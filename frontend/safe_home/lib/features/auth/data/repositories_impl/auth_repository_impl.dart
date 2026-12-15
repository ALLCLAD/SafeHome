import '../../../../core/error/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/jwt_decoder.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    DateTime Function()? clock,
  }) : _remote = remote,
       _local = local,
       _clock = clock;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final DateTime Function()? _clock;

  static const String invalidCredentialsMessage =
      'Email ou mot de passe incorrect.';

  @override
  Future<User> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final session = await _remote.login(email: email, password: password);
      await _local.saveSession(session, rememberMe: rememberMe);
      return session.user;
    } on ApiException catch (error) {
      throw _mapLoginError(error);
    } on Failure {
      rethrow;
    } on Object {
      throw const ServerFailure(
        'Impossible d\'enregistrer la session sur cet appareil.',
      );
    }
  }

  @override
  Future<User?> restoreSession() async {
    try {
      final cached = await _local.readSession();
      if (cached == null) return null;

      final expired = JwtDecoder.isExpired(
        cached.session.token,
        now: _clock?.call(),
      );
      if (!cached.rememberMe || expired) {
        await _local.clearSession();
        return null;
      }
      return cached.session.user;
    } on Object {
      // Stockage illisible (ex. clé Keystore invalidée) : repartir de zéro.
      await _safeClear();
      return null;
    }
  }

  @override
  Future<void> logout() => _safeClear();

  Future<void> _safeClear() async {
    try {
      await _local.clearSession();
    } on Object {
      // La session est de toute façon abandonnée côté application.
    }
  }

  Failure _mapLoginError(ApiException error) {
    if (error.isNetworkError) return NetworkFailure(error.message);
    if (error.statusCode == 401 || error.statusCode == 403) {
      return const UnauthorizedFailure(invalidCredentialsMessage);
    }
    return ServerFailure(error.message);
  }
}
