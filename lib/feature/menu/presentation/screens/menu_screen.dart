import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/resource/route_management.dart';
import '../../../../core/widgets/item_tile.dart';
import '../../../profile/domain/entities/user_entity.dart';
import '../../../profile/presenation/controller/auth_controller.dart';
import 'group_charter/group_charter.dart';
import 'off_details/off_calender.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final isSupervisor = authController.currentUser.value?.role == UserRole.supervisor;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('منو', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                if (isSupervisor) ...[
                  ItemTile(
                    title: 'مدیریت مسئولیت‌های روزانه',
                    subtitle: 'تعریف، ایجاد و فعال‌سازی مسئولیت‌های کافه',
                    icon: Icons.playlist_add_check_rounded,
                    onTap: () {
                      Get.toNamed(RouteManagement.responsibilityConfig);
                    },
                  ),
                  const SizedBox(height: 14),
                ],
                ItemTile(
                  title: 'تنظیمات عمومی',
                  subtitle: 'تم برنامه، نوتیفیکیشن‌ها ...',
                  icon: Icons.settings,
                  onTap: () {},
                ),
                const SizedBox(height: 14),
                ItemTile(
                  title: 'لیست آف پرسنل',
                  subtitle: 'نمایش جامع وضعیت آف پرسنل',
                  icon: Icons.person,
                  onTap: () {
                    Get.to(() => const OffCalender());
                  },
                ),
                const SizedBox(height: 14),
                ItemTile(
                  title: 'منشور مجموعه',
                  subtitle: 'قوانین و مقررات رفتاری مجموعه',
                  icon: Icons.rule,
                  onTap: () {
                    Get.to(() => const GroupCharter());
                  },
                ),
                const SizedBox(height: 14),
                ItemTile(
                  title: 'درباره ما',
                  subtitle: 'هر آنچه از ما لازم است بدانید!',
                  icon: Icons.info,
                  onTap: () {},
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
