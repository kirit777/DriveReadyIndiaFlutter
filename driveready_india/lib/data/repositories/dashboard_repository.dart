import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/seed_data.dart';
import '../local/preferences_service.dart';
import '../models/dashboard_summary.dart';

typedef DbRow = Map<String, Object?>;

class DashboardRepository {
  const DashboardRepository({
    required AppDatabase database,
    required PreferencesService preferences,
  }) : _database = database,
       _preferences = preferences;

  final AppDatabase _database;
  final PreferencesService _preferences;

  String _dateKeyFor(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<DashboardSummary> loadSummary({required String languageCode}) async {
    final Database db = await _database.database;
    await SeedData.ensureSeeded(db);
    final DateTime now = DateTime.now();
    final String todayKey = _dateKeyFor(now);

    // 1. Today's daily activity
    final List<DbRow> todayRows = await db.query(
      'daily_activity',
      where: 'date_key = ?',
      whereArgs: <Object?>[todayKey],
      limit: 1,
    );
    final int todayQuestionsAnswered = todayRows.isEmpty
        ? 0
        : (todayRows.first['questions_answered'] as int? ?? 0);

    // 2. Streak calculation from real daily_activity rows
    final List<DbRow> activityRows = await db.query(
      'daily_activity',
      where: 'questions_answered > 0 OR mock_tests_completed > 0',
      orderBy: 'date_key DESC',
      limit: 60,
    );
    final Set<String> activeDates = activityRows
        .map((DbRow row) => row['date_key'] as String)
        .toSet();
    final int streakDays = _computeStreak(activeDates, now);

    // 3. Learning topics progress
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

    // 4. Continue learning topic (next incomplete topic)
    final String titleCol = switch (languageCode) {
      'hi' => 'title_hi',
      'gu' => 'title_gu',
      _ => 'title_en',
    };
    final String summaryCol = switch (languageCode) {
      'hi' => 'summary_hi',
      'gu' => 'summary_gu',
      _ => 'summary_en',
    };

    final List<DbRow> nextTopicRows = await db.query(
      'learning_topics',
      where: 'is_completed = 0',
      orderBy: 'sort_order ASC',
      limit: 1,
    );
    ContinueLearningTopic? continueTopic;
    if (nextTopicRows.isNotEmpty) {
      final DbRow row = nextTopicRows.first;
      continueTopic = ContinueLearningTopic(
        id: row['id'] as String,
        category: row['category'] as String,
        title: (row[titleCol] as String?) ?? (row['title_en'] as String),
        summary: (row[summaryCol] as String?) ?? (row['summary_en'] as String),
        progressPercent: (row['progress_percent'] as num?)?.toDouble() ?? 0.0,
      );
    }

    // 5. Question attempts & accuracy
    final List<DbRow> questionStatsRows = await db.rawQuery(
      'SELECT COALESCE(SUM(attempts), 0) AS total_attempts, '
      'COALESCE(SUM(correct_attempts), 0) AS total_correct '
      'FROM user_question_progress',
    );
    final int totalAttempts = questionStatsRows.isEmpty
        ? 0
        : (questionStatsRows.first['total_attempts'] as int? ?? 0);
    final int totalCorrect = questionStatsRows.isEmpty
        ? 0
        : (questionStatsRows.first['total_correct'] as int? ?? 0);
    final double accuracyPercent = totalAttempts > 0
        ? ((totalCorrect / totalAttempts) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    // 6. Completed mock tests & latest test result
    final List<DbRow> mockCountRows = await db.rawQuery(
      "SELECT COUNT(*) AS cnt FROM test_attempts WHERE mode = 'mock'",
    );
    final int completedMockTests = mockCountRows.isEmpty
        ? 0
        : (mockCountRows.first['cnt'] as int? ?? 0);

    final List<DbRow> latestAttemptRows = await db.query(
      'test_attempts',
      orderBy: 'created_at DESC',
      limit: 5,
    );

    LatestTestSummary? latestTest;
    final List<RecentActivityItem> recentActivities = <RecentActivityItem>[];

    for (int i = 0; i < latestAttemptRows.length; i++) {
      final DbRow row = latestAttemptRows[i];
      final String id = row['id'] as String;
      final String mode = row['mode'] as String;
      final String stateCode = row['state_code'] as String;
      final int correct = row['correct_count'] as int? ?? 0;
      final int total = row['total_questions'] as int? ?? 0;
      final double scorePercent =
          (row['score_percent'] as num?)?.toDouble() ?? 0.0;
      final int? passedInt = row['passed'] as int?;
      final bool? passed = passedInt == null ? null : passedInt == 1;
      final DateTime createdAt =
          DateTime.tryParse(row['created_at'] as String? ?? '') ?? now;

      if (i == 0) {
        latestTest = LatestTestSummary(
          id: id,
          mode: mode,
          stateCode: stateCode,
          correctCount: correct,
          totalQuestions: total,
          scorePercent: scorePercent,
          passed: passed,
          createdAt: createdAt,
        );
      }

      recentActivities.add(
        RecentActivityItem(
          id: id,
          kind: mode == 'mock'
              ? RecentActivityKind.mockTest
              : RecentActivityKind.practiceSession,
          title: mode == 'mock'
              ? 'RTO Mock Test ($stateCode)'
              : 'Practice Session',
          subtitle: '$correct / $total correct • ${scorePercent.round()}%',
          timestamp: createdAt,
          scorePercent: scorePercent,
        ),
      );
    }

    if (recentActivities.isEmpty && activityRows.isNotEmpty) {
      for (final DbRow row in activityRows.take(3)) {
        final String dateKey = row['date_key'] as String;
        final int qCount = row['questions_answered'] as int? ?? 0;
        final int cCount = row['correct_answers'] as int? ?? 0;
        recentActivities.add(
          RecentActivityItem(
            id: 'daily_$dateKey',
            kind: RecentActivityKind.dailyStudy,
            title: 'Daily Study Session',
            subtitle: '$cCount / $qCount questions answered correctly',
            timestamp: DateTime.tryParse(dateKey) ?? now,
          ),
        );
      }
    }

    return DashboardSummary(
      userDisplayName: _preferences.userDisplayName,
      stateCode: _preferences.stateCode,
      dailyGoal: _preferences.dailyQuestionGoal,
      todayQuestionsAnswered: todayQuestionsAnswered,
      streakDays: streakDays,
      completedTopics: completedTopics,
      totalTopics: totalTopics,
      totalQuestionsAttempted: totalAttempts,
      accuracyPercent: accuracyPercent,
      completedMockTests: completedMockTests,
      continueTopic: continueTopic,
      latestTest: latestTest,
      recentActivities: recentActivities,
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

final Provider<DashboardRepository> dashboardRepositoryProvider =
    Provider<DashboardRepository>((Ref ref) {
      return DashboardRepository(
        database: ref.watch(appDatabaseProvider),
        preferences: ref.watch(preferencesServiceProvider),
      );
    });

final FutureProvider<DashboardSummary> dashboardSummaryProvider =
    FutureProvider<DashboardSummary>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final DashboardRepository repository = ref.watch(
        dashboardRepositoryProvider,
      );
      return repository.loadSummary(languageCode: settings.languageCode);
    });
