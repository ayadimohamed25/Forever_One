import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

/// Records the signed-in user's activity (taps, scrolls, key presses) and
/// ends the session after 8 hours without any, also when the app sits open
/// or comes back from the background with no request to make.
class SessionActivityGuard extends ConsumerStatefulWidget {
  const SessionActivityGuard({
    super.key,
    required this.child,
    this.checkEvery = const Duration(minutes: 1),
  });

  final Widget child;
  final Duration checkEvery;

  @override
  ConsumerState<SessionActivityGuard> createState() =>
      _SessionActivityGuardState();
}

class _SessionActivityGuardState extends ConsumerState<SessionActivityGuard>
    with WidgetsBindingObserver {
  Timer? _timer;

  bool get _signedIn => ref.read(authNotifierProvider).isAuthenticated;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
    _timer = Timer.periodic(widget.checkEvery, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back is checked before any tap can count as new activity.
    if (state == AppLifecycleState.resumed) _check();
  }

  bool _onKey(KeyEvent event) {
    _touch();
    return false;
  }

  void _touch() {
    if (_signedIn) ref.read(apiClientProvider).session.touch();
  }

  Future<void> _check() async {
    if (!_signedIn) return;
    if (await ref.read(apiClientProvider).session.isIdleTooLong()) {
      await ref.read(authNotifierProvider.notifier).sessionTimedOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      onPointerSignal: (_) => _touch(),
      child: widget.child,
    );
  }
}
