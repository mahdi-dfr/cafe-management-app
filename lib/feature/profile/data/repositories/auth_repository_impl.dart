import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.apiClient,
    required this.authStorage,
  });

  final ApiClient apiClient;
  final AuthStorage authStorage;

  @override
  Future<AuthTokensEntity> login({
    required String mobileNumber,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiConstants.login,
      data: {
        'mobile_number': mobileNumber,
        'password': password,
      },
    );

    final tokens = AuthTokensModel.fromJson(response.data as Map<String, dynamic>);

    await authStorage.saveAccessToken(tokens.access);
    await authStorage.saveRefreshToken(tokens.refresh);

    if (tokens.user != null && tokens.user is UserModel) {
      await authStorage.saveUserProfile((tokens.user as UserModel).toJson());
    }

    return tokens;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await authStorage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await apiClient.post(
          ApiConstants.logout,
          data: {'refresh': refreshToken},
        );
      }
    } catch (_) {
      // Allow local logout to proceed even if remote logout fails
    } finally {
      await authStorage.clearAuthData();
    }
  }

  @override
  Future<UserEntity?> restoreSession() async {
    final hasSession = await authStorage.hasLocalSession();
    if (!hasSession) return null;

    final cachedJson = authStorage.getUserProfile();
    if (cachedJson != null) {
      try {
        return UserModel.fromJson(cachedJson);
      } catch (_) {}
    }
    return null;
  }
}

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required this.apiClient,
    required this.authStorage,
  });

  final ApiClient apiClient;
  final AuthStorage authStorage;

  @override
  Future<UserEntity> getProfile() async {
    final response = await apiClient.get(ApiConstants.profile);
    final userModel = UserModel.fromJson(response.data as Map<String, dynamic>);
    await authStorage.saveUserProfile(userModel.toJson());
    return userModel;
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await apiClient.post(
      ApiConstants.changePassword,
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
  }
}
