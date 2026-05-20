import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../entities/analytics_data.dart';
import '../../repositories/completion_repository.dart';
import '../../repositories/habit_repository.dart';

/// Returns all-time [AnalyticsData] across every habit.
class GetOverallStatsUseCase {
  final HabitRepository habitRepository;
  final CompletionRepository completionRepository;

  GetOverallStatsUseCase({
    required this.habitRepository,
    required this.completionRepository,
  });

  Future<Either<Failure, AnalyticsData>> call() async {
    try {
      final habitsResult = await habitRepository.getHabits();
      if (habitsResult.isLeft()) {
        return Left(habitsResult.getLeft().toNullable()!);
      }
      final habits = habitsResult.getRight().toNullable()!;

      int totalCompleted = 0;
      final allDates = <DateTime>{};
      final byCategory = <String, int>{};

      for (final habit in habits) {
        final result =
            await completionRepository.getCompletionsForHabit(habit.id);
        final completions = result.getRight().toNullable() ?? [];
        totalCompleted += completions.length;
        for (final c in completions) {
          allDates.add(c.completedAt.dateOnly);
          byCategory[habit.categoryId] =
              (byCategory[habit.categoryId] ?? 0) + 1;
        }
      }

      return Right(AnalyticsData(
        dailyStats: const [],
        totalCompletions: totalCompleted,
        totalPossible: totalCompleted, // all-time: possible == completed
        overallRate: 1.0,
        bestStreak: StreakCalculator.bestStreak(allDates),
        currentStreak: StreakCalculator.currentStreak(allDates),
        completionsByCategory: byCategory,
      ));
    } catch (e) {
      return Left(DatabaseFailure('Failed to compute overall stats: $e'));
    }
  }
}
