import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/resource/route_management.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_use_cases.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  LoginController({
    required this.loginUseCase,
    required this.getProfileUseCase,
    required this.authController,
  });

  final LoginUseCase loginUseCase;
  final GetProfileUseCase getProfileUseCase;
  final AuthController authController;

  late TextEditingController username; // Mobile number
  late TextEditingController password;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    username = TextEditingController();
    password = TextEditingController();
    super.onInit();
  }

  @override
  void onClose() {
    username.dispose();
    password.dispose();
    super.onClose();
  }

  Future<void> login() async {
    final mobile = username.text.trim();
    final pass = password.text.trim();

    if (mobile.isEmpty) {
      Get.snackbar(
        'خطا',
        'لطفاً شماره موبایل را وارد کنید.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }

    if (pass.isEmpty) {
      Get.snackbar(
        'خطا',
        'لطفاً رمز عبور را وارد کنید.',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final tokens = await loginUseCase.execute(mobileNumber: mobile, password: pass);

      if (tokens.user != null) {
        authController.setCurrentUser(tokens.user!);
      } else {
        final profile = await getProfileUseCase.execute();
        authController.setCurrentUser(profile);
      }

      if (authController.currentUser.value?.role == UserRole.platformAdmin) {
        Get.offAllNamed(RouteManagement.accessDenied);
      } else {
        Get.offAllNamed(RouteManagement.mainNavigation);
      }
      Get.snackbar(
        'خوش آمدید',
        'ورود با موفقیت انجام شد.',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'خطا در ورود',
        e.toString(),
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
