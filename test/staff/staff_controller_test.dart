import 'package:cafe_app/feature/staff/data/mock_staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:cafe_app/feature/staff/domain/use_cases.dart';
import 'package:cafe_app/feature/staff/presentation/staff_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockStaffRepository repository;
  late PerformanceCalculator calculator;
  late StartTaskUseCase startTaskUseCase;
  late CompleteTaskUseCase completeTaskUseCase;
  late EvaluateTaskUseCase evaluateTaskUseCase;
  late StaffController controller;

  setUp(() {
    repository = MockStaffRepository();
    calculator = const PerformanceCalculator();
    startTaskUseCase = StartTaskUseCase(repository);
    completeTaskUseCase = CompleteTaskUseCase(repository, calculator);
    evaluateTaskUseCase = EvaluateTaskUseCase(repository);

    controller = StaffController(
      repository,
      calculator,
      completeTaskUseCase,
      startTaskUseCase,
      evaluateTaskUseCase,
    );
    controller.onInit();
  });

  group('StaffController Tests', () {
    test('fetches assigned tasks for barista', () {
      final tasks = controller.tasksFor('2');
      expect(tasks.isNotEmpty, isTrue);
    });

    test('counts completed tasks correctly', () {
      final tasks = controller.tasksFor('2');
      final completed = controller.completedCount(tasks);
      expect(completed, greaterThanOrEqualTo(1));
    });

    test('calculates overall score for completed tasks', () {
      final tasks = controller.tasksFor('2');
      final score = controller.overallScore(tasks);
      expect(score, greaterThan(0));
      expect(score, lessThanOrEqualTo(10));
    });

    test('starts and completes task idempotently', () {
      final tasks = controller.tasksFor('2');
      final pendingTask = tasks.firstWhere((t) => !t.isStarted && !t.isCompleted);

      final startedResult = controller.startTask(pendingTask);
      expect(startedResult, isTrue);

      final completedAt = DateTime.now();
      final completeResult = controller.completeTask(
        pendingTask,
        completedAt: completedAt,
        explanation: 'تست تکمیل',
      );

      expect(completeResult, isTrue);

      final updatedTasks = controller.tasksFor('2');
      final completedTask = updatedTasks.firstWhere((t) => t.assignment.id == pendingTask.assignment.id);
      expect(completedTask.isCompleted, isTrue);

      // Duplicate attempt should return false
      final duplicateResult = controller.completeTask(
        completedTask,
        completedAt: completedAt,
      );
      expect(duplicateResult, isFalse);
    });
  });
}
