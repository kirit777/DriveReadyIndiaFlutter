import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/preferences_service.dart';
import '../local/seed_data.dart';
import '../models/learning_models.dart';
import '../models/practice_models.dart';

typedef DbRow = Map<String, Object?>;

class PracticeRepository {
  const PracticeRepository({
    required AppDatabase database,
    required PreferencesService preferences,
  }) : _database = database,
       _preferences = preferences;

  final AppDatabase _database;
  final PreferencesService _preferences;

  Future<Database> _seededDb() async {
    final Database db = await _database.database;
    await SeedData.ensureSeeded(db);
    return db;
  }

  String _dateKeyFor(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<PracticeHubOverview> loadHubOverview({
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);

    final int totalQuestions =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM questions'),
        ) ??
        0;

    final int wrongCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM user_question_progress WHERE in_wrong_notebook = 1',
          ),
        ) ??
        0;

    final int bookmarkedCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM user_question_progress WHERE is_bookmarked = 1',
          ),
        ) ??
        0;

    final List<DbRow> topicRows = await db.rawQuery('''
      SELECT
        t.id,
        t.category,
        t.title_$lang AS localized_title,
        t.title_en,
        COUNT(q.id) AS total_q,
        COALESCE(SUM(CASE WHEN p.last_answered_correctly = 1 THEN 1 ELSE 0 END), 0) AS mastered_q
      FROM learning_topics t
      LEFT JOIN questions q ON q.topic_id = t.id
      LEFT JOIN user_question_progress p ON p.question_id = q.id
      GROUP BY t.id
      ORDER BY t.sort_order ASC
    ''');

    final List<TopicPracticeSummary> topics = topicRows.map((DbRow row) {
      return TopicPracticeSummary(
        topicId: row['id'] as String,
        category: row['category'] as String,
        title:
            (row['localized_title'] as String?) ?? (row['title_en'] as String),
        totalQuestions: row['total_q'] as int? ?? 0,
        masteredQuestions: row['mastered_q'] as int? ?? 0,
      );
    }).toList();

    final List<DbRow> historyRows = await db.query(
      'test_attempts',
      where: 'mode = ?',
      whereArgs: <Object?>['practice'],
      orderBy: 'created_at DESC',
      limit: 6,
    );

    final List<PracticeHistoryItem> history = historyRows.map((DbRow row) {
      return PracticeHistoryItem(
        id: row['id'] as String,
        correctCount: row['correct_count'] as int? ?? 0,
        totalQuestions: row['total_questions'] as int? ?? 0,
        scorePercent: (row['score_percent'] as num?)?.toDouble() ?? 0.0,
        timeTakenSeconds: row['time_taken_seconds'] as int? ?? 0,
        createdAt:
            DateTime.tryParse(row['created_at'] as String? ?? '') ??
            DateTime.now(),
      );
    }).toList();

    return PracticeHubOverview(
      totalQuestionBankSize: totalQuestions,
      wrongNotebookCount: wrongCount,
      bookmarkedCount: bookmarkedCount,
      topics: topics,
      recentSessions: history,
    );
  }

  Future<List<PracticeQuestionCardData>> buildSessionQuestions({
    required PracticeSessionConfig config,
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);

    List<DbRow> rows;
    if (config.specificQuestionIds != null &&
        config.specificQuestionIds!.isNotEmpty) {
      final List<String> ids = config.specificQuestionIds!;
      final String placeholders = List<String>.filled(
        ids.length,
        '?',
      ).join(',');
      rows = await db.rawQuery('''
        SELECT q.*,
               COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
               COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
        FROM questions q
        LEFT JOIN user_question_progress p ON p.question_id = q.id
        WHERE q.id IN ($placeholders)
      ''', ids);
    } else if (config.mode == PracticeMode.topic && config.topicId != null) {
      rows = await db.rawQuery('''
        SELECT q.*,
               COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
               COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
        FROM questions q
        LEFT JOIN user_question_progress p ON p.question_id = q.id
        WHERE q.topic_id = ?
        ORDER BY q.id ASC
      ''', <Object?>[config.topicId]);
    } else if (config.mode == PracticeMode.wrongNotebook) {
      rows = await db.rawQuery('''
        SELECT q.*,
               COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
               COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
        FROM questions q
        INNER JOIN user_question_progress p ON p.question_id = q.id
        WHERE p.in_wrong_notebook = 1
      ''');
    } else if (config.mode == PracticeMode.bookmarked) {
      rows = await db.rawQuery('''
        SELECT q.*,
               COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
               COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
        FROM questions q
        INNER JOIN user_question_progress p ON p.question_id = q.id
        WHERE p.is_bookmarked = 1
      ''');
    } else {
      rows = await db.rawQuery('''
        SELECT q.*,
               COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
               COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
        FROM questions q
        LEFT JOIN user_question_progress p ON p.question_id = q.id
      ''');
    }

    final math.Random rng = math.Random();
    final List<DbRow> mutableRows = List<DbRow>.of(rows);
    if (config.mode == PracticeMode.random ||
        config.mode == PracticeMode.wrongNotebook ||
        config.mode == PracticeMode.bookmarked) {
      mutableRows.shuffle(rng);
    }

    final int limit = config.questionCount > 0
        ? math.min(config.questionCount, mutableRows.length)
        : mutableRows.length;

    final List<PracticeQuestionCardData> result = <PracticeQuestionCardData>[];
    for (int i = 0; i < limit; i++) {
      final DbRow row = mutableRows[i];
      final String rawOptions =
          (row['options_$lang'] as String?) ?? (row['options_en'] as String);
      final List<String> originalOptions = (jsonDecode(rawOptions) as List<dynamic>)
          .map((dynamic e) => e.toString())
          .toList();
      final int originalCorrect = row['correct_index'] as int? ?? 0;

      final StudyQuestionItem item = StudyQuestionItem(
        id: row['id'] as String,
        topicId: row['topic_id'] as String,
        questionText:
            (row['question_$lang'] as String?) ??
            (row['question_en'] as String),
        options: originalOptions,
        correctIndex: originalCorrect,
        explanation:
            (row['explanation_$lang'] as String?) ??
            (row['explanation_en'] as String),
        difficulty: row['difficulty'] as String? ?? 'standard',
        signId: row['sign_id'] as String?,
        provenance: row['provenance'] as String? ?? 'bundled_curated',
      );

      List<String> displayOptions = List<String>.of(originalOptions);
      int displayCorrectIndex = originalCorrect;

      if (config.shuffleOptions && originalOptions.length > 1) {
        final List<int> indices = List<int>.generate(
          originalOptions.length,
          (int idx) => idx,
        )..shuffle(rng);
        displayOptions = indices
            .map((int idx) => originalOptions[idx])
            .toList();
        displayCorrectIndex = indices.indexOf(originalCorrect);
      }

      result.add(
        PracticeQuestionCardData(
          question: item,
          displayOptions: displayOptions,
          displayCorrectIndex: displayCorrectIndex,
          isBookmarked: (row['is_bookmarked'] as int? ?? 0) == 1,
          inWrongNotebook: (row['in_wrong_notebook'] as int? ?? 0) == 1,
        ),
      );
    }

    return result;
  }

  Future<void> recordQuestionAnswer({
    required String questionId,
    required bool isCorrect,
  }) async {
    final Database db = await _seededDb();
    final DateTime now = DateTime.now();
    final String nowIso = now.toIso8601String();
    final String todayKey = _dateKeyFor(now);

    final List<DbRow> existing = await db.query(
      'user_question_progress',
      where: 'question_id = ?',
      whereArgs: <Object?>[questionId],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert('user_question_progress', <String, Object?>{
        'question_id': questionId,
        'attempts': 1,
        'correct_attempts': isCorrect ? 1 : 0,
        'last_answered_correctly': isCorrect ? 1 : 0,
        'is_bookmarked': 0,
        'in_wrong_notebook': isCorrect ? 0 : 1,
        'last_attempted_at': nowIso,
      });
    } else {
      final DbRow row = existing.first;
      final int attempts = (row['attempts'] as int? ?? 0) + 1;
      final int correctAttempts =
          (row['correct_attempts'] as int? ?? 0) + (isCorrect ? 1 : 0);
      await db.update(
        'user_question_progress',
        <String, Object?>{
          'attempts': attempts,
          'correct_attempts': correctAttempts,
          'last_answered_correctly': isCorrect ? 1 : 0,
          'in_wrong_notebook': isCorrect ? 0 : 1,
          'last_attempted_at': nowIso,
        },
        where: 'question_id = ?',
        whereArgs: <Object?>[questionId],
      );
    }

    final List<DbRow> dayRows = await db.query(
      'daily_activity',
      where: 'date_key = ?',
      whereArgs: <Object?>[todayKey],
      limit: 1,
    );
    if (dayRows.isEmpty) {
      await db.insert('daily_activity', <String, Object?>{
        'date_key': todayKey,
        'questions_answered': 1,
        'correct_answers': isCorrect ? 1 : 0,
        'mock_tests_completed': 0,
        'daily_challenge_completed': 0,
      });
    } else {
      final DbRow dRow = dayRows.first;
      await db.update(
        'daily_activity',
        <String, Object?>{
          'questions_answered': (dRow['questions_answered'] as int? ?? 0) + 1,
          'correct_answers':
              (dRow['correct_answers'] as int? ?? 0) + (isCorrect ? 1 : 0),
        },
        where: 'date_key = ?',
        whereArgs: <Object?>[todayKey],
      );
    }
  }

  Future<void> toggleQuestionBookmark({
    required String questionId,
    required bool isBookmarked,
  }) async {
    final Database db = await _seededDb();
    final List<DbRow> existing = await db.query(
      'user_question_progress',
      where: 'question_id = ?',
      whereArgs: <Object?>[questionId],
      limit: 1,
    );

    if (existing.isEmpty) {
      await db.insert('user_question_progress', <String, Object?>{
        'question_id': questionId,
        'attempts': 0,
        'correct_attempts': 0,
        'last_answered_correctly': 0,
        'is_bookmarked': isBookmarked ? 1 : 0,
        'in_wrong_notebook': 0,
      });
    } else {
      await db.update(
        'user_question_progress',
        <String, Object?>{'is_bookmarked': isBookmarked ? 1 : 0},
        where: 'question_id = ?',
        whereArgs: <Object?>[questionId],
      );
    }
  }

  Future<void> savePracticeSessionResult(PracticeSessionResult result) async {
    final Database db = await _seededDb();
    final DateTime now = DateTime.now();
    final String id = 'practice_${now.microsecondsSinceEpoch}';

    final Map<String, Map<String, int>> topicBreakdown =
        <String, Map<String, int>>{
          result.config.title: <String, int>{
            'correct': result.correctCount,
            'total': result.totalQuestions,
          },
        };

    final List<DbRow> serializedAnswers = result.outcomes.map((
      PracticeAnswerOutcome o,
    ) {
      return <String, Object?>{
        'questionId': o.questionId,
        'selectedIndex': o.selectedIndex,
        'correctIndex': o.correctIndex,
        'isCorrect': o.isCorrect,
      };
    }).toList();

    await db.insert('test_attempts', <String, Object?>{
      'id': id,
      'mode': 'practice',
      'state_code': _preferences.stateCode,
      'total_questions': result.totalQuestions,
      'correct_count': result.correctCount,
      'incorrect_count': result.incorrectCount,
      'unanswered_count': result.skippedCount,
      'score_percent': result.scorePercent,
      'passed': null,
      'time_taken_seconds': result.timeTakenSeconds,
      'topic_breakdown_json': jsonEncode(topicBreakdown),
      'answers_json': jsonEncode(serializedAnswers),
      'created_at': now.toIso8601String(),
    });
  }

  String _normalizeLang(String code) {
    return switch (code) {
      'hi' => 'hi',
      'gu' => 'gu',
      _ => 'en',
    };
  }
}

final Provider<PracticeRepository> practiceRepositoryProvider =
    Provider<PracticeRepository>((Ref ref) {
      return PracticeRepository(
        database: ref.watch(appDatabaseProvider),
        preferences: ref.watch(preferencesServiceProvider),
      );
    });

final FutureProvider<PracticeHubOverview> practiceHubOverviewProvider =
    FutureProvider<PracticeHubOverview>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final PracticeRepository repo = ref.watch(practiceRepositoryProvider);
      return repo.loadHubOverview(languageCode: settings.languageCode);
    });
