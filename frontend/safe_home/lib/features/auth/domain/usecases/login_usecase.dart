import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<User> call({
    required String email,
    required String password,
    bool rememberMe = true,
  }) {
    return _repository.login(
      email: email.trim(),
      password: password,
      rememberMe: rememberMe,
    );
  }
}
