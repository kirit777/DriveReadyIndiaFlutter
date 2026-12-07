import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/preferences_service.dart';
import '../local/seed_data.dart';
import '../models/learning_models.dart';
import '../models/revision_models.dart';

typedef DbRow = Map<String, Object?>;

class RevisionRepository {
  const RevisionRepository({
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

  String _normalizeLang(String code) {
    return switch (code) {
      'hi' => 'hi',
      'gu' => 'gu',
      _ => 'en',
    };
  }

  Future<SavedNotebookData> loadSavedNotebook({
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);

    final List<DbRow> wrongRows = await db.rawQuery('''
      SELECT q.*,
             t.title_$lang AS topic_title,
             t.title_en AS topic_title_en,
             p.attempts,
             p.correct_attempts,
             p.is_bookmarked,
             p.in_wrong_notebook
      FROM questions q
      INNER JOIN user_question_progress p ON p.question_id = q.id
      LEFT JOIN learning_topics t ON t.id = q.topic_id
      WHERE p.in_wrong_notebook = 1
      ORDER BY p.last_attempted_at DESC
    ''');

    final List<DbRow> bookmarkedRows = await db.rawQuery('''
      SELECT q.*,
             t.title_$lang AS topic_title,
             t.title_en AS topic_title_en,
             p.attempts,
             p.correct_attempts,
             p.is_bookmarked,
             p.in_wrong_notebook
      FROM questions q
      INNER JOIN user_question_progress p ON p.question_id = q.id
      LEFT JOIN learning_topics t ON t.id = q.topic_id
      WHERE p.is_bookmarked = 1
      ORDER BY q.id ASC
    ''');

    final List<DbRow> signRows = await db.query(
      'traffic_signs',
      where: 'is_bookmarked = 1',
      orderBy: 'code ASC',
    );

    return SavedNotebookData(
      wrongQuestions: wrongRows
          .map((DbRow r) => _mapSavedQuestion(r, lang))
          .toList(),
      bookmarkedQuestions: bookmarkedRows
          .map((DbRow r) => _mapSavedQuestion(r, lang))
          .toList(),
      savedSigns: signRows.map((DbRow r) => _mapSign(r, lang)).toList(),
    );
  }

  Future<void> removeFromWrongNotebook(String questionId) async {
    final Database db = await _seededDb();
    await db.update(
      'user_question_progress',
      <String, Object?>{'in_wrong_notebook': 0},
      where: 'question_id = ?',
      whereArgs: <Object?>[questionId],
    );
  }

  Future<DailyChallengeOverview> loadDailyChallenge({
    DateTime? referenceDate,
  }) async {
    final Database db = await _seededDb();
    final DateTime now = referenceDate ?? DateTime.now();
    final String todayKey = _dateKeyFor(now);

    final List<DbRow> allQRows = await db.query(
      'questions',
      columns: <String>['id'],
      orderBy: 'id ASC',
    );
    final List<String> allIds = allQRows
        .map((DbRow r) => r['id'] as String)
        .toList();

    // Deterministic date-seeded daily selection of 5 questions
    final int seed = now.year * 10000 + now.month * 100 + now.day;
    final List<String> seededPool = List<String>.of(allIds)
      ..shuffle(math.Random(seed));
    final List<String> challengeIds = seededPool.take(5).toList();

    final List<DbRow> todayRows = await db.query(
      'daily_activity',
      where: 'date_key = ?',
      whereArgs: <Object?>[todayKey],
      limit: 1,
    );
    final int todayAnswered = todayRows.isEmpty
        ? 0
        : (todayRows.first['questions_answered'] as int? ?? 0);
    final bool completedToday = todayRows.isNotEmpty &&
        (todayRows.first['daily_challenge_completed'] as int? ?? 0) == 1;

    final List<DbRow> activityRows = await db.query(
      'daily_activity',
      where: 'questions_answered > 0 OR mock_tests_completed > 0',
      orderBy: 'date_key DESC',
      limit: 60,
    );
    final Set<String> activeDates = activityRows
        .map((DbRow r) => r['date_key'] as String)
        .toSet();
    final int streakDays = _computeStreak(activeDates, now);

    final int totalAnswered =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COALESCE(SUM(attempts), 0) FROM user_question_progress',
          ),
        ) ??
        0;

    final int passedMocks =
        Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM test_attempts WHERE mode = 'mock' AND passed = 1",
          ),
        ) ??
        0;

    final int totalChallengesDone =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COALESCE(SUM(daily_challenge_completed), 0) FROM daily_activity',
          ),
        ) ??
        0;

    final int dailyGoal = _preferences.dailyQuestionGoal;
    final List<DailyAchievementItem> achievements = <DailyAchievementItem>[
      DailyAchievementItem(
        id: 'first_step',
        title: 'First Question Answered',
        description: 'Begin your Learner\'s Licence practice on this device.',
        isUnlocked: totalAnswered >= 1,
      ),
      DailyAchievementItem(
        id: 'daily_goal',
        title: 'Daily Goal Achiever',
        description: 'Complete your daily target of $dailyGoal questions.',
        isUnlocked: todayAnswered >= dailyGoal,
      ),
      DailyAchievementItem(
        id: 'challenge_champ',
        title: 'Daily Challenge Finisher',
        description: 'Complete at least one 5-question Daily Challenge.',
        isUnlocked: totalChallengesDone >= 1 || completedToday,
      ),
      DailyAchievementItem(
        id: 'streak_3',
        title: '3-Day Study Streak',
        description: 'Practice traffic rules for 3 consecutive days.',
        isUnlocked: streakDays >= 3,
      ),
      DailyAchievementItem(
        id: 'mock_pass',
        title: 'Mock Benchmark Cleared',
        description: 'Pass an RTO Learner\'s Licence mock simulation.',
        isUnlocked: passedMocks >= 1,
      ),
    ];

    return DailyChallengeOverview(
      dateKey: todayKey,
      isCompletedToday: completedToday,
      todayQuestionsAnswered: todayAnswered,
      dailyGoal: dailyGoal,
      streakDays: streakDays,
      challengeQuestionIds: challengeIds,
      achievements: achievements,
    );
  }

  Future<void> markDailyChallengeCompleted({DateTime? referenceDate}) async {
    final Database db = await _seededDb();
    final DateTime now = referenceDate ?? DateTime.now();
    final String todayKey = _dateKeyFor(now);

    final List<DbRow> existing = await db.query(
      'daily_activity',
      where: 'date_key = ?',
      whereArgs: <Object?>[todayKey],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert('daily_activity', <String, Object?>{
        'date_key': todayKey,
        'questions_answered': 0,
        'correct_answers': 0,
        'mock_tests_completed': 0,
        'daily_challenge_completed': 1,
      });
    } else {
      await db.update(
        'daily_activity',
        <String, Object?>{'daily_challenge_completed': 1},
        where: 'date_key = ?',
        whereArgs: <Object?>[todayKey],
      );
    }
  }

  Future<QuickRevisionBundle> loadQuickRevisionBundle({
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);

    final List<DbRow> topicRows = await db.query(
      'learning_topics',
      orderBy: 'sort_order ASC',
    );

    final List<QuickRevisionRuleItem> trafficRules = <QuickRevisionRuleItem>[];
    final List<QuickRevisionRuleItem> safetyRules = <QuickRevisionRuleItem>[];

    for (final DbRow row in topicRows) {
      final String id = row['id'] as String;
      final String category = row['category'] as String;
      final String title =
          (row['title_$lang'] as String?) ?? (row['title_en'] as String);
      final Map<String, dynamic> payload =
          jsonDecode(row['content_json'] as String) as Map<String, dynamic>;
      final Map<String, dynamic> notes =
          payload['importantNote'] as Map<String, dynamic>;
      final String goldenRule =
          (notes[lang] as String?) ?? (notes['en'] as String);

      final QuickRevisionRuleItem item = QuickRevisionRuleItem(
        topicId: id,
        category: category,
        title: title,
        goldenRule: goldenRule,
      );

      if (category == 'Safety & Emergency') {
        safetyRules.add(item);
      } else {
        trafficRules.add(item);
      }
    }

    final List<DbRow> frequentRows = await db.rawQuery('''
      SELECT q.*,
             t.title_$lang AS topic_title,
             t.title_en AS topic_title_en,
             COALESCE(p.attempts, 0) AS attempts,
             COALESCE(p.correct_attempts, 0) AS correct_attempts,
             COALESCE(p.is_bookmarked, 0) AS is_bookmarked,
             COALESCE(p.in_wrong_notebook, 0) AS in_wrong_notebook
      FROM questions q
      LEFT JOIN user_question_progress p ON p.question_id = q.id
      LEFT JOIN learning_topics t ON t.id = q.topic_id
      ORDER BY COALESCE(p.attempts, 0) DESC, q.id ASC
      LIMIT 6
    ''');

    return QuickRevisionBundle(
      trafficRules: trafficRules,
      safetyRules: safetyRules,
      frequentlyPractisedQuestions: frequentRows
          .map((DbRow r) => _mapSavedQuestion(r, lang))
          .toList(),
    );
  }

  SavedQuestionItem _mapSavedQuestion(DbRow row, String lang) {
    final String rawOpts =
        (row['options_$lang'] as String?) ?? (row['options_en'] as String);
    final List<String> options = (jsonDecode(rawOpts) as List<dynamic>)
        .map((dynamic e) => e.toString())
        .toList();

    final StudyQuestionItem question = StudyQuestionItem(
      id: row['id'] as String,
      topicId: row['topic_id'] as String,
      questionText:
          (row['question_$lang'] as String?) ?? (row['question_en'] as String),
      options: options,
      correctIndex: row['correct_index'] as int? ?? 0,
      explanation:
          (row['explanation_$lang'] as String?) ??
          (row['explanation_en'] as String),
      difficulty: row['difficulty'] as String? ?? 'standard',
      signId: row['sign_id'] as String?,
      provenance: row['provenance'] as String? ?? 'bundled_curated',
    );

    return SavedQuestionItem(
      question: question,
      topicTitle:
          (row['topic_title'] as String?) ??
          (row['topic_title_en'] as String? ?? ''),
      attempts: row['attempts'] as int? ?? 0,
      correctAttempts: row['correct_attempts'] as int? ?? 0,
      isBookmarked: (row['is_bookmarked'] as int? ?? 0) == 1,
      inWrongNotebook: (row['in_wrong_notebook'] as int? ?? 0) == 1,
    );
  }

  TrafficSignItem _mapSign(DbRow row, String lang) {
    return TrafficSignItem(
      id: row['id'] as String,
      code: row['code'] as String,
      category: SignCategory.fromKey(row['category'] as String),
      name: (row['name_$lang'] as String?) ?? (row['name_en'] as String),
      meaning:
          (row['meaning_$lang'] as String?) ?? (row['meaning_en'] as String),
      explanation:
          (row['explanation_$lang'] as String?) ??
          (row['explanation_en'] as String),
      assetPath: row['asset_path'] as String,
      isBookmarked: (row['is_bookmarked'] as int? ?? 0) == 1,
    );
  }

  int _computeStreak(Set<String> activeDates, DateTime now) {
    if (activeDates.isEmpty) {
      return 0;
    }
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime yesterday = today.subtract(const Duration(days: 1));

    DateTime cursor;
    if (activeDates.contains(_dateKeyFor(today))) {
      cursor = today;
    } else if (activeDates.contains(_dateKeyFor(yesterday))) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (activeDates.contains(_dateKeyFor(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

final Provider<RevisionRepository> revisionRepositoryProvider =
    Provider<RevisionRepository>((Ref ref) {
      return RevisionRepository(
        database: ref.watch(appDatabaseProvider),
        preferences: ref.watch(preferencesServiceProvider),
      );
    });

final FutureProvider<SavedNotebookData> savedNotebookProvider =
    FutureProvider<SavedNotebookData>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final RevisionRepository repo = ref.watch(revisionRepositoryProvider);
      return repo.loadSavedNotebook(languageCode: settings.languageCode);
    });

final FutureProvider<DailyChallengeOverview> dailyChallengeOverviewProvider =
    FutureProvider<DailyChallengeOverview>((Ref ref) async {
      final RevisionRepository repo = ref.watch(revisionRepositoryProvider);
      return repo.loadDailyChallenge();
    });

final FutureProvider<QuickRevisionBundle> quickRevisionBundleProvider =
    FutureProvider<QuickRevisionBundle>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final RevisionRepository repo = ref.watch(revisionRepositoryProvider);
      return repo.loadQuickRevisionBundle(languageCode: settings.languageCode);
    });
