import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/habit_entity.dart';
import '../../repositories/habit_repository.dart';

class UpdateHabitUseCase {
  final HabitRepository repository;

  UpdateHabitUseCase(this.repository);

  Future<Either<Failure, HabitEntity>> call(HabitEntity habit) async {
    if (habit.title.trim().isEmpty) {
      return Left(ValidationFailure('Habit title cannot be empty'));
    }
    return repository.updateHabit(habit);
  }
}
