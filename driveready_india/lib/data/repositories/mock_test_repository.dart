import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/state_exam_configs.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/seed_data.dart';
import '../models/learning_models.dart';
import '../models/mock_test_models.dart';

typedef DbRow = Map<String, Object?>;

class MockTestRepository {
  const MockTestRepository({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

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


  Future<MockTestAttemptResult?> getAttemptResultById({
    required String attemptId,
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);

    final List<DbRow> attemptRows = await db.query(
      'test_attempts',
      where: 'id = ?',
      whereArgs: <Object?>[attemptId],
      limit: 1,
    );
    if (attemptRows.isEmpty) {
      return null;
    }

    final DbRow attempt = attemptRows.first;
    final String stateCode = attempt['state_code'] as String;
    final StateExamConfig stateCfg = StateExamConfigs.forState(stateCode);
    final int totalQuestions = attempt['total_questions'] as int? ?? 0;
    final int correctCount = attempt['correct_count'] as int? ?? 0;
    final int incorrectCount = attempt['incorrect_count'] as int? ?? 0;
    final int unansweredCount = attempt['unanswered_count'] as int? ?? 0;
    final double scorePercent =
        (attempt['score_percent'] as num?)?.toDouble() ?? 0.0;
    final int? passedInt = attempt['passed'] as int?;
    final bool? passed = passedInt == null ? null : passedInt == 1;
    final int timeTaken = attempt['time_taken_seconds'] as int? ?? 0;
    final DateTime createdAt =
        DateTime.tryParse(attempt['created_at'] as String? ?? '') ??
        DateTime.now();

    final List<DbRow> topicRows = await db.query('learning_topics');
    final Map<String, String> topicTitles = <String, String>{};
    for (final DbRow tRow in topicRows) {
      final String id = tRow['id'] as String;
      topicTitles[id] =
          (tRow['title_$lang'] as String?) ?? (tRow['title_en'] as String);
    }

    final List<DbRow> qRows = await db.query('questions');
    final Map<String, DbRow> qMap = <String, DbRow>{
      for (final DbRow qRow in qRows) (qRow['id'] as String): qRow,
    };

    final List<dynamic> decodedAnswers =
        jsonDecode(attempt['answers_json'] as String? ?? '[]')
            as List<dynamic>;

    final List<MockQuestionResultItem> questionResults =
        <MockQuestionResultItem>[];
    final Map<String, ({String title, int correct, int total})> buckets =
        <String, ({String title, int correct, int total})>{};

    for (int i = 0; i < decodedAnswers.length; i++) {
      final Map<String, dynamic> ans =
          decodedAnswers[i] as Map<String, dynamic>;
      final String qId = ans['questionId'] as String? ?? '';
      final DbRow? qRow = qMap[qId];
      final String topicId =
          (ans['topicId'] as String?) ??
          (qRow?['topic_id'] as String? ?? '');
      final String topicTitle = topicTitles[topicId] ?? topicId;

      final List<String> options;
      final String questionText;
      final String explanation;
      final int storedCorrectIndex;
      final String? signId;

      if (qRow != null) {
        final String rawOpts =
            (qRow['options_$lang'] as String?) ??
            (qRow['options_en'] as String);
        options = (jsonDecode(rawOpts) as List<dynamic>)
            .map((dynamic e) => e.toString())
            .toList();
        questionText =
            (qRow['question_$lang'] as String?) ??
            (qRow['question_en'] as String);
        explanation =
            (qRow['explanation_$lang'] as String?) ??
            (qRow['explanation_en'] as String);
        storedCorrectIndex = qRow['correct_index'] as int? ?? 0;
        signId = qRow['sign_id'] as String?;
      } else {
        options = <String>['Option A', 'Option B', 'Option C', 'Option D'];
        questionText = qId;
        explanation = '';
        storedCorrectIndex = 0;
        signId = null;
      }

      final int? selectedIndex = ans['selectedIndex'] as int?;
      final int correctIndex =
          (ans['correctIndex'] as int?) ?? storedCorrectIndex;
      final bool isCorrect =
          (ans['isCorrect'] as bool?) ??
          (selectedIndex != null && selectedIndex == correctIndex);

      final ({String title, int correct, int total}) prev =
          buckets[topicId] ?? (title: topicTitle, correct: 0, total: 0);
      buckets[topicId] = (
        title: topicTitle,
        correct: prev.correct + (isCorrect ? 1 : 0),
        total: prev.total + 1,
      );

      questionResults.add(
        MockQuestionResultItem(
          questionIndex: i,
          questionId: qId,
          topicId: topicId,
          topicTitle: topicTitle,
          questionText: questionText,
          options: options,
          correctIndex: correctIndex,
          selectedIndex: selectedIndex,
          isMarkedForReview: ans['isMarkedForReview'] as bool? ?? false,
          explanation: explanation,
          signId: signId,
        ),
      );
    }

    final List<TopicPerformanceStat> topicBreakdown = buckets.entries.map((
      MapEntry<String, ({String title, int correct, int total})> entry,
    ) {
      return TopicPerformanceStat(
        topicId: entry.key,
        topicTitle: entry.value.title,
        correct: entry.value.correct,
        total: entry.value.total,
      );
    }).toList();

    return MockTestAttemptResult(
      attemptId: attemptId,
      stateCode: stateCode,
      stateName: stateCfg.stateName,
      totalQuestions: totalQuestions,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
      scorePercent: scorePercent,
      passingPercent: passed == null ? null : stateCfg.referencePassingPercent,
      passed: passed,
      timeTakenSeconds: timeTaken,
      durationLimitSeconds: stateCfg.defaultDurationMinutes * 60,
      autoSubmittedOnTimeout: false,
      topicBreakdown: topicBreakdown,
      questionResults: questionResults,
      createdAt: createdAt,
    );
  }

  String _normalizeLang(String code) {
    return switch (code) {
      'hi' => 'hi',
      'gu' => 'gu',
      _ => 'en',
    };
  }

  Future<MockTestHubOverview> loadHubOverview({
    required String stateCode,
  }) async {
    final Database db = await _seededDb();
    final StateExamConfig stateConfig = StateExamConfigs.forState(stateCode);

    final List<DbRow> rows = await db.query(
      'test_attempts',
      where: 'mode = ?',
      whereArgs: <Object?>['mock'],
      orderBy: 'created_at DESC',
    );

    double bestScore = 0.0;
    double sumScore = 0.0;
    final List<MockAttemptHistorySummary> recent =
        <MockAttemptHistorySummary>[];

    for (int i = 0; i < rows.length; i++) {
      final DbRow row = rows[i];
      final double score = (row['score_percent'] as num?)?.toDouble() ?? 0.0;
      if (score > bestScore) {
        bestScore = score;
      }
      sumScore += score;

      if (i < 5) {
        final int? passedInt = row['passed'] as int?;
        recent.add(
          MockAttemptHistorySummary(
            id: row['id'] as String,
            stateCode: row['state_code'] as String,
            correctCount: row['correct_count'] as int? ?? 0,
            totalQuestions: row['total_questions'] as int? ?? 0,
            scorePercent: score,
            passed: passedInt == null ? null : passedInt == 1,
            timeTakenSeconds: row['time_taken_seconds'] as int? ?? 0,
            createdAt:
                DateTime.tryParse(row['created_at'] as String? ?? '') ??
                DateTime.now(),
          ),
        );
      }
    }

    final double avgScore = rows.isEmpty ? 0.0 : (sumScore / rows.length);

    return MockTestHubOverview(
      stateConfig: stateConfig,
      totalAttempts: rows.length,
      bestScorePercent: bestScore,
      averageScorePercent: avgScore,
      recentAttempts: recent,
    );
  }

  Future<List<MockExamQuestion>> generateExamQuestions({
    required MockTestConfig config,
    required String languageCode,
    math.Random? random,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);
    final math.Random rng = random ?? math.Random();

    final List<DbRow> rows = await db.query('questions', orderBy: 'id ASC');
    final List<DbRow> pool = List<DbRow>.of(rows);
    if (config.shuffleQuestions) {
      pool.shuffle(rng);
    }

    final int count = math.min(config.questionCount, pool.length);
    final List<MockExamQuestion> examQuestions = <MockExamQuestion>[];

    for (int i = 0; i < count; i++) {
      final DbRow row = pool[i];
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

      examQuestions.add(
        MockExamQuestion(
          index: i,
          question: item,
          displayOptions: displayOptions,
          displayCorrectIndex: displayCorrectIndex,
          isVisited: i == 0,
        ),
      );
    }

    return examQuestions;
  }

  Future<MockTestAttemptResult> evaluateAndSaveAttempt({
    required MockTestConfig config,
    required List<MockExamQuestion> questions,
    required int timeTakenSeconds,
    required bool autoSubmittedOnTimeout,
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final String lang = _normalizeLang(languageCode);
    final DateTime now = DateTime.now();
    final String attemptId = 'mock_${now.microsecondsSinceEpoch}';
    final String todayKey = _dateKeyFor(now);

    final List<DbRow> topicRows = await db.query('learning_topics');
    final Map<String, String> topicTitles = <String, String>{};
    for (final DbRow tRow in topicRows) {
      final String id = tRow['id'] as String;
      topicTitles[id] =
          (tRow['title_$lang'] as String?) ?? (tRow['title_en'] as String);
    }

    int correctCount = 0;
    int incorrectCount = 0;
    int unansweredCount = 0;

    final Map<String, ({String title, int correct, int total})> topicBuckets =
        <String, ({String title, int correct, int total})>{};
    final List<MockQuestionResultItem> questionResults =
        <MockQuestionResultItem>[];

    for (int i = 0; i < questions.length; i++) {
      final MockExamQuestion q = questions[i];
      final int? selected = q.selectedOptionIndex;
      final bool isCorrect =
          selected != null && selected == q.displayCorrectIndex;

      if (selected == null) {
        unansweredCount++;
      } else if (isCorrect) {
        correctCount++;
      } else {
        incorrectCount++;
      }

      final String topicId = q.question.topicId;
      final String topicTitle = topicTitles[topicId] ?? topicId;
      final ({String title, int correct, int total}) prev =
          topicBuckets[topicId] ?? (title: topicTitle, correct: 0, total: 0);
      topicBuckets[topicId] = (
        title: topicTitle,
        correct: prev.correct + (isCorrect ? 1 : 0),
        total: prev.total + 1,
      );

      questionResults.add(
        MockQuestionResultItem(
          questionIndex: i,
          questionId: q.question.id,
          topicId: topicId,
          topicTitle: topicTitle,
          questionText: q.question.questionText,
          options: q.displayOptions,
          correctIndex: q.displayCorrectIndex,
          selectedIndex: selected,
          isMarkedForReview: q.isMarkedForReview,
          explanation: q.question.explanation,
          signId: q.question.signId,
        ),
      );
    }

    final int totalQuestions = questions.length;
    final double scorePercent = totalQuestions > 0
        ? ((correctCount / totalQuestions) * 100.0).clamp(0.0, 100.0)
        : 0.0;
    final bool? passed = config.passingPercent == null
        ? null
        : scorePercent >= config.passingPercent!;

    final List<TopicPerformanceStat> topicBreakdown = topicBuckets.entries.map((
      MapEntry<String, ({String title, int correct, int total})> entry,
    ) {
      return TopicPerformanceStat(
        topicId: entry.key,
        topicTitle: entry.value.title,
        correct: entry.value.correct,
        total: entry.value.total,
      );
    }).toList();

    final Map<String, DbRow> topicBreakdownPayload = <String, DbRow>{
      for (final TopicPerformanceStat stat in topicBreakdown)
        stat.topicId: <String, Object?>{
          'title': stat.topicTitle,
          'correct': stat.correct,
          'total': stat.total,
        },
    };

    final List<DbRow> answersPayload = questionResults.map((
      MockQuestionResultItem item,
    ) {
      return <String, Object?>{
        'questionId': item.questionId,
        'topicId': item.topicId,
        'selectedIndex': item.selectedIndex,
        'correctIndex': item.correctIndex,
        'isCorrect': item.isCorrect,
        'isMarkedForReview': item.isMarkedForReview,
      };
    }).toList();

    await db.insert('test_attempts', <String, Object?>{
      'id': attemptId,
      'mode': 'mock',
      'state_code': config.stateCode,
      'total_questions': totalQuestions,
      'correct_count': correctCount,
      'incorrect_count': incorrectCount,
      'unanswered_count': unansweredCount,
      'score_percent': scorePercent,
      'passed': passed == null ? null : (passed ? 1 : 0),
      'time_taken_seconds': timeTakenSeconds,
      'topic_breakdown_json': jsonEncode(topicBreakdownPayload),
      'answers_json': jsonEncode(answersPayload),
      'created_at': now.toIso8601String(),
    });

    // Update per-question progress for answered items
    final String nowIso = now.toIso8601String();
    for (final MockQuestionResultItem item in questionResults) {
      if (!item.isAnswered) {
        continue;
      }
      final List<DbRow> existing = await db.query(
        'user_question_progress',
        where: 'question_id = ?',
        whereArgs: <Object?>[item.questionId],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert('user_question_progress', <String, Object?>{
          'question_id': item.questionId,
          'attempts': 1,
          'correct_attempts': item.isCorrect ? 1 : 0,
          'last_answered_correctly': item.isCorrect ? 1 : 0,
          'is_bookmarked': 0,
          'in_wrong_notebook': item.isCorrect ? 0 : 1,
          'last_attempted_at': nowIso,
        });
      } else {
        final DbRow row = existing.first;
        await db.update(
          'user_question_progress',
          <String, Object?>{
            'attempts': (row['attempts'] as int? ?? 0) + 1,
            'correct_attempts':
                (row['correct_attempts'] as int? ?? 0) +
                (item.isCorrect ? 1 : 0),
            'last_answered_correctly': item.isCorrect ? 1 : 0,
            'in_wrong_notebook': item.isCorrect ? 0 : 1,
            'last_attempted_at': nowIso,
          },
          where: 'question_id = ?',
          whereArgs: <Object?>[item.questionId],
        );
      }
    }

    // Update daily_activity
    final int answeredNow = correctCount + incorrectCount;
    final List<DbRow> dayRows = await db.query(
      'daily_activity',
      where: 'date_key = ?',
      whereArgs: <Object?>[todayKey],
      limit: 1,
    );
    if (dayRows.isEmpty) {
      await db.insert('daily_activity', <String, Object?>{
        'date_key': todayKey,
        'questions_answered': answeredNow,
        'correct_answers': correctCount,
        'mock_tests_completed': 1,
        'daily_challenge_completed': 0,
      });
    } else {
      final DbRow dRow = dayRows.first;
      await db.update(
        'daily_activity',
        <String, Object?>{
          'questions_answered':
              (dRow['questions_answered'] as int? ?? 0) + answeredNow,
          'correct_answers':
              (dRow['correct_answers'] as int? ?? 0) + correctCount,
          'mock_tests_completed':
              (dRow['mock_tests_completed'] as int? ?? 0) + 1,
        },
        where: 'date_key = ?',
        whereArgs: <Object?>[todayKey],
      );
    }

    return MockTestAttemptResult(
      attemptId: attemptId,
      stateCode: config.stateCode,
      stateName: config.stateName,
      totalQuestions: totalQuestions,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unansweredCount: unansweredCount,
      scorePercent: scorePercent,
      passingPercent: config.passingPercent,
      passed: passed,
      timeTakenSeconds: timeTakenSeconds,
      durationLimitSeconds: config.totalDurationSeconds,
      autoSubmittedOnTimeout: autoSubmittedOnTimeout,
      topicBreakdown: topicBreakdown,
      questionResults: questionResults,
      createdAt: now,
    );
  }
}

final Provider<MockTestRepository> mockTestRepositoryProvider =
    Provider<MockTestRepository>((Ref ref) {
      return MockTestRepository(database: ref.watch(appDatabaseProvider));
    });

final FutureProvider<MockTestHubOverview> mockTestHubOverviewProvider =
    FutureProvider<MockTestHubOverview>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final MockTestRepository repo = ref.watch(mockTestRepositoryProvider);
      return repo.loadHubOverview(stateCode: settings.stateCode);
    });
