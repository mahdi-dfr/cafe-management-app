import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../domain/entities.dart';
import 'staff_controller.dart';

class ManagerStaffResponsibilities extends StatelessWidget {
  const ManagerStaffResponsibilities({super.key, required this.baristaId});

  final String baristaId;

  @override
  Widget build(BuildContext context) {
    final StaffController controller = Get.find<StaffController>();

    return Obx(() {
      controller.responsibilities.length;
      final tasks = controller.tasksFor(baristaId);
      final completed = controller.completedCount(tasks);
      final score = controller.overallScore(tasks);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Expanded(child: _SummaryItem(title: 'تکمیل‌شده', value: '$completed', icon: Icons.check_circle_outline)),
              Expanded(child: _SummaryItem(title: 'در انتظار', value: '${tasks.length - completed}', icon: Icons.pending_outlined)),
              Expanded(child: _SummaryItem(title: 'امتیاز روز', value: '$score/10', icon: Icons.grade_outlined)),
            ]),
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(18)),
              child: const Text('مسئولیتی برای این کاربر تعریف نشده است.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
            )
          else
            for (final task in tasks) _ManagerTaskCard(task: task, controller: controller),
          const SizedBox(height: 80),
        ],
      );
    });
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: AppColors.primaryColor),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 2),
      Text(title, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
    ]);
  }
}

class _ManagerTaskCard extends StatelessWidget {
  const _ManagerTaskCard({required this.task, required this.controller});
  final StaffTaskView task;
  final StaffController controller;

  @override
  Widget build(BuildContext context) {
    final completed = task.isCompleted;
    final delayed = task.isDelayed;
    final review = task.completion?.explanation?.isNotEmpty == true
        ? task.evaluation?.reviewStatus ?? ReviewStatus.pending
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: delayed ? AppColors.warning.withOpacity(0.5) : AppColors.tertiaryColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? (delayed ? AppColors.warning : AppColors.success) : AppColors.textHint),
          const SizedBox(width: 10),
          Expanded(child: Text(task.responsibility.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
          if (task.evaluation != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(color: AppColors.primaryColor.withOpacity(0.14), borderRadius: BorderRadius.circular(14)),
              child: Text('${task.evaluation!.effectiveScore}/10', style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold)),
            ),
        ]),
        const SizedBox(height: 10),
        Text('مدت انتظار: ${task.responsibility.expectedMinutes} دقیقه', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        if (completed) ...[
          const SizedBox(height: 5),
          Text('زمان تکمیل: ${_time(task.completion!.completedAt)}', style: TextStyle(color: delayed ? AppColors.warning : AppColors.success, fontSize: 13)),
        ],
        if (task.completion?.explanation?.isNotEmpty == true) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.tertiaryColor, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('توضیح باریستا', style: TextStyle(color: AppColors.secondaryColor, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Text(task.completion!.explanation!, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 10),
              Row(children: [
                _ReviewBadge(status: review!),
                const Spacer(),
                if (review == ReviewStatus.pending) ...[
                  OutlinedButton(
                    onPressed: () => _confirmReview(context, ReviewStatus.rejected),
                    child: const Text('رد'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _confirmReview(context, ReviewStatus.accepted),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('قبول'),
                  ),
                ],
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  void _confirmReview(BuildContext context, ReviewStatus status) {
    Get.defaultDialog(
      title: status == ReviewStatus.accepted ? 'قبول توضیح' : 'رد توضیح',
      titleStyle: const TextStyle(color: Colors.white),
      middleText: 'آیا این تصمیم را نهایی می‌کنید؟ امتیاز ثبت‌شده تغییر خواهد کرد.',
      middleTextStyle: TextStyle(color: AppColors.textSecondary),
      backgroundColor: AppColors.cardBackground,
      textCancel: 'انصراف',
      textConfirm: 'تأیید',
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.review(task.assignment.id, status);
        Get.back();
        Get.snackbar('ثبت شد', 'تصمیم مدیر ذخیره شد.', backgroundColor: AppColors.success, colorText: Colors.white);
      },
    );
  }

  String _time(DateTime time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge({required this.status});
  final ReviewStatus status;

  @override
  Widget build(BuildContext context) {
    String text;
    Color color;
    switch (status) {
      case ReviewStatus.accepted:
        text = 'پذیرفته شده';
        color = AppColors.success;
        break;
      case ReviewStatus.rejected:
        text = 'رد شده';
        color = AppColors.error;
        break;
      case ReviewStatus.pending:
        text = 'منتظر بررسی';
        color = AppColors.warning;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.16), borderRadius: BorderRadius.circular(14)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}
