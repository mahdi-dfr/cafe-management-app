import 'package:cafe_app/feature/staff/domain/performance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = PerformanceCalculator();
  final assignedAt = DateTime(2026, 12, 23, 8);

  group('PerformanceCalculator', () {
    test('awards full score when completed within expected duration', () {
      final score = calculator.calculate(
        expectedMinutes: 5,
        assignedAt: assignedAt,
        completedAt: assignedAt.add(const Duration(minutes: 5)),
      );

      expect(score, 10);
    });

    test('reduces score proportionally for an overrun', () {
      final score = calculator.calculate(
        expectedMinutes: 5,
        assignedAt: assignedAt,
        completedAt: assignedAt.add(const Duration(minutes: 10)),
      );

      expect(score, 5);
    });

    test('handles invalid and zero-duration inputs safely', () {
      expect(
        calculator.calculate(
          expectedMinutes: 5,
          assignedAt: assignedAt,
          completedAt: assignedAt.subtract(const Duration(seconds: 1)),
        ),
        1,
      );
      expect(
        calculator.calculate(
          expectedMinutes: 0,
          assignedAt: assignedAt,
          completedAt: assignedAt,
        ),
        10,
      );
      expect(
        calculator.calculate(
          expectedMinutes: 0,
          assignedAt: assignedAt,
          completedAt: assignedAt.add(const Duration(seconds: 1)),
        ),
        1,
      );
    });

    test('uses the configurable overrun formula and clamps its result', () {
      const customCalculator = PerformanceCalculator(
        overrunFormula: _customFormula,
      );

      final score = customCalculator.calculate(
        expectedMinutes: 5,
        assignedAt: assignedAt,
        completedAt: assignedAt.add(const Duration(minutes: 10)),
      );

      expect(score, 7);
    });

    test('determines delay using exact elapsed duration', () {
      expect(
        calculator.isLate(
          expectedMinutes: 5,
          assignedAt: assignedAt,
          completedAt: assignedAt.add(const Duration(minutes: 5)),
        ),
        isFalse,
      );
      expect(
        calculator.isLate(
          expectedMinutes: 5,
          assignedAt: assignedAt,
          completedAt: assignedAt.add(const Duration(minutes: 5, seconds: 1)),
        ),
        isTrue,
      );
    });
  });
}

int _customFormula(int expectedMilliseconds, int actualMilliseconds) =>
  (10 * expectedMilliseconds / actualMilliseconds).floor() + 2;
