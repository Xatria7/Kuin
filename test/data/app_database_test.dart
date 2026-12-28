import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:kuin/core/db/app_database.dart';
import 'package:kuin/data/models/game_session.dart';
import 'package:kuin/data/models/question.dart';
import 'package:kuin/data/repositories/profile_repository.dart';
import 'package:kuin/data/repositories/session_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase appDb;
  late Database ffiDb;

  setUp(() async {
    ffiDb = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) async {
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
      },
    );
    appDb = AppDatabase();
    await appDb.init(overrideDb: ffiDb);
  });

  tearDown(() async {
    await ffiDb.close();
  });

  test('ProfileRepository creates and fetches profiles', () async {
    final repo = ProfileRepository(appDb);
    final p1 = await repo.createProfile('Rizky', 1);
    expect(p1.id, greaterThan(0));
    expect(p1.name, 'Rizky');

    final profiles = await repo.getAllProfiles();
    expect(profiles.length, equals(1));
    expect(profiles.first.name, equals('Rizky'));
  });

  test('SessionRepository fetches top leaderboard and excludes duel sessions',
      () async {
    final profileRepo = ProfileRepository(appDb);
    final sessionRepo = SessionRepository(appDb);

    final p = await profileRepo.createProfile('Nisa', 2);
    final leaderboard = await sessionRepo.getTopLeaderboard();
    expect(leaderboard, isEmpty);

    final now = DateTime.now();
    await sessionRepo.saveSessionResult(
      GameSessionResult(
        id: 'duel_1',
        profileId: p.id,
        seed: 1,
        mode: GameMode.duel,
        startedAt: now,
        finishedAt: now,
        questions: const [],
        answers: const [],
      ),
    );
    await sessionRepo.saveSessionResult(
      GameSessionResult(
        id: 'solo_1',
        profileId: p.id,
        seed: 2,
        mode: GameMode.solo,
        startedAt: now,
        finishedAt: now,
        questions: const [],
        answers: const [],
      ),
    );

    final top = await sessionRepo.getTopLeaderboard();
    expect(top.length, 1);
    expect(top.first.sessionId, 'solo_1');

    final history = await sessionRepo.getProfileHistory(p.id);
    expect(history.length, 2);
  });
}
