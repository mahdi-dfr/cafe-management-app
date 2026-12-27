import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../core/constants/app_colors.dart';
import '../feature/history/presenation/history_screen.dart';
import '../feature/home/presenation/screen/home_screen.dart';
import '../feature/home/presenation/screen/personnle/personnle_management.dart';
import '../feature/profile/domain/entities/user_entity.dart';
import '../feature/profile/presenation/controller/auth_controller.dart';
import '../feature/profile/presenation/profile_screen.dart';
import '../feature/staff/presentation/barista_responsibilities_screen.dart';

/// Main navigation screen with dynamic role-based bottom navigation bar
class MainNavigation extends StatelessWidget {
  MainNavigation({super.key});

  final PersistentTabController _controller = PersistentTabController(
    initialIndex: 0,
  );

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final user = authController.currentUser.value;
      final role = user?.role ?? UserRole.barista;
      final isSupervisor = role == UserRole.supervisor;

      final screens = <Widget>[
        const HomeScreen(),
        if (isSupervisor)
          const PersonnelList()
        else
          BaristaResponsibilitiesScreen(baristaId: user?.id.toString() ?? '2'),
        const HistoryScreen(),
        const ProfileScreen(),
      ];

      final items = <PersistentBottomNavBarItem>[
        PersistentBottomNavBarItem(
          icon: const Icon(Icons.home_rounded),
          title: 'خانه',
          activeColorPrimary: AppColors.primaryColor,
          inactiveColorPrimary: AppColors.surfaceColor,
        ),
        if (isSupervisor)
          PersistentBottomNavBarItem(
            icon: const Icon(Icons.people_alt_rounded),
            title: 'مدیریت پرسنل',
            activeColorPrimary: AppColors.primaryColor,
            inactiveColorPrimary: AppColors.surfaceColor,
          )
        else
          PersistentBottomNavBarItem(
            icon: const Icon(Icons.task_alt_rounded),
            title: 'مسئولیت‌ها',
            activeColorPrimary: AppColors.primaryColor,
            inactiveColorPrimary: AppColors.surfaceColor,
          ),
        PersistentBottomNavBarItem(
          icon: const Icon(Icons.history_rounded),
          title: 'تاریخچه',
          activeColorPrimary: AppColors.primaryColor,
          inactiveColorPrimary: AppColors.surfaceColor,
        ),
        PersistentBottomNavBarItem(
          icon: const Icon(Icons.person_rounded),
          title: 'حساب کاربری',
          activeColorPrimary: AppColors.primaryColor,
          inactiveColorPrimary: AppColors.surfaceColor,
        ),
      ];

      return PersistentTabView(
        context,
        controller: _controller,
        screens: screens,
        items: items,
        onItemSelected: (index) {},
        navBarHeight: 65,
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.backgroundColor,
        navBarStyle: NavBarStyle.style12,
        hideNavigationBarWhenKeyboardAppears: true,
        decoration: NavBarDecoration(
          borderRadius: BorderRadius.circular(0),
          colorBehindNavBar: AppColors.backgroundColor,
        ),
      );
    });
  }
}
