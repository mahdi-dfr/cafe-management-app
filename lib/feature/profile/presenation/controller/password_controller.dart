import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/usecases/auth_use_cases.dart';

class PasswordController extends GetxController {
  PasswordController({required this.changePasswordUseCase});

  final ChangePasswordUseCase changePasswordUseCase;

  late final TextEditingController oldPasswordController;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    oldPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  bool validatePassword(String password) {
    if (password.length < 6) return false;
    final hasLetter = password.contains(RegExp(r'[a-zA-Z]'));
    final hasDigit = password.contains(RegExp(r'[0-9]'));
    final hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    return hasLetter && hasDigit && hasSpecial;
  }

  Future<bool> changePassword() async {
    final oldPass = oldPasswordController.text.trim();
    final newPass = newPasswordController.text.trim();
    final confirmPass = confirmPasswordController.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      Get.snackbar('خطا', 'لطفاً تمامی فیلدها را وارد کنید.');
      return false;
    }

    if (newPass != confirmPass) {
      Get.snackbar('خطا', 'تکرار گذرواژه جدید مطابقت ندارد.');
      return false;
    }

    if (!validatePassword(newPass)) {
      Get.snackbar(
        'خطا در ساختار رمز عبور',
        'رمز عبور جدید باید حداقل ۶ کاراکتر شامل حرف، عدد و علامت خاص باشد.',
      );
      return false;
    }

    isLoading.value = true;
    try {
      await changePasswordUseCase.execute(oldPassword: oldPass, newPassword: newPass);
      Get.snackbar('موفقیت', 'گذرواژه با موفقیت تغییر کرد.');
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      return true;
    } catch (e) {
      Get.snackbar('خطا در تغییر گذرواژه', e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
