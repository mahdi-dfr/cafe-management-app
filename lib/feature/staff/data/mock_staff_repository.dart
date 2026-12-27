import '../domain/entities.dart';
import '../domain/staff_repository.dart';

class MockStaffRepository implements StaffRepository {
  MockStaffRepository() {
    final now = DateTime.now();
    final todayStr = _formatDate(now);
    final yesterdayStr = _formatDate(now.subtract(const Duration(days: 1)));

    for (final baristaId in ['1', '2', '3', '4', '7']) {
      // Create assignments for Today
      for (var i = 0; i < _responsibilities.length; i++) {
        final resp = _responsibilities[i];
        final assignmentId = '$baristaId-$todayStr-$i';
        _assignments.add(TaskAssignment(
          id: assignmentId,
          responsibilityId: resp.id,
          baristaId: baristaId,
          workDate: todayStr,
          titleSnapshot: resp.title,
          descriptionSnapshot: resp.description,
          expectedMinutesSnapshot: resp.expectedMinutes,
          status: TaskStatus.pending,
          assignedAt: DateTime(now.year, now.month, now.day, 8, 0 + i * 15),
        ));
      }

      // Create assignments for Yesterday
      for (var i = 0; i < 3; i++) {
        final resp = _responsibilities[i];
        final assignmentId = '$baristaId-$yesterdayStr-$i';
        final started = DateTime(now.year, now.month, now.day - 1, 8, 30 + i * 20);
        final completed = started.add(Duration(minutes: resp.expectedMinutes + (i == 1 ? 10 : 0)));

        _assignments.add(TaskAssignment(
          id: assignmentId,
          responsibilityId: resp.id,
          baristaId: baristaId,
          workDate: yesterdayStr,
          titleSnapshot: resp.title,
          descriptionSnapshot: resp.description,
          expectedMinutesSnapshot: resp.expectedMinutes,
          status: TaskStatus.completed,
          assignedAt: DateTime(now.year, now.month, now.day - 1, 8, 0),
          startedAt: started,
          completedAt: completed,
          explanation: i == 1 ? 'نیازمند نظافت بیشتر دستگاه بود' : null,
        ));

        _completions[assignmentId] = TaskCompletion(
          assignmentId: assignmentId,
          startedAt: started,
          completedAt: completed,
          explanation: i == 1 ? 'نیازمند نظافت بیشتر دستگاه بود' : null,
        );

        final suggested = i == 1 ? 6 : 10;
        _evaluations[assignmentId] = TaskEvaluation(
          assignmentId: assignmentId,
          suggestedScore: suggested,
          finalScore: suggested,
          supervisorComment: i == 1 ? 'توضیحات پذیرفته شد' : 'عالی',
          evaluatedAt: DateTime.now(),
        );
      }
    }

    // Demo completion data for current barista (baristaId '2') today
    final demoAssignment0 = '2-$todayStr-0';
    final demoStart0 = DateTime(now.year, now.month, now.day, 8, 5);
    final demoComplete0 = DateTime(now.year, now.month, now.day, 8, 18);
    _updateAssignmentStatus(demoAssignment0, TaskStatus.completed, demoStart0, demoComplete0);
    _completions[demoAssignment0] = TaskCompletion(
      assignmentId: demoAssignment0,
      startedAt: demoStart0,
      completedAt: demoComplete0,
    );
    _evaluations[demoAssignment0] = TaskEvaluation(
      assignmentId: demoAssignment0,
      suggestedScore: 10,
      finalScore: 10,
      supervisorComment: 'نظافت عالی',
      evaluatedAt: DateTime.now(),
    );

    final demoAssignment1 = '2-$todayStr-1';
    final demoStart1 = DateTime(now.year, now.month, now.day, 8, 20);
    _updateAssignmentStatus(demoAssignment1, TaskStatus.inProgress, demoStart1, null);
  }

  static String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  final List<ResponsibilityDefinition> _responsibilities = [
    const ResponsibilityDefinition(
        id: 'r0',
        title: 'جارو و نظافت کافه',
        description: 'نظافت کامل فضای مشتریان و میزها.',
        expectedMinutes: 15,
        active: true,
        displayOrder: 1),
    const ResponsibilityDefinition(
        id: 'r1',
        title: 'روشن کردن سیستم موسیقی',
        description: 'فعال‌سازی سیستم و تنظیم سطح صدا.',
        expectedMinutes: 5,
        active: true,
        displayOrder: 2),
    const ResponsibilityDefinition(
        id: 'r2',
        title: 'آماده‌سازی مواد غذایی',
        description: 'برش و آماده‌سازی مواد اولیه شیفت.',
        expectedMinutes: 30,
        active: true,
        displayOrder: 3),
    const ResponsibilityDefinition(
        id: 'r3',
        title: 'بررسی دستگاه قهوه',
        description: 'چک کردن تمیزی و آماده‌بودن دستگاه.',
        expectedMinutes: 10,
        active: true,
        displayOrder: 4),
    const ResponsibilityDefinition(
        id: 'r4',
        title: 'آماده‌سازی میز خدمات',
        description: 'چیدن لیوان‌ها و لوازم میز تحویل.',
        expectedMinutes: 20,
        active: true,
        displayOrder: 5),
  ];

  final List<TaskAssignment> _assignments = [];
  final Map<String, TaskCompletion> _completions = {};
  final Map<String, TaskEvaluation> _evaluations = {};

  void _updateAssignmentStatus(String id, TaskStatus status, DateTime? started, DateTime? completed) {
    final idx = _assignments.indexWhere((a) => a.id == id);
    if (idx >= 0) {
      _assignments[idx] = _assignments[idx].copyWith(
        status: status,
        startedAt: started ?? _assignments[idx].startedAt,
        completedAt: completed ?? _assignments[idx].completedAt,
      );
    }
  }

  @override
  List<ResponsibilityDefinition> getResponsibilities() => List.unmodifiable(_responsibilities);

  @override
  List<TaskAssignment> getAssignments({required String baristaId, String? workDate}) {
    final targetDate = workDate ?? _formatDate(DateTime.now());
    var list = _assignments.where((a) => a.baristaId == baristaId && a.workDate == targetDate).toList();
    if (list.isEmpty) {
      // Auto-assign active responsibilities for the target date if not assigned yet
      final now = DateTime.now();
      for (var i = 0; i < _responsibilities.length; i++) {
        final resp = _responsibilities[i];
        if (!resp.active) continue;
        final newId = '$baristaId-$targetDate-${resp.id}';
        final newAssignment = TaskAssignment(
          id: newId,
          responsibilityId: resp.id,
          baristaId: baristaId,
          workDate: targetDate,
          titleSnapshot: resp.title,
          descriptionSnapshot: resp.description,
          expectedMinutesSnapshot: resp.expectedMinutes,
          status: TaskStatus.pending,
          assignedAt: now,
        );
        _assignments.add(newAssignment);
        list.add(newAssignment);
      }
    }
    return list;
  }

  @override
  TaskCompletion? getCompletion(String assignmentId) => _completions[assignmentId];

  @override
  TaskEvaluation? getEvaluation(String assignmentId) => _evaluations[assignmentId];

  @override
  void addResponsibility(ResponsibilityDefinition responsibility) {
    _responsibilities.add(responsibility);
  }

  @override
  void updateResponsibility(ResponsibilityDefinition responsibility) {
    final index = _responsibilities.indexWhere((item) => item.id == responsibility.id);
    if (index >= 0) _responsibilities[index] = responsibility;
  }

  @override
  void deleteResponsibility(String responsibilityId) {
    _responsibilities.removeWhere((item) => item.id == responsibilityId);
  }

  @override
  TaskAssignment? startTask(String assignmentId, DateTime startedAt) {
    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    if (idx < 0) return null;

    final current = _assignments[idx];
    if (current.status == TaskStatus.completed) return current;

    final updated = current.copyWith(
      status: TaskStatus.inProgress,
      startedAt: current.startedAt ?? startedAt,
    );
    _assignments[idx] = updated;
    return updated;
  }

  @override
  TaskCompletion completeTask({
    required String assignmentId,
    required DateTime completedAt,
    String? explanation,
  }) {
    final existingCompletion = _completions[assignmentId];
    if (existingCompletion != null) return existingCompletion;

    final idx = _assignments.indexWhere((a) => a.id == assignmentId);
    DateTime? started;
    if (idx >= 0) {
      started = _assignments[idx].startedAt ?? completedAt.subtract(const Duration(minutes: 10));
      _assignments[idx] = _assignments[idx].copyWith(
        status: TaskStatus.completed,
        startedAt: started,
        completedAt: completedAt,
        explanation: explanation,
      );
    }

    final completion = TaskCompletion(
      assignmentId: assignmentId,
      startedAt: started,
      completedAt: completedAt,
      explanation: explanation,
    );
    _completions[assignmentId] = completion;
    return completion;
  }

  @override
  void saveEvaluation(TaskEvaluation evaluation) {
    _evaluations[evaluation.assignmentId] = evaluation;
  }

  @override
  void setExplanation(String assignmentId, String explanation) {
    final old = _completions[assignmentId];
    if (old != null) {
      _completions[assignmentId] = TaskCompletion(
        assignmentId: assignmentId,
        startedAt: old.startedAt,
        completedAt: old.completedAt,
        explanation: explanation,
      );
    }
  }

  @override
  void reviewExplanation(String assignmentId, ReviewStatus status) {
    final evaluation = _evaluations[assignmentId];
    if (evaluation != null) {
      _evaluations[assignmentId] = TaskEvaluation(
        assignmentId: assignmentId,
        suggestedScore: evaluation.suggestedScore,
        finalScore: evaluation.finalScore,
        supervisorComment: evaluation.supervisorComment,
        evaluatedBy: evaluation.evaluatedBy,
        evaluatedAt: DateTime.now(),
      );
    }
  }
}
