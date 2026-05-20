import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../repositories/habit_repository.dart';

class DeleteHabitUseCase {
  final HabitRepository repository;

  DeleteHabitUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return repository.deleteHabit(id);
  }
}
