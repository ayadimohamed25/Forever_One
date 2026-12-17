import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/app_layout.dart';
import '../../../../shared/widgets/app_page_header.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/ai_message_entity.dart';
import '../providers/ai_provider.dart';

/// Status tags the model sometimes emits, e.g. [ALERTE RUPTURE].
/// They are pulled out of the text and drawn as pills, so a raw tag can
/// never reach the screen.
final _tagPattern = RegExp(r"\[([A-ZÀ-ÖØ-Þ][A-ZÀ-ÖØ-Þ0-9 _'\-]{1,40})\](?!\()");

({String text, List<String> tags}) _splitTags(String answer) {
  final tags = <String>[];
  final stripped = answer.replaceAllMapped(_tagPattern, (m) {
    tags.add(m[1]!.trim());
    return '';
  });

  final cleaned = stripped
      .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  return (text: cleaned, tags: tags.toSet().toList());
}

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final questionController = TextEditingController();
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(aiProvider.notifier).loadHistory());
  }

  @override
  void dispose() {
    questionController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _send(String question) {
    if (question.trim().isEmpty) return;
    // The assistant answers in the language currently selected in the app.
    final locale = Localizations.localeOf(context).languageCode;
    ref.read(aiProvider.notifier).ask(question.trim(), locale: locale);
    questionController.clear();
    FocusScope.of(context).unfocus();
    // The question appears straight away, under the earlier answers.
    _scrollToEnd();
  }

  void _scrollToEnd() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  /// Translates a tag into the language currently selected in the app.
  String _tagLabel(String raw, AppLocalizations l10n) {
    final t = raw.toUpperCase();
    if (t.contains('RUPTURE') || t.contains('OUT OF STOCK')) {
      return l10n.rupture;
    }
    if (t.contains('STOCK BAS') || t.contains('LOW STOCK')) return l10n.soon;
    if (t.contains('RETARD') || t.contains('OVERDUE')) return l10n.overdue;
    if (t.contains('PLAFOND') || t.contains('CREDIT')) {
      return l10n.creditLimitExceeded;
    }
    return raw;
  }

  /// Backend error codes become a sentence in the app's language.
  String _errorLabel(String code, AppLocalizations l10n) {
    switch (code) {
      case 'AI_NO_KEY':
        return l10n.aiNoKey;
      case 'AI_QUOTA':
        return l10n.aiQuota;
      case 'AI_NETWORK':
        return l10n.aiNetwork;
      case 'AI_BLOCKED':
        return l10n.aiBlocked;
      case 'AI_UNAVAILABLE':
      case 'AI_MODEL_NOT_FOUND':
        return l10n.aiUnavailable;
      default:
        return code;
    }
  }

  /// Shown in place of a dead-end message: what happened, and a way out.
  Widget _errorCard(AiState state, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _errorLabel(state.error!, l10n),
                  style: AppTheme.font(
                    size: 13.5,
                    height: 1.4,
                    color: AppColors.danger,
                  ),
                ),
                if (state.pendingQuestion != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => ref.read(aiProvider.notifier).retry(),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(l10n.retry),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(aiProvider.notifier).dismissError(),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: Text(l10n.cancel),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final base = AppTheme.font(size: 15, height: 1.5);
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: base,
      listBullet: base,
      strong: AppTheme.font(size: 15, weight: FontWeight.w700, height: 1.5),
      em: base.copyWith(fontStyle: FontStyle.italic),
      h1: AppTheme.font(size: 18, weight: FontWeight.w700),
      h2: AppTheme.font(size: 17, weight: FontWeight.w700),
      h3: AppTheme.font(size: 16, weight: FontWeight.w600),
      tableHead: AppTheme.font(
        size: 14,
        weight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
      tableBody: AppTheme.font(size: 15, weight: FontWeight.w600),
      tableBorder: const TableBorder(
        top: BorderSide(color: AppColors.border),
        bottom: BorderSide(color: AppColors.border),
        horizontalInside: BorderSide(color: AppColors.border, width: 0.5),
      ),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      tableCellsDecoration: const BoxDecoration(color: AppColors.primarySoft),
      tableColumnWidth: const IntrinsicColumnWidth(flex: 1),
      code: AppTheme.font(size: 13).copyWith(backgroundColor: AppColors.fill),
      blockSpacing: 10,
      listIndent: 22,
    );
  }

  Widget _userBubble(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isDesktopLayout(context)
              ? 560
              : MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(6),
          ),
        ),
        child: Text(
          text,
          style: AppTheme.font(size: 15, height: 1.4, color: Colors.white),
        ),
      ),
    );
  }

  /// The answer's first paragraph sits beside the sparkle; tables and
  /// lists after it use the card's full width.
  static ({String lead, String rest}) splitLead(String text) {
    final i = text.indexOf('\n\n');
    final first = i < 0 ? text : text.substring(0, i);
    // A list, table, heading or quote; "**6 customers**" is a paragraph.
    final block = RegExp(r'^\s*([|#>]|[*\-+]\s|\d+\.\s)');
    if (first.contains('\n') && block.hasMatch(first.split('\n')[1])) {
      return (lead: '', rest: text);
    }
    if (block.hasMatch(first)) return (lead: '', rest: text);
    return (lead: first, rest: i < 0 ? '' : text.substring(i + 2).trim());
  }

  static final _kvLine = RegExp(r'^\s*[-*]\s+\*\*(.+?)\*\*\s+[—–-]\s+(.+)$');

  /// The rows of a block made only of "**name** — value" list lines, or
  /// null when the block is anything else.
  static List<({String name, String value, String note})>? kvRows(
    String block,
  ) {
    final lines = block.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.length < 2) return null;
    final rows = <({String name, String value, String note})>[];
    for (final l in lines) {
      final m = _kvLine.firstMatch(l);
      if (m == null) return null;
      final parts = m[2]!.split(' · ');
      rows.add((
        name: m[1]!.trim(),
        value: parts.first.trim(),
        note: parts.skip(1).join(' · ').trim(),
      ));
    }
    return rows;
  }

  Widget _kvTable(List<({String name, String value, String note})> rows) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              color: i.isOdd ? AppColors.primarySoft : null,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rows[i].name,
                          style: AppTheme.font(
                            size: 15,
                            weight: FontWeight.w600,
                          ),
                        ),
                        if (rows[i].note.isNotEmpty)
                          Text(
                            rows[i].note,
                            style: AppTheme.font(
                              size: 13,
                              color: AppColors.dangerText,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    rows[i].value,
                    style: AppTheme.font(
                      size: 15,
                      weight: FontWeight.w600,
                      tabularFigures: true,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Markdown, except name / value lists, which become tables.
  List<Widget> _body(String text, MarkdownStyleSheet style) {
    final out = <Widget>[];
    final pending = <String>[];
    void flush() {
      if (pending.isEmpty) return;
      out.add(MarkdownBody(data: pending.join('\n\n'), styleSheet: style));
      pending.clear();
    }

    for (final block in text.split(RegExp(r'\n\s*\n'))) {
      final rows = kvRows(block);
      if (rows == null) {
        pending.add(block);
        continue;
      }
      flush();
      out.add(_kvTable(rows));
    }
    flush();
    return [
      for (var i = 0; i < out.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        out[i],
      ],
    ];
  }

  Widget _assistantBubble(AiMessageEntity m, AppLocalizations l10n) {
    final parsed = _splitTags(m.answer);
    final split = splitLead(parsed.text);
    final style = _markdownStyle(context);
    const sparkle = Icon(
      Icons.auto_awesome,
      size: 20,
      color: AppColors.primary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sheet),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.isLocal) ...[
                AppPillBox(label: l10n.localData, tone: AppStatusTone.neutral),
                const SizedBox(height: 10),
              ],
              if (parsed.tags.isNotEmpty) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in parsed.tags)
                      AppPillBox(
                        label: _tagLabel(tag, l10n),
                        tone: AppStatusTone.danger,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              if (split.lead.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1, right: 8),
                      child: sparkle,
                    ),
                    Expanded(
                      child: MarkdownBody(data: split.lead, styleSheet: style),
                    ),
                  ],
                )
              else
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: sparkle,
                ),
              if (split.rest.isNotEmpty) ...[
                if (split.lead.isNotEmpty) const SizedBox(height: 10),
                ..._body(split.rest, style),
              ],
            ],
          ),
        ),
        if (m.createdAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              formatDateTime(m.createdAt!),
              style: AppTheme.font(size: 12, color: AppColors.textSecondary),
            ),
          ),
      ],
    );
  }

  /// The suggestions over the input, never cut off: the web wraps them; a
  /// phone scrolls them, fading out at the edge while there is more.
  Widget _suggestionRow(List<String> suggestions, bool disabled) {
    final chips = [
      for (final s in suggestions)
        SizedBox(height: 44, child: _suggestionChip(s, disabled)),
    ];
    if (isDesktopLayout(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
        child: Wrap(runSpacing: 8, children: chips),
      );
    }
    return SizedBox(
      height: 52,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: const [Colors.black, Colors.black, Colors.transparent],
          stops: [0, 1 - 40 / bounds.width, 1],
        ).createShader(bounds),
        child: ListView(
          scrollDirection: Axis.horizontal,
          // Room after the last chip, so it ends clear of the fade.
          padding: const EdgeInsets.fromLTRB(16, 6, 40, 2),
          children: chips,
        ),
      ),
    );
  }

  Widget _suggestionChip(String text, bool disabled) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : () => _send(text),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                style: AppTheme.font(
                  size: 15,
                  weight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState(List<String> suggestions, AppLocalizations l10n) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: const Icon(
                Icons.auto_awesome_outlined,
                size: 30,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.askYourBusiness,
              textAlign: TextAlign.center,
              style: AppTheme.font(size: 20, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.askQuestionSubtitle,
              textAlign: TextAlign.center,
              style: AppTheme.label,
            ),
            const SizedBox(height: 28),
            for (final s in suggestions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _send(s),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_outlined,
                              size: 17,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s,
                              maxLines: 2,
                              style: AppTheme.font(
                                size: 14,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiProvider);
    final l10n = AppLocalizations.of(context)!;

    // Only the questions the role can get an answer to (the server answers
    // nothing about the rest).
    final suggestions = [
      if (ref.can('view_products')) l10n.suggestStockRupture,
      if (ref.can('view_customers')) l10n.suggestCustomerDebts,
      if (ref.can('view_sales')) l10n.suggestActivitySummary,
    ];

    // Errors are shown in the card above the input, not as a snackbar.
    ref.listen(aiProvider, (previous, next) {
      if (next.messages.length > (previous?.messages.length ?? 0)) {
        _scrollToEnd();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: isDesktopLayout(context)
          ? AppPageHeader(
              title: l10n.aiCopilot,
              subtitle: l10n.aiAssistant,
              icon: Icons.auto_awesome_outlined,
              color: AppColors.accent,
            )
          : AppDetailTopBar(title: l10n.aiCopilot) as PreferredSizeWidget,
      body: AppContentFrame(
        maxWidth: isDesktopLayout(context) ? 842 : 920,
        child: Column(
          children: [
            Expanded(
              child: state.messages.isEmpty && !state.isLoading
                  ? _emptyState(suggestions, l10n)
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      // While waiting, the question already shows as the
                      // last bubble, with the "analysing" line under it.
                      itemCount: state.messages.length +
                          (state.isLoading && state.pendingQuestion != null
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        if (index == state.messages.length) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [_userBubble(state.pendingQuestion!)],
                            ),
                          );
                        }
                        final m = state.messages[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _userBubble(m.question),
                              _assistantBubble(m, l10n),
                            ],
                          ),
                        );
                      },
                    ),
            ),

            if (state.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(l10n.analyzingData, style: AppTheme.label),
                  ],
                ),
              ),

            if (state.error != null) _errorCard(state, l10n),

            if (state.messages.isNotEmpty)
              _suggestionRow(suggestions, state.isLoading),

            Container(
              color: AppColors.canvas,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppRadius.sheet),
                        ),
                        child: TextField(
                          controller: questionController,
                          textInputAction: TextInputAction.send,
                          minLines: 1,
                          maxLines: 4,
                          onSubmitted: _send,
                          style: AppTheme.font(size: 15),
                          decoration: InputDecoration(
                            hintText: l10n.askYourQuestion,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            hintStyle: AppTheme.font(
                              size: 15,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: state.isLoading
                          ? AppColors.track
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: state.isLoading
                            ? null
                            : () => _send(questionController.text),
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(
                            Icons.arrow_upward,
                            size: 24,
                            color: Colors.white,
                            semanticLabel: l10n.send,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
