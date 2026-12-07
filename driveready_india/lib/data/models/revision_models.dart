import 'learning_models.dart';

class SavedQuestionItem {
  const SavedQuestionItem({
    required this.question,
    required this.topicTitle,
    required this.attempts,
    required this.correctAttempts,
    required this.isBookmarked,
    required this.inWrongNotebook,
  });

  final StudyQuestionItem question;
  final String topicTitle;
  final int attempts;
  final int correctAttempts;
  final bool isBookmarked;
  final bool inWrongNotebook;
}

class SavedNotebookData {
  const SavedNotebookData({
    required this.wrongQuestions,
    required this.bookmarkedQuestions,
    required this.savedSigns,
  });

  final List<SavedQuestionItem> wrongQuestions;
  final List<SavedQuestionItem> bookmarkedQuestions;
  final List<TrafficSignItem> savedSigns;
}

class DailyAchievementItem {
  const DailyAchievementItem({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final bool isUnlocked;
}

class DailyChallengeOverview {
  const DailyChallengeOverview({
    required this.dateKey,
    required this.isCompletedToday,
    required this.todayQuestionsAnswered,
    required this.dailyGoal,
    required this.streakDays,
    required this.challengeQuestionIds,
    required this.achievements,
  });

  final String dateKey;
  final bool isCompletedToday;
  final int todayQuestionsAnswered;
  final int dailyGoal;
  final int streakDays;
  final List<String> challengeQuestionIds;
  final List<DailyAchievementItem> achievements;
}

class QuickRevisionRuleItem {
  const QuickRevisionRuleItem({
    required this.topicId,
    required this.category,
    required this.title,
    required this.goldenRule,
  });

  final String topicId;
  final String category;
  final String title;
  final String goldenRule;
}

class QuickRevisionBundle {
  const QuickRevisionBundle({
    required this.trafficRules,
    required this.safetyRules,
    required this.frequentlyPractisedQuestions,
  });

  final List<QuickRevisionRuleItem> trafficRules;
  final List<QuickRevisionRuleItem> safetyRules;
  final List<SavedQuestionItem> frequentlyPractisedQuestions;
}
