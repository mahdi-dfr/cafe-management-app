import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<AuthTokensEntity> execute({required String mobileNumber, required String password}) {
    return _repository.login(mobileNumber: mobileNumber, password: password);
  }
}

class LogoutUseCase {
  LogoutUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> execute() {
    return _repository.logout();
  }
}

class RestoreSessionUseCase {
  RestoreSessionUseCase(this._repository);
  final AuthRepository _repository;

  Future<UserEntity?> execute() {
    return _repository.restoreSession();
  }
}

class GetProfileUseCase {
  GetProfileUseCase(this._repository);
  final ProfileRepository _repository;

  Future<UserEntity> execute() {
    return _repository.getProfile();
  }
}

class ChangePasswordUseCase {
  ChangePasswordUseCase(this._repository);
  final ProfileRepository _repository;

  Future<void> execute({required String oldPassword, required String newPassword}) {
    return _repository.changePassword(oldPassword: oldPassword, newPassword: newPassword);
  }
}
