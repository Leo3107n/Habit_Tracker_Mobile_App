import '../extensions/date_extensions.dart';

/// Pure utility for computing streak information from a set of completion dates.
class StreakCalculator {
  StreakCalculator._();

  /// Calculates the current streak (consecutive days ending today or yesterday).
  ///
  /// [completedDates] — set of date-only [DateTime] objects when the habit was done.
  static int currentStreak(Set<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;

    final today = DateTime.now().dateOnly;
    int streak = 0;
    DateTime cursor = today;

    // Allow streak to start from yesterday if today isn't completed yet
    if (!completedDates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    while (completedDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Calculates the all-time best streak.
  static int bestStreak(Set<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;

    final sorted = completedDates.toList()..sort();
    int best = 1;
    int current = 1;

    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }

    return best;
  }

  /// Returns the completion rate (0.0–1.0) over the last [days] days.
  static double completionRate(Set<DateTime> completedDates, {int days = 30}) {
    if (days <= 0) return 0.0;
    final today = DateTime.now().dateOnly;
    int completed = 0;
    for (int i = 0; i < days; i++) {
      final date = today.subtract(Duration(days: i));
      if (completedDates.contains(date)) completed++;
    }
    return completed / days;
  }

  /// Returns `true` if the habit was completed today.
  static bool isCompletedToday(Set<DateTime> completedDates) {
    return completedDates.contains(DateTime.now().dateOnly);
  }
}
