import 'entities.dart';
import 'performance_calculator.dart';
import 'staff_repository.dart';

class CompleteTaskUseCase {
  CompleteTaskUseCase(this.repository, this.calculator);
  final StaffRepository repository;
  final PerformanceCalculator calculator;

  TaskCompletion execute({
    required TaskAssignment assignment,
    required ResponsibilityDefinition responsibility,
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
    final score = calculator.calculate(
      expectedMinutes: responsibility.expectedMinutes,
      assignedAt: assignment.assignedAt,
      completedAt: completedAt,
    );
    repository.saveEvaluation(TaskEvaluation(
      assignmentId: assignment.id,
      originalScore: score,
      reviewStatus: ReviewStatus.pending,
    ));
    return completion;
  }
}

class ReviewExplanationUseCase {
  ReviewExplanationUseCase(this.repository);
  final StaffRepository repository;

  void execute(String assignmentId, ReviewStatus status) {
    repository.reviewExplanation(assignmentId, status);
  }
}
