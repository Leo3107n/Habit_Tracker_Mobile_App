import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../../core/enums/habit_frequency.dart';
import '../../entities/habit_entity.dart';
import '../../repositories/habit_repository.dart';

/// Returns all non-archived habits that are scheduled for [date].
class GetHabitsForDateUseCase {
  final HabitRepository repository;

  GetHabitsForDateUseCase(this.repository);

  Future<Either<Failure, List<HabitEntity>>> call(DateTime date) async {
    final result = await repository.getHabits();
    return result.map((habits) => habits
        .where((h) => !h.isArchived && _isScheduledFor(h, date))
        .toList());
  }

  bool _isScheduledFor(HabitEntity habit, DateTime date) {
    switch (habit.frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekly:
        // Scheduled on the same weekday as the habit was created.
        return date.weekday == habit.createdAt.weekday;
      case HabitFrequency.monthly:
        // Scheduled on the same day-of-month as creation.
        return date.day == habit.createdAt.day;
      case HabitFrequency.custom:
        // Custom scheduling not yet implemented — show every day.
        return true;
    }
  }
}
