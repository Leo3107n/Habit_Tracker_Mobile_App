import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/completion_entity.dart';
import '../../repositories/completion_repository.dart';

class GetCompletionsRangeUseCase {
  final CompletionRepository repository;

  GetCompletionsRangeUseCase(this.repository);

  Future<Either<Failure, List<CompletionEntity>>> call(
    String habitId,
    DateTime start,
    DateTime end,
  ) async {
    return repository.getCompletionsInRange(habitId, start, end);
  }
}
