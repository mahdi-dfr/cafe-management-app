import 'package:get/get.dart';

import '../domain/entities.dart';
import '../domain/performance_calculator.dart';
import '../domain/staff_repository.dart';
import '../domain/use_cases.dart';

class StaffTaskView {
  const StaffTaskView({
    required this.assignment,
    required this.responsibility,
    this.completion,
    this.evaluation,
  });

  final TaskAssignment assignment;
  final ResponsibilityDefinition responsibility;
  final TaskCompletion? completion;
  final TaskEvaluation? evaluation;

  bool get isCompleted => completion != null;
  bool get isDelayed {
    if (!isCompleted) return false;
    return const PerformanceCalculator().isLate(
      expectedMinutes: responsibility.expectedMinutes,
      assignedAt: assignment.assignedAt,
      completedAt: completion!.completedAt,
    );
  }
}

class StaffController extends GetxController {
  StaffController(this._repository, this._calculator, this._completeTaskUseCase);

  final StaffRepository _repository;
  final PerformanceCalculator _calculator;
  final CompleteTaskUseCase _completeTaskUseCase;

  final RxBool isLoading = false.obs;
  final RxString selectedBaristaId = '2'.obs;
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

  List<StaffTaskView> tasksFor(String baristaId) {
    final result = <StaffTaskView>[];
    for (final assignment in _repository.getAssignments(baristaId: baristaId)) {
      final index = responsibilities.indexWhere((item) => item.id == assignment.responsibilityId);
      if (index < 0) continue;
      result.add(StaffTaskView(
        assignment: assignment,
        responsibility: responsibilities[index],
        completion: _repository.getCompletion(assignment.id),
        evaluation: _repository.getEvaluation(assignment.id),
      ));
    }
    result.sort((a, b) => a.responsibility.displayOrder.compareTo(b.responsibility.displayOrder));
    return result;
  }

  int completedCount(List<StaffTaskView> tasks) => tasks.where((task) => task.isCompleted).length;

  int overallScore(List<StaffTaskView> tasks) {
    final completed = tasks.where((task) => task.isCompleted).toList();
    if (completed.isEmpty) return 0;
    final total = completed.fold<int>(0, (sum, task) {
      if (task.evaluation != null) return sum + task.evaluation!.effectiveScore;
      final score = _calculator.calculate(
        expectedMinutes: task.responsibility.expectedMinutes,
        assignedAt: task.assignment.assignedAt,
        completedAt: task.completion!.completedAt,
      );
      return sum + score;
    });
    return (total / completed.length).round();
  }

  DateTime captureCompletionTime() => DateTime.now();

  bool isDelayedAt(StaffTaskView task, DateTime completedAt) => _calculator.isLate(
        expectedMinutes: task.responsibility.expectedMinutes,
        assignedAt: task.assignment.assignedAt,
        completedAt: completedAt,
      );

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
      responsibility: task.responsibility,
      completedAt: completedAt,
      explanation: explanation,
    );
    taskRevision.value++;
    responsibilities.refresh();
    return true;
  }

  void setExplanation(String assignmentId, String explanation) {
    _repository.setExplanation(assignmentId, explanation);
    responsibilities.refresh();
  }

  void review(String assignmentId, ReviewStatus status) {
    _repository.reviewExplanation(assignmentId, status);
    responsibilities.refresh();
  }

  void addResponsibility({required String title, required String description, required int expectedMinutes, required bool active, required int displayOrder}) {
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
