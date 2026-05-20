import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../entities/analytics_data.dart';
import '../../entities/habit_entity.dart';
import '../../repositories/completion_repository.dart';
import '../../repositories/habit_repository.dart';

/// Returns [AnalyticsData] for the 30 days ending on [endDate] (defaults to today).
class GetMonthlyAnalyticsUseCase {
  final HabitRepository habitRepository;
  final CompletionRepository completionRepository;

  GetMonthlyAnalyticsUseCase({
    required this.habitRepository,
    required this.completionRepository,
  });

  Future<Either<Failure, AnalyticsData>> call({DateTime? endDate}) async {
    try {
      final end = (endDate ?? DateTime.now()).dateOnly;
      final start = end.subtract(const Duration(days: 29));

      final habitsResult = await habitRepository.getHabits();
      if (habitsResult.isLeft()) {
        return Left(habitsResult.getLeft().toNullable()!);
      }
      final habits =
          habitsResult.getRight().toNullable()!.where((h) => !h.isArchived).toList();

      return Right(await _buildAnalytics(habits, start, end));
    } catch (e) {
      return Left(DatabaseFailure('Failed to compute monthly analytics: $e'));
    }
  }

  Future<AnalyticsData> _buildAnalytics(
    List<HabitEntity> habits,
    DateTime start,
    DateTime end,
  ) async {
    final days = <DateTime>[];
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      days.add(d);
    }

    final dailyStats = <DailyStats>[];
    int totalCompleted = 0;
    int totalPossible = 0;
    final allCompletedDates = <DateTime>{};
    final byCategory = <String, int>{};

    for (final day in days) {
      final completionsResult =
          await completionRepository.getCompletionsForDate(day);
      final completions = completionsResult.getRight().toNullable() ?? [];
      final completedCount = completions.length;

      dailyStats.add(DailyStats(
        date: day,
        completed: completedCount,
        total: habits.length,
      ));

      totalCompleted += completedCount;
      totalPossible += habits.length;

      for (final c in completions) {
        allCompletedDates.add(day);
        if (habits.isNotEmpty) {
          final habit = habits.firstWhere(
            (h) => h.id == c.habitId,
            orElse: () => habits.first,
          );
          byCategory[habit.categoryId] =
              (byCategory[habit.categoryId] ?? 0) + 1;
        }
      }
    }

    return AnalyticsData(
      dailyStats: dailyStats,
      totalCompletions: totalCompleted,
      totalPossible: totalPossible,
      overallRate:
          totalPossible == 0 ? 0.0 : totalCompleted / totalPossible,
      bestStreak: StreakCalculator.bestStreak(allCompletedDates),
      currentStreak: StreakCalculator.currentStreak(allCompletedDates),
      completionsByCategory: byCategory,
    );
  }
}
