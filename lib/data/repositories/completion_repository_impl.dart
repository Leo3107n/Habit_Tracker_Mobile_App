import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import '../../core/errors/failure.dart';
import '../../core/utils/streak_calculator.dart';
import '../../domain/entities/completion_entity.dart';
import '../../domain/entities/streak_info.dart';
import '../../domain/repositories/completion_repository.dart';
import '../datasources/local/completion_local_datasource.dart';
import '../models/completion_model.dart';

class CompletionRepositoryImpl implements CompletionRepository {
  final CompletionLocalDataSource localDataSource;
  final Uuid _uuid = const Uuid();

  CompletionRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsForHabit(
      String habitId) async {
    try {
      final models = await localDataSource.getCompletionsForHabit(habitId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch completions: $e'));
    }
  }

  @override
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsForDate(
      DateTime date) async {
    try {
      final models = await localDataSource.getCompletionsForDate(date);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch completions for date: $e'));
    }
  }

  @override
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsInRange(
      String habitId, DateTime start, DateTime end) async {
    try {
      final models =
          await localDataSource.getCompletionsInRange(habitId, start, end);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch completions in range: $e'));
    }
  }

  @override
  Future<Either<Failure, CompletionEntity?>> toggleCompletion(
      String habitId, DateTime date) async {
    try {
      final existing = await localDataSource.getCompletionsForDate(date);
      final match = existing.where((c) => c.habitId == habitId).toList();

      if (match.isNotEmpty) {
        // Already completed — remove it
        await localDataSource.deleteCompletion(match.first.id);
        return const Right(null);
      } else {
        // Not completed — create it (timestamp = today at current time)
        final now = DateTime.now();
        final completedAt = DateTime(
            date.year, date.month, date.day, now.hour, now.minute);
        final model = CompletionModel(
          id: _uuid.v4(),
          habitId: habitId,
          completedAtMs: completedAt.millisecondsSinceEpoch,
        );
        await localDataSource.saveCompletion(model);
        return Right(model.toEntity());
      }
    } catch (e) {
      return Left(DatabaseFailure('Failed to toggle completion: $e'));
    }
  }

  @override
  Future<Either<Failure, StreakInfo>> getStreakInfo(String habitId) async {
    try {
      final models = await localDataSource.getCompletionsForHabit(habitId);

      // Convert ms timestamps to date-only DateTime objects for streak calc
      final dates = models.map((m) {
        final dt = DateTime.fromMillisecondsSinceEpoch(m.completedAtMs);
        return DateTime(dt.year, dt.month, dt.day);
      }).toSet();

      // Find the most recent completion timestamp
      DateTime? lastCompletedAt;
      if (models.isNotEmpty) {
        final sorted = models.toList()
          ..sort((a, b) => b.completedAtMs.compareTo(a.completedAtMs));
        lastCompletedAt =
            DateTime.fromMillisecondsSinceEpoch(sorted.first.completedAtMs);
      }

      return Right(StreakInfo(
        habitId: habitId,
        currentStreak: StreakCalculator.currentStreak(dates),
        bestStreak: StreakCalculator.bestStreak(dates),
        completionRate30d: StreakCalculator.completionRate(dates),
        isCompletedToday: StreakCalculator.isCompletedToday(dates),
        lastCompletedAt: lastCompletedAt,
      ));
    } catch (e) {
      return Left(DatabaseFailure('Failed to compute streak: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAllForHabit(String habitId) async {
    try {
      await localDataSource.deleteAllForHabit(habitId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete completions: $e'));
    }
  }
}
