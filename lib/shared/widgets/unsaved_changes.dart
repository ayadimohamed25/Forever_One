import 'package:flutter/widgets.dart';

/// A form that knows whether the user changed something, so that leaving it
/// asks "Leave this page?" only then.
mixin UnsavedChanges<T extends StatefulWidget> on State<T> {
  static final _open = <UnsavedChanges>{};

  /// Whether any open form holds changes that leaving would lose.
  static bool get any => _open.any((form) => form.mounted && form.isDirty);

  /// Everything the user can change.
  List<Object?> get formValues;

  String? _clean;

  /// Call once the form shows its starting values: in initState, and again
  /// when a saved record has been loaded into it.
  void markClean() => _clean = formValues.join('\u0001');

  bool get isDirty => _clean != null && formValues.join('\u0001') != _clean;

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
