import '../domain/entities.dart';
import '../domain/staff_repository.dart';

class MockStaffRepository implements StaffRepository {
  MockStaffRepository() {
    final now = DateTime.now();
    for (final baristaId in ['2', '3', '4', '7']) {
      for (var i = 0; i < 5; i++) {
        final assignmentId = '$baristaId-$i';
        _assignments.add(TaskAssignment(
          id: assignmentId,
          responsibilityId: 'r$i',
          baristaId: baristaId,
          assignedAt: DateTime(now.year, now.month, now.day, 7, 30 + i * 8),
       ));
      }
    }

    // Demo completion data for the main barista profile.
    _completions['2-0'] = TaskCompletion(
      assignmentId: '2-0',
      completedAt: DateTime(now.year, now.month, now.day, 7, 34),
    );
    _evaluations['2-0'] = const TaskEvaluation(
      assignmentId: '2-0', originalScore: 10, reviewStatus: ReviewStatus.pending,
    );
    _completions['2-1'] = TaskCompletion(
      assignmentId: '2-1',
      completedAt: DateTime(now.year, now.month, now.day, 7, 58),
      explanation: 'دستگاه موسیقی به شبکه مجدد نیاز داشت.',
    );
    _evaluations['2-1'] = const TaskEvaluation(
      assignmentId: '2-1', originalScore: 4, reviewStatus: ReviewStatus.pending,
    );
  }

  final List<ResponsibilityDefinition> _responsibilities = [
    const ResponsibilityDefinition(id: 'r0', title: 'جارو و نظافت کافه', description: 'نظافت کامل فضای مشتریان و میزها.', expectedMinutes: 15, active: true, displayOrder: 1),
    const ResponsibilityDefinition(id: 'r1', title: 'روشن کردن سیستم موسیقی', description: 'فعال‌سازی سیستم و تنظیم سطح صدا.', expectedMinutes: 5, active: true, displayOrder: 2),
    const ResponsibilityDefinition(id: 'r2', title: 'آماده‌سازی مواد غذایی', description: 'برش و آماده‌سازی مواد اولیه شیفت.', expectedMinutes: 30, active: true, displayOrder: 3),
    const ResponsibilityDefinition(id: 'r3', title: 'بررسی دستگاه قهوه', description: 'چک کردن تمیزی و آماده‌بودن دستگاه.', expectedMinutes: 10, active: true, displayOrder: 4),
    const ResponsibilityDefinition(id: 'r4', title: 'آماده‌سازی میز خدمات', description: 'چیدن لیوان‌ها و لوازم میز تحویل.', expectedMinutes: 20, active: true, displayOrder: 5),
  ];

  final List<TaskAssignment> _assignments = [];
  final Map<String, TaskCompletion> _completions = {};
  final Map<String, TaskEvaluation> _evaluations = {};

  @override
  List<ResponsibilityDefinition> getResponsibilities() => List.unmodifiable(_responsibilities);

  @override
  List<TaskAssignment> getAssignments({required String baristaId}) =>
      _assignments.where((a) => a.baristaId == baristaId).toList(growable: false);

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
  TaskCompletion completeTask({required String assignmentId, required DateTime completedAt, String? explanation}) {
    final existingCompletion = _completions[assignmentId];
    if (existingCompletion != null) return existingCompletion;

    final completion = TaskCompletion(assignmentId: assignmentId, completedAt: completedAt, explanation: explanation);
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
        originalScore: evaluation.originalScore,
        reviewStatus: status,
      );
    }
  }
}
