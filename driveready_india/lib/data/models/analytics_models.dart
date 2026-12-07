class ScoreTrendPoint {
  const ScoreTrendPoint({
    required this.attemptId,
    required this.label,
    required this.scorePercent,
    required this.passed,
    required this.createdAt,
  });

  final String attemptId;
  final String label;
  final double scorePercent;
  final bool? passed;
  final DateTime createdAt;
}

class DailyActivityPoint {
  const DailyActivityPoint({
    required this.dateKey,
    required this.dayLabel,
    required this.questionsAnswered,
    required this.correctAnswers,
    required this.mockTestsCompleted,
  });

  final String dateKey;
  final String dayLabel;
  final int questionsAnswered;
  final int correctAnswers;
  final int mockTestsCompleted;
}

class TopicAccuracyItem {
  const TopicAccuracyItem({
    required this.topicId,
    required this.category,
    required this.title,
    required this.totalQuestions,
    required this.attemptedQuestions,
    required this.correctQuestions,
  });

  final String topicId;
  final String category;
  final String title;
  final int totalQuestions;
  final int attemptedQuestions;
  final int correctQuestions;

  double get accuracyPercent {
    if (attemptedQuestions <= 0) {
      return 0.0;
    }
    return ((correctQuestions / attemptedQuestions) * 100.0).clamp(0.0, 100.0);
  }

  bool get isWeak => attemptedQuestions > 0 && accuracyPercent < 65.0;
}

class TestHistoryEntry {
  const TestHistoryEntry({
    required this.id,
    required this.mode,
    required this.stateCode,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timeTakenSeconds,
    required this.createdAt,
  });

  final String id;
  final String mode;
  final String stateCode;
  final int correctCount;
  final int totalQuestions;
  final double scorePercent;
  final bool? passed;
  final int timeTakenSeconds;
  final DateTime createdAt;
}

class AnalyticsOverview {
  const AnalyticsOverview({
    required this.totalTestsAttempted,
    required this.mockTestsAttempted,
    required this.practiceSessionsAttempted,
    required this.averageMockScorePercent,
    required this.overallAccuracyPercent,
    required this.totalQuestionsAttempted,
    required this.completedTopics,
    required this.totalTopics,
    required this.streakDays,
    required this.dailyGoal,
    required this.scoreTrends,
    required this.last7DaysActivity,
    required this.topicAccuracies,
    required this.weakTopics,
    required this.testHistory,
  });

  final int totalTestsAttempted;
  final int mockTestsAttempted;
  final int practiceSessionsAttempted;
  final double averageMockScorePercent;
  final double overallAccuracyPercent;
  final int totalQuestionsAttempted;
  final int completedTopics;
  final int totalTopics;
  final int streakDays;
  final int dailyGoal;
  final List<ScoreTrendPoint> scoreTrends;
  final List<DailyActivityPoint> last7DaysActivity;
  final List<TopicAccuracyItem> topicAccuracies;
  final List<TopicAccuracyItem> weakTopics;
  final List<TestHistoryEntry> testHistory;

  double get learningCompletionPercent {
    if (totalTopics <= 0) {
      return 0.0;
    }
    return ((completedTopics / totalTopics) * 100.0).clamp(0.0, 100.0);
  }
}
