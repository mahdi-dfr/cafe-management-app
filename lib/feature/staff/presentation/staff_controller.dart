import 'package:get/get.dart';

import '../../../core/resource/persian_date_helper.dart';
import '../domain/entities.dart';
import '../domain/performance_calculator.dart';
import '../domain/staff_repository.dart';
import '../domain/use_cases.dart';

class StaffTaskView {
  const StaffTaskView({
    required this.assignment,
    this.completion,
    this.evaluation,
  });

  final TaskAssignment assignment;
  final TaskCompletion? completion;
  final TaskEvaluation? evaluation;

  bool get isStarted => assignment.isStarted;
  bool get isCompleted => assignment.isCompleted || completion != null;
  bool get isOverdue {
    if (assignment.status == TaskStatus.overdue) return true;
    if (isCompleted && assignment.startedAt != null && assignment.completedAt != null) {
      return const PerformanceCalculator().isOverdue(
        expectedMinutes: assignment.expectedMinutesSnapshot,
        startedAt: assignment.startedAt!,
        completedAt: assignment.completedAt!,
      );
    }
    return false;
  }
}

class StaffController extends GetxController {
  StaffController(
    this._repository,
    this._calculator,
    this._completeTaskUseCase,
    this._startTaskUseCase,
    this._evaluateTaskUseCase,
  );

  final StaffRepository _repository;
  final PerformanceCalculator _calculator;
  final CompleteTaskUseCase _completeTaskUseCase;
  final StartTaskUseCase _startTaskUseCase;
  final EvaluateTaskUseCase _evaluateTaskUseCase;

  final RxBool isLoading = false.obs;
  final RxString selectedBaristaId = '2'.obs;
  final Rx<DateTime> selectedDate = Rx<DateTime>(DateTime.now());
  final RxList<ResponsibilityDefinition> responsibilities = <ResponsibilityDefinition>[].obs;
  final RxInt taskRevision = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshResponsibilities();
  }

  void refreshResponsibilities() {
    final list = List<ResponsibilityDefinition>.from(_repository.getResponsibilities())
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    responsibilities.assignAll(list);
  }

  void setSelectedDate(DateTime date) {
    selectedDate.value = date;
    taskRevision.value++;
  }

  List<StaffTaskView> tasksFor(String baristaId, {DateTime? date}) {
    final targetDateStr = PersianDateHelper.toIsoDate(date ?? selectedDate.value);
    final result = <StaffTaskView>[];
    final assignments = _repository.getAssignments(baristaId: baristaId, workDate: targetDateStr);

    for (final assignment in assignments) {
      result.add(StaffTaskView(
        assignment: assignment,
        completion: _repository.getCompletion(assignment.id),
        evaluation: _repository.getEvaluation(assignment.id),
      ));
    }
    return result;
  }

  int completedCount(List<StaffTaskView> tasks) => tasks.where((task) => task.isCompleted).length;

  int overallScore(List<StaffTaskView> tasks) {
    final completed = tasks.where((task) => task.isCompleted).toList();
    if (completed.isEmpty) return 0;

    final total = completed.fold<int>(0, (sum, task) {
      if (task.evaluation != null) return sum + task.evaluation!.finalScore;
      final started = task.assignment.startedAt ?? task.assignment.assignedAt;
      final completedAt = task.completion?.completedAt ?? task.assignment.completedAt ?? DateTime.now();
      final suggested = _calculator.calculateSuggestedScore(
        expectedMinutes: task.assignment.expectedMinutesSnapshot,
        startedAt: started,
        completedAt: completedAt,
      );
      return sum + suggested;
    });

    return (total / completed.length).round();
  }

  bool startTask(StaffTaskView task) {
    if (task.isStarted || task.isCompleted) return false;
    final now = DateTime.now();
    _startTaskUseCase.execute(task.assignment.id, now);
    taskRevision.value++;
    responsibilities.refresh();
    return true;
  }

  bool completeTask(
    StaffTaskView task, {
    required DateTime completedAt,
    String? explanation,
  }) {
    if (task.isCompleted || _repository.getCompletion(task.assignment.id) != null) {
      return false;
    }
    _completeTaskUseCase.execute(
      assignment: task.assignment,
      completedAt: completedAt,
      explanation: explanation,
    );
    taskRevision.value++;
    responsibilities.refresh();
    return true;
  }

  void evaluateTask(
    String assignmentId, {
    required int suggestedScore,
    required int finalScore,
    String? comment,
    String? supervisorId,
  }) {
    _evaluateTaskUseCase.execute(
      assignmentId: assignmentId,
      suggestedScore: suggestedScore,
      finalScore: finalScore,
      comment: comment,
      supervisorId: supervisorId,
    );
    taskRevision.value++;
    responsibilities.refresh();
  }

  void addResponsibility({
    required String title,
    required String description,
    required int expectedMinutes,
    required bool active,
    required int displayOrder,
  }) {
    final id = 'r${DateTime.now().millisecondsSinceEpoch}';
    _repository.addResponsibility(ResponsibilityDefinition(
      id: id,
      title: title,
      description: description,
      expectedMinutes: expectedMinutes,
      active: active,
      displayOrder: displayOrder,
    ));
    refreshResponsibilities();
  }

  void updateResponsibility(ResponsibilityDefinition responsibility) {
    _repository.updateResponsibility(responsibility);
    refreshResponsibilities();
  }

  void deleteResponsibility(String responsibilityId) {
    _repository.deleteResponsibility(responsibilityId);
    refreshResponsibilities();
  }
}
