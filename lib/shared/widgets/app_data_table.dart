import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, toBeginningOfSentenceCase;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'app_motion.dart';
import 'app_pressable.dart';
import 'app_layout.dart' as kit;
import 'app_shell.dart';
import 'app_status_pill.dart';
import 'app_widgets.dart' show AppRowMenu;

/// Lower case without accents, for sorting text the way people expect
/// (é, è, ê → e; ç → c; …).
String foldAccents(String s) {
  const from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyyoa';
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}

/// The phone list label for a date: Today, Yesterday, This week, This month,
/// then the month ("October 2026"). Rows must be sorted newest first.
String phoneDayGroup(
  AppLocalizations l10n,
  String locale,
  DateTime date, [
  DateTime? now,
]) {
  final n = now ?? DateTime.now();
  final days = DateTime(
    n.year,
    n.month,
    n.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (days <= 0) return l10n.today;
  if (days == 1) return l10n.yesterday;
  // The calendar week, from Monday: "This week" never shows last Saturday.
  if (days < n.weekday) return l10n.thisWeek;
  if (date.year == n.year && date.month == n.month) return l10n.periodThisMonth;
  return toBeginningOfSentenceCase(DateFormat('MMMM y', locale).format(date)) ??
      '';
}

/// One column of an [AppDataTable].
///
/// Column order on every list: name first, then information columns, then
/// amounts, then Status, then the ⋮ menu.
class AppTableColumn<T> {
  final String label;

  /// Title used on phones when [label] is long ("Total" for "Total incl.
  /// VAT"), so the column stays as narrow as its values.
  final String? shortLabel;

  /// The FIRST column (the name) is flexible and takes all remaining width.
  /// Other columns are sized to their content: give [measure] (the text the
  /// cell shows) and the table measures the widest value. Without [measure],
  /// [width] is used as a fixed width.
  final double? width;

  /// Upper bound for a measured column (long values are ellipsized).
  final double maxWidth;

  /// Right-aligned (amounts, quantities).
  final bool numeric;

  /// The cell is a status chip (measured with chip padding).
  final bool chip;

  /// Only shown when the table is at least this wide (0 = always).
  /// Phones get the essential columns; tablets and the web get the rest.
  final double showFrom;

  final Widget Function(T row) cell;

  /// The text a cell shows, used to size the column to its content.
  final String Function(T row)? measure;

  /// What the cell shows on phones when it differs ("7 left" for "7").
  final String Function(T row)? phoneMeasure;

  /// Tapping the title sorts by this value; null = not sortable.
  final Comparable<Object?> Function(T row)? sortValue;

  /// Kept for older call sites: ignored, the first column always flexes.
  final int flex;

  const AppTableColumn({
    required this.label,
    required this.cell,
    this.shortLabel,
    this.width,
    this.maxWidth = 180,
    this.numeric = false,
    this.chip = false,
    this.showFrom = 0,
    this.measure,
    this.phoneMeasure,
    this.sortValue,
    this.flex = 1,
  });
}

/// A filter shown in the table toolbar (status, period…).
class AppTableFilter<T> {
  final String label;
  final List<AppFilterOption<T>> options;
  const AppTableFilter({required this.label, required this.options});
}

class AppFilterOption<T> {
  final String label;

  /// Null = "All" (keeps every row).
  final bool Function(T row)? test;
  const AppFilterOption(this.label, [this.test]);
}

/// One sort of the phone filter sheet: [label] sorts on [column] in the
/// given direction ("Date (newest first)" = date column, descending).
class AppSortChoice {
  final String label;
  final int column;
  final bool ascending;
  const AppSortChoice(this.label, this.column, {this.ascending = true});
}

/// One figure of the summary strip above a table (Invoiced, Paid, Unpaid…).
/// Tapping it selects tab [tab] when given.
class AppTableStat {
  final String label;
  final String value;
  final Color? color;
  final int? tab;

  /// Phones: a small icon in the card's corner (Stitch summary tiles).
  final IconData? icon;

  /// Phones: tints the card (Low stock amber, Overdue red). Null: taken
  /// from [color] (warning / danger text colours tint, others don't).
  final AppStatusTone? tone;
  const AppTableStat({
    required this.label,
    required this.value,
    this.color,
    this.tab,
    this.icon,
    this.tone,
  });
}

/// Width of the table currently laid out, readable by cells:
/// `AppTableWidth.of(context) >= 760` tells a cell whether a column with
/// `showFrom: 760` is visible (e.g. don't repeat the date under the name when
/// the Date column shows it).
class AppTableWidth extends InheritedWidget {
  final double width;

  /// The table is in its phone layout (one card per row).
  final bool phone;
  const AppTableWidth({
    super.key,
    required this.width,
    this.phone = false,
    required super.child,
  });

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppTableWidth>()?.width ??
      MediaQuery.sizeOf(context).width;

  /// Whether cells are drawn in a phone row card (bigger type, as on the
  /// Stitch list screens).
  static bool isPhone(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppTableWidth>()?.phone ??
      MediaQuery.sizeOf(context).width < 600;

  @override
  bool updateShouldNotify(AppTableWidth old) =>
      old.width != width || old.phone != phone;
}

/// The shared list table.
///
/// - One white bordered container: header row of column titles, then compact
///   rows (58px; a long name wraps onto 2 lines before being cut).
/// - The name column takes all remaining width; other columns are as wide as
///   their content; the status chip sits right before the ⋮ menu.
/// - Tap a title to sort; tap anywhere on a row to open it; hover highlights.
/// - Wide screens (≥ 840px): content max 1200px centred, a toolbar (search,
///   filters, result count, add button) and pagination (25 per page).
/// - Phones: simple scrolling, with bottom room for the floating add button.
class AppDataTable<T> extends StatefulWidget {
  final List<AppTableColumn<T>> columns;
  final List<T> rows;
  final void Function(T row)? onRowTap;
  final Widget Function(T row)? rowMenu;

  final int? initialSortColumn;
  final bool initialAscending;

  /// Widgets shown above the table inside the same scroll view (filters).
  final List<Widget> header;

  /// Extra bottom padding on phones (room for the floating add button).
  final double bottomPadding;

  /// Toolbar (wide screens): search over this text, these filters, and an
  /// add button.
  final String Function(T row)? searchText;
  final String? searchHint;
  final List<AppTableFilter<T>> filters;
  final VoidCallback? onAdd;
  final String? addLabel;

  /// Phones: true while the list is scrolled, so the page's floating add
  /// button can shrink to a round "+".
  final ValueNotifier<bool>? fabCompact;

  /// Phones: figure cards per row (2, or 3 for a trio).
  final int phoneSummaryColumns;

  /// Rows per page on wide screens.
  final int pageSize;

  /// Status tabs with counts ("All 57 · Unpaid 11 · …"): underline tabs at
  /// the top of the table on wide screens, chips above the list on phones.
  /// They filter on every screen size.
  final AppTableFilter<T>? tabs;

  /// Figures shown above the table; tapping one selects its tab.
  final List<AppTableStat> summary;

  /// Wide screens: the selected row is highlighted and [detailPanel] is shown
  /// beside the table. The PAGE owns the selection; the table only lays it
  /// out. Phones ignore both and keep navigating to the detail page.
  final bool Function(T row)? isSelected;
  final Widget? detailPanel;

  /// Called when the selected row is no longer in the filtered rows (a tab or
  /// search hid it), so the page can close its panel.
  final VoidCallback? onSelectionHidden;

  /// Phones: rows are split into labelled cards ("Today", "Yesterday",
  /// "Earlier") by this key, while the list keeps its initial sort.
  final String Function(T row)? phoneGroup;

  /// Phones: a widget before the name (an initials avatar, a category tile).
  final Widget Function(T row)? phoneLeading;

  /// Phones: the page title at the top of the list ("Sales") with a count
  /// pill ("67 sales"), under the main top bar, as on the Stitch screens.
  final String? phoneTitle;
  final String? phoneCount;

  /// Phones: a scan button in the search field (Stock).
  final VoidCallback? onScan;

  /// Phones: show the [tabs] as chips. Off where the summary cards already
  /// pick them (Stock: its chips are the categories).
  final bool phoneTabChips;

  /// Phones: a filter button beside the title (Stitch "Sales") opening a
  /// sheet with these sorts and the [tabs] as status chips.
  final List<AppSortChoice>? phoneSorts;

  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.rowMenu,
    this.initialSortColumn,
    this.initialAscending = true,
    this.header = const [],
    this.bottomPadding = 112,
    this.searchText,
    this.searchHint,
    this.filters = const [],
    this.onAdd,
    this.addLabel,
    this.fabCompact,
    this.phoneSummaryColumns = 2,
    this.pageSize = 25,
    this.tabs,
    this.summary = const [],
    this.isSelected,
    this.detailPanel,
    this.onSelectionHidden,
    this.phoneGroup,
    this.phoneLeading,
    this.phoneTitle,
    this.phoneCount,
    this.onScan,
    this.phoneTabChips = true,
    this.phoneSorts,
  });

  /// Width of the side panel on wide screens.
  static const double panelWidth = 380;

  /// Where the toolbar, pagination and 1200px cap kick in.
  static const double wideFrom = 840;
  static const double maxContentWidth = 1200;

  @override
  State<AppDataTable<T>> createState() => _AppDataTableState<T>();
}

class _AppDataTableState<T> extends State<AppDataTable<T>> {
  int? _sortColumn;
  bool _ascending = true;
  String _query = '';
  late List<int> _filterChoice;
  int _page = 0;
  int _tab = 0;

  /// Rows fade in only while the table first appears; rows built later
  /// (scrolled into view, next page) show at once.
  bool _entering = true;
  Timer? _enteringTimer;
  final _scroll = ScrollController();

  void _selectTab(int i) => setState(() {
    _tab = i;
    _page = 0;
  });

  @override
  void dispose() {
    _enteringTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// A new page starts at its first row, not where the pager was.
  void _goToPage(int page) {
    setState(() => _page = page);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  static const double _menuWidth = 40;
  static const double _hPad = 14;
  static const double _gap = 12;
  static const double _phoneGap = 10;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final n = widget.fabCompact;
      if (n != null && _scroll.hasClients) n.value = _scroll.offset > 24;
    });
    _enteringTimer = Timer(const Duration(milliseconds: 900), () {
      _entering = false;
    });
    _sortColumn = widget.initialSortColumn;
    _ascending = widget.initialAscending;
    _filterChoice = List.filled(widget.filters.length, 0);
  }

  @override
  void didUpdateWidget(covariant AppDataTable<T> old) {
    super.didUpdateWidget(old);
    if (old.filters.length != widget.filters.length) {
      _filterChoice = List.filled(widget.filters.length, 0);
    }
  }

  /// Rows matching the search and toolbar filters, before the tab: the base
  /// for the tab counts.
  Iterable<T> _searched(bool wide) {
    Iterable<T> rows = widget.rows;
    if (_query.trim().isNotEmpty && widget.searchText != null) {
      final q = _query.trim().toLowerCase();
      rows = rows.where((r) => widget.searchText!(r).toLowerCase().contains(q));
    }
    return rows;
  }

  List<T> _visibleRows(bool wide) {
    Iterable<T> rows = _searched(wide);
    final tabs = widget.tabs;
    if (tabs != null && _tab < tabs.options.length) {
      final test = tabs.options[_tab].test;
      if (test != null) rows = rows.where(test);
    }
    if (wide) {
      for (var i = 0; i < widget.filters.length; i++) {
        final test = widget.filters[i].options[_filterChoice[i]].test;
        if (test != null) rows = rows.where(test);
      }
    }
    final list = rows.toList();
    final col = _sortColumn;
    if (col != null && col < widget.columns.length) {
      final key = widget.columns[col].sortValue;
      if (key != null) {
        list.sort((a, b) {
          final ka = key(a), kb = key(b);
          // Text sorts like a dictionary: "Épicerie" next to "Emballage",
          // not after "Produits".
          final r = ka is String && kb is String
              ? foldAccents(ka).compareTo(foldAccents(kb))
              : Comparable.compare(ka, kb);
          return _ascending ? r : -r;
        });
      }
    }
    return list;
  }

  /// Phones: sort and status in one sheet. Each choice applies at once; the
  /// button closes the sheet and says how many rows are left.
  Future<void> _openFilterSheet(List<int> tabCounts) async {
    final sorts = widget.phoneSorts!;
    final tabs = widget.tabs;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) {
          final l10n = AppLocalizations.of(sheet)!;
          void apply(VoidCallback change) {
            setState(change);
            setSheet(() {});
          }

          Widget section(String text) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              text.toUpperCase(),
              style: AppTheme.font(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          );

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.sortAndFilter,
                              style: AppTheme.heading(size: 20),
                            ),
                          ),
                          TextButton(
                            onPressed: () => apply(() {
                              _tab = 0;
                              _page = 0;
                              _sortColumn = widget.initialSortColumn;
                              _ascending = widget.initialAscending;
                            }),
                            child: Text(l10n.resetFilters),
                          ),
                        ],
                      ),
                    ),
                    section(l10n.sortBy),
                    for (final o in sorts)
                      ListTile(
                        minTileHeight: 52,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        title: Text(
                          o.label,
                          style: AppTheme.font(
                            size: 16,
                            weight:
                                _sortColumn == o.column &&
                                    _ascending == o.ascending
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        trailing:
                            _sortColumn == o.column && _ascending == o.ascending
                            ? const Icon(Icons.check, color: AppColors.primary)
                            : null,
                        onTap: () => apply(() {
                          _sortColumn = o.column;
                          _ascending = o.ascending;
                        }),
                      ),
                    if (tabs != null) ...[
                      section(tabs.label),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < tabs.options.length; i++)
                              ChoiceChip(
                                label: Text(
                                  '${tabs.options[i].label} (${tabCounts[i]})',
                                ),
                                selected: _tab == i,
                                showCheckmark: false,
                                labelStyle: AppTheme.font(
                                  size: 15,
                                  weight: FontWeight.w500,
                                  tabularFigures: true,
                                  color: _tab == i
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                                selectedColor: AppColors.primary,
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: _tab == i
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                onSelected: (_) => apply(() {
                                  _tab = i;
                                  _page = 0;
                                }),
                              ),
                          ],
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => Navigator.of(sheet).pop(),
                        child: Text(
                          l10n.showResults(_visibleRows(false).length),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _toggleSort(int index) {
    setState(() {
      if (_sortColumn == index) {
        _ascending = !_ascending;
      } else {
        _sortColumn = index;
        _ascending = true;
      }
    });
  }

  // ── Content-sized columns ──

  double _textWidth(String text, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      // The cells follow the system text size, so the measure must too.
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return tp.width;
  }

  /// Width of every non-first column: the widest of its header and its values.
  /// On phones ([headers] false) only the values count: a long title such
  /// as "Total incl. VAT" is ellipsized instead of stealing the name's room.
  Map<int, double> _columnWidths(
    List<int> visible,
    List<T> rows, {
    bool headers = true,
  }) {
    final head = AppTheme.font(size: 12, weight: FontWeight.w500);
    // Phones draw values at 17 bold (AppCellText), so measure them so.
    final value = AppTheme.font(
      size: headers ? 14 : 17,
      weight: headers ? FontWeight.w600 : FontWeight.w700,
      tabularFigures: true,
    );
    final chip = AppTheme.font(size: 12, weight: FontWeight.w500);
    final widths = <int, double>{};
    for (final i in visible.skip(1)) {
      final c = widget.columns[i];
      if (c.measure == null) {
        widths[i] = c.width ?? 80;
        continue;
      }
      // Wide: the title plus room for its sort arrow. Phones: the title's
      // own width (never cut to an icon), plus the arrow only on the column
      // actually sorted — other columns show no arrow there.
      // Phones draw no column titles (sorting is the Sort button), so only
      // the values count there.
      var w = headers
          ? _textWidth(c.label, head) + (c.sortValue == null ? 0 : 18)
          : 0.0;
      final measure = !headers && c.phoneMeasure != null
          ? c.phoneMeasure!
          : c.measure!;
      for (final r in rows) {
        final t = measure(r);
        // A phone measure is a pill label ("Out of stock"): add its padding.
        final tw = c.chip || (!headers && c.phoneMeasure != null)
            ? _textWidth(t, chip) + 30
            : _textWidth(t, value);
        if (tw > w) w = tw;
      }
      widths[i] = (w + (headers ? 6 : 2)).clamp(32, c.maxWidth).toDouble();
    }
    return widths;
  }

  Widget _cell(AppTableColumn<T> c, Widget child, double? width) {
    final aligned = Align(
      // Chips sit at the right edge, flush against the ⋮ menu whatever
      // their length ("Paid" vs "Partially paid").
      alignment: c.numeric || c.chip
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: child,
    );
    return width == null
        ? Expanded(child: aligned)
        : SizedBox(width: width, child: aligned);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, box) {
        // Wide follows the shell (sidebar shown = toolbar, no FAB), so the add
        // action is never missing; outside a shell (tests) the width decides.
        final wide =
            AppShellScope.maybeOf(context)?.sidebarVisible ??
            box.maxWidth >= AppDataTable.wideFrom;
        // The web layout: separate figure cards, tabs and search in one
        // card, then the table card.
        final desktop = isDesktopLayout(context);
        final pad = wide ? 24.0 : AppSpacing.page;
        final frameWidth = (box.maxWidth - 2 * pad)
            .clamp(0, desktop ? 1232 : AppDataTable.maxContentWidth)
            .toDouble();
        final sidePad = (box.maxWidth - frameWidth) / 2;
        // On wide screens an open detail panel takes its share of the frame.
        final panelOpen = wide && widget.detailPanel != null;
        final contentWidth = panelOpen
            ? (frameWidth - AppDataTable.panelWidth - 20)
                  .clamp(0, frameWidth)
                  .toDouble()
            : frameWidth;

        final visible = [
          for (var i = 0; i < widget.columns.length; i++)
            if (contentWidth >= widget.columns[i].showFrom) i,
        ];
        final all = _visibleRows(wide);
        final pageCount = wide ? ((all.length - 1) ~/ widget.pageSize) + 1 : 1;
        final page = _page.clamp(0, pageCount - 1);
        final rows = wide
            ? all.skip(page * widget.pageSize).take(widget.pageSize).toList()
            : all;
        // Phones stack the status chip under the amount before it, as on the
        // approved Phone board: one right-hand column instead of two, so the
        // name keeps most of the row.
        int? stackChip;
        int? stackInto;
        if (!wide) {
          final chipPos = visible.indexWhere((i) => widget.columns[i].chip);
          for (var p = chipPos - 1; p > 0; p--) {
            if (widget.columns[visible[p]].numeric) {
              stackInto = visible[p];
              stackChip = visible[chipPos];
              break;
            }
          }
        }
        final laidOut = [
          for (final i in visible)
            if (i != stackChip) i,
        ];
        final widths = _columnWidths(
          visible,
          rows.isEmpty ? all : rows,
          headers: wide,
        );
        if (stackInto != null && stackChip != null) {
          final a = widths[stackInto] ?? 0, b = widths[stackChip] ?? 0;
          widths[stackInto] = a > b ? a : b;
        }
        // Phones show no ⋮ (Stitch rows): a long press opens the same
        // actions in a sheet.
        final hasMenu = wide && widget.rowMenu != null;
        final isSelected = widget.isSelected;
        if (panelOpen &&
            isSelected != null &&
            widget.onSelectionHidden != null &&
            !all.any(isSelected)) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => widget.onSelectionHidden?.call(),
          );
        }
        final tabs = widget.tabs;
        final searched = tabs == null ? const [] : _searched(wide).toList();
        final tabCounts = [
          if (tabs != null)
            for (final o in tabs.options)
              o.test == null
                  ? searched.length
                  : searched.where((r) => o.test!(r as T)).length,
        ];
        final tabsOnTop = wide && !desktop && tabs != null;
        // Hidden columns stay sortable (the date on phones), so the list can
        // always go back to its initial order.
        final sortable = [
          for (var i = 0; i < widget.columns.length; i++)
            if (widget.columns[i].sortValue != null) i,
        ];

        // Phones group rows into labelled cards while the list keeps its
        // initial order (a day label means nothing when sorted by amount).
        final group =
            !wide &&
                widget.phoneGroup != null &&
                _sortColumn == widget.initialSortColumn &&
                _ascending == widget.initialAscending
            ? widget.phoneGroup
            : null;

        Widget rowCells(Widget Function(int i) cellOf) => Row(
          children: [
            for (final i in laidOut) ...[
              if (i != laidOut.first) SizedBox(width: wide ? _gap : _phoneGap),
              _cell(
                widget.columns[i],
                cellOf(i),
                i == laidOut.first ? null : widths[i],
              ),
            ],
            if (hasMenu) const SizedBox(width: 4),
          ],
        );

        Widget headerRow() => Container(
          height: 40,
          padding: EdgeInsets.only(
            left: _hPad,
            right: hasMenu ? _menuWidth : _hPad,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            border: const Border.fromBorderSide(
              BorderSide(color: AppColors.border),
            ),
            borderRadius: tabsOnTop
                ? null
                : const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.card),
                  ),
          ),
          child: rowCells(
            (i) => _HeaderLabel(
              label: wide
                  ? widget.columns[i].label
                  : (widget.columns[i].shortLabel ?? widget.columns[i].label),
              sortable: widget.columns[i].sortValue != null,
              active: _sortColumn == i,
              ascending: _ascending,
              numeric: widget.columns[i].numeric,
              compact: !wide,
              onTap: widget.columns[i].sortValue == null
                  ? null
                  : () => _toggleSort(i),
            ),
          ),
        );

        Widget row(
          T item, {
          required bool first,
          required bool last,
          required int index,
        }) {
          final selected = panelOpen && isSelected != null && isSelected(item);
          final content = Container(
            constraints: BoxConstraints(minHeight: wide ? 58 : 76),
            padding: wide
                ? EdgeInsets.only(left: _hPad, right: hasMenu ? 0 : _hPad)
                : const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                if (!wide && widget.phoneLeading != null) ...[
                  widget.phoneLeading!(item),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: rowCells(
                    (i) => i == stackInto && stackChip != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              widget.columns[i].cell(item),
                              const SizedBox(height: 6),
                              widget.columns[stackChip].cell(item),
                            ],
                          )
                        : widget.columns[i].cell(item),
                  ),
                ),
                if (hasMenu)
                  SizedBox(width: _menuWidth, child: widget.rowMenu!(item)),
              ],
            ),
          );
          final tappable = widget.onRowTap == null
              ? content
              : AppPressable(
                  onTap: () => widget.onRowTap!(item),
                  borderRadius: BorderRadius.zero,
                  selected: selected,
                  hoverColor: AppColors.surfaceAlt,
                  child: content,
                );
          final Widget cell;
          if (wide) {
            cell = Container(
              decoration: BoxDecoration(
                color: selected ? AppColors.rowSelected : AppColors.surface,
                border: const Border(
                  left: BorderSide(color: AppColors.border),
                  right: BorderSide(color: AppColors.border),
                  bottom: BorderSide(color: AppColors.border),
                ),
              ),
              child: tappable,
            );
          } else {
            // Phones: every row is its own white card (Stitch list screens).
            final menu = widget.rowMenu;
            cell = Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.cardShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sheet - 1),
                  child: GestureDetector(
                    onLongPress: menu == null
                        ? null
                        : () => _showRowActions(context, menu(item)),
                    child: tappable,
                  ),
                ),
              ),
            );
          }
          return AppEntrance(
            index: index,
            stagger: AppMotion.stagger,
            offset: 6,
            animate: _entering,
            child: cell,
          );
        }

        List<Widget> rowWidgets() {
          final out = <Widget>[];
          String? previous;
          for (var i = 0; i < rows.length; i++) {
            final g = group?.call(rows[i]);
            final next = group != null && i + 1 < rows.length
                ? group(rows[i + 1])
                : null;
            final starts = g != null && (i == 0 || g != previous);
            if (starts) out.add(_GroupLabel(g, first: i == 0));
            out.add(
              row(
                rows[i],
                first: !wide && (i == 0 || starts),
                last: i == rows.length - 1 || (g != null && next != g),
                index: i,
              ),
            );
            previous = g;
          }
          return out;
        }

        final showToolbar =
            wide &&
            (widget.searchText != null ||
                widget.filters.isNotEmpty ||
                widget.onAdd != null);

        String sortText() {
          final c = _sortColumn;
          if (c == null || c >= widget.columns.length) return l10n.sortBy;
          // Same words as the filter sheet when it offers this sort.
          for (final o in widget.phoneSorts ?? const <AppSortChoice>[]) {
            if (o.column == c && o.ascending == _ascending) return o.label;
          }
          final key = widget.columns[c].sortValue;
          final sample = all.isEmpty || key == null ? null : key(all.first);
          final dir = sample is DateTime
              ? (_ascending ? l10n.sortOldestFirst : l10n.sortNewestFirst)
              : sample is num
              ? (_ascending ? l10n.sortLowestFirst : l10n.sortHighestFirst)
              : (_ascending ? l10n.sortAZ : l10n.sortZA);
          return '${widget.columns[c].label} ($dir)';
        }

        final items = <Widget>[
          if (!wide && widget.phoneTitle != null)
            _PhoneTitle(
              widget.phoneTitle!,
              count: widget.phoneCount,
              onFilter: widget.phoneSorts == null
                  ? null
                  : () => _openFilterSheet(tabCounts),
              filterActive:
                  _tab != 0 ||
                  _sortColumn != widget.initialSortColumn ||
                  _ascending != widget.initialAscending,
            ),
          // Phones: the search field right under the title (the web has it
          // in the toolbar). Same local filter on both.
          if (!wide && widget.searchText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: kit.AppSearchField(
                hint: widget.searchHint ?? l10n.search,
                onChanged: (v) => setState(() => _query = v),
                onScan: widget.onScan,
              ),
            ),
          ...widget.header,
          if (widget.summary.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(bottom: wide ? 16 : 14),
              child: desktop
                  ? _SummaryCards(
                      stats: widget.summary,
                      onTab: tabs == null ? null : _selectTab,
                    )
                  : wide
                  ? _SummaryStrip(
                      stats: widget.summary,
                      compact: false,
                      onTab: tabs == null ? null : _selectTab,
                    )
                  : _PhoneSummary(
                      perRow: widget.phoneSummaryColumns,
                      stats: widget.summary,
                      onTab: tabs == null ? null : _selectTab,
                    ),
            ),
          if (desktop && (showToolbar || tabs != null))
            _ToolbarCard(
              tabs: tabs == null
                  ? null
                  : [
                      for (var i = 0; i < tabs.options.length; i++)
                        _TabButton(
                          label: tabs.options[i].label,
                          count: tabCounts[i],
                          selected: i == _tab,
                          onTap: () => _selectTab(i),
                        ),
                    ],
              toolbar: !showToolbar
                  ? null
                  : _Toolbar(
                      bottom: 0,
                      searchHint: widget.searchText == null
                          ? null
                          : widget.searchHint,
                      onSearch: (v) => setState(() {
                        _query = v;
                        _page = 0;
                      }),
                      filters: widget.filters,
                      choices: _filterChoice,
                      onFilter: (f, o) => setState(() {
                        _filterChoice[f] = o;
                        _page = 0;
                      }),
                      countText: l10n.tableResults(all.length),
                      onAdd: widget.onAdd,
                      addLabel: widget.addLabel,
                    ),
            ),
          if (showToolbar && !desktop)
            _Toolbar(
              searchHint: widget.searchText == null ? null : widget.searchHint,
              onSearch: (v) => setState(() {
                _query = v;
                _page = 0;
              }),
              filters: widget.filters,
              choices: _filterChoice,
              onFilter: (f, o) => setState(() {
                _filterChoice[f] = o;
                _page = 0;
              }),
              countText: l10n.tableResults(all.length),
              onAdd: widget.onAdd,
              addLabel: widget.addLabel,
            ),
          if (!wide && tabs != null && widget.phoneTabChips)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: kit.AppFilterChips<int>(
                padding: EdgeInsets.zero,
                options: [
                  for (var i = 0; i < tabs.options.length; i++)
                    kit.AppChipOption(
                      value: i,
                      label: tabs.options[i].label,
                      count: tabCounts[i],
                    ),
                ],
                selected: _tab,
                onSelected: _selectTab,
              ),
            ),
          if (!wide && sortable.isNotEmpty)
            _SortLine(
              text: sortText(),
              labels: {for (final i in sortable) i: widget.columns[i].label},
              column: _sortColumn,
              ascending: _ascending,
              onSort: _toggleSort,
            ),
          // Phones: rows have a hidden long-press menu (edit, delete);
          // say so once, under the sort line.
          if (!wide && widget.rowMenu != null && rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(l10n.rowActionsHint, style: AppTheme.label),
                  ),
                ],
              ),
            ),
          if (tabsOnTop)
            _TabStrip(
              labels: [for (final o in tabs.options) o.label],
              counts: tabCounts,
              selected: _tab,
              onSelect: _selectTab,
            ),
          if (wide) headerRow(),
          if (rows.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: wide
                    ? const Border(
                        left: BorderSide(color: AppColors.border),
                        right: BorderSide(color: AppColors.border),
                        bottom: BorderSide(color: AppColors.border),
                      )
                    : Border.all(color: AppColors.border),
                borderRadius: wide
                    ? null
                    : BorderRadius.circular(AppRadius.card),
              ),
              alignment: Alignment.center,
              child: Text(l10n.tableResults(0), style: AppTheme.label),
            ),
          ...rowWidgets(),
          if (wide)
            _Pagination(
              buttons: desktop,
              from: all.isEmpty ? 0 : page * widget.pageSize + 1,
              to: page * widget.pageSize + rows.length,
              total: all.length,
              onPrevious: page > 0 ? () => _goToPage(page - 1) : null,
              onNext: page < pageCount - 1 ? () => _goToPage(page + 1) : null,
            ),
        ];

        final list = AppTableWidth(
          width: contentWidth,
          phone: !wide,
          child: ListView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              sidePad,
              desktop ? pad : AppSpacing.gap,
              panelOpen ? 10 : sidePad,
              wide ? 32 : widget.bottomPadding,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) => items[index],
          ),
        );
        if (!panelOpen) return list;
        // Table and panel side by side inside the 1200px frame; each scrolls
        // on its own so the panel stays in view while the list moves.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: list),
            Padding(
              padding: EdgeInsets.fromLTRB(
                10,
                desktop ? pad : AppSpacing.gap,
                sidePad,
                24,
              ),
              child: SizedBox(
                width: AppDataTable.panelWidth,
                child: _PanelEntrance(child: widget.detailPanel!),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Slides the detail panel in from the right when it first appears.
class _PanelEntrance extends StatelessWidget {
  final Widget child;
  const _PanelEntrance({required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.of(context, AppMotion.medium),
      curve: AppMotion.curve,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(24 * (1 - t), 0),
          child: child,
        ),
      ),
    );
  }
}

/// Figures above the table in one bordered card; tapping one selects its tab.
///
/// Wide: one row. Phones: a 2-column grid, so labels are never cut and every
/// figure keeps the same size (no per-cell shrinking). A zero is shown in the
/// neutral colour: red or amber on "0" reads as an alarm that isn't there.
class _SummaryStrip extends StatelessWidget {
  final List<AppTableStat> stats;
  final bool compact;
  final ValueChanged<int>? onTab;

  /// Shrink a long figure instead of cutting it (web cards).
  final bool fit;

  const _SummaryStrip({
    required this.stats,
    required this.compact,
    required this.onTab,
    this.fit = false,
  });

  static bool _isZero(String value) =>
      RegExp(r'^[\s ]*[0.,\s ]+(DT)?[\s ]*$').hasMatch(value) &&
      !RegExp(r'[1-9]').hasMatch(value);

  Widget _cell(
    AppTableStat s, {
    required bool leftRule,
    required bool topRule,
  }) {
    final color = _isZero(s.value)
        ? AppColors.textPrimary
        : (s.color ?? AppColors.textPrimary);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: leftRule
              ? const BorderSide(color: AppColors.border)
              : BorderSide.none,
          top: topRule
              ? const BorderSide(color: AppColors.border)
              : BorderSide.none,
        ),
      ),
      child: AppPressable(
        onTap: s.tab == null || onTab == null ? null : () => onTab!(s.tab!),
        borderRadius: BorderRadius.zero,
        hoverColor: AppColors.surfaceAlt,
        semanticLabel: '${s.label} ${s.value}',
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 20,
            vertical: compact ? 12 : 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.font(
                  size: compact ? 12 : 13,
                  weight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              if (fit)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.heading(
                      size: compact ? 17 : 22,
                      tabularFigures: true,
                      color: color,
                    ),
                  ),
                )
              else
                Text(
                  s.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.heading(
                    size: compact ? 17 : 22,
                    tabularFigures: true,
                    color: color,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final perRow = compact ? 2 : stats.length;
    final rows = <List<AppTableStat>>[
      for (var i = 0; i < stats.length; i += perRow)
        stats.sublist(i, (i + perRow).clamp(0, stats.length)),
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var r = 0; r < rows.length; r++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < perRow; c++)
                  Expanded(
                    // An odd last cell spans the free column as well.
                    flex: c == rows[r].length - 1 && rows[r].length < perRow
                        ? perRow - c
                        : 1,
                    child: c < rows[r].length
                        ? _cell(rows[r][c], leftRule: c > 0, topRule: r > 0)
                        : const SizedBox.shrink(),
                  ),
              ].take(rows[r].length).toList(),
            ),
        ],
      ),
    );
  }
}

/// Wide screens: underline tabs with counts at the top of the table card.
class _TabStrip extends StatelessWidget {
  final List<String> labels;
  final List<int> counts;
  final int selected;
  final ValueChanged<int> onSelect;

  const _TabStrip({
    required this.labels,
    required this.counts,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
          left: BorderSide(color: AppColors.border),
          right: BorderSide(color: AppColors.border),
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.fast),
                    height: 46,
                    margin: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: i == selected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          labels[i],
                          style: AppTheme.font(
                            size: 14,
                            weight: i == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: i == selected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Count(counts[i], selected: i == selected),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Phones: the page title with its count pill ("Sales  67 sales").
class _PhoneTitle extends StatelessWidget {
  final String title;
  final String? count;
  final VoidCallback? onFilter;
  final bool filterActive;
  const _PhoneTitle(
    this.title, {
    this.count,
    this.onFilter,
    this.filterActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: Row(
        children: [
          // Title and count on the left; the filter button (if any) at the
          // right edge.
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.heading(size: 28, height: 34 / 28),
                    ),
                  ),
                ),
                if (count != null && count!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      count!,
                      maxLines: 1,
                      style: AppTheme.font(
                        size: 14,
                        weight: FontWeight.w600,
                        color: AppColors.primaryText,
                        tabularFigures: true,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onFilter != null) ...[
            const SizedBox(width: 8),
            Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context)!;
                return Tooltip(
                  message: l10n.sortAndFilter,
                  child: Material(
                    color: filterActive
                        ? AppColors.primary
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: InkWell(
                      onTap: onFilter,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Semantics(
                        button: true,
                        label: l10n.sortAndFilter,
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.tune,
                            size: 22,
                            color: filterActive
                                ? Colors.white
                                : AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Phones: the summary figures as cards two per row; a warning or danger
/// figure tints its card (a zero never does).
class _PhoneSummary extends StatelessWidget {
  final List<AppTableStat> stats;
  final ValueChanged<int>? onTab;
  final int perRow;
  const _PhoneSummary({
    required this.stats,
    required this.onTab,
    this.perRow = 2,
  });

  @override
  Widget build(BuildContext context) {
    return kit.AppSummaryGrid(
      perRow: perRow,
      cards: [
        for (final s in stats)
          () {
            final zero = _SummaryStrip._isZero(s.value);
            final tone = zero
                ? null
                : s.tone ??
                      (s.color == AppColors.dangerText
                          ? AppStatusTone.danger
                          : s.color == AppColors.warningText
                          ? AppStatusTone.warning
                          : null);
            return kit.AppSummaryCard(
              label: s.label,
              value: s.value,
              tone: tone,
              icon: s.icon,
              dense: true,
              showArrow: false,
              valueColor: tone == null && !zero ? s.color : null,
              onTap: s.tab == null || onTab == null
                  ? null
                  : () => onTab!(s.tab!),
            );
          }(),
      ],
    );
  }
}

/// Phones: "⇅ Date (newest first) ⌄", the current order; tapping lists the
/// sortable columns, and picking the current one again flips it.
class _SortLine extends StatelessWidget {
  final String text;
  final Map<int, String> labels;
  final int? column;
  final bool ascending;
  final ValueChanged<int> onSort;

  const _SortLine({
    required this.text,
    required this.labels,
    required this.column,
    required this.ascending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<int>(
        tooltip: l10n.sortBy,
        onSelected: onSort,
        position: PopupMenuPosition.under,
        itemBuilder: (_) => [
          for (final e in labels.entries)
            PopupMenuItem(
              value: e.key,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      e.value,
                      style: AppTheme.font(
                        size: 15,
                        weight: e.key == column
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (e.key == column)
                    Icon(
                      ascending ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16,
                      color: AppColors.primary,
                    ),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 10, 8, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.swap_vert,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.font(
                    size: 15,
                    weight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.expand_more,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Phones: the row's ⋮ actions in a bottom sheet (long press on a row).
void _showRowActions(BuildContext context, Widget menu) {
  if (menu is! AppRowMenu) return;
  HapticFeedback.selectionClick();
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final a in menu.actions)
            ListTile(
              minTileHeight: 52,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: Icon(
                a.icon,
                color:
                    a.color ??
                    (a.destructive ? AppColors.danger : AppColors.icon),
              ),
              title: Text(
                a.label,
                style: AppTheme.font(
                  size: 16,
                  color:
                      a.color ??
                      (a.destructive
                          ? AppColors.danger
                          : AppColors.textPrimary),
                ),
              ),
              onTap: () {
                Navigator.of(sheet).pop();
                a.onTap();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Phones: the day label above a card of rows ("TODAY").
class _GroupLabel extends StatelessWidget {
  final String label;
  final bool first;
  const _GroupLabel(this.label, {required this.first});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 8 : 12, 4, 10),
      child: Semantics(
        header: true,
        child: Text(
          label.toUpperCase(),
          style: AppTheme.font(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int value;
  final bool selected;
  const _Count(this.value, {required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: selected ? AppColors.primarySoft : AppColors.fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$value',
        style: AppTheme.font(
          size: 12,
          weight: FontWeight.w500,
          tabularFigures: true,
          color: selected ? AppColors.primaryText : AppColors.textLabel,
        ),
      ),
    );
  }
}

class _Toolbar<T> extends StatelessWidget {
  final String? searchHint;
  final ValueChanged<String> onSearch;
  final List<AppTableFilter<T>> filters;
  final List<int> choices;
  final void Function(int filter, int option) onFilter;
  final String countText;
  final VoidCallback? onAdd;
  final String? addLabel;
  final double bottom;

  const _Toolbar({
    this.bottom = AppSpacing.gap,
    required this.searchHint,
    required this.onSearch,
    required this.filters,
    required this.choices,
    required this.onFilter,
    required this.countText,
    required this.onAdd,
    required this.addLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      // Search, filters and the count on the left; the page's main action
      // at the right edge, where web apps put it.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (searchHint != null)
                  SizedBox(
                    width: 280,
                    height: 40,
                    child: TextField(
                      onChanged: onSearch,
                      style: AppTheme.font(size: 14),
                      decoration: InputDecoration(
                        hintText: searchHint,
                        constraints: const BoxConstraints(
                          minHeight: 40,
                          maxHeight: 40,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        prefixIcon: const Icon(Icons.search, size: 18),
                      ),
                    ),
                  ),
                for (var i = 0; i < filters.length; i++)
                  Container(
                    height: 40,
                    padding: const EdgeInsets.only(left: 12, right: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(
                        color: choices[i] == 0
                            ? AppColors.fieldBorder
                            : AppColors.primary,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: choices[i],
                        isDense: true,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        icon: const Icon(Icons.expand_more, size: 18),
                        style: AppTheme.font(
                          size: 13,
                          weight: FontWeight.w500,
                          color: AppColors.textLabel,
                        ),
                        items: [
                          for (var o = 0; o < filters[i].options.length; o++)
                            DropdownMenuItem(
                              value: o,
                              child: Text(
                                o == 0
                                    ? '${filters[i].label}: ${filters[i].options[o].label}'
                                    : filters[i].options[o].label,
                              ),
                            ),
                        ],
                        onChanged: (o) => onFilter(i, o ?? 0),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(countText, style: AppTheme.label),
                ),
              ],
            ),
          ),
          if (onAdd != null && addLabel != null) ...[
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(addLabel!),
              style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  final int from;
  final int to;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// "Previous / Next" as words (web layout).
  final bool buttons;

  const _Pagination({
    this.buttons = false,
    required this.from,
    required this.to,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          left: BorderSide(color: AppColors.border),
          right: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.card),
        ),
      ),
      child: Row(
        children: [
          Text(
            l10n.tableRange(from, to, total),
            style: AppTheme.font(
              size: 13,
              color: AppColors.textSecondary,
              tabularFigures: true,
            ),
          ),
          const Spacer(),
          if (buttons) ...[
            OutlinedButton(
              onPressed: onPrevious,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32)),
              child: Text(l10n.pagePrevious),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onNext,
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 32)),
              child: Text(l10n.pageNext),
            ),
            const SizedBox(width: 8),
          ] else ...[
            IconButton(
              tooltip: l10n.previousPage,
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l10n.nextPage,
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderLabel extends StatelessWidget {
  final String label;
  final bool sortable;
  final bool active;
  final bool ascending;
  final bool numeric;
  final VoidCallback? onTap;

  /// Phones: the arrow shows only on the sorted column.
  final bool compact;

  const _HeaderLabel({
    required this.label,
    required this.sortable,
    required this.active,
    required this.ascending,
    required this.numeric,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Flexible(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.font(
          size: 12,
          weight: FontWeight.w500,
          color: active ? AppColors.textPrimary : AppColors.textSecondary,
        ),
      ),
    );
    final arrow = Icon(
      active
          ? (ascending ? Icons.arrow_upward : Icons.arrow_downward)
          : Icons.unfold_more,
      size: 14,
      color: active ? AppColors.textPrimary : AppColors.textMuted,
    );
    // The arrow always follows the title, on every column.
    final showArrow = sortable && (active || !compact);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        text,
        if (showArrow) const SizedBox(width: 2),
        if (showArrow) arrow,
      ],
    );
    if (!sortable) return content;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: content,
        ),
      ),
    );
  }
}

/// Keeps a number with its unit and a short last word with the word before
/// it, using non-breaking spaces, so a wrapped name never ends a line on
/// "500" with "g" alone below ("Pâtes spaghetti 500 g", "(pack 8)").
String keepUnitsTogether(String s) {
  const nbsp = '\u00A0';
  var out = s.replaceAllMapped(
    RegExp(r'(\d)\s+(?=(?:[a-zA-Zµ]{1,3}\b|x\d|%))'),
    (m) => '${m[1]}$nbsp',
  );
  // "(pack 8)" or "… 1 L": glue a final token of up to 3 characters.
  out = out.replaceAllMapped(RegExp(r'\s+(\S{1,3})$'), (m) => '$nbsp${m[1]}');
  return out;
}

/// A table cell's text with an optional small grey line under it (category
/// under a product, date under a customer). The main line may wrap onto
/// [maxLines] lines before being cut.
class AppCellText extends StatelessWidget {
  final String text;
  final String? sub;
  final bool strong;
  final Color? color;
  final bool numeric;
  final int maxLines;

  /// Optional widget before the sub line (a category colour dot).
  final Widget? subLeading;

  const AppCellText(
    this.text, {
    super.key,
    this.sub,
    this.strong = false,
    this.color,
    this.numeric = false,
    this.maxLines = 1,
    this.subLeading,
  });

  @override
  Widget build(BuildContext context) {
    final phone = AppTableWidth.isPhone(context);
    // Web tables keep every value on one line, cut with "…".
    final lines = isDesktopLayout(context) ? 1 : maxLines;
    final style = AppTheme.font(
      size: phone ? (strong || numeric ? 17 : 15) : 14,
      weight: phone
          ? (numeric
                ? FontWeight.w700
                : strong
                ? FontWeight.w600
                : FontWeight.w400)
          : (strong ? FontWeight.w500 : FontWeight.w400),
      color: color ?? AppColors.textPrimary,
      tabularFigures: numeric,
      height: 1.3,
    );
    // Phones: the amount big, its "DT" small and grey ("75.92 DT").
    final money = phone && numeric && RegExp(r'[\s ]DT$').hasMatch(text);
    final main = money
        ? Text.rich(
            TextSpan(
              children: [
                TextSpan(text: text.substring(0, text.length - 3)),
                TextSpan(
                  text: ' DT',
                  style: AppTheme.font(
                    size: 12,
                    weight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            textAlign: TextAlign.right,
            style: style,
          )
        : Text(
            keepUnitsTogether(text),
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            textAlign: numeric ? TextAlign.right : TextAlign.left,
            style: style,
          );
    if (sub == null || sub!.isEmpty) return main;
    final subText = Text(
      sub!,
      // Phones: two lines, so a description is not cut off.
      maxLines: phone ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: AppTheme.font(
        size: phone ? 15 : 12,
        color: AppColors.textSecondary,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: numeric
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        main,
        const SizedBox(height: 2),
        subLeading == null
            ? subText
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  subLeading!,
                  const SizedBox(width: 6),
                  Flexible(child: subText),
                ],
              ),
      ],
    );
  }
}

/// Small round colour swatch (a category's colour).
class AppColorDot extends StatelessWidget {
  final Color color;
  final double size;
  const AppColorDot(this.color, {super.key, this.size = 8});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Initials avatar before a person's or company's name.
class AppAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// Rounded square (phone list rows, detail headers) instead of a circle.
  final bool square;

  /// Navy with white initials (detail page headers, Stitch).
  final bool filled;
  const AppAvatar(
    this.name, {
    super.key,
    this.size = 32,
    this.square = false,
    this.filled = false,
  });

  /// Soft background / text pairs; a name always gets the same one, so a
  /// customer is recognisable by colour from list to detail.
  /// Stitch: navy initials on light navy, the same for everyone (colour
  /// is kept for statuses).
  static (Color, Color) tintOf(String name) =>
      (AppColors.primarySoft, AppColors.primary);

  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = filled ? (AppColors.primary, Colors.white) : tintOf(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(size * 0.3) : null,
      ),
      child: ExcludeSemantics(
        child: Text(
          initialsOf(name),
          style: AppTheme.heading(size: size * 0.36, color: fg),
        ),
      ),
    );
  }
}

/// Web layout: one card per figure; tapping one selects its tab.
class _SummaryCards extends StatelessWidget {
  final List<AppTableStat> stats;
  final ValueChanged<int>? onTab;
  const _SummaryCards({required this.stats, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              clipBehavior: Clip.antiAlias,
              child: _SummaryStrip(
                stats: [stats[i]],
                compact: false,
                onTab: onTab,
                fit: true,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Web layout: the status tabs, then search and filters, in one card.
class _ToolbarCard extends StatelessWidget {
  final List<Widget>? tabs;
  final Widget? toolbar;
  const _ToolbarCard({required this.tabs, required this.toolbar});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tabs != null) Wrap(spacing: 4, runSpacing: 4, children: tabs!),
          if (tabs != null && toolbar != null) const Divider(height: 24),
          ?toolbar,
        ],
      ),
    );
  }
}

/// A status tab with its count; navy when chosen.
class _TabButton extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: '$label $count',
      borderRadius: BorderRadius.circular(AppRadius.control),
      color: selected ? AppColors.primary : Colors.transparent,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$label $count',
              maxLines: 1,
              softWrap: false,
              style: AppTheme.font(
                size: 14,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                tabularFigures: true,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
