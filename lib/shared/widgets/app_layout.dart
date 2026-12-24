import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../l10n/app_localizations.dart';
import 'app_logo.dart';
import 'app_notification_bell.dart';
import 'app_page_header.dart';
import 'app_pressable.dart';
import 'app_shell.dart';
import 'web/web_top_bar.dart';
import 'app_widgets.dart';
import 'unsaved_changes.dart';

// The phone layout kit of the approved Stitch design ("Forever One
// Mobile"). Screens are moved onto these one by one; each widget only draws,
// the data and the actions come from the screen.
//
//   AppMainTopBar     ☰ · logo + company · bell        (Home, Sales, Stock,
//                                                       Customers, More)
//   AppDetailTopBar   ← or × · title                    (details, forms)
//   AppSearchField    search, optional scan button
//   AppSummaryCard    label over a big figure; AppSummaryGrid lays out two
//   AppFilterChips    "All (7)", "Unpaid (6)"…
//   AppListRow        initials avatar · title/subtitle · value/pill
//   AppStatusPill     (app_status_pill.dart) fixed colours per status
//   AppAddFab         (app_page_header.dart) "+ New …"
//   AppFormSection    (app_widgets.dart) titled white card for forms
//   AppFixedActionButton (app_widgets.dart) Save at the bottom
//   AppDrawer, AppTabsScaffold: the drawer and the bottom bar.

// ═════════════════════════ Top bars ═════════════════════════

/// The top bar of the five main screens: ☰ on the left (opens the drawer),
/// the logo with "Forever One" and the company name, and the one
/// notification bell with its count on the right. No account button: the
/// user is shown in the drawer, on More and in the Home greeting.
class AppMainTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppMainTopBar({super.key});

  static const double barHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(
        authNotifierProvider.select((s) => s.user?.companyName ?? ''));
    // With the permanent web sidebar there is no drawer to open.
    final sidebar = isDesktopLayout(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Material(
        color: AppColors.surface,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: SizedBox(
            height: barHeight - 1,
            child: Padding(
              padding: EdgeInsets.only(left: sidebar ? 16 : 4, right: 4),
              child: Row(
                children: [
                  if (!sidebar) AppMenuButton(tooltip: l10n.openMenu),
                  const SizedBox(width: 4),
                  const AppLogo(size: 40, semanticLabel: null),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.appTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.titleMd.copyWith(fontSize: 17)),
                          if (company.isNotEmpty)
                            Text(company,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.font(
                                    size: 13,
                                    height: 18 / 13,
                                    color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                  const AppNotificationBell(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The top bar of detail screens and forms: a back arrow (or × for a form
/// opened as a sheet) and the title in sentence case. Nothing else, except
/// [actions] where the app has one (My profile's pencil).
class AppDetailTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppDetailTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.close,
    this.onBack,
    this.backRoute = '/',
    this.actions = const [],
  });

  /// Sentence case ("Customer details"), from the ARB files.
  final String title;

  /// A short line under the title ("13 alerts" on Notifications).
  final String? subtitle;

  /// × instead of ←. Null: × when the route is a full-screen dialog.
  final bool? close;

  /// Replaces the default pop (to confirm discarding a form, say).
  final VoidCallback? onBack;

  /// Where back goes when there is nothing to pop (drawer pages).
  final String backRoute;

  final List<Widget> actions;

  static const double barHeight = 60;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final route = ModalRoute.of(context);
    final asCross =
        close ?? (route is PageRoute && route.fullscreenDialog);

    // The web layout has one top bar; a page opened from the sidebar has
    // nothing to go back to.
    if (isDesktopLayout(context)) {
      return WebTopBar(
        title: title,
        subtitle: subtitle,
        actions: actions,
        onBack: (route?.canPop ?? false)
            ? onBack ?? () => Navigator.of(context).maybePop()
            : null,
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Material(
        color: AppColors.canvas,
        child: Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: SizedBox(
            height: barHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  AppIconButton(
                    icon: asCross ? Icons.close : Icons.arrow_back,
                    tooltip: asCross ? l10n.close : l10n.back,
                    color: AppColors.textPrimary,
                    onTap: onBack ??
                        () async {
                          // maybePop, so a form with changes asks first.
                          final nav = Navigator.of(context);
                          if (nav.canPop()) {
                            nav.maybePop();
                            return;
                          }
                          // A page the drawer opened replaced the route, so
                          // there is nothing to pop: go to its parent, once a
                          // form with changes (Stock movement) has asked.
                          if (!await UnsavedChanges.confirmLeaveAny(context)) {
                            return;
                          }
                          if (context.mounted) {
                            GoRouter.maybeOf(context)?.go(backRoute);
                          }
                        },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.headlineMd,
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.labelMd
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════ Search ═════════════════════════

/// The search field of the list screens: white, 52 high, a magnifier, a
/// clear button once something is typed, and an optional navy scan button
/// on the right (Stock: search by name or scan a code).
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.onScan,
    this.autofocus = false,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  /// Shows the scan button when set.
  final VoidCallback? onScan;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final none = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppColors.cardShadow,
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.search,
          style: AppTheme.bodyLg,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTheme.bodyLg.copyWith(color: AppColors.textMuted),
            constraints: const BoxConstraints(minHeight: 52),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            fillColor: AppColors.surface,
            border: none,
            enabledBorder: none,
            focusedBorder: none.copyWith(
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2)),
            prefixIcon: const Icon(Icons.search,
                size: 24, color: AppColors.iconMuted),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (value.text.isNotEmpty)
                  IconButton(
                    tooltip: l10n.clearSearch,
                    icon: const Icon(Icons.close,
                        size: 20, color: AppColors.iconMuted),
                    onPressed: () {
                      _controller.clear();
                      widget.onChanged('');
                    },
                  ),
                if (widget.onScan != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Tooltip(
                      message: l10n.scanCode,
                      child: Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        child: InkWell(
                          onTap: widget.onScan,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          child: Semantics(
                            button: true,
                            label: l10n.scanCode,
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(Icons.qr_code_scanner,
                                  size: 22, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════ Summary figures ═════════════════════════

/// A figure card: label over a big tabular number ("Stock value
/// 4 580.30 DT"). A [tone] tints the card for a status figure (Low stock:
/// amber, Out of stock: red) and adds a dot before the label; [onTap] adds an
/// arrow. The value is a ready-formatted string from the screen.
class AppSummaryCard extends StatelessWidget {
  const AppSummaryCard({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.tone,
    this.valueColor,
    this.onTap,
    this.icon,
    this.dense = false,
    this.showArrow = true,
  });

  final String label;
  final String value;

  /// A small icon in the top-right corner (Sales: Invoiced, Paid…).
  final IconData? icon;

  /// Smaller padding and figure, for four cards above a list.
  final bool dense;

  /// The → after the label when the card is tappable.
  final bool showArrow;

  /// A line under the figure ("8 overdue invoices").
  final String? caption;

  /// Status colouring; null is a plain white card.
  final AppStatusTone? tone;

  /// Colour of the figure on a white card (green net position, red overdue).
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = tone == null ? null : statusToneColors(tone!);
    final fg = c?.fg ?? AppColors.textPrimary;

    final card = Container(
      padding: EdgeInsets.all(dense ? 14 : AppSpacing.lg),
      decoration: BoxDecoration(
        color: c?.bg ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c?.border ?? AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            if (c != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: c.dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.labelLg.copyWith(
                      color: c?.fg ?? AppColors.textSecondary)),
            ),
            if (onTap != null && showArrow)
              Icon(Icons.arrow_forward, size: 20, color: c?.fg ?? AppColors.icon)
            else if (icon != null)
              Icon(icon, size: 20, color: c?.fg ?? AppColors.iconMuted),
          ]),
          SizedBox(height: dense ? 6 : AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                maxLines: 1,
                style: AppTheme.currencyDisplay.copyWith(
                    fontSize: dense ? 22 : null,
                    height: dense ? 28 / 22 : null,
                    color: valueColor ?? fg)),
          ),
          if (caption != null && caption!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(caption!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(container: true, child: card);
    }
    return AppPressable(
      onTap: onTap,
      semanticLabel: '$label, $value',
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: card,
    );
  }
}

/// Summary cards two per row, equal heights, 12 apart.
class AppSummaryGrid extends StatelessWidget {
  const AppSummaryGrid({super.key, required this.cards, this.perRow = 2});

  final List<Widget> cards;

  /// Cards per row (2 by default; 3 for a trio of short figures).
  final int perRow;

  @override
  Widget build(BuildContext context) {
    if (perRow == 3 && cards.length == 3) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: cards[i]),
            ],
          ],
        ),
      );
    }
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpacing.gap));
      // An odd last card takes the whole row.
      if (i + 1 >= cards.length) {
        rows.add(SizedBox(width: double.infinity, child: cards[i]));
        break;
      }
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: cards[i]),
            const SizedBox(width: AppSpacing.gap),
            Expanded(
                child: i + 1 < cards.length ? cards[i + 1] : const SizedBox()),
          ],
        ),
      ));
    }
    return Column(children: rows);
  }
}

// ═════════════════════════ Filter chips ═════════════════════════

/// One filter: its label, how many rows it keeps (null hides the count) and
/// the value handed back when chosen.
class AppChipOption<T> {
  const AppChipOption({required this.value, required this.label, this.count});
  final T value;
  final String label;
  final int? count;
}

/// A horizontal row of filter chips with counts: "All (7)", "Unpaid (6)".
/// Selected: navy with white text; the others white with a grey border.
/// They wrap onto a second row when they do not fit: no chip is ever
/// hidden past the screen edge.
class AppFilterChips<T> extends StatefulWidget {
  const AppFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.page),
  });

  final List<AppChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsets padding;

  @override
  State<AppFilterChips<T>> createState() => _AppFilterChipsState<T>();
}

class _AppFilterChipsState<T> extends State<AppFilterChips<T>> {
  final _scroll = ScrollController();
  final _row = GlobalKey();
  final _keys = <int, GlobalKey>{};

  @override
  void didUpdateWidget(covariant AppFilterChips<T> old) {
    super.didUpdateWidget(old);
    // Chosen elsewhere (a summary card, the filter sheet): bring the
    // selected chip into view so the row never hides the active filter.
    if (old.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final i = widget.options.indexWhere((o) => o.value == widget.selected);
    final chip = _keys[i]?.currentContext?.findRenderObject() as RenderBox?;
    final row = _row.currentContext?.findRenderObject() as RenderBox?;
    if (chip == null || row == null) return;
    final left = chip.localToGlobal(Offset.zero, ancestor: row).dx;
    final view = _scroll.position.viewportDimension;
    final pad = widget.padding.left;
    final offset = _scroll.offset;
    double? target;
    if (left + pad < offset) {
      target = left;
    } else if (left + pad + chip.size.width > offset + view) {
      target = left + pad + chip.size.width - view + widget.padding.right;
    }
    if (target == null) return;
    _scroll.animateTo(
      target.clamp(0.0, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    return Padding(
      padding: widget.padding,
      child: Wrap(
        key: _row,
        spacing: AppSpacing.sm,
        runSpacing: 2,
        children: [
          for (var i = 0; i < options.length; i++)
            _FilterChip(
              key: _keys.putIfAbsent(i, GlobalKey.new),
              label: options[i].count == null
                  ? options[i].label
                  : '${options[i].label} (${options[i].count})',
              selected: options[i].value == widget.selected,
              onTap: () => widget.onSelected(options[i].value),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 40 high visually, inside a 44 touch target.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: AppPressable(
        onTap: onTap,
        selected: selected,
        semanticLabel: label,
        color: selected ? AppColors.primary : AppColors.surface,
        hoverColor: selected ? AppColors.primaryHover : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border),
          ),
          // Centre widthFactor 1: the chip is as wide as its text, so
          // several fit on a row.
          child: Center(
            widthFactor: 1,
            child: Text(label,
                maxLines: 1,
                style: AppTheme.font(
                  size: 15,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Colors.white : AppColors.textSecondary,
                )),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════ List rows ═════════════════════════

/// A name's initials on a light navy square ("Café Majestic" → "CM").
class AppInitialsAvatar extends StatelessWidget {
  const AppInitialsAvatar(this.name, {super.key, this.size = 44, this.solid = false});

  final String name;
  final double size;

  /// Navy square with white initials (detail page header).
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: solid ? AppColors.primary : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(size * 0.22),
        ),
        child: Text(
          AppLeadingTile.initialsOf(name),
          style: AppTheme.font(
            size: size * 0.36,
            weight: FontWeight.w700,
            color: solid ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// A row of a list screen, as a white card: optional leading (initials
/// avatar, icon tile), the title and a grey subtitle, and on the right a
/// value over a status pill. Structured on purpose: never an ID or an
/// internal code; the screen passes names, dates and amounts.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.value,
    this.valueColor,
    this.status,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Usually an [AppInitialsAvatar].
  final Widget? leading;

  /// A ready-formatted figure ("561.88 DT"), right aligned, tabular.
  final String? value;
  final Color? valueColor;

  /// The pill under the value.
  final Widget? status;

  /// Replaces value + status when the row needs something else.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final right = trailing ??
        (value == null && status == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (value != null)
                    Text(value!,
                        maxLines: 1,
                        style: AppTheme.currencyRow.copyWith(
                            fontSize: 17,
                            color: valueColor ?? AppColors.textPrimary)),
                  if (value != null && status != null)
                    const SizedBox(height: 6),
                  ?status,
                ],
              ));

    final row = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.titleMd.copyWith(fontSize: 17)),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.font(
                          size: 15,
                          height: 20 / 15,
                          color: AppColors.textSecondary,
                          tabularFigures: true)),
                ],
              ],
            ),
          ),
          if (right != null) ...[const SizedBox(width: AppSpacing.md), right],
        ],
      ),
    );

    if (onTap == null) return row;
    return AppPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: row,
    );
  }
}
