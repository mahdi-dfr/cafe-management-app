typedef PerformanceScoreFormula = int Function(int expectedMilliseconds, int actualMilliseconds);

int proportionalPerformanceScore(int expectedMilliseconds, int actualMilliseconds) =>
    (10 * expectedMilliseconds / actualMilliseconds).floor();

class PerformanceCalculator {
  const PerformanceCalculator({this.overrunFormula = proportionalPerformanceScore});

  final PerformanceScoreFormula overrunFormula;

  bool isLate({
    required int expectedMinutes,
    required DateTime assignedAt,
    required DateTime completedAt,
  }) {
    if (!completedAt.isAfter(assignedAt)) return false;
    final allowedDuration = Duration(minutes: expectedMinutes < 0 ? 0 : expectedMinutes);
    return completedAt.difference(assignedAt) > allowedDuration;
  }

  int calculate({
    required int expectedMinutes,
    required DateTime assignedAt,
    required DateTime completedAt,
  }) {
    final actualDuration = completedAt.difference(assignedAt);
    if (actualDuration.isNegative) return 1;
    if (expectedMinutes < 0) return 1;
    if (expectedMinutes == 0) return actualDuration == Duration.zero ? 10 : 1;

    final expectedDuration = Duration(minutes: expectedMinutes);
    if (actualDuration <= expectedDuration) return 10;

    final proportionalScore = overrunFormula(
      expectedDuration.inMilliseconds,
      actualDuration.inMilliseconds,
    );
    return proportionalScore.clamp(1, 10).toInt();
  }
}
