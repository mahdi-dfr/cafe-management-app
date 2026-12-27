import 'package:cafe_app/core/constants/constant.dart';
import 'package:cafe_app/feature/menu/presentation/screens/group_charter/group_charter.dart';
import 'package:cafe_app/feature/profile/presenation/controller/profile_controller.dart';
import 'package:cafe_app/feature/profile/presenation/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/item_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "حساب کاربری",
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 24),
        ),
      ),
      body: Obx(() {
        final user = controller.user;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // profile header
                Column(
                  children: [
                    CircleAvatar(radius: 55, backgroundImage: NetworkImage(AppConstants.img)),
                    const SizedBox(height: 10),
                    Text(
                      user?.fullName.isNotEmpty == true ? user!.fullName : 'نام کاربری',
                      style: TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(user?.mobileNumber ?? '---', style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 25),

                    // SizedBox(
                    //   width: MediaQuery.sizeOf(context).width,
                    //   child: ElevatedButton(
                    //     onPressed: () {
                    //       Get.to(() => EditProfileScreen());
                    //     },
                    //     style: ElevatedButton.styleFrom(backgroundColor: AppColors.cardBackground),
                    //     child: const Text('ویرایش پروفایل'),
                    //   ),
                    // ),

                    const SizedBox(height: 14),

                    SizedBox(
                      width: MediaQuery.sizeOf(context).width,
                      child: ElevatedButton(
                        onPressed: () => controller.logout(),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.cardBackground),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_outlined, color: Colors.red),
                            SizedBox(width: 10),
                            Text('خروج از حساب', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      width: 100,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: AppColors.primaryColor, width: 1),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '102',
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryColor),
                              ),
                              const SizedBox(height: 8),
                              const Text('امتیاز این ماه'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: AppColors.primaryColor, width: 1),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '1200',
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryColor),
                              ),
                              const SizedBox(height: 8),
                              const Text('مجموع امتیازات'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                ItemTile(
                  title: "نقش کاربری",
                  subtitle: user?.role.label ?? 'باریستا',
                  icon: Icons.badge,
                  onTap: () {},
                ),
                const SizedBox(height: 14),

                ItemTile(
                  title: "روز آف",
                  subtitle: user?.dayOff?.faLabel ?? 'ثبت نشده',
                  icon: Icons.calendar_month,
                  onTap: () {},
                ),
                const SizedBox(height: 14),

                ItemTile(
                  title: "مهارت‌ها",
                  subtitle: user?.skills.isNotEmpty == true ? user!.skills.join('، ') : 'ثبت نشده',
                  icon: Icons.psychology_outlined,
                  onTap: () {},
                ),
                const SizedBox(height: 14),

                ItemTile(
                  title: "وضعیت حساب",
                  subtitle: user?.isActive == true ? 'فعال' : 'غیرفعال',
                  icon: Icons.check_circle_outline,
                  onTap: () {},
                ),
                const SizedBox(height: 14),

                ItemTile(
                  title: "منشور مجموعه",
                  subtitle: "قوانین مجموعه",
                  icon: Icons.description_outlined,
                  onTap: () {
                    Get.to(() => GroupCharter());
                  },
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      }),
    );
  }
}
