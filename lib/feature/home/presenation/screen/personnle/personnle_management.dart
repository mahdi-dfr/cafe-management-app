import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/constant.dart';

import '../../../../../core/resource/persian_date_helper.dart';
import '../../../../profile/domain/entities/user_entity.dart';
import '../../../../staff/presentation/barista_management_controller.dart';
import '../../../../staff/presentation/staff_controller.dart';
import 'add_user_screen.dart';

class PersonnelList extends StatefulWidget {
  const PersonnelList({super.key});

  @override
  State<PersonnelList> createState() => _PersonnelListState();
}

class _PersonnelListState extends State<PersonnelList> with SingleTickerProviderStateMixin {
  late final AnimationController _fabController;
  final TextEditingController _searchController = TextEditingController();
  final RxString _searchQuery = ''.obs;
  final RxnBool _activeFilter = RxnBool(); // null: all, true: active, false: inactive

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(vsync: this, duration: const Duration(milliseconds: 200), value: 1);
  }

  @override
  void dispose() {
    _fabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BaristaManagementController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text('مدیریت پرسنل', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FadeTransition(
        opacity: _fabController,
        child: ScaleTransition(
          scale: _fabController,
          child: FloatingActionButton.extended(
            onPressed: () => Get.to(() => AddUserScreen()),
            backgroundColor: AppColors.secondaryColor,
            icon: Icon(Icons.person_add_rounded, color: AppColors.backgroundColor),
            label: Text('کاربر جدید', style: TextStyle(color: AppColors.backgroundColor, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchBaristas(),
          child: Column(
            children: [
              // Search & Filter Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (val) => _searchQuery.value = val.trim(),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'جستجوی پرسنل (نام، شماره تماس)...',
                        hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
                        prefixIcon: Icon(Icons.search_rounded, color: AppColors.secondaryColor),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, color: Colors.white54),
                                onPressed: () {
                                  _searchController.clear();
                                  _searchQuery.value = '';
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.cardBackground,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.tertiaryColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.tertiaryColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.primaryColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Obx(() => SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text('همه'),
                                selected: _activeFilter.value == null,
                                onSelected: (_) => _activeFilter.value = null,
                                selectedColor: AppColors.primaryColor.withValues(alpha: 0.3),
                                checkmarkColor: AppColors.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: const Text('فعال'),
                                selected: _activeFilter.value == true,
                                onSelected: (_) => _activeFilter.value = true,
                                selectedColor: AppColors.success.withValues(alpha: 0.3),
                                checkmarkColor: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              FilterChip(
                                label: const Text('غیرفعال'),
                                selected: _activeFilter.value == false,
                                onSelected: (_) => _activeFilter.value = false,
                                selectedColor: AppColors.error.withValues(alpha: 0.3),
                                checkmarkColor: AppColors.error,
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),

              // Staff Grid List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value && controller.baristas.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.errorMessage.value != null && controller.baristas.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                          const SizedBox(height: 12),
                          Text(
                            'خطا در دریافت لیست پرسنل',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => controller.fetchBaristas(),
                            child: const Text('تلاش مجدد'),
                          ),
                        ],
                      ),
                    );
                  }

                  var filteredList = controller.baristas.where((user) {
                    final query = _searchQuery.value.toLowerCase();
                    final matchesQuery = query.isEmpty ||
                        user.fullName.toLowerCase().contains(query) ||
                        user.mobileNumber.contains(query);
                    final matchesFilter = _activeFilter.value == null || user.isActive == _activeFilter.value;
                    return matchesQuery && matchesFilter;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_outline_rounded, size: 48, color: AppColors.textHint),
                          const SizedBox(height: 12),
                          Text(
                            'هیچ پرسنلی یافت نشد',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12.0,
                      crossAxisSpacing: 12.0,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final user = filteredList[index];
                      return _StaffMemberCard(
                        user: user,
                        onTap: () => Get.to(() => StaffProfilePage(personnel: user)),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaffMemberCard extends StatelessWidget {
  const _StaffMemberCard({required this.user, required this.onTap});

  final UserEntity user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = user.isActive ? AppColors.success : AppColors.error;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.tertiaryColor),
          boxShadow: [
            BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.tertiaryColor,
                  child: Icon(Icons.person_rounded, size: 36, color: AppColors.secondaryColor),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBackground, width: 2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              user.fullName.isNotEmpty ? user.fullName : 'کاربر #${user.id}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              user.mobileNumber,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: user.isActive ? AppColors.success.withValues(alpha: 0.12) : AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.isActive ? 'فعال' : 'غیرفعال',
                style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================
// STAFF PROFILE PAGE
// ===========================================================

class StaffProfilePage extends StatefulWidget {
  const StaffProfilePage({required this.personnel, super.key});

  final UserEntity personnel;

  @override
  State<StaffProfilePage> createState() => _StaffProfilePageState();
}

class _StaffProfilePageState extends State<StaffProfilePage> with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late final AnimationController _animController;

  late UserEntity _user;

  @override
  void initState() {
    super.initState();
    _user = widget.personnel;
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _openEditDialog() {
    final firstNameCtrl = TextEditingController(text: _user.firstName);
    final lastNameCtrl = TextEditingController(text: _user.lastName);
    final mobileCtrl = TextEditingController(text: _user.mobileNumber);
    DayOff? selectedDayOff = _user.dayOff;
    bool isActive = _user.isActive;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('ویرایش اطلاعات پرسنل', style: TextStyle(color: Colors.white, fontSize: 17)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'نام'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: lastNameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'نام خانوادگی'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: mobileCtrl,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'شماره موبایل'),
              ),
              const SizedBox(height: 12),
              StatefulBuilder(
                builder: (context, setStateSB) {
                  return Column(
                    children: [
                      DropdownButtonFormField<DayOff>(
                        value: selectedDayOff,
                        dropdownColor: AppColors.cardBackground,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'روز آف'),
                        items: DayOff.values
                            .map((d) => DropdownMenuItem(value: d, child: Text(d.faLabel)))
                            .toList(),
                        onChanged: (val) => setStateSB(() => selectedDayOff = val),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        value: isActive,
                        activeColor: AppColors.primaryColor,
                        title: const Text('وضعیت حساب (فعال)', style: TextStyle(color: Colors.white)),
                        onChanged: (val) => setStateSB(() => isActive = val),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
          ElevatedButton(
            onPressed: () async {
              final controller = Get.find<BaristaManagementController>();
              final success = await controller.updateBarista(
                _user.id,
                firstName: firstNameCtrl.text.trim(),
                lastName: lastNameCtrl.text.trim(),
                mobileNumber: mobileCtrl.text.trim(),
                dayOff: selectedDayOff,
                isActive: isActive,
              );
              if (success) {
                setState(() {
                  _user = UserEntity(
                    id: _user.id,
                    mobileNumber: mobileCtrl.text.trim(),
                    firstName: firstNameCtrl.text.trim(),
                    lastName: lastNameCtrl.text.trim(),
                    role: _user.role,
                    cafe: _user.cafe,
                    dayOff: selectedDayOff,
                    skills: _user.skills,
                    isActive: isActive,
                  );
                });
                Get.back();
                Get.snackbar('موفقیت', 'اطلاعات پرسنل بروزرسانی شد.', backgroundColor: AppColors.success, colorText: Colors.white);
              }
            },
            child: const Text('ذخیره تغییرات'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text('پروفایل ${_user.fullName}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: _openEditDialog,
            tooltip: 'ویرایش پرسنل',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.tertiaryColor),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: AppColors.tertiaryColor,
                      child: Icon(Icons.person_rounded, size: 48, color: AppColors.secondaryColor),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _user.fullName.isNotEmpty ? _user.fullName : 'کاربر #${_user.id}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(_user.role.label, style: TextStyle(fontSize: 14, color: AppColors.secondaryColor)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _user.isActive ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _user.isActive ? 'وضعیت: فعال' : 'وضعیت: غیرفعال',
                        style: TextStyle(color: _user.isActive ? AppColors.success : AppColors.error, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Segmented Tabs
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    _ProfileTabButton(
                      title: 'اطلاعات',
                      isSelected: _selectedTabIndex == 0,
                      onTap: () => setState(() => _selectedTabIndex = 0),
                    ),
                    _ProfileTabButton(
                      title: 'عملکرد و ارزیابی',
                      isSelected: _selectedTabIndex == 1,
                      onTap: () => setState(() => _selectedTabIndex = 1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              IndexedStack(
                index: _selectedTabIndex,
                children: [
                  _PersonalInfoSection(user: _user),
                  _PerformanceSection(baristaId: _user.id.toString()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  const _ProfileTabButton({required this.title, required this.isSelected, required this.onTap});

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 42,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? AppColors.backgroundColor : AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonalInfoSection extends StatelessWidget {
  const _PersonalInfoSection({required this.user});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.tertiaryColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مشخصات فردی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          _InfoRow('شماره تماس', user.mobileNumber),
          const Divider(color: Colors.white10),
          _InfoRow('روز مرخصی (آف)', user.dayOff?.faLabel ?? 'تعیین نشده'),
          const Divider(color: Colors.white10),
          _InfoRow('نقش سازمانی', user.role.label),
          const SizedBox(height: 16),
          const Text('مهارت‌های ثبت‌شده', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          if (user.skills.isEmpty)
            Text('مهارتی ثبت نشده است', style: TextStyle(color: AppColors.textHint, fontSize: 12))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: user.skills.map((s) => Chip(
                label: Text(s, style: const TextStyle(fontSize: 12, color: Colors.white)),
                backgroundColor: AppColors.tertiaryColor,
              )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _InfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class _PerformanceSection extends StatelessWidget {
  const _PerformanceSection({required this.baristaId});

  final String baristaId;

  @override
  Widget build(BuildContext context) {
    final staffController = Get.find<StaffController>();

    return Obx(() {
      staffController.taskRevision.value;
      final selectedDate = staffController.selectedDate.value;
      final tasks = staffController.tasksFor(baristaId, date: selectedDate);
      final completed = staffController.completedCount(tasks);
      final score = staffController.overallScore(tasks);

      final now = DateTime.now();
      final isToday = selectedDate.year == now.year && selectedDate.month == now.month && selectedDate.day == now.day;
      final yesterday = now.subtract(const Duration(days: 1));
      final isYesterday = selectedDate.year == yesterday.year && selectedDate.month == yesterday.month && selectedDate.day == yesterday.day;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Date Selector Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.tertiaryColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تاریخ: ${PersianDateHelper.formatPersianDate(selectedDate)}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          staffController.setSelectedDate(picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: const Text('انتخاب تاریخ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondaryColor,
                        foregroundColor: AppColors.backgroundColor,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('امروز'),
                      selected: isToday,
                      onSelected: (_) => staffController.setSelectedDate(DateTime.now()),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('دیروز'),
                      selected: isYesterday,
                      onSelected: (_) => staffController.setSelectedDate(DateTime.now().subtract(const Duration(days: 1))),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Daily Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('$completed / ${tasks.length}', style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('تکمیل شده', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
                Container(width: 1, height: 36, color: Colors.white10),
                Expanded(
                  child: Column(
                    children: [
                      Text('$score/10', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('میانگین امتیاز روز', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Task List & Scoring
          if (tasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(20)),
              child: const Text('هیچ مسئولیتی برای این تاریخ ثبت نشده است.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _SupervisorTaskEvaluationTile(task: task, controller: staffController);
              },
            ),
        ],
      );
    });
  }
}

class _SupervisorTaskEvaluationTile extends StatefulWidget {
  const _SupervisorTaskEvaluationTile({required this.task, required this.controller});

  final StaffTaskView task;
  final StaffController controller;

  @override
  State<_SupervisorTaskEvaluationTile> createState() => _SupervisorTaskEvaluationTileState();
}

class _SupervisorTaskEvaluationTileState extends State<_SupervisorTaskEvaluationTile> {
  double _score = 10;
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final eval = widget.task.evaluation;
    _score = (eval?.finalScore ?? eval?.suggestedScore ?? 10).toDouble();
    _commentCtrl.text = eval?.supervisorComment ?? '';
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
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
                child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              if (task.evaluation != null)
                Text(
                  'امتیاز نهایی: ${task.evaluation!.finalScore}/10',
                  style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold, fontSize: 13),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(task.assignment.titleSnapshot, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          if (task.assignment.descriptionSnapshot.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(task.assignment.descriptionSnapshot, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.timer_outlined, size: 15, color: AppColors.secondaryColor),
              const SizedBox(width: 4),
              Text('زمان مورد انتظار: ${task.assignment.expectedMinutesSnapshot} دقیقه', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              if (actualMin != null) ...[
                const SizedBox(width: 12),
                Icon(Icons.history_toggle_off_rounded, size: 15, color: statusColor),
                const SizedBox(width: 4),
                Text('زمان واقعی: $actualMin دقیقه', style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ],
          ),
          if (task.assignment.explanation?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.tertiaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'توضیح باریستا: ${task.assignment.explanation}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ],
          if (isComplete) ...[
            const Divider(height: 24, color: Colors.white10),
            Text(
              'ارزیابی و امتیازدهی سرپرست',
              style: TextStyle(color: AppColors.secondaryColor, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('امتیاز سرپرست:', style: TextStyle(color: Colors.white, fontSize: 12)),
                const Spacer(),
                Text('${_score.toInt()} از ۱۰', style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            Slider(
              value: _score,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: AppColors.primaryColor,
              inactiveColor: AppColors.tertiaryColor,
              label: '${_score.toInt()}',
              onChanged: (val) => setState(() => _score = val),
            ),
            TextField(
              controller: _commentCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: InputDecoration(
                hintText: 'توضیحات یا نظر ارزیابی (اختیاری)...',
                hintStyle: TextStyle(color: AppColors.textHint, fontSize: 12),
                filled: true,
                fillColor: AppColors.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () {
                  final suggested = task.evaluation?.suggestedScore ?? 10;
                  widget.controller.evaluateTask(
                    task.assignment.id,
                    suggestedScore: suggested,
                    finalScore: _score.toInt(),
                    comment: _commentCtrl.text.trim(),
                  );
                  Get.snackbar(
                    'ارزیابی ثبت شد',
                    'امتیاز ${_score.toInt()} برای این مسئولیت ثبت شد.',
                    backgroundColor: AppColors.success,
                    colorText: Colors.white,
                  );
                },
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('ثبت ارزیابی'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.backgroundColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
