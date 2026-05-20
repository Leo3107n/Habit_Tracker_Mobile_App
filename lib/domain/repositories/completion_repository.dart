import 'package:fpdart/fpdart.dart';
import '../../core/errors/failure.dart';
import '../entities/completion_entity.dart';
import '../entities/streak_info.dart';

abstract class CompletionRepository {
  /// Returns all completions for [habitId].
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsForHabit(
      String habitId);

  /// Returns all completions on a specific [date] (any habit).
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsForDate(
      DateTime date);

  /// Returns completions for [habitId] within [start]–[end] inclusive.
  Future<Either<Failure, List<CompletionEntity>>> getCompletionsInRange(
      String habitId, DateTime start, DateTime end);

  /// Toggles the completion for [habitId] on [date].
  /// Creates a new completion if none exists; deletes it if one does.
  /// Returns the resulting [CompletionEntity] or null if it was removed.
  Future<Either<Failure, CompletionEntity?>> toggleCompletion(
      String habitId, DateTime date);

  /// Computes and returns [StreakInfo] for [habitId].
  Future<Either<Failure, StreakInfo>> getStreakInfo(String habitId);

  /// Deletes all completions for [habitId] (used when a habit is deleted).
  Future<Either<Failure, void>> deleteAllForHabit(String habitId);
}
