import 'package:cafe_app/core/constants/app_colors.dart';
import 'package:cafe_app/core/resource/route_management.dart';
import 'package:cafe_app/core/widgets/custom_button.dart';
import 'package:cafe_app/core/widgets/custom_text_field.dart';
import 'package:cafe_app/feature/profile/presenation/controller/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../core/constants/assets_route.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final _controller = Get.find<LoginController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: Obx(() {
        final isLoading = _controller.isLoading.value;
        return CustomConfirmButton(
          title: isLoading ? 'در حال ورود...' : 'ورود به برنامه',
          onPressed: isLoading ? () {} : () => _controller.login(),
          textColor: AppColors.backgroundColor,
          buttonColor: isLoading ? AppColors.grey : AppColors.primaryColor,
        );
      }),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          children: [
            Lottie.asset(AssetsRoute.cafe2),
            const SizedBox(height: 50),
            const Text('ورود به برنامه', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
            const SizedBox(height: 20),
            CustomTextField(
              controller: _controller.username,
              label: 'شماره موبایل',
              icon: Icons.phone_android,
              iconColor: AppColors.primaryColor,
              fillColor: AppColors.cardBackground,
              borderColor: AppColors.primaryColor,
            ),
            const SizedBox(height: 25),
            CustomTextField(
              controller: _controller.password,
              label: 'رمز عبور',
              isPassword: true,
              icon: Icons.security,
              iconColor: AppColors.primaryColor,
              fillColor: AppColors.cardBackground,
              borderColor: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
