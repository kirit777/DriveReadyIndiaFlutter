import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/preferences_service.dart';
import '../local/seed_data.dart';
import '../models/analytics_models.dart';

typedef DbRow = Map<String, Object?>;

class AnalyticsRepository {
  const AnalyticsRepository({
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

  String _shortWeekday(DateTime dt) {
    const List<String> names = <String>[
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    return names[(dt.weekday - 1).clamp(0, 6)];
  }

  String _normalizeLang(String code) {
    return switch (code) {
      'hi' => 'hi',
      'gu' => 'gu',
      _ => 'en',
    };
  }

  Future<AnalyticsOverview> loadOverview({required String languageCode}) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);
    final DateTime now = DateTime.now();

    // 1. Test attempts & history
    final List<DbRow> attemptRows = await db.query(
      'test_attempts',
      orderBy: 'created_at DESC',
    );

    int mockCount = 0;
    int practiceCount = 0;
    double mockScoreSum = 0.0;
    final List<TestHistoryEntry> history = <TestHistoryEntry>[];
    final List<DbRow> mockRowsChronological = <DbRow>[];

    for (final DbRow row in attemptRows) {
      final String id = row['id'] as String;
      final String mode = row['mode'] as String;
      final String stateCode = row['state_code'] as String;
      final int correct = row['correct_count'] as int? ?? 0;
      final int total = row['total_questions'] as int? ?? 0;
      final double score = (row['score_percent'] as num?)?.toDouble() ?? 0.0;
      final int? passedInt = row['passed'] as int?;
      final bool? passed = passedInt == null ? null : passedInt == 1;
      final int timeTaken = row['time_taken_seconds'] as int? ?? 0;
      final DateTime createdAt =
          DateTime.tryParse(row['created_at'] as String? ?? '') ?? now;

      if (mode == 'mock') {
        mockCount++;
        mockScoreSum += score;
        if (mockRowsChronological.length < 10) {
          mockRowsChronological.add(row);
        }
      } else {
        practiceCount++;
      }

      if (history.length < 20) {
        history.add(
          TestHistoryEntry(
            id: id,
            mode: mode,
            stateCode: stateCode,
            correctCount: correct,
            totalQuestions: total,
            scorePercent: score,
            passed: passed,
            timeTakenSeconds: timeTaken,
            createdAt: createdAt,
          ),
        );
      }
    }

    final double avgMockScore = mockCount > 0 ? (mockScoreSum / mockCount) : 0.0;

    final List<ScoreTrendPoint> scoreTrends = <ScoreTrendPoint>[];
    final List<DbRow> reversedMocks = mockRowsChronological.reversed.toList();
    for (int i = 0; i < reversedMocks.length; i++) {
      final DbRow mRow = reversedMocks[i];
      final int? passedInt = mRow['passed'] as int?;
      scoreTrends.add(
        ScoreTrendPoint(
          attemptId: mRow['id'] as String,
          label: '#${i + 1}',
          scorePercent: (mRow['score_percent'] as num?)?.toDouble() ?? 0.0,
          passed: passedInt == null ? null : passedInt == 1,
          createdAt:
              DateTime.tryParse(mRow['created_at'] as String? ?? '') ?? now,
        ),
      );
    }

    // 2. Overall accuracy from user_question_progress
    final List<DbRow> qStatRows = await db.rawQuery(
      'SELECT COALESCE(SUM(attempts), 0) AS total_attempts, '
      'COALESCE(SUM(correct_attempts), 0) AS total_correct '
      'FROM user_question_progress',
    );
    final int totalAttempts = qStatRows.isEmpty
        ? 0
        : (qStatRows.first['total_attempts'] as int? ?? 0);
    final int totalCorrect = qStatRows.isEmpty
        ? 0
        : (qStatRows.first['total_correct'] as int? ?? 0);
    final double overallAccuracy = totalAttempts > 0
        ? ((totalCorrect / totalAttempts) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    // 3. Learning topics completion
    final List<DbRow> topicCountRows = await db.rawQuery(
      'SELECT COUNT(*) AS total, '
      'COALESCE(SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END), 0) AS completed '
      'FROM learning_topics',
    );
    final int totalTopics = topicCountRows.isEmpty
        ? 0
        : (topicCountRows.first['total'] as int? ?? 0);
    final int completedTopics = topicCountRows.isEmpty
        ? 0
        : (topicCountRows.first['completed'] as int? ?? 0);

    // 4. Topic-wise accuracy & weak topics
    final List<DbRow> topicAccRows = await db.rawQuery('''
      SELECT
        t.id,
        t.category,
        t.title_$lang AS localized_title,
        t.title_en,
        COUNT(q.id) AS total_q,
        COALESCE(SUM(CASE WHEN p.attempts > 0 THEN 1 ELSE 0 END), 0) AS attempted_q,
        COALESCE(SUM(CASE WHEN p.last_answered_correctly = 1 THEN 1 ELSE 0 END), 0) AS correct_q
      FROM learning_topics t
      LEFT JOIN questions q ON q.topic_id = t.id
      LEFT JOIN user_question_progress p ON p.question_id = q.id
      GROUP BY t.id
      ORDER BY t.sort_order ASC
    ''');

    final List<TopicAccuracyItem> topicAccuracies = topicAccRows.map((
      DbRow row,
    ) {
      return TopicAccuracyItem(
        topicId: row['id'] as String,
        category: row['category'] as String,
        title:
            (row['localized_title'] as String?) ?? (row['title_en'] as String),
        totalQuestions: row['total_q'] as int? ?? 0,
        attemptedQuestions: row['attempted_q'] as int? ?? 0,
        correctQuestions: row['correct_q'] as int? ?? 0,
      );
    }).toList();

    final List<TopicAccuracyItem> weakTopics =
        topicAccuracies
            .where((TopicAccuracyItem item) => item.isWeak)
            .toList()
          ..sort(
            (TopicAccuracyItem a, TopicAccuracyItem b) =>
                a.accuracyPercent.compareTo(b.accuracyPercent),
          );

    // 5. Last 7 days daily activity & streak
    final List<DbRow> activityRows = await db.query(
      'daily_activity',
      orderBy: 'date_key DESC',
      limit: 60,
    );
    final Map<String, DbRow> activityByDate = <String, DbRow>{
      for (final DbRow r in activityRows) (r['date_key'] as String): r,
    };

    final Set<String> activeDates = activityRows
        .where(
          (DbRow r) =>
              (r['questions_answered'] as int? ?? 0) > 0 ||
              (r['mock_tests_completed'] as int? ?? 0) > 0,
        )
        .map((DbRow r) => r['date_key'] as String)
        .toSet();
    final int streakDays = _computeStreak(activeDates, now);

    final List<DailyActivityPoint> last7Days = <DailyActivityPoint>[];
    final DateTime today = DateTime(now.year, now.month, now.day);
    for (int offset = 6; offset >= 0; offset--) {
      final DateTime day = today.subtract(Duration(days: offset));
      final String key = _dateKeyFor(day);
      final DbRow? row = activityByDate[key];
      last7Days.add(
        DailyActivityPoint(
          dateKey: key,
          dayLabel: _shortWeekday(day),
          questionsAnswered: row?['questions_answered'] as int? ?? 0,
          correctAnswers: row?['correct_answers'] as int? ?? 0,
          mockTestsCompleted: row?['mock_tests_completed'] as int? ?? 0,
        ),
      );
    }

    return AnalyticsOverview(
      totalTestsAttempted: attemptRows.length,
      mockTestsAttempted: mockCount,
      practiceSessionsAttempted: practiceCount,
      averageMockScorePercent: avgMockScore,
      overallAccuracyPercent: overallAccuracy,
      totalQuestionsAttempted: totalAttempts,
      completedTopics: completedTopics,
      totalTopics: totalTopics,
      streakDays: streakDays,
      dailyGoal: _preferences.dailyQuestionGoal,
      scoreTrends: scoreTrends,
      last7DaysActivity: last7Days,
      topicAccuracies: topicAccuracies,
      weakTopics: weakTopics,
      testHistory: history,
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

final Provider<AnalyticsRepository> analyticsRepositoryProvider =
    Provider<AnalyticsRepository>((Ref ref) {
      return AnalyticsRepository(
        database: ref.watch(appDatabaseProvider),
        preferences: ref.watch(preferencesServiceProvider),
      );
    });

final FutureProvider<AnalyticsOverview> analyticsOverviewProvider =
    FutureProvider<AnalyticsOverview>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final AnalyticsRepository repo = ref.watch(analyticsRepositoryProvider);
      return repo.loadOverview(languageCode: settings.languageCode);
    });
