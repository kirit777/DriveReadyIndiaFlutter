class ContinueLearningTopic {
  const ContinueLearningTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.progressPercent,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final double progressPercent;
}

class LatestTestSummary {
  const LatestTestSummary({
    required this.id,
    required this.mode,
    required this.stateCode,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.createdAt,
  });

  final String id;
  final String mode;
  final String stateCode;
  final int correctCount;
  final int totalQuestions;
  final double scorePercent;
  final bool? passed;
  final DateTime createdAt;
}

enum RecentActivityKind { mockTest, practiceSession, dailyStudy }

class RecentActivityItem {
  const RecentActivityItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.scorePercent,
  });

  final String id;
  final RecentActivityKind kind;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final double? scorePercent;
}

class DashboardSummary {
  const DashboardSummary({
    required this.userDisplayName,
    required this.stateCode,
    required this.dailyGoal,
    required this.todayQuestionsAnswered,
    required this.streakDays,
    required this.completedTopics,
    required this.totalTopics,
    required this.totalQuestionsAttempted,
    required this.accuracyPercent,
    required this.completedMockTests,
    required this.continueTopic,
    required this.latestTest,
    required this.recentActivities,
  });

  final String userDisplayName;
  final String stateCode;
  final int dailyGoal;
  final int todayQuestionsAnswered;
  final int streakDays;
  final int completedTopics;
  final int totalTopics;
  final int totalQuestionsAttempted;
  final double accuracyPercent;
  final int completedMockTests;
  final ContinueLearningTopic? continueTopic;
  final LatestTestSummary? latestTest;
  final List<RecentActivityItem> recentActivities;

  double get learningProgressPercent {
    if (totalTopics <= 0) {
      return 0.0;
    }
    return ((completedTopics / totalTopics) * 100.0).clamp(0.0, 100.0);
  }

  double get dailyGoalRatio {
    if (dailyGoal <= 0) {
      return 0.0;
    }
    return (todayQuestionsAnswered / dailyGoal).clamp(0.0, 1.0);
  }

  bool get isBrandNewUser =>
      totalQuestionsAttempted == 0 &&
      completedMockTests == 0 &&
      completedTopics == 0 &&
      recentActivities.isEmpty;
}
