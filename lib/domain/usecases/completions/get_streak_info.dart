import 'package:fpdart/fpdart.dart';
import '../../../core/errors/failure.dart';
import '../../entities/streak_info.dart';
import '../../repositories/completion_repository.dart';

class GetStreakInfoUseCase {
  final CompletionRepository repository;

  GetStreakInfoUseCase(this.repository);

  Future<Either<Failure, StreakInfo>> call(String habitId) async {
    return repository.getStreakInfo(habitId);
  }
}
