import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:foreverone/core/errors/failures.dart';
import 'package:foreverone/core/network/auth_interceptor.dart';
import 'package:foreverone/core/network/session_store.dart';
import 'package:foreverone/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:foreverone/features/auth/data/repositories/auth_repository_impl.dart';

class _MockRemote extends Mock implements AuthRemoteDatasource {}

class _RequestHandler extends RequestInterceptorHandler {
  RequestOptions? sent;
  DioException? rejected;
  @override
  void next(RequestOptions requestOptions) => sent = requestOptions;
  @override
  void reject(DioException error,
          [bool callFollowingErrorInterceptor = false]) =>
      rejected = error;
}

class _ErrorHandler extends ErrorInterceptorHandler {
  Response<dynamic>? resolved;
  DioException? passed;
  @override
  void next(DioException err) => passed = err;
  @override
  void resolve(Response<dynamic> response) => resolved = response;
}

/// An unsigned JWT that only needs a readable `exp`.
String _jwt(DateTime exp, [String id = 'a']) {
  String part(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'exp': exp.millisecondsSinceEpoch ~/ 1000, 'id': id})}.sig';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, String> disk;
  late DateTime now;
  late SessionStore session;

  setUp(() {
    disk = {};
    now = DateTime(2026, 12, 2, 9);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async {
        final args = (call.arguments as Map?) ?? {};
        final key = args['key'] as String?;
        switch (call.method) {
          case 'write':
            disk[key!] = args['value'] as String;
          case 'read':
            return disk[key];
          case 'delete':
            disk.remove(key);
        }
        return null;
      },
    );
    session = SessionStore(clock: () => now);
  });

  Future<_RequestHandler> send(AuthInterceptor interceptor,
      [String path = '/products']) async {
    final handler = _RequestHandler();
    interceptor.onRequest(RequestOptions(path: path), handler);
    for (var i = 0; i < 20 && handler.sent == null && handler.rejected == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return handler;
  }

  group('token expiry', () {
    test('renews only when less than 50 minutes are left', () {
      expect(session.needsRenewal(_jwt(now.add(const Duration(minutes: 55)))),
          isFalse);
      expect(session.needsRenewal(_jwt(now.add(const Duration(minutes: 30)))),
          isTrue);
      expect(session.needsRenewal(_jwt(now.subtract(const Duration(hours: 2)))),
          isTrue, reason: 'an expired token can still be renewed');
      expect(session.needsRenewal('not-a-jwt'), isFalse);
    });
  });

  group('silent renewal', () {
    test('a token about to expire is renewed before the request goes out',
        () async {
      final old = _jwt(now.add(const Duration(minutes: 5)), 'old');
      final fresh = _jwt(now.add(const Duration(hours: 1)), 'new');
      await session.start(old);
      var renewals = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (t) async {
          renewals++;
          expect(t, old);
          return fresh;
        },
      );
      final h = await send(interceptor);
      expect(h.sent?.headers['Authorization'], 'Bearer $fresh');
      expect(disk[SessionStore.tokenKey], fresh);
      expect(renewals, 1);
    });

    test('a fresh token is sent as it is', () async {
      final token = _jwt(now.add(const Duration(minutes: 58)));
      await session.start(token);
      final interceptor = AuthInterceptor(
          session: session, renew: (_) async => fail('no renewal expected'));
      final h = await send(interceptor);
      expect(h.sent?.headers['Authorization'], 'Bearer $token');
    });

    test('requests sent together share one renewal', () async {
      await session.start(_jwt(now.add(const Duration(minutes: 1))));
      var renewals = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async {
          renewals++;
          await Future<void>.delayed(const Duration(milliseconds: 5));
          return _jwt(now.add(const Duration(hours: 1)), 'new');
        },
      );
      final handlers = List.generate(3, (_) => _RequestHandler());
      for (final h in handlers) {
        interceptor.onRequest(RequestOptions(path: '/products'), h);
      }
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(renewals, 1);
      expect(handlers.every((h) => h.sent != null), isTrue);
    });

    test('a refused renewal ends the session', () async {
      await session.start(_jwt(now.subtract(const Duration(hours: 9))));
      var ended = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async => null,
        onUnauthorized: () async => ended++,
      );
      final h = await send(interceptor);
      expect(ended, 1);
      expect(h.rejected?.response?.statusCode, 401);
    });

    test('an unreachable server keeps the session and the token', () async {
      final old = _jwt(now.add(const Duration(minutes: 10)));
      await session.start(old);
      var ended = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async => throw DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionError),
        onUnauthorized: () async => ended++,
      );
      final h = await send(interceptor);
      expect(ended, 0);
      expect(h.sent?.headers['Authorization'], 'Bearer $old');
    });

    test('a 401 on a valid-looking token renews once and retries', () async {
      final fresh = _jwt(now.add(const Duration(hours: 1)), 'new');
      await session.start(_jwt(now.add(const Duration(minutes: 55))));
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async => fresh,
        retry: (o) async {
          expect(o.headers['Authorization'], 'Bearer $fresh');
          return Response(requestOptions: o, statusCode: 200);
        },
      );
      final options = RequestOptions(path: '/products');
      final h = _ErrorHandler();
      interceptor.onError(
          DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 401)),
          h);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(h.resolved?.statusCode, 200);
    });
  });

  group('inactivity', () {
    test('7 hours away keeps the session', () async {
      await session.start(_jwt(now.subtract(const Duration(hours: 6))));
      now = now.add(const Duration(hours: 7));
      session = SessionStore(clock: () => now); // a new app start
      var ended = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async => _jwt(now.add(const Duration(hours: 1))),
        onUnauthorized: () async => ended++,
      );
      final h = await send(interceptor);
      expect(ended, 0);
      expect(h.sent, isNotNull);
    });

    test('more than 8 hours away ends the session', () async {
      await session.start(_jwt(now.add(const Duration(hours: 1))));
      now = now.add(const Duration(hours: 8, minutes: 1));
      var ended = 0;
      final interceptor = AuthInterceptor(
        session: session,
        renew: (_) async => fail('an idle session is not renewed'),
        onUnauthorized: () async => ended++,
      );
      final h = await send(interceptor);
      expect(ended, 1);
      expect(h.rejected, isNotNull);
    });

    test('activity keeps pushing the limit back', () async {
      await session.start(_jwt(now.add(const Duration(hours: 1))));
      now = now.add(const Duration(hours: 6));
      await session.touch();
      now = now.add(const Duration(hours: 6));
      expect(await session.isIdleTooLong(), isFalse);
      now = now.add(const Duration(hours: 3));
      expect(await session.isIdleTooLong(), isTrue);
    });

    test('restoring after 8 idle hours signs out and deletes the token',
        () async {
      final remote = _MockRemote();
      await session.start(_jwt(now));
      now = now.add(const Duration(hours: 9));
      final repo = AuthRepositoryImpl(remote,
          session: SessionStore(clock: () => now));
      final result = await repo.restoreSession();
      expect(result.fold((f) => f, (_) => null), isA<SessionExpiredFailure>());
      expect(disk.containsKey(SessionStore.tokenKey), isFalse);
      verifyNever(() => remote.profile());
    });
  });
}
