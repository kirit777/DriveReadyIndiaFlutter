import 'learning_models.dart';

enum PracticeMode { topic, random, wrongNotebook, bookmarked }

class PracticeSessionConfig {
  const PracticeSessionConfig({
    required this.mode,
    required this.title,
    this.topicId,
    this.questionCount = 10,
    this.specificQuestionIds,
    this.shuffleOptions = true,
    this.isDailyChallenge = false,
  });

  final PracticeMode mode;
  final String title;
  final String? topicId;
  final int questionCount;
  final List<String>? specificQuestionIds;
  final bool shuffleOptions;
  final bool isDailyChallenge;
}

class PracticeQuestionCardData {
  const PracticeQuestionCardData({
    required this.question,
    required this.displayOptions,
    required this.displayCorrectIndex,
    required this.isBookmarked,
    required this.inWrongNotebook,
  });

  final StudyQuestionItem question;
  final List<String> displayOptions;
  final int displayCorrectIndex;
  final bool isBookmarked;
  final bool inWrongNotebook;

  PracticeQuestionCardData copyWith({
    bool? isBookmarked,
    bool? inWrongNotebook,
  }) {
    return PracticeQuestionCardData(
      question: question,
      displayOptions: displayOptions,
      displayCorrectIndex: displayCorrectIndex,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      inWrongNotebook: inWrongNotebook ?? this.inWrongNotebook,
    );
  }
}

class PracticeAnswerOutcome {
  const PracticeAnswerOutcome({
    required this.questionId,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.selectedIndex,
    required this.explanation,
    this.signId,
  });

  final String questionId;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final int? selectedIndex;
  final String explanation;
  final String? signId;

  bool get isAnswered => selectedIndex != null;
  bool get isCorrect => selectedIndex != null && selectedIndex == correctIndex;
  bool get isIncorrect => selectedIndex != null && selectedIndex != correctIndex;
}

class PracticeSessionResult {
  const PracticeSessionResult({
    required this.config,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.timeTakenSeconds,
    required this.outcomes,
  });

  final PracticeSessionConfig config;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int timeTakenSeconds;
  final List<PracticeAnswerOutcome> outcomes;

  double get scorePercent {
    if (totalQuestions <= 0) {
      return 0.0;
    }
    return ((correctCount / totalQuestions) * 100.0).clamp(0.0, 100.0);
  }

  List<String> get incorrectQuestionIds => outcomes
      .where((PracticeAnswerOutcome o) => o.isIncorrect)
      .map((PracticeAnswerOutcome o) => o.questionId)
      .toList();
}

class TopicPracticeSummary {
  const TopicPracticeSummary({
    required this.topicId,
    required this.category,
    required this.title,
    required this.totalQuestions,
    required this.masteredQuestions,
  });

  final String topicId;
  final String category;
  final String title;
  final int totalQuestions;
  final int masteredQuestions;
}

class PracticeHistoryItem {
  const PracticeHistoryItem({
    required this.id,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
    required this.timeTakenSeconds,
    required this.createdAt,
  });

  final String id;
  final int correctCount;
  final int totalQuestions;
  final double scorePercent;
  final int timeTakenSeconds;
  final DateTime createdAt;
}

class PracticeHubOverview {
  const PracticeHubOverview({
    required this.totalQuestionBankSize,
    required this.wrongNotebookCount,
    required this.bookmarkedCount,
    required this.topics,
    required this.recentSessions,
  });

  final int totalQuestionBankSize;
  final int wrongNotebookCount;
  final int bookmarkedCount;
  final List<TopicPracticeSummary> topics;
  final List<PracticeHistoryItem> recentSessions;
}
