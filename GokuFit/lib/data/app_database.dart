import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

class AppDatabase {
  AppDatabase._();

  static final Future<Database> instance = _open();

  static Future<Database> _open() async {
    final databasePath = path.join(await getDatabasesPath(), 'gokufit.db');
    return openDatabase(
      databasePath,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
      },
      onCreate: (db, version) async {
        await _createVersionOne(db);
        await _upgrade(db, 1, version);
      },
      onUpgrade: _upgrade,
    );
  }

  static Future<void> _createVersionOne(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        muscle TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
      )
    ''');
    await db.execute('''
      CREATE TABLE workouts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
      )
    ''');
    await db.execute('''
      CREATE TABLE workout_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workout_id INTEGER NOT NULL REFERENCES workouts(id) ON DELETE CASCADE,
        exercise_id INTEGER NOT NULL REFERENCES exercises(id),
        position INTEGER NOT NULL,
        sets INTEGER NOT NULL CHECK(sets >= 1),
        reps INTEGER NOT NULL CHECK(reps >= 1),
        rest_seconds INTEGER NOT NULL CHECK(rest_seconds >= 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workout_id INTEGER REFERENCES workouts(id) ON DELETE SET NULL,
        workout_name TEXT NOT NULL,
        status TEXT NOT NULL CHECK(status IN ('in_progress','completed')),
        started_at TEXT NOT NULL,
        completed_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE session_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
        exercise_id INTEGER REFERENCES exercises(id) ON DELETE SET NULL,
        exercise_name TEXT NOT NULL,
        muscle TEXT NOT NULL,
        position INTEGER NOT NULL,
        rest_seconds INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE session_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_exercise_id INTEGER NOT NULL REFERENCES session_exercises(id) ON DELETE CASCADE,
        set_number INTEGER NOT NULL,
        target_reps INTEGER NOT NULL,
        weight REAL,
        completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT
      )
    ''');
    await db.execute('PRAGMA user_version = 1');
  }

  static Future<void> _upgrade(
    DatabaseExecutor db,
    int oldVersion,
    int newVersion,
  ) async {
    var version = oldVersion;
    if (version < 2 && newVersion >= 2) {
      await db.execute('ALTER TABLE sessions ADD COLUMN rest_started_at TEXT');
      await db.execute(
        'ALTER TABLE sessions ADD COLUMN rest_duration_seconds INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('PRAGMA user_version = 2');
      version = 2;
    }
    if (version < 3 && newVersion >= 3) {
      await db.execute(
        "CREATE UNIQUE INDEX one_active_session ON sessions(status) WHERE status='in_progress'",
      );
      await db.execute('PRAGMA user_version = 3');
      version = 3;
    }
    if (version < 4 && newVersion >= 4) {
      await db.rawInsert(
        "INSERT OR IGNORE INTO exercises(name, muscle) VALUES "
        "('Lying Leg Curl', 'Hamstrings'), "
        "('Leg Extensions', 'Quads'), "
        "('Cable Row', 'Back'), "
        "('Machine Row', 'Back'), "
        "('Lat Pulldown', 'Back'), "
        "('Machine Press', 'Chest'), "
        "('Incline Dumbbell Bench Press', 'Chest'), "
        "('Seated Dumbbell Press', 'Shoulders'), "
        "('Lateral Dumbbell Raise', 'Shoulders'), "
        "('Standing Machine Calf Raise', 'Calves')",
      );
      await db.execute('PRAGMA user_version = 4');
    }
  }
}
