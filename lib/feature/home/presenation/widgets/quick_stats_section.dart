import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../staff/presentation/barista_responsibilities_screen.dart';
import '../controller/home_controller.dart';
import '../screen/inventory/warehouse_management.dart';
import 'stat_card.dart';

/// Quick stats section widget
class QuickStatsSection extends StatelessWidget {
  const QuickStatsSection({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'مسئولیت‌های روزانه',
            value: Icons.assignment_turned_in_rounded,
            color: AppColors.backgroundColor,
            onTap: () {
              Get.to(() => const BaristaResponsibilitiesScreen());
            },
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: StatCard(
            title: 'انبار داری',
            value: Icons.warehouse,
            color: AppColors.backgroundColor,
            onTap: () {
              Get.to(() => WarehouseManagementScreen());
            },
          ),
        ),
      ],
    );
  }
}
