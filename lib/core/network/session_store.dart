import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// How long a session lasts, and when its token is renewed.
///
/// The API issues one-hour tokens that can be renewed (`POST /auth/refresh`)
/// up to 8 hours after they were issued. The app renews the token silently
/// while it is in use, and ends the session itself after 8 hours without a
/// tap or a key press.
abstract final class SessionPolicy {
  /// No user activity for this long ends the session.
  static const inactivityLimit = Duration(hours: 8);

  /// A token with less life left than this is renewed before the request
  /// goes out (so one is issued about every 10 minutes of use).
  static const renewWhenLeft = Duration(minutes: 50);

  /// Activity is written to storage at most this often.
  static const activityWriteEvery = Duration(minutes: 1);
}

/// The stored token and the time of the user's last activity. Activity is
/// kept in memory and on disk, so a session closed for the night is ended on
/// the next start.
class SessionStore {
  SessionStore({FlutterSecureStorage? storage, DateTime Function()? clock})
      : _storage = storage ?? const FlutterSecureStorage(),
        _clock = clock ?? DateTime.now;

  static const tokenKey = 'auth_token';
  static const activityKey = 'last_activity';

  final FlutterSecureStorage _storage;
  final DateTime Function() _clock;

  DateTime? _lastActivity;
  DateTime? _lastWrite;

  DateTime now() => _clock();

  Future<String?> readToken() => _storage.read(key: tokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: tokenKey, value: token);

  /// Signing in starts a fresh activity period.
  Future<void> start(String token) async {
    await writeToken(token);
    await touch(force: true);
  }

  Future<void> clear() async {
    _lastActivity = null;
    _lastWrite = null;
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: activityKey);
  }

  /// Records a tap or key press. Cheap: the disk write is throttled.
  Future<void> touch({bool force = false}) async {
    final at = _clock();
    _lastActivity = at;
    final last = _lastWrite;
    if (!force &&
        last != null &&
        at.difference(last) < SessionPolicy.activityWriteEvery) {
      return;
    }
    _lastWrite = at;
    await _storage.write(
        key: activityKey, value: at.millisecondsSinceEpoch.toString());
  }

  Future<DateTime?> lastActivity() async {
    if (_lastActivity != null) return _lastActivity;
    final raw = await _storage.read(key: activityKey);
    final ms = int.tryParse(raw ?? '');
    if (ms == null) return null;
    return _lastActivity = DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// True once the user has been away longer than the limit. A session with
  /// no recorded activity (signed in before this was tracked) starts
  /// counting now.
  Future<bool> isIdleTooLong() async {
    final last = await lastActivity();
    if (last == null) {
      await touch(force: true);
      return false;
    }
    return _clock().difference(last) > SessionPolicy.inactivityLimit;
  }

  /// True when [token] expires within [SessionPolicy.renewWhenLeft], or has
  /// expired. A token that cannot be read is left to the server to judge.
  bool needsRenewal(String token) {
    final exp = tokenExpiry(token);
    if (exp == null) return false;
    return exp.difference(_clock()) < SessionPolicy.renewWhenLeft;
  }

  /// The `exp` claim of a JWT. The signature is the server's business; the
  /// app only reads the expiry to know when to renew.
  static DateTime? tokenExpiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final exp = payload is Map ? payload['exp'] : null;
      if (exp is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
    } catch (_) {
      return null;
    }
  }
}
