import 'package:fpdart/fpdart.dart';
import '../../core/errors/failure.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/local/habit_local_datasource.dart';
import '../models/habit_model.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitLocalDataSource localDataSource;
  // Note: Add RemoteDataSource here later for Firebase Cloud Sync

  HabitRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<HabitEntity>>> getHabits() async {
    try {
      final models = await localDataSource.getCachedHabits();
      final entities = models.map((model) => model.toEntity()).toList();
      return Right(entities);
    } catch (e) {
      return Left(DatabaseFailure('Failed to fetch habits: $e'));
    }
  }

  @override
  Future<Either<Failure, HabitEntity>> createHabit(HabitEntity habit) async {
    try {
      final model = HabitModel.fromEntity(habit);
      await localDataSource.cacheHabit(model);
      return Right(habit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to create habit: $e'));
    }
  }

  @override
  Future<Either<Failure, HabitEntity>> updateHabit(HabitEntity habit) async {
    try {
      final model = HabitModel.fromEntity(habit);
      await localDataSource.cacheHabit(model); // SQLite INSERT OR REPLACE (upsert)
      return Right(habit);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update habit: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHabit(String id) async {
    try {
      await localDataSource.deleteHabit(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete habit: $e'));
    }
  }
}