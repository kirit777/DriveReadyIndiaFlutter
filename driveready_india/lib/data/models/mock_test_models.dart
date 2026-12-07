import '../../core/constants/state_exam_configs.dart';
import 'learning_models.dart';

class MockTestConfig {
  const MockTestConfig({
    required this.stateCode,
    required this.stateName,
    required this.questionCount,
    required this.durationMinutes,
    required this.passingPercent,
    this.shuffleQuestions = true,
    this.shuffleOptions = true,
  });

  final String stateCode;
  final String stateName;
  final int questionCount;
  final int durationMinutes;
  final int? passingPercent;
  final bool shuffleQuestions;
  final bool shuffleOptions;

  int get totalDurationSeconds => durationMinutes * 60;
}

class MockExamQuestion {
  const MockExamQuestion({
    required this.index,
    required this.question,
    required this.displayOptions,
    required this.displayCorrectIndex,
    this.selectedOptionIndex,
    this.isMarkedForReview = false,
    this.isVisited = false,
  });

  final int index;
  final StudyQuestionItem question;
  final List<String> displayOptions;
  final int displayCorrectIndex;
  final int? selectedOptionIndex;
  final bool isMarkedForReview;
  final bool isVisited;

  bool get isAnswered => selectedOptionIndex != null;

  MockExamQuestion copyWith({
    int? selectedOptionIndex,
    bool clearSelection = false,
    bool? isMarkedForReview,
    bool? isVisited,
  }) {
    return MockExamQuestion(
      index: index,
      question: question,
      displayOptions: displayOptions,
      displayCorrectIndex: displayCorrectIndex,
      selectedOptionIndex: clearSelection
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      isMarkedForReview: isMarkedForReview ?? this.isMarkedForReview,
      isVisited: isVisited ?? this.isVisited,
    );
  }
}

class TopicPerformanceStat {
  const TopicPerformanceStat({
    required this.topicId,
    required this.topicTitle,
    required this.correct,
    required this.total,
  });

  final String topicId;
  final String topicTitle;
  final int correct;
  final int total;

  double get accuracyPercent {
    if (total <= 0) {
      return 0.0;
    }
    return ((correct / total) * 100.0).clamp(0.0, 100.0);
  }
}

class MockQuestionResultItem {
  const MockQuestionResultItem({
    required this.questionIndex,
    required this.questionId,
    required this.topicId,
    required this.topicTitle,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.selectedIndex,
    required this.isMarkedForReview,
    required this.explanation,
    this.signId,
  });

  final int questionIndex;
  final String questionId;
  final String topicId;
  final String topicTitle;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final int? selectedIndex;
  final bool isMarkedForReview;
  final String explanation;
  final String? signId;

  bool get isAnswered => selectedIndex != null;
  bool get isCorrect => selectedIndex != null && selectedIndex == correctIndex;
  bool get isIncorrect => selectedIndex != null && selectedIndex != correctIndex;
}

class MockTestAttemptResult {
  const MockTestAttemptResult({
    required this.attemptId,
    required this.stateCode,
    required this.stateName,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.scorePercent,
    required this.passingPercent,
    required this.passed,
    required this.timeTakenSeconds,
    required this.durationLimitSeconds,
    required this.autoSubmittedOnTimeout,
    required this.topicBreakdown,
    required this.questionResults,
    required this.createdAt,
  });

  final String attemptId;
  final String stateCode;
  final String stateName;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final double scorePercent;
  final int? passingPercent;
  final bool? passed;
  final int timeTakenSeconds;
  final int durationLimitSeconds;
  final bool autoSubmittedOnTimeout;
  final List<TopicPerformanceStat> topicBreakdown;
  final List<MockQuestionResultItem> questionResults;
  final DateTime createdAt;
}

class MockAttemptHistorySummary {
  const MockAttemptHistorySummary({
    required this.id,
    required this.stateCode,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
    required this.passed,
    required this.timeTakenSeconds,
    required this.createdAt,
  });

  final String id;
  final String stateCode;
  final int correctCount;
  final int totalQuestions;
  final double scorePercent;
  final bool? passed;
  final int timeTakenSeconds;
  final DateTime createdAt;
}

class MockTestHubOverview {
  const MockTestHubOverview({
    required this.stateConfig,
    required this.totalAttempts,
    required this.bestScorePercent,
    required this.averageScorePercent,
    required this.recentAttempts,
  });

  final StateExamConfig stateConfig;
  final int totalAttempts;
  final double bestScorePercent;
  final double averageScorePercent;
  final List<MockAttemptHistorySummary> recentAttempts;
}
