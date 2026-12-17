import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'auth_interceptor.dart';
import 'session_store.dart';

class ApiClient {
  static const _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// The API root: --dart-define=API_BASE_URL=… when given (a real phone,
  /// another server). Otherwise, in a browser, the PC's own localhost (a
  /// Chrome run from Android Studio needs no argument), and on Android
  /// 10.0.2.2, the address the emulator uses to reach the PC's localhost.
  static String get baseUrl => _fromDefine.isNotEmpty
      ? _fromDefine
      : kIsWeb
          ? 'http://localhost/forever-one-backend/public/index.php/api/v1'
          : 'http://10.0.2.2/forever-one-backend/public/index.php/api/v1';

  final Dio dio;

  /// The token and the user's last activity, shared with the auth layer.
  final SessionStore session;

  /// Called when the session has ended (token refused, or 8 hours without
  /// activity). Set by the auth provider; null until then, in which case
  /// 401s just surface as errors.
  Future<void> Function()? onUnauthorized;

  ApiClient({SessionStore? session})
      : dio = Dio(),
        session = session ?? SessionStore() {
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 20);
    dio.options.receiveTimeout = const Duration(seconds: 90);
    dio.interceptors.add(AuthInterceptor(
      session: this.session,
      onUnauthorized: () async => onUnauthorized?.call(),
      renew: _renewToken,
      retry: dio.fetch,
    ));
  }

  /// Plain Dio for the renewal call, so it never goes through the
  /// interceptor that triggered it.
  late final Dio _renewDio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));

  Future<String?> _renewToken(String token) async {
    try {
      final response = await _renewDio.post(
        '/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final data = response.data;
      return data is Map ? data['token']?.toString() : null;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) return null;
      rethrow;
    }
  }
}
