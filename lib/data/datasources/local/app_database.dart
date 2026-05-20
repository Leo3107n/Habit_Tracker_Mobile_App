import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// SQLite database singleton.
///
/// Schema version history:
///   v1 — initial: habits + completions tables
class AppDatabase {
  static const String _dbName = 'habit_tracker.db';
  static const int _dbVersion = 1;

  // ── Table names ────────────────────────────────────────────────────────────
  static const String tableHabits = 'habits';
  static const String tableCompletions = 'completions';

  // ── Habits columns ─────────────────────────────────────────────────────────
  static const String colId = 'id';
  static const String colTitle = 'title';
  static const String colDescription = 'description';
  static const String colCategoryId = 'category_id';
  static const String colColorHex = 'color_hex';
  static const String colIconName = 'icon_name';
  static const String colFrequencyIndex = 'frequency_index';
  static const String colCreatedAtMs = 'created_at_ms';
  static const String colIsArchived = 'is_archived';

  // ── Completions columns ────────────────────────────────────────────────────
  static const String colHabitId = 'habit_id';
  static const String colCompletedAtMs = 'completed_at_ms';
  static const String colNote = 'note';

  Database? _db;

  /// Opens (or creates) the database. Safe to call multiple times.
  Future<void> init() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    _db = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        // Enable foreign-key enforcement
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Database get db {
    assert(_db != null, 'AppDatabase.init() must be called before use');
    return _db!;
  }

  // ── Schema ─────────────────────────────────────────────────────────────────

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableHabits (
        $colId            TEXT PRIMARY KEY,
        $colTitle         TEXT NOT NULL,
        $colDescription   TEXT NOT NULL DEFAULT '',
        $colCategoryId    TEXT NOT NULL,
        $colColorHex      TEXT NOT NULL,
        $colIconName      TEXT NOT NULL,
        $colFrequencyIndex INTEGER NOT NULL DEFAULT 0,
        $colCreatedAtMs   INTEGER NOT NULL,
        $colIsArchived    INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCompletions (
        $colId            TEXT PRIMARY KEY,
        $colHabitId       TEXT NOT NULL,
        $colCompletedAtMs INTEGER NOT NULL,
        $colNote          TEXT,
        FOREIGN KEY ($colHabitId) REFERENCES $tableHabits($colId)
          ON DELETE CASCADE
      )
    ''');

    // Index for fast date-range queries on completions
    await db.execute('''
      CREATE INDEX idx_completions_habit_id
        ON $tableCompletions ($colHabitId)
    ''');

    await db.execute('''
      CREATE INDEX idx_completions_date
        ON $tableCompletions ($colCompletedAtMs)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here, e.g.:
    // if (oldVersion < 2) { await db.execute('ALTER TABLE ...'); }
  }

  /// Closes the database. Useful in tests.
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
