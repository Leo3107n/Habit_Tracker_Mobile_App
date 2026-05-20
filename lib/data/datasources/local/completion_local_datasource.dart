import 'package:sqflite/sqflite.dart';
import '../../models/completion_model.dart';
import 'app_database.dart';

abstract class CompletionLocalDataSource {
  Future<List<CompletionModel>> getCompletionsForHabit(String habitId);
  Future<List<CompletionModel>> getCompletionsForDate(DateTime date);
  Future<List<CompletionModel>> getCompletionsInRange(
      String habitId, DateTime start, DateTime end);
  Future<void> saveCompletion(CompletionModel completion);
  Future<void> deleteCompletion(String id);
  Future<void> deleteAllForHabit(String habitId);
}

class CompletionLocalDataSourceImpl implements CompletionLocalDataSource {
  final AppDatabase appDatabase;

  CompletionLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<CompletionModel>> getCompletionsForHabit(
      String habitId) async {
    final rows = await appDatabase.db.query(
      AppDatabase.tableCompletions,
      where: '${AppDatabase.colHabitId} = ?',
      whereArgs: [habitId],
      orderBy: '${AppDatabase.colCompletedAtMs} ASC',
    );
    return rows.map(CompletionModel.fromMap).toList();
  }

  @override
  Future<List<CompletionModel>> getCompletionsForDate(DateTime date) async {
    // Build midnight-to-midnight range in milliseconds
    final startMs = DateTime(date.year, date.month, date.day)
        .millisecondsSinceEpoch;
    final endMs = DateTime(date.year, date.month, date.day, 23, 59, 59, 999)
        .millisecondsSinceEpoch;

    final rows = await appDatabase.db.query(
      AppDatabase.tableCompletions,
      where:
          '${AppDatabase.colCompletedAtMs} >= ? AND ${AppDatabase.colCompletedAtMs} <= ?',
      whereArgs: [startMs, endMs],
    );
    return rows.map(CompletionModel.fromMap).toList();
  }

  @override
  Future<List<CompletionModel>> getCompletionsInRange(
      String habitId, DateTime start, DateTime end) async {
    final startMs =
        DateTime(start.year, start.month, start.day).millisecondsSinceEpoch;
    final endMs = DateTime(end.year, end.month, end.day, 23, 59, 59, 999)
        .millisecondsSinceEpoch;

    final rows = await appDatabase.db.query(
      AppDatabase.tableCompletions,
      where:
          '${AppDatabase.colHabitId} = ? AND ${AppDatabase.colCompletedAtMs} >= ? AND ${AppDatabase.colCompletedAtMs} <= ?',
      whereArgs: [habitId, startMs, endMs],
      orderBy: '${AppDatabase.colCompletedAtMs} ASC',
    );
    return rows.map(CompletionModel.fromMap).toList();
  }

  @override
  Future<void> saveCompletion(CompletionModel completion) async {
    await appDatabase.db.insert(
      AppDatabase.tableCompletions,
      completion.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteCompletion(String id) async {
    await appDatabase.db.delete(
      AppDatabase.tableCompletions,
      where: '${AppDatabase.colId} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteAllForHabit(String habitId) async {
    await appDatabase.db.delete(
      AppDatabase.tableCompletions,
      where: '${AppDatabase.colHabitId} = ?',
      whereArgs: [habitId],
    );
  }
}
