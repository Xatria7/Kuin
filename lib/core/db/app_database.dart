import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  static const String _dbName = 'kuin.db';
  static const int _dbVersion = 1;

  Database? _db;

  Database? get dbOrNull => _db;

  Database get db {
    if (_db == null) {
      throw StateError('Database has not been initialized. Call init() first.');
    }
    return _db!;
  }

  bool get isReady => _db != null;

  Future<void> init({Database? overrideDb}) async {
    if (overrideDb != null) {
      _db = overrideDb;
      return;
    }

    if (_db != null) return;

    if (kIsWeb) {
      // In Web browser, native C-SQLite is disabled to prevent web worker errors.
      return;
    }

    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _dbName);

      _db = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _onCreate,
      );
    } catch (_) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _db = await databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: _dbVersion,
          onCreate: _onCreate,
        ),
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE PROFILES (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        avatar_index INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE SESSIONS (
        id TEXT PRIMARY KEY,
        profile_id INTEGER NOT NULL,
        mode TEXT NOT NULL,
        seed INTEGER NOT NULL,
        duel_id TEXT,
        started_at INTEGER NOT NULL,
        finished_at INTEGER NOT NULL,
        score_percent INTEGER NOT NULL,
        total_time_ms INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ANSWERS (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        level INTEGER NOT NULL,
        question_id TEXT NOT NULL,
        selected_index INTEGER,
        outcome TEXT NOT NULL,
        time_ms INTEGER NOT NULL,
        lifeline_used TEXT,
        points INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ACHIEVEMENTS_UNLOCKED (
        profile_id INTEGER NOT NULL,
        achievement_id TEXT NOT NULL,
        unlocked_at INTEGER NOT NULL,
        PRIMARY KEY (profile_id, achievement_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE SEEN_QUESTIONS (
        profile_id INTEGER NOT NULL,
        question_id TEXT NOT NULL,
        last_seen_at INTEGER NOT NULL,
        PRIMARY KEY (profile_id, question_id)
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_sessions_profile_finished ON SESSIONS(profile_id, finished_at)');
    await db.execute(
        'CREATE INDEX idx_sessions_score_time ON SESSIONS(score_percent DESC, total_time_ms ASC)');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
