import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import 'staff_controller.dart';

class BaristaResponsibilitiesScreen extends StatelessWidget {
  const BaristaResponsibilitiesScreen({super.key, this.baristaId = '2'});

  final String baristaId;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StaffController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('مسئولیت‌های روزانه', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.backgroundColor,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Obx(() {
          controller.taskRevision.value;
          final tasks = controller.tasksFor(baristaId);
          final completed = controller.completedCount(tasks);

          if (tasks.isEmpty) {
            return const _EmptyResponsibilities();
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                itemCount: tasks.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _ProgressCard(completed: completed, total: tasks.length);
                  }
                  final task = tasks[index - 1];
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _BaristaTaskCard(task: task, controller: controller),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    final allComplete = completed == total && total > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.cardBackground, AppColors.tertiaryColor],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(Icons.local_cafe_rounded, color: AppColors.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'برنامه امروز شما',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      allComplete ? 'همه کارها با موفقیت انجام شد 🎉' : 'قدم‌به‌قدم شیفت خوبی بسازید',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$completed/$total',
                style: TextStyle(color: AppColors.primaryColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.backgroundColor,
              color: allComplete ? AppColors.success : AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '$completed مسئولیت از $total مسئولیت تکمیل شده',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _BaristaTaskCard extends StatelessWidget {
  const _BaristaTaskCard({required this.task, required this.controller});

  final StaffTaskView task;
  final StaffController controller;

  @override
  Widget build(BuildContext context) {
    final isComplete = task.isCompleted;
    final isStarted = task.isStarted;
    final isOverdue = task.isOverdue;

    Color statusColor = AppColors.textHint;
    String statusText = 'در انتظار';
    if (isComplete) {
      statusColor = isOverdue ? AppColors.warning : AppColors.success;
      statusText = 'تکمیل‌شده';
    } else if (isStarted) {
      statusColor = AppColors.info;
      statusText = 'در حال انجام';
    }

    final actualMin = task.assignment.actualMinutes;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: isComplete
              ? statusColor.withValues(alpha: 0.45)
              : (isStarted ? AppColors.info.withValues(alpha: 0.5) : AppColors.secondaryColor.withValues(alpha: 0.10)),
        ),
        boxShadow: [
          BoxShadow(color: AppColors.shadowColor, blurRadius: 12, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              if (task.evaluation != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'امتیاز: ${task.evaluation!.finalScore}/10',
                    style: TextStyle(color: AppColors.primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task.assignment.titleSnapshot,
            style: TextStyle(
              color: isComplete ? AppColors.textSecondary : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              decoration: isComplete ? TextDecoration.lineThrough : null,
              decorationColor: AppColors.textHint,
            ),
          ),
          if (task.assignment.descriptionSnapshot.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              task.assignment.descriptionSnapshot,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.timer_outlined,
                label: 'مدت مورد انتظار ${task.assignment.expectedMinutesSnapshot} دقیقه',
              ),
              if (actualMin != null)
                _InfoChip(
                  icon: Icons.history_toggle_off_rounded,
                  label: 'مدت واقعی $actualMin دقیقه',
                  color: statusColor,
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!isStarted && !isComplete) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  controller.startTask(task);
                  Get.snackbar(
                    'شروع کار',
                    'زمان شروع مسئولیت ثبت شد.',
                    backgroundColor: AppColors.info,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 2),
                  );
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('شروع کار', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.info,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ] else if (isStarted && !isComplete) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _complete(context),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('تکمیل کار', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.backgroundColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
          if (task.assignment.explanation?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tertiaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'توضیح شما: ${task.assignment.explanation}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _complete(BuildContext context) async {
    if (task.isCompleted) return;

    final completedAt = DateTime.now();
    final startedAt = task.assignment.startedAt ?? completedAt.subtract(const Duration(minutes: 5));
    final durationMin = completedAt.difference(startedAt).inMinutes;
    final isDelayed = durationMin > task.assignment.expectedMinutesSnapshot;

    String? explanation;
    if (isDelayed) {
      final result = await Get.dialog<String>(
        _DelayExplanationDialog(
          taskTitle: task.assignment.titleSnapshot,
          expectedMinutes: task.assignment.expectedMinutesSnapshot,
        ),
        barrierDismissible: false,
      );
      if (!context.mounted || result == null) return;
      explanation = result.trim().isEmpty ? null : result.trim();
    }

    final saved = controller.completeTask(
      task,
      completedAt: completedAt,
      explanation: explanation,
    );
    if (saved && context.mounted) {
      Get.snackbar(
        'تکمیل ثبت شد',
        'زمان دقیق انجام مسئولیت ذخیره شد.',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        margin: const EdgeInsets.all(14),
        borderRadius: 14,
      );
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.secondaryColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: chipColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: chipColor, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _DelayExplanationDialog extends StatefulWidget {
  const _DelayExplanationDialog({required this.taskTitle, required this.expectedMinutes});

  final String taskTitle;
  final int expectedMinutes;

  @override
  State<_DelayExplanationDialog> createState() => _DelayExplanationDialogState();
}

class _DelayExplanationDialogState extends State<_DelayExplanationDialog> {
  late final TextEditingController _explanationController;

  @override
  void initState() {
    super.initState();
    _explanationController = TextEditingController();
  }

  @override
  void dispose() {
    _explanationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text('توضیح زمان انجام', style: TextStyle(color: Colors.white, fontSize: 17)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'برای «${widget.taskTitle}» زمان مورد انتظار ${widget.expectedMinutes} دقیقه بود. اگر مایلید علت تأخیر را ثبت کنید.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _explanationController,
              minLines: 3,
              maxLines: 5,
              maxLength: 300,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'علت تأخیر را بنویسید (مثلاً: تراکم سفارشات)...',
                hintStyle: TextStyle(color: AppColors.textHint, fontSize: 12),
                filled: true,
                fillColor: AppColors.backgroundColor,
                contentPadding: const EdgeInsets.all(13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text('ثبت بدون توضیح', style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_explanationController.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: AppColors.backgroundColor,
          ),
          child: const Text('ثبت تکمیل', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _EmptyResponsibilities extends StatelessWidget {
  const _EmptyResponsibilities();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.task_alt_rounded, size: 35, color: AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            const Text(
              'امروز مسئولیتی ندارید',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 7),
            Text(
              'مسئولیت‌های اختصاص‌یافته در این بخش نمایش داده می‌شوند.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.5, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
