import 'package:equatable/equatable.dart';

/// Aggregated streak data for a single habit.
class StreakInfo extends Equatable {
  final String habitId;
  final int currentStreak;
  final int bestStreak;
  final double completionRate30d; // 0.0 – 1.0
  final bool isCompletedToday;
  final DateTime? lastCompletedAt;

  const StreakInfo({
    required this.habitId,
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate30d,
    required this.isCompletedToday,
    this.lastCompletedAt,
  });

  /// Convenience: percentage string like `"73%"`.
  String get completionRateLabel =>
      '${(completionRate30d * 100).round()}%';

  static StreakInfo empty(String habitId) => StreakInfo(
        habitId: habitId,
        currentStreak: 0,
        bestStreak: 0,
        completionRate30d: 0,
        isCompletedToday: false,
      );

  @override
  List<Object?> get props => [
        habitId,
        currentStreak,
        bestStreak,
        completionRate30d,
        isCompletedToday,
        lastCompletedAt,
      ];
}
