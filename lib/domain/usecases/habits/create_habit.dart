import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/habit_entity.dart';
import '../../repositories/habit_repository.dart';

class CreateHabitUseCase {
  final HabitRepository repository;

  CreateHabitUseCase(this.repository);

  Future<Either<Failure, HabitEntity>> call(HabitEntity habit) async {
    if (habit.title.isEmpty) {
      return Left(ValidationFailure('Habit title cannot be empty'));
    }
    return await repository.createHabit(habit);
  }
}