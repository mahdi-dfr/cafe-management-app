import 'package:cafe_app/feature/staff/data/mock_staff_repository.dart';
import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:cafe_app/feature/staff/domain/use_cases.dart';
import 'package:cafe_app/feature/staff/presentation/staff_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockStaffRepository repository;
  late PerformanceCalculator calculator;
  late CompleteTaskUseCase completeTaskUseCase;
  late StaffController controller;

  setUp(() {
    repository = MockStaffRepository();
    calculator = const PerformanceCalculator();
    completeTaskUseCase = CompleteTaskUseCase(repository, calculator);
    controller = StaffController(repository, calculator, completeTaskUseCase);
    controller.onInit();
  });

  group('StaffController Tests', () {
    test('fetches assigned tasks for barista', () {
      final tasks = controller.tasksFor('2');
      expect(tasks.isNotEmpty, isTrue);
      expect(tasks.length, 5);
    });

    test('counts completed tasks correctly', () {
      final tasks = controller.tasksFor('2');
      final completed = controller.completedCount(tasks);
      expect(completed, 2);
    });

    test('calculates overall score for completed tasks', () {
      final tasks = controller.tasksFor('2');
      final score = controller.overallScore(tasks);
      expect(score, greaterThan(0));
      expect(score, lessThanOrEqualTo(10));
    });

    test('captures completion time on interaction', () {
      final now = controller.captureCompletionTime();
      expect(now.isBefore(DateTime.now().add(const Duration(seconds: 1))), isTrue);
    });

    test('completes task and updates status idempotently', () {
      final tasks = controller.tasksFor('2');
      final pendingTask = tasks.firstWhere((t) => !t.isCompleted);

      final completedAt = DateTime.now();
      final result = controller.completeTask(
        pendingTask,
        completedAt: completedAt,
        explanation: 'تست تکمیل',
      );

      expect(result, isTrue);

      final updatedTasks = controller.tasksFor('2');
      final completedTask = updatedTasks.firstWhere((t) => t.assignment.id == pendingTask.assignment.id);
      expect(completedTask.isCompleted, isTrue);
      expect(completedTask.completion?.explanation, 'تست تکمیل');

      // Duplicate attempt should return false
      final duplicateResult = controller.completeTask(
        completedTask,
        completedAt: completedAt,
      );
      expect(duplicateResult, isFalse);
    });
  });
}
