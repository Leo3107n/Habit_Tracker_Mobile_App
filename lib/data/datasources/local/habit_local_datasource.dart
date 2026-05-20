import 'package:sqflite/sqflite.dart';
import '../../models/habit_model.dart';
import 'app_database.dart';

abstract class HabitLocalDataSource {
  Future<List<HabitModel>> getCachedHabits();
  Future<void> cacheHabit(HabitModel habit);
  Future<void> deleteHabit(String id);
}

class HabitLocalDataSourceImpl implements HabitLocalDataSource {
  final AppDatabase appDatabase;

  HabitLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<HabitModel>> getCachedHabits() async {
    final rows = await appDatabase.db.query(
      AppDatabase.tableHabits,
      orderBy: '${AppDatabase.colCreatedAtMs} ASC',
    );
    return rows.map(HabitModel.fromMap).toList();
  }

  @override
  Future<void> cacheHabit(HabitModel habit) async {
    // INSERT OR REPLACE acts as upsert
    await appDatabase.db.insert(
      AppDatabase.tableHabits,
      habit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteHabit(String id) async {
    await appDatabase.db.delete(
      AppDatabase.tableHabits,
      where: '${AppDatabase.colId} = ?',
      whereArgs: [id],
    );
  }
}
