import 'entities.dart';

abstract class StaffRepository {
  List<ResponsibilityDefinition> getResponsibilities();
  List<TaskAssignment> getAssignments({required String baristaId, String? workDate});
  TaskCompletion? getCompletion(String assignmentId);
  TaskEvaluation? getEvaluation(String assignmentId);

  void addResponsibility(ResponsibilityDefinition responsibility);
  void updateResponsibility(ResponsibilityDefinition responsibility);
  void deleteResponsibility(String responsibilityId);

  TaskAssignment? startTask(String assignmentId, DateTime startedAt);
  TaskCompletion completeTask({
    required String assignmentId,
    required DateTime completedAt,
    String? explanation,
  });

  void saveEvaluation(TaskEvaluation evaluation);
  void setExplanation(String assignmentId, String explanation);
  void reviewExplanation(String assignmentId, ReviewStatus status);
}
