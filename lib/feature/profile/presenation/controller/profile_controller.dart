import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth_use_cases.dart';
import 'auth_controller.dart';

/// Controller for Profile Screen managing user data
class ProfileController extends GetxController {
  ProfileController({
    required this.getProfileUseCase,
    required this.authController,
  });

  final GetProfileUseCase getProfileUseCase;
  final AuthController authController;

  final RxBool isLoading = false.obs;

  UserEntity? get user => authController.currentUser.value;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final freshUser = await getProfileUseCase.execute();
      authController.setCurrentUser(freshUser);
    } catch (e) {
      // Keep displaying cached user information on temporary network issues
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await authController.logout();
  }
}
