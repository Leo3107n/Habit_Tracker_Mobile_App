import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/completion_entity.dart';
import '../../repositories/completion_repository.dart';

class ToggleCompletionUseCase {
  final CompletionRepository repository;

  ToggleCompletionUseCase(this.repository);

  /// Toggles the completion for [habitId] on [date].
  /// Returns the new [CompletionEntity] if created, or null if removed.
  Future<Either<Failure, CompletionEntity?>> call(
      String habitId, DateTime date) async {
    return repository.toggleCompletion(habitId, date);
  }
}
