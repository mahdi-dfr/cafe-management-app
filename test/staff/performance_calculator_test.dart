import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = PerformanceCalculator();
  final startedAt = DateTime(2026, 12, 23, 8);

  group('PerformanceCalculator', () {
    test('awards full score when completed within expected duration', () {
      final score = calculator.calculateSuggestedScore(
        expectedMinutes: 5,
        startedAt: startedAt,
        completedAt: startedAt.add(const Duration(minutes: 5)),
      );

      expect(score, 10);
    });

    test('reduces score proportionally for an overrun', () {
      final score = calculator.calculateSuggestedScore(
        expectedMinutes: 5,
        startedAt: startedAt,
        completedAt: startedAt.add(const Duration(minutes: 10)),
      );

      expect(score, 5);
    });

    test('handles negative elapsed duration safely', () {
      expect(
        calculator.calculateSuggestedScore(
          expectedMinutes: 5,
          startedAt: startedAt,
          completedAt: startedAt.subtract(const Duration(seconds: 1)),
        ),
        10,
      );
    });

    test('determines overdue status using exact elapsed duration', () {
      expect(
        calculator.isOverdue(
          expectedMinutes: 5,
          startedAt: startedAt,
          completedAt: startedAt.add(const Duration(minutes: 5)),
        ),
        isFalse,
      );
      expect(
        calculator.isOverdue(
          expectedMinutes: 5,
          startedAt: startedAt,
          completedAt: startedAt.add(const Duration(minutes: 5, seconds: 1)),
        ),
        isTrue,
      );
    });
  });
}
