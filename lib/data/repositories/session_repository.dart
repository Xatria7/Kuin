import 'package:sqflite/sqflite.dart';
import '../../core/db/app_database.dart';
import '../models/game_session.dart';

class LeaderboardEntry {
  final String sessionId;
  final int profileId;
  final String name;
  final int avatarIndex;
  final int scorePercent;
  final int totalTimeMs;
  final DateTime finishedAt;

  const LeaderboardEntry({
    required this.sessionId,
    required this.profileId,
    required this.name,
    required this.avatarIndex,
    required this.scorePercent,
    required this.totalTimeMs,
    required this.finishedAt,
  });
}

class SessionRepository {
  final AppDatabase _appDb;
  final List<LeaderboardEntry> _memoryLeaderboard = [];

  SessionRepository(this._appDb);

  /// Saves a finished GameSessionResult and its 15 AnswerRecords in a single transaction.
  Future<void> saveSessionResult(GameSessionResult result) async {
    if (!_appDb.isReady) {
      _memoryLeaderboard.add(LeaderboardEntry(
        sessionId: result.id,
        profileId: result.profileId,
        name: 'Mahasiswa',
        avatarIndex: 0,
        scorePercent: result.scorePercent,
        totalTimeMs: result.totalTimeMs,
        finishedAt: result.finishedAt,
      ));
      return;
    }

    await _appDb.db.transaction((txn) async {
      await txn.insert('SESSIONS', {
        'id': result.id,
        'profile_id': result.profileId,
        'mode': result.mode.name,
        'seed': result.seed,
        'duel_id': result.duelId,
        'started_at': result.startedAt.millisecondsSinceEpoch,
        'finished_at': result.finishedAt.millisecondsSinceEpoch,
        'score_percent': result.scorePercent,
        'total_time_ms': result.totalTimeMs,
      });

      for (var answer in result.answers) {
        await txn.insert('ANSWERS', {
          'session_id': result.id,
          'level': answer.level,
          'question_id': answer.questionId,
          'selected_index': answer.selectedIndex,
          'outcome': answer.outcome.name,
          'time_ms': answer.timeMs,
          'lifeline_used': answer.lifelineUsed?.name,
          'points': answer.pointsEarned,
        });

        // Record seen question
        await txn.insert(
          'SEEN_QUESTIONS',
          {
            'profile_id': result.profileId,
            'question_id': answer.questionId,
            'last_seen_at': result.finishedAt.millisecondsSinceEpoch,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // Trim seen questions to 60 most recent per profile
      await txn.rawDelete('''
        DELETE FROM SEEN_QUESTIONS
        WHERE profile_id = ? AND question_id NOT IN (
          SELECT question_id FROM SEEN_QUESTIONS
          WHERE profile_id = ?
          ORDER BY last_seen_at DESC
          LIMIT 60
        )
      ''', [result.profileId, result.profileId]);
    });
  }

  /// Get top 10 sessions across all profiles for local leaderboard.
  Future<List<LeaderboardEntry>> getTopLeaderboard({int limit = 10}) async {
    if (!_appDb.isReady) {
      final list = List<LeaderboardEntry>.from(_memoryLeaderboard);
      list.sort((a, b) => b.scorePercent.compareTo(a.scorePercent));
      return list.take(limit).toList();
    }

    final List<Map<String, dynamic>> maps = await _appDb.db.rawQuery('''
      SELECT s.id as session_id, s.profile_id, p.name, p.avatar_index,
             s.score_percent, s.total_time_ms, s.finished_at
      FROM SESSIONS s
      JOIN PROFILES p ON s.profile_id = p.id
      ORDER BY s.score_percent DESC, s.total_time_ms ASC
      LIMIT ?
    ''', [limit]);

    return maps
        .map((m) => LeaderboardEntry(
              sessionId: m['session_id'] as String,
              profileId: m['profile_id'] as int,
              name: m['name'] as String,
              avatarIndex: m['avatar_index'] as int,
              scorePercent: m['score_percent'] as int,
              totalTimeMs: m['total_time_ms'] as int,
              finishedAt: DateTime.fromMillisecondsSinceEpoch(
                  m['finished_at'] as int),
            ))
        .toList();
  }

  /// Get history of sessions for a profile.
  Future<List<LeaderboardEntry>> getProfileHistory(int profileId) async {
    if (!_appDb.isReady) {
      return _memoryLeaderboard.where((e) => e.profileId == profileId).toList();
    }

    final List<Map<String, dynamic>> maps = await _appDb.db.rawQuery('''
      SELECT s.id as session_id, s.profile_id, p.name, p.avatar_index,
             s.score_percent, s.total_time_ms, s.finished_at
      FROM SESSIONS s
      JOIN PROFILES p ON s.profile_id = p.id
      WHERE s.profile_id = ?
      ORDER BY s.finished_at DESC
    ''', [profileId]);

    return maps
        .map((m) => LeaderboardEntry(
              sessionId: m['session_id'] as String,
              profileId: m['profile_id'] as int,
              name: m['name'] as String,
              avatarIndex: m['avatar_index'] as int,
              scorePercent: m['score_percent'] as int,
              totalTimeMs: m['total_time_ms'] as int,
              finishedAt: DateTime.fromMillisecondsSinceEpoch(
                  m['finished_at'] as int),
            ))
        .toList();
  }

  /// Get set of question IDs seen by a profile.
  Future<Set<String>> getSeenQuestionIds(int profileId) async {
    if (!_appDb.isReady) return {};

    final List<Map<String, dynamic>> maps = await _appDb.db.query(
      'SEEN_QUESTIONS',
      columns: ['question_id'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    return maps.map((m) => m['question_id'] as String).toSet();
  }
}
