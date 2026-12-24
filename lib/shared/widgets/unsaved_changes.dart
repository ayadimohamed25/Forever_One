import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// A form that knows whether the user changed something, so that leaving it
/// asks "Discard …?" only then.
///
/// Wrap the page in [guardLeave] (see the forms' build): the × or ← in the
/// top bar, Android Back and the back gesture then ask first. A form that is
/// a section of its own (Stock movement from the menu or the bottom bar) has
/// nothing to pop: the shell asks instead, through [confirmLeaveAny], before
/// Back goes home, a bottom-bar tab or a menu item opens another section, as
/// the web sidebar does. Saving pops with `Navigator.pop`, which does not ask.
mixin UnsavedChanges<T extends StatefulWidget> on State<T> {
  static final _open = <UnsavedChanges>{};

  /// Whether any open form holds changes that leaving would lose.
  static bool get any => _open.any((form) => form.mounted && form.isDirty);

  /// Asks the question of the changed form (the newest one open), if any.
  /// True when there is nothing to lose or the user chose Discard; the
  /// changed forms then drop their changes (see [discardChanges]).
  static Future<bool> confirmLeaveAny(BuildContext context) async {
    final dirty = _open.where((f) => f.mounted && f.isDirty).toList();
    if (dirty.isEmpty) return true;
    if (!await dirty.last._ask(context)) return false;
    for (final form in dirty) {
      if (form.mounted) form.discardChanges();
    }
    return true;
  }

  /// After Discard, for a form that stays in memory (a bottom-bar tab keeps
  /// its page when another tab shows): put back the starting values, so
  /// coming back shows a fresh form. A form that closes needs nothing.
  void discardChanges() {}

  /// Everything the user can change.
  List<Object?> get formValues;

  String? _clean;
  bool _asking = false;

  /// Call once the form shows its starting values: in initState, and again
  /// when a saved record has been loaded into it.
  void markClean() => _clean = formValues.join('\u0001');

  bool get isDirty => _clean != null && formValues.join('\u0001') != _clean;

  /// The question's title ("Discard this sale?").
  String leaveTitle(AppLocalizations l10n) => l10n.discardChangesTitle;

  /// The line under it.
  String leaveBody(AppLocalizations l10n) => l10n.discardBody;

  /// False where the page is not a form opened over another screen (a
  /// bottom-bar tab), so Back keeps its usual meaning there.
  bool get guardsLeave => true;

  Future<bool> _ask(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(leaveTitle(l10n)),
        content: Text(leaveBody(l10n)),
        actions: [
          TextButton(
            key: const ValueKey('leave-keep'),
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            key: const ValueKey('leave-discard'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(l10n.discardAction),
          ),
        ],
      ),
    );
    return leave == true;
  }

  /// Wraps the form's page: leaving it with changes asks first.
  Widget guardLeave(BuildContext pageContext, Widget page) {
    final route = ModalRoute.of(pageContext);
    if (!guardsLeave || route == null || !route.canPop) return page;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _asking) return;
        _asking = true;
        final leave = !isDirty || await _ask(context);
        _asking = false;
        if (leave && mounted) Navigator.of(context).pop(result);
      },
      child: page,
    );
  }

  @override
  void initState() {
    super.initState();
    _open.add(this);
  }

  @override
  void dispose() {
    _open.remove(this);
    super.dispose();
  }
}
