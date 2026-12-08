// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DriveReady India';

  @override
  String get appTagline => 'Learn. Practice. Pass.';

  @override
  String get navHome => 'Home';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPractice => 'Practice';

  @override
  String get navMockTest => 'Mock Test';

  @override
  String get navProfile => 'Profile';

  @override
  String get offlineReadyBadge => '100% Offline Ready';

  @override
  String get continueAction => 'Continue';

  @override
  String get skipAction => 'Skip';

  @override
  String get nextAction => 'Next';

  @override
  String get previousAction => 'Previous';

  @override
  String get getStartedAction => 'Get Started';

  @override
  String get onboardingTitle1 => 'Learn Indian Traffic Signs';

  @override
  String get onboardingDesc1 =>
      'Master mandatory, cautionary, and informatory road signs, traffic signals, and road markings with clear real-world explanations.';

  @override
  String get onboardingTitle2 => 'Practice Topic-Wise Questions';

  @override
  String get onboardingDesc2 =>
      'Build confidence with curated Learner\'s Licence MCQs, instant feedback, detailed rule explanations, and smart bookmarks.';

  @override
  String get onboardingTitle3 => 'Take Realistic RTO Mock Tests';

  @override
  String get onboardingDesc3 =>
      'Simulate computer-based Learner\'s Licence exams with timed sessions, question palettes, and detailed performance tracking.';

  @override
  String get setupStepBadge => 'Personalize Your Prep';

  @override
  String get selectLanguageTitle => 'Choose Your Language';

  @override
  String get selectLanguageSubtitle =>
      'All traffic rules, signs, and practice tests are stored offline in your selected language.';

  @override
  String get selectStateTitle => 'Select Your State / UT';

  @override
  String get selectStateSubtitle =>
      'Used to configure RTO Learner\'s Licence rules and state-specific guidance.';

  @override
  String get searchStateHint =>
      'Search state or RTO code (e.g. Gujarat, GJ)...';

  @override
  String get completeSetupAction => 'Complete Setup';

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get greetingAfternoon => 'Good Afternoon';

  @override
  String get greetingEvening => 'Good Evening';

  @override
  String get dailyGoalTitle => 'Daily Learning Goal';

  @override
  String questionsTodayLabel(int done, int goal) {
    return '$done of $goal questions today';
  }

  @override
  String dayStreakLabel(int days) {
    return '$days Day Streak';
  }

  @override
  String get startMockTestTitle => 'RTO Learner\'s Licence Mock Test';

  @override
  String startMockTestSubtitle(String stateName) {
    return 'Timed computer-based practice exam tailored for $stateName.';
  }

  @override
  String get startMockTestAction => 'Start Mock Test';

  @override
  String get continueLearningTitle => 'Continue Learning';

  @override
  String get recommendedNextTitle => 'Recommended Next Step';

  @override
  String get recommendedNewUserTitle => 'Start with Traffic Signs & Road Rules';

  @override
  String get recommendedNewUserSubtitle =>
      'Build your foundation with mandatory signs, signals, and right-of-way rules before taking a mock test.';

  @override
  String get startLearningAction => 'Start Learning';

  @override
  String get quickAccessTitle => 'Quick Access';

  @override
  String get quickTrafficSigns => 'Traffic Signs';

  @override
  String get quickTrafficSignsSub => 'Visual sign library';

  @override
  String get quickPractice => 'Topic Practice';

  @override
  String get quickPracticeSub => 'MCQs with explanations';

  @override
  String get quickMockExam => 'Mock Exam';

  @override
  String get quickMockExamSub => 'Timed RTO simulation';

  @override
  String get quickRtoGuide => 'RTO Guide';

  @override
  String get quickRtoGuideSub => 'Application checklist';

  @override
  String get yourProgressTitle => 'Your Progress';

  @override
  String get viewAnalyticsAction => 'View Analytics';

  @override
  String get statLearningProgress => 'Learning Progress';

  @override
  String get statQuestionsAttempted => 'Questions Attempted';

  @override
  String get statAccuracy => 'Accuracy';

  @override
  String get statMockTests => 'Mock Tests Done';

  @override
  String get latestTestTitle => 'Latest Test Result';

  @override
  String get noTestsEmptyTitle => 'No Mock Tests Taken Yet';

  @override
  String get noTestsEmptySubtitle =>
      'Take your first timed Learner\'s Licence simulation to see your score and readiness locally.';

  @override
  String get recentActivityTitle => 'Recent Activity';

  @override
  String get noActivityEmptyTitle => 'No Recent Activity';

  @override
  String get noActivityEmptySubtitle =>
      'Your completed lessons, practice sessions, and mock tests will appear here automatically.';

  @override
  String get learningCentreTitle => 'Learning Centre';

  @override
  String get searchTopicsHint => 'Search traffic rules, signals, markings...';

  @override
  String get trafficSignExplorerTitle => 'Traffic Sign Explorer';

  @override
  String get trafficSignExplorerSub =>
      '40 IRC:67 road signs with meanings & flashcards';

  @override
  String get openSignLibraryAction => 'Explore Signs';

  @override
  String get flashcardModeTitle => 'Flashcards';

  @override
  String get filterAll => 'All';

  @override
  String get filterMandatory => 'Mandatory';

  @override
  String get filterCautionary => 'Cautionary';

  @override
  String get filterInformatory => 'Informatory';

  @override
  String get filterFavorites => 'Favorites';

  @override
  String get searchSignsHint => 'Search road sign name, code, or meaning...';

  @override
  String get signMeaningLabel => 'Official Meaning';

  @override
  String get signExplanationLabel => 'Real-World Driving Rule';

  @override
  String get markLessonCompleted => 'Mark Lesson Completed';

  @override
  String get lessonCompletedBadge => 'Completed';

  @override
  String get examplesSectionTitle => 'Practical Examples';

  @override
  String get importantRuleTitle => 'Important RTO Exam Note';

  @override
  String get relatedQuestionsTitle => 'Related Practice Questions';

  @override
  String get revealAnswerAction => 'Show Answer';

  @override
  String get hideAnswerAction => 'Hide Answer';

  @override
  String get tapToFlipHint => 'Tap card to reveal meaning';

  @override
  String get shuffleAction => 'Shuffle';

  @override
  String get noMatchingSignsTitle => 'No Matching Traffic Signs';

  @override
  String get noMatchingSignsSubtitle =>
      'Try clearing your search query or switching the category filter.';

  @override
  String get noMatchingTopicsTitle => 'No Matching Topics';

  @override
  String get noMatchingTopicsSubtitle =>
      'Try searching with another traffic rule keyword.';

  @override
  String get practiceCentreTitle => 'Practice Centre';

  @override
  String get randomPracticeTitle => 'Random MCQ Practice';

  @override
  String get randomPracticeSubtitle =>
      'Mix questions across all Indian traffic rules and road signs.';

  @override
  String get questionCountLabel => 'Session Length';

  @override
  String get startRandomPracticeAction => 'Start Random Practice';

  @override
  String get smartRevisionSetsTitle => 'Focused Review Sets';

  @override
  String get wrongAnswersSetTitle => 'Wrong-Answer Notebook';

  @override
  String get bookmarkedSetTitle => 'Bookmarked Questions';

  @override
  String get topicWisePracticeTitle => 'Topic-Wise Practice';

  @override
  String get recentPracticeHistoryTitle => 'Recent Practice Sessions';

  @override
  String get noPracticeHistoryTitle => 'No Practice Sessions Yet';

  @override
  String get noPracticeHistorySubtitle =>
      'Complete a topic-wise or random MCQ session to track your accuracy locally.';

  @override
  String questionProgressLabel(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get correctFeedbackTitle => 'Correct Answer';

  @override
  String get incorrectFeedbackTitle => 'Incorrect Answer';

  @override
  String get explanationHeading => 'Explanation';

  @override
  String get finishSessionAction => 'Finish Session';

  @override
  String get practiceSummaryTitle => 'Practice Summary';

  @override
  String get correctCountLabel => 'Correct';

  @override
  String get incorrectCountLabel => 'Incorrect';

  @override
  String get skippedCountLabel => 'Skipped';

  @override
  String retryIncorrectAction(int count) {
    return 'Retry Incorrect ($count)';
  }

  @override
  String get practiceAgainAction => 'Practice Again';

  @override
  String get backToPracticeAction => 'Back to Practice';

  @override
  String get answerReviewTitle => 'Answer Review';

  @override
  String get mockTestHubTitle => 'RTO Mock Test';

  @override
  String get customSimulationBadge => 'Customizable Practice Simulation';

  @override
  String get examSettingsTitle => 'Configure Simulation Settings';

  @override
  String get examDurationLabel => 'Time Limit';

  @override
  String get passingBenchmarkLabel => 'Passing Benchmark';

  @override
  String get ungradedPracticeLabel => 'Ungraded';

  @override
  String get examInstructionsTitle => 'Examination Instructions';

  @override
  String get examInstruction1 =>
      'Questions and answer choices are randomized offline for each attempt.';

  @override
  String get examInstruction2 =>
      'Use the Question Palette to jump between questions or mark doubts for review.';

  @override
  String get examInstruction3 =>
      'Your test submits automatically if the countdown timer reaches 00:00.';

  @override
  String get examInstruction4 =>
      'All scores and history are calculated and stored privately on your device.';

  @override
  String get markForReviewAction => 'Mark for Review';

  @override
  String get markedForReviewLabel => 'Marked';

  @override
  String get clearAnswerAction => 'Clear Answer';

  @override
  String get questionPaletteTitle => 'Question Palette';

  @override
  String get answeredLegend => 'Answered';

  @override
  String get unansweredLegend => 'Unanswered';

  @override
  String get reviewLegend => 'Review';

  @override
  String get submitExamAction => 'Submit Test';

  @override
  String get submitExamConfirmTitle => 'Submit Mock Test?';

  @override
  String get submitExamConfirmBody =>
      'Review your attempt summary before submitting. Unanswered questions receive zero marks.';

  @override
  String get confirmSubmitAction => 'Confirm Submit';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get leaveExamTitle => 'Leave Active Exam?';

  @override
  String get leaveExamBody =>
      'Your current mock test answers will not be saved if you exit now.';

  @override
  String get leaveExamAction => 'Exit Exam';

  @override
  String get stayInExamAction => 'Continue Exam';

  @override
  String get autoSubmittedNotice =>
      'Time expired — test submitted automatically.';

  @override
  String get mockResultTitle => 'Mock Test Result';

  @override
  String get passedStatusLabel => 'Benchmark Cleared';

  @override
  String get failedStatusLabel => 'Below Benchmark';

  @override
  String get simulationCompletedLabel => 'Simulation Completed';

  @override
  String get timeTakenLabel => 'Time Taken';

  @override
  String get takeAnotherMockAction => 'Take Another Mock Test';

  @override
  String get backToMockHubAction => 'Back to Mock Test';

  @override
  String get topicPerformanceTitle => 'Topic-Wise Performance';

  @override
  String get shareResultAction => 'Share Summary';

  @override
  String get resultCopiedNotice => 'Test result summary copied to clipboard.';

  @override
  String get analyticsScreenTitle => 'Progress & Analytics';

  @override
  String get totalTestsAttemptedLabel => 'Total Tests';

  @override
  String get averageMockScoreLabel => 'Avg Mock Score';

  @override
  String get performanceTrendTitle => 'Mock Test Score Trend';

  @override
  String get dailyActivityChartTitle => 'Last 7 Days Activity';

  @override
  String get weakTopicsTitle => 'Topics to Strengthen';

  @override
  String get noWeakTopicsNotice =>
      'No weak topics detected yet. Keep practicing to build detailed topic insights.';

  @override
  String get topicAccuracyTitle => 'Topic-Wise Accuracy';

  @override
  String get testHistoryTitle => 'Complete Test History';

  @override
  String get practiceWeakTopicAction => 'Practice';

  @override
  String get dailyChallengeTitle => 'Daily Challenge';

  @override
  String get dailyChallengeSubtitle =>
      '5 curated offline questions generated for today.';

  @override
  String get startDailyChallengeAction => 'Start Today\'s Challenge';

  @override
  String get challengeCompletedBadge => 'Completed Today';

  @override
  String get achievementsTitle => 'Local Milestones';

  @override
  String get bookmarksNotebookTitle => 'Bookmarks & Notebook';

  @override
  String get savedSignsTabLabel => 'Saved Signs';

  @override
  String practiceAllAction(int count) {
    return 'Practice All ($count)';
  }

  @override
  String get removeAction => 'Remove';

  @override
  String get noWrongQuestionsTitle => 'Wrong-Answer Notebook is Clear';

  @override
  String get noWrongQuestionsSubtitle =>
      'Questions you miss during practice or mock tests are saved here automatically for revision.';

  @override
  String get noBookmarkedQuestionsTitle => 'No Bookmarked Questions';

  @override
  String get noBookmarkedQuestionsSubtitle =>
      'Tap the bookmark icon on any practice question to save it here.';

  @override
  String get noSavedSignsTitle => 'No Saved Traffic Signs';

  @override
  String get noSavedSignsSubtitle =>
      'Tap the heart icon on any traffic sign to build your personal quick-reference list.';

  @override
  String get quickRevisionTitle => 'Quick Revision';

  @override
  String get preExamModeTitle => 'Pre-Exam Readiness Drill';

  @override
  String get preExamModeSubtitle =>
      'Rapid 10-question mixed revision covering signs, signals, and right-of-way.';

  @override
  String get startPreExamDrillAction => 'Start 10-Q Pre-Exam Drill';

  @override
  String get quick5DrillAction => 'Quick 5-Q Sprint';

  @override
  String get goldenTrafficRulesTitle => 'Essential Traffic Rules';

  @override
  String get roadSafetyRulesTitle => 'Key Road Safety Rules';

  @override
  String get frequentlyPractisedTitle => 'Frequently Practised Questions';

  @override
  String get masteredLabel => 'Mastered';

  @override
  String get stillLearningLabel => 'Review Again';

  @override
  String get rtoGuideTitle => 'RTO Application Guide';

  @override
  String get rtoGuideSubtitle =>
      'Learner\'s Licence documents, application workflow, and official portals.';

  @override
  String get lastVerifiedLabel => 'Last verified: December 2026';

  @override
  String get rtoInfoChangeNotice =>
      'Government fees, document rules, and contactless test eligibility may change per MoRTH / State Transport notifications. This app provides educational guidance only and does not submit applications or book RTO appointments.';

  @override
  String get requiredDocumentsTitle => 'Required Documents';

  @override
  String get applicationStepsTitle => 'Learner\'s Licence Application Steps';

  @override
  String get importantInstructionsTitle => 'Important Eligibility & Rules';

  @override
  String get examChecklistTitle => 'Exam Preparation Checklist';

  @override
  String get officialPortalsTitle =>
      'Official Government Portals (Requires Internet)';

  @override
  String get openPortalAction => 'Open Portal';

  @override
  String get linkCopiedOfflineNotice =>
      'Browser unavailable or offline. Portal URL copied to clipboard.';

  @override
  String get listenAloudAction => 'Listen';

  @override
  String get stopListeningAction => 'Stop';

  @override
  String get offlineStorageStatusTitle => 'Offline Content Integrity';

  @override
  String get profileScreenTitle => 'Profile & Settings';

  @override
  String get studyPreferencesSectionTitle => 'Study & Region Preferences';

  @override
  String get appearanceSectionTitle => 'Appearance & Feedback';

  @override
  String get themeModeLabel => 'Theme Mode';

  @override
  String get themeSystemLabel => 'System';

  @override
  String get themeLightLabel => 'Light';

  @override
  String get themeDarkLabel => 'Dark';

  @override
  String get hapticsFeedbackLabel => 'Haptic Feedback';

  @override
  String get hapticsFeedbackSubtitle =>
      'Tactile feedback on answer selection and navigation';

  @override
  String get dataPrivacySectionTitle => 'Offline Storage & Data';

  @override
  String get resetProgressAction => 'Reset Local Progress';

  @override
  String get resetProgressSubtitle =>
      'Clear completed lessons, attempts, notebook items, and history';

  @override
  String get resetProgressConfirmTitle => 'Reset All Local Progress?';

  @override
  String get resetProgressConfirmBody =>
      'This permanently deletes your completed lessons, mock & practice history, wrong answers, and daily streak on this device. Your language and state preferences remain intact.';

  @override
  String get resetProgressSuccessNotice =>
      'Local study progress has been reset.';

  @override
  String get aboutAppSectionTitle => 'About DriveReady India';

  @override
  String get emptyStateDefaultTitle => 'Nothing Here Yet';

  @override
  String get emptyStateDefaultSubtitle =>
      'Start learning or practicing to see your progress recorded locally on this device.';

  @override
  String get loadingMessage => 'Preparing offline study material...';

  @override
  String get rtoDisclaimer =>
      'Independent educational preparation app. Not affiliated with any RTO or government authority.';
}
