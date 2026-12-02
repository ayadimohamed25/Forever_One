import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/session_store.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remote;
  final SessionStore _session;

  AuthRepositoryImpl(this.remote, {SessionStore? session})
      : _session = session ?? SessionStore();

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final data = await remote.login(email, password);
      await _session.start('${data['token']}');

      return Right(UserModel.fromJson(Map<String, dynamic>.from(data['user'])));
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? (e.response?.data['error'] ?? 'LOGIN_FAILED')
          : 'NETWORK_ERROR';
      return Left(AuthFailure(message));
    }
  }

  @override
  Future<void> logout() async {
    await _session.clear();
  }

  @override
  Future<Either<Failure, UserEntity>> restoreSession() async {
    final token = await _session.readToken();
    if (token == null || token.isEmpty) {
      return const Left(SessionExpiredFailure());
    }
    // Away for more than 8 hours: the session is over, whatever the token.
    if (await _session.isIdleTooLong()) {
      await _session.clear();
      return const Left(SessionExpiredFailure());
    }
    try {
      final data = await remote.profile();
      final merged = Map<String, dynamic>.from(data['user']);
      merged['permissions'] = data['permissions'] ?? [];
      return Right(UserModel.fromJson(merged));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        // Only a rejected token ends the session. A network error keeps it.
        await _session.clear();
        return const Left(SessionExpiredFailure());
      }
      return const Left(NetworkFailure());
    }
  }
  @override
  Future<Either<Failure, UserEntity>> register({
    required String companyName,
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? city,
  }) async {
    try {
      final data = await remote.register({
        'company_name': companyName,
        'full_name': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'city': city,
      });
      await _session.start('${data['token']}');
      return Right(UserModel.fromJson(Map<String, dynamic>.from(data['user'])));
    } on DioException catch (e) {
      final code = e.response?.data is Map
          ? '${e.response?.data['error'] ?? 'REGISTRATION_FAILED'}'
          : 'REGISTRATION_FAILED';
      return Left(AuthFailure(code));
    }
  }
}