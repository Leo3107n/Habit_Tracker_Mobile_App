import 'package:equatable/equatable.dart';

/// Daily completion count for chart rendering.
class DailyStats extends Equatable {
  final DateTime date;
  final int completed;
  final int total;

  const DailyStats({
    required this.date,
    required this.completed,
    required this.total,
  });

  double get rate => total == 0 ? 0.0 : completed / total;

  @override
  List<Object?> get props => [date, completed, total];
}

/// Aggregated analytics for a time window.
class AnalyticsData extends Equatable {
  final List<DailyStats> dailyStats;
  final int totalCompletions;
  final int totalPossible;
  final double overallRate; // 0.0–1.0
  final int bestStreak;
  final int currentStreak;
  final Map<String, int> completionsByCategory; // categoryId → count

  const AnalyticsData({
    required this.dailyStats,
    required this.totalCompletions,
    required this.totalPossible,
    required this.overallRate,
    required this.bestStreak,
    required this.currentStreak,
    required this.completionsByCategory,
  });

  static AnalyticsData empty() => const AnalyticsData(
        dailyStats: [],
        totalCompletions: 0,
        totalPossible: 0,
        overallRate: 0,
        bestStreak: 0,
        currentStreak: 0,
        completionsByCategory: {},
      );

  @override
  List<Object?> get props => [
        dailyStats,
        totalCompletions,
        totalPossible,
        overallRate,
        bestStreak,
        currentStreak,
        completionsByCategory,
      ];
}
