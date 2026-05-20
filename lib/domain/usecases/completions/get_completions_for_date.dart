import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/completion_entity.dart';
import '../../repositories/completion_repository.dart';

class GetCompletionsForDateUseCase {
  final CompletionRepository repository;

  GetCompletionsForDateUseCase(this.repository);

  Future<Either<Failure, List<CompletionEntity>>> call(DateTime date) async {
    return repository.getCompletionsForDate(date);
  }
}
