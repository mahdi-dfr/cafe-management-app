import 'package:get/get.dart';
import '../../../../core/resource/route_management.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_use_cases.dart';

class AuthController extends GetxController {
  AuthController({
    required this.restoreSessionUseCase,
    required this.getProfileUseCase,
    required this.logoutUseCase,
  });

  final RestoreSessionUseCase restoreSessionUseCase;
  final GetProfileUseCase getProfileUseCase;
  final LogoutUseCase logoutUseCase;

  final Rxn<UserEntity> currentUser = Rxn<UserEntity>();
  final RxBool isLoading = false.obs;

  bool get isLoggedIn => currentUser.value != null;

  Future<bool> initSession() async {
    isLoading.value = true;
    try {
      final cachedUser = await restoreSessionUseCase.execute();
      if (cachedUser != null) {
        currentUser.value = cachedUser;
        // Fetch fresh profile in background
        _refreshProfileInBackground();
        isLoading.value = false;
        return true;
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  Future<void> _refreshProfileInBackground() async {
    try {
      final freshProfile = await getProfileUseCase.execute();
      currentUser.value = freshProfile;
    } catch (_) {
      // Retain cached profile on background network error
    }
  }

  void setCurrentUser(UserEntity user) {
    currentUser.value = user;
  }

  Future<void> logout() async {
    try {
      await logoutUseCase.execute();
    } catch (_) {
    } finally {
      currentUser.value = null;
      Get.offAllNamed(RouteManagement.login);
    }
  }
}
