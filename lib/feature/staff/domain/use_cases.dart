import 'entities.dart';
import 'performance_calculator.dart';
import 'staff_repository.dart';

class StartTaskUseCase {
  StartTaskUseCase(this.repository);
  final StaffRepository repository;

  TaskAssignment? execute(String assignmentId, DateTime startedAt) {
    return repository.startTask(assignmentId, startedAt);
  }
}

class CompleteTaskUseCase {
  CompleteTaskUseCase(this.repository, this.calculator);
  final StaffRepository repository;
  final PerformanceCalculator calculator;

  TaskCompletion execute({
    required TaskAssignment assignment,
    required DateTime completedAt,
    String? explanation,
  }) {
    final existingCompletion = repository.getCompletion(assignment.id);
    if (existingCompletion != null) return existingCompletion;

    final completion = repository.completeTask(
      assignmentId: assignment.id,
      completedAt: completedAt,
      explanation: explanation,
    );

    final startedAt = assignment.startedAt ?? assignment.assignedAt;
    final suggested = calculator.calculateSuggestedScore(
      expectedMinutes: assignment.expectedMinutesSnapshot,
      startedAt: startedAt,
      completedAt: completedAt,
    );

    repository.saveEvaluation(TaskEvaluation(
      assignmentId: assignment.id,
      suggestedScore: suggested,
      finalScore: suggested,
      evaluatedAt: DateTime.now(),
    ));

    return completion;
  }
}

class EvaluateTaskUseCase {
  EvaluateTaskUseCase(this.repository);
  final StaffRepository repository;

  void execute({
    required String assignmentId,
    required int suggestedScore,
    required int finalScore,
    String? comment,
    String? supervisorId,
  }) {
    repository.saveEvaluation(TaskEvaluation(
      assignmentId: assignmentId,
      suggestedScore: suggestedScore,
      finalScore: finalScore,
      supervisorComment: comment,
      evaluatedBy: supervisorId,
      evaluatedAt: DateTime.now(),
    ));
  }
}
