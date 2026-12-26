import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../domain/entities.dart';
import 'staff_controller.dart';

class ResponsibilityConfigScreen extends StatelessWidget {
  const ResponsibilityConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StaffController controller = Get.find<StaffController>();
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(title: const Text('تنظیم مسئولیت‌ها'), backgroundColor: AppColors.backgroundColor),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, controller),
        backgroundColor: AppColors.primaryColor,
        icon: Icon(Icons.add, color: AppColors.backgroundColor),
        label: Text('مسئولیت جدید', style: TextStyle(color: AppColors.backgroundColor, fontWeight: FontWeight.bold)),
      ),
      body: Obx(() {
        final items = controller.responsibilities;
        if (items.isEmpty) {
          return const Center(child: Text('هنوز مسئولیتی ثبت نشده است.', style: TextStyle(color: Colors.white)));
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, index) => _ResponsibilityTile(item: items[index], controller: controller),
        );
      }),
    );
  }

  void _openEditor(BuildContext context, StaffController controller, [ResponsibilityDefinition? item]) {
    Get.dialog(_ResponsibilityEditor(controller: controller, item: item), barrierDismissible: false);
  }
}

class _ResponsibilityTile extends StatelessWidget {
  const _ResponsibilityTile({required this.item, required this.controller});
  final ResponsibilityDefinition item;
  final StaffController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(item.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
          Switch(
            value: item.active,
            activeColor: AppColors.primaryColor,
            onChanged: (value) => controller.updateResponsibility(item.copyWith(active: value)),
          ),
        ]),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(item.description, style: TextStyle(color: AppColors.textSecondary, height: 1.35)),
        ],
        const SizedBox(height: 10),
        Row(children: [
          _SmallInfo(icon: Icons.timer_outlined, text: '${item.expectedMinutes} دقیقه'),
          const SizedBox(width: 8),
          _SmallInfo(icon: Icons.sort, text: 'ترتیب ${item.displayOrder}'),
          const Spacer(),
          IconButton(onPressed: () => Get.dialog(_ResponsibilityEditor(controller: controller, item: item), barrierDismissible: false), icon: Icon(Icons.edit_outlined, color: AppColors.primaryColor)),
          IconButton(onPressed: () => _confirmDelete(context), icon: const Icon(Icons.delete_outline, color: Color(0xFFFF8A80))),
        ]),
      ]),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.defaultDialog(
      title: 'حذف مسئولیت',
      titleStyle: const TextStyle(color: Colors.white),
      middleText: 'این مسئولیت حذف شود؟',
      middleTextStyle: TextStyle(color: AppColors.textSecondary),
      backgroundColor: AppColors.cardBackground,
      textCancel: 'انصراف',
      textConfirm: 'حذف',
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.deleteResponsibility(item.id);
        Get.back();
      },
    );
  }
}

class _SmallInfo extends StatelessWidget {
  const _SmallInfo({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: AppColors.tertiaryColor, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: AppColors.secondaryColor),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ]),
    );
  }
}

class _ResponsibilityEditor extends StatefulWidget {
  const _ResponsibilityEditor({required this.controller, this.item});
  final StaffController controller;
  final ResponsibilityDefinition? item;

  @override
  State<_ResponsibilityEditor> createState() => _ResponsibilityEditorState();
}

class _ResponsibilityEditorState extends State<_ResponsibilityEditor> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController minutesController;
  late final TextEditingController orderController;
  late bool active;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.item?.title);
    descriptionController = TextEditingController(text: widget.item?.description);
    minutesController = TextEditingController(text: widget.item?.expectedMinutes.toString() ?? '10');
    orderController = TextEditingController(text: widget.item?.displayOrder.toString() ?? '${widget.controller.responsibilities.length + 1}');
    active = widget.item?.active ?? true;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    minutesController.dispose();
    orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(widget.item == null ? 'مسئولیت جدید' : 'ویرایش مسئولیت', style: const TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'عنوان مسئولیت')),
          const SizedBox(height: 10),
          TextField(controller: descriptionController, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'توضیح کوتاه')),
          const SizedBox(height: 10),
          TextField(controller: minutesController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'مدت انتظار (دقیقه)', prefixIcon: Icon(Icons.timer_outlined))),
          const SizedBox(height: 10),
          TextField(controller: orderController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'ترتیب نمایش')),
          const SizedBox(height: 8),
          SwitchListTile(value: active, activeColor: AppColors.primaryColor, title: const Text('فعال', style: TextStyle(color: Colors.white)), onChanged: (value) => setState(() => active = value)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
        ElevatedButton(onPressed: _save, child: const Text('ذخیره')),
      ],
    );
  }

  void _save() {
    final title = titleController.text.trim();
    final minutes = int.tryParse(minutesController.text.trim()) ?? 0;
    final order = int.tryParse(orderController.text.trim()) ?? 1;
    if (title.isEmpty || minutes <= 0) {
      Get.snackbar('اطلاعات ناقص', 'عنوان و مدت معتبر وارد کنید.', backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }

    if (widget.item == null) {
      widget.controller.addResponsibility(title: title, description: descriptionController.text.trim(), expectedMinutes: minutes, active: active, displayOrder: order);
    } else {
      widget.controller.updateResponsibility(widget.item!.copyWith(
        title: title,
        description: descriptionController.text.trim(),
        expectedMinutes: minutes,
        active: active,
        displayOrder: order,
      ));
    }
    Get.back();
  }
}
