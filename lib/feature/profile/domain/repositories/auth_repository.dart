import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<AuthTokensEntity> login({required String mobileNumber, required String password});
  Future<void> logout();
  Future<UserEntity?> restoreSession();
}

abstract class ProfileRepository {
  Future<UserEntity> getProfile();
  Future<void> changePassword({required String oldPassword, required String newPassword});
}
