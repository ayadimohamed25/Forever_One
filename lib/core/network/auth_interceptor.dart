import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session_store.dart';

/// Exchanges a token for a fresh one. Returns null when the server refuses
/// it (the session is over); throws when the server cannot be reached.
typedef TokenRenewer = Future<String?> Function(String token);

/// Adds the bearer token to every request, renews it silently before it
/// expires, and reports a session that has ended.
///
/// The session ends after [SessionPolicy.inactivityLimit] without user
/// activity, or when the server refuses to renew the token. Permissions are
/// untouched: every renewed token carries the role read again by the server.
class AuthInterceptor extends Interceptor {
  final SessionStore _session;

  /// Called when the session has ended: a 401 that renewal cannot fix, or
  /// too long without activity. Not called for the sign-in endpoints, where
  /// a 401 means "wrong password".
  final Future<void> Function()? onUnauthorized;

  final TokenRenewer? renew;

  /// Sends a request again (after renewing the token on a 401).
  final Future<Response<dynamic>> Function(RequestOptions options)? retry;

  AuthInterceptor({
    this.onUnauthorized,
    this.renew,
    this.retry,
    SessionStore? session,
    FlutterSecureStorage? storage,
  }) : _session = session ?? SessionStore(storage: storage);

  static const _publicPaths = ['/auth/login', '/auth/register', '/auth/refresh'];
  static const _retriedKey = 'auth_retried';

  /// One renewal at a time: requests that arrive meanwhile wait for it.
  Future<String?>? _renewing;

  static bool _isPublic(RequestOptions options) =>
      _publicPaths.any((p) => options.path.endsWith(p));

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (_isPublic(options)) return handler.next(options);

    var token = await _session.readToken();
    if (token != null && token.isNotEmpty) {
      if (await _session.isIdleTooLong()) {
        debugPrint('[auth] no activity for 8 hours, signing out');
        await onUnauthorized?.call();
        return handler.reject(_ended(options));
      }
      if (renew != null && _session.needsRenewal(token)) {
        token = await _renewOnce(token);
        if (token == null) return handler.reject(_ended(options));
      }
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || _isPublic(options)) {
      return handler.next(err);
    }

    // The token was refused although it looked valid (a phone clock behind
    // the server's, for one): renew once and send the request again.
    final token = await _session.readToken();
    if (renew != null &&
        retry != null &&
        options.extra[_retriedKey] != true &&
        token != null &&
        token.isNotEmpty) {
      final fresh = await _renewOnce(token);
      if (fresh != null) {
        options.extra[_retriedKey] = true;
        options.headers['Authorization'] = 'Bearer $fresh';
        try {
          return handler.resolve(await retry!(options));
        } on DioException catch (e) {
          return handler.next(e);
        }
      }
      // _renewOnce already reported the ended session.
      return handler.next(err);
    }

    await onUnauthorized?.call();
    return handler.next(err);
  }

  Future<String?> _renewOnce(String token) {
    return _renewing ??= _renew(token).whenComplete(() => _renewing = null);
  }

  /// The token to use: the renewed one, the old one when the server is out
  /// of reach (the request decides), or null when the session has ended.
  Future<String?> _renew(String token) async {
    try {
      final fresh = await renew!(token);
      if (fresh == null || fresh.isEmpty) {
        debugPrint('[auth] token renewal refused, signing out');
        await onUnauthorized?.call();
        return null;
      }
      await _session.writeToken(fresh);
      return fresh;
    } catch (e) {
      debugPrint('[auth] token renewal failed, keeping the token: $e');
      return token;
    }
  }

  static DioException _ended(RequestOptions options) => DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 401,
          data: const {'error': 'SESSION_EXPIRED'},
        ),
        type: DioExceptionType.badResponse,
      );
}
