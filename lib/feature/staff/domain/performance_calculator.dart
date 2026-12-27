class PerformanceCalculator {
  const PerformanceCalculator();

  bool isOverdue({
    required int expectedMinutes,
    required DateTime startedAt,
    required DateTime completedAt,
  }) {
    if (!completedAt.isAfter(startedAt)) return false;
    final allowedDuration = Duration(minutes: expectedMinutes < 0 ? 0 : expectedMinutes);
    return completedAt.difference(startedAt) > allowedDuration;
  }

  /// Calculates a suggested score (1 to 10) based on expected vs actual completion duration.
  /// Tasks completed within or before expected duration receive 10.
  /// Longer durations reduce the score proportionally down to a minimum of 1.
  int calculateSuggestedScore({
    required int expectedMinutes,
    required DateTime startedAt,
    required DateTime completedAt,
  }) {
    final actualDuration = completedAt.difference(startedAt);
    if (actualDuration.isNegative) return 10;
    if (expectedMinutes <= 0) return 10;

    final actualMinutes = actualDuration.inMinutes;
    if (actualMinutes <= expectedMinutes) return 10;

    final ratio = expectedMinutes / (actualMinutes == 0 ? 1 : actualMinutes);
    final score = (10 * ratio).round();
    return score.clamp(1, 10);
  }
}
