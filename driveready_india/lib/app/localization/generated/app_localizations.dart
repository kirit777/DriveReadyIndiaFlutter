import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'DriveReady India'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Learn. Practice. Pass.'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navPractice;

  /// No description provided for @navMockTest.
  ///
  /// In en, this message translates to:
  /// **'Mock Test'**
  String get navMockTest;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @offlineReadyBadge.
  ///
  /// In en, this message translates to:
  /// **'100% Offline Ready'**
  String get offlineReadyBadge;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @skipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipAction;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextAction;

  /// No description provided for @previousAction.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousAction;

  /// No description provided for @getStartedAction.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStartedAction;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Learn Indian Traffic Signs'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'Master mandatory, cautionary, and informatory road signs, traffic signals, and road markings with clear real-world explanations.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Practice Topic-Wise Questions'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Build confidence with curated Learner\'s Licence MCQs, instant feedback, detailed rule explanations, and smart bookmarks.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Take Realistic RTO Mock Tests'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Simulate computer-based Learner\'s Licence exams with timed sessions, question palettes, and detailed performance tracking.'**
  String get onboardingDesc3;

  /// No description provided for @setupStepBadge.
  ///
  /// In en, this message translates to:
  /// **'Personalize Your Prep'**
  String get setupStepBadge;

  /// No description provided for @selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get selectLanguageTitle;

  /// No description provided for @selectLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All traffic rules, signs, and practice tests are stored offline in your selected language.'**
  String get selectLanguageSubtitle;

  /// No description provided for @selectStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your State / UT'**
  String get selectStateTitle;

  /// No description provided for @selectStateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to configure RTO Learner\'s Licence rules and state-specific guidance.'**
  String get selectStateSubtitle;

  /// No description provided for @searchStateHint.
  ///
  /// In en, this message translates to:
  /// **'Search state or RTO code (e.g. Gujarat, GJ)...'**
  String get searchStateHint;

  /// No description provided for @completeSetupAction.
  ///
  /// In en, this message translates to:
  /// **'Complete Setup'**
  String get completeSetupAction;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get greetingEvening;

  /// No description provided for @dailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Learning Goal'**
  String get dailyGoalTitle;

  /// No description provided for @questionsTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal} questions today'**
  String questionsTodayLabel(int done, int goal);

  /// No description provided for @dayStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'{days} Day Streak'**
  String dayStreakLabel(int days);

  /// No description provided for @startMockTestTitle.
  ///
  /// In en, this message translates to:
  /// **'RTO Learner\'s Licence Mock Test'**
  String get startMockTestTitle;

  /// No description provided for @startMockTestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Timed computer-based practice exam tailored for {stateName}.'**
  String startMockTestSubtitle(String stateName);

  /// No description provided for @startMockTestAction.
  ///
  /// In en, this message translates to:
  /// **'Start Mock Test'**
  String get startMockTestAction;

  /// No description provided for @continueLearningTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get continueLearningTitle;

  /// No description provided for @recommendedNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended Next Step'**
  String get recommendedNextTitle;

  /// No description provided for @recommendedNewUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with Traffic Signs & Road Rules'**
  String get recommendedNewUserTitle;

  /// No description provided for @recommendedNewUserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your foundation with mandatory signs, signals, and right-of-way rules before taking a mock test.'**
  String get recommendedNewUserSubtitle;

  /// No description provided for @startLearningAction.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get startLearningAction;

  /// No description provided for @quickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccessTitle;

  /// No description provided for @quickTrafficSigns.
  ///
  /// In en, this message translates to:
  /// **'Traffic Signs'**
  String get quickTrafficSigns;

  /// No description provided for @quickTrafficSignsSub.
  ///
  /// In en, this message translates to:
  /// **'Visual sign library'**
  String get quickTrafficSignsSub;

  /// No description provided for @quickPractice.
  ///
  /// In en, this message translates to:
  /// **'Topic Practice'**
  String get quickPractice;

  /// No description provided for @quickPracticeSub.
  ///
  /// In en, this message translates to:
  /// **'MCQs with explanations'**
  String get quickPracticeSub;

  /// No description provided for @quickMockExam.
  ///
  /// In en, this message translates to:
  /// **'Mock Exam'**
  String get quickMockExam;

  /// No description provided for @quickMockExamSub.
  ///
  /// In en, this message translates to:
  /// **'Timed RTO simulation'**
  String get quickMockExamSub;

  /// No description provided for @quickRtoGuide.
  ///
  /// In en, this message translates to:
  /// **'RTO Guide'**
  String get quickRtoGuide;

  /// No description provided for @quickRtoGuideSub.
  ///
  /// In en, this message translates to:
  /// **'Application checklist'**
  String get quickRtoGuideSub;

  /// No description provided for @yourProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgressTitle;

  /// No description provided for @viewAnalyticsAction.
  ///
  /// In en, this message translates to:
  /// **'View Analytics'**
  String get viewAnalyticsAction;

  /// No description provided for @statLearningProgress.
  ///
  /// In en, this message translates to:
  /// **'Learning Progress'**
  String get statLearningProgress;

  /// No description provided for @statQuestionsAttempted.
  ///
  /// In en, this message translates to:
  /// **'Questions Attempted'**
  String get statQuestionsAttempted;

  /// No description provided for @statAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get statAccuracy;

  /// No description provided for @statMockTests.
  ///
  /// In en, this message translates to:
  /// **'Mock Tests Done'**
  String get statMockTests;

  /// No description provided for @latestTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest Test Result'**
  String get latestTestTitle;

  /// No description provided for @noTestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Mock Tests Taken Yet'**
  String get noTestsEmptyTitle;

  /// No description provided for @noTestsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take your first timed Learner\'s Licence simulation to see your score and readiness locally.'**
  String get noTestsEmptySubtitle;

  /// No description provided for @recentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivityTitle;

  /// No description provided for @noActivityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Recent Activity'**
  String get noActivityEmptyTitle;

  /// No description provided for @noActivityEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your completed lessons, practice sessions, and mock tests will appear here automatically.'**
  String get noActivityEmptySubtitle;

  /// No description provided for @learningCentreTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning Centre'**
  String get learningCentreTitle;

  /// No description provided for @searchTopicsHint.
  ///
  /// In en, this message translates to:
  /// **'Search traffic rules, signals, markings...'**
  String get searchTopicsHint;

  /// No description provided for @trafficSignExplorerTitle.
  ///
  /// In en, this message translates to:
  /// **'Traffic Sign Explorer'**
  String get trafficSignExplorerTitle;

  /// No description provided for @trafficSignExplorerSub.
  ///
  /// In en, this message translates to:
  /// **'40 IRC:67 road signs with meanings & flashcards'**
  String get trafficSignExplorerSub;

  /// No description provided for @openSignLibraryAction.
  ///
  /// In en, this message translates to:
  /// **'Explore Signs'**
  String get openSignLibraryAction;

  /// No description provided for @flashcardModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardModeTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterMandatory.
  ///
  /// In en, this message translates to:
  /// **'Mandatory'**
  String get filterMandatory;

  /// No description provided for @filterCautionary.
  ///
  /// In en, this message translates to:
  /// **'Cautionary'**
  String get filterCautionary;

  /// No description provided for @filterInformatory.
  ///
  /// In en, this message translates to:
  /// **'Informatory'**
  String get filterInformatory;

  /// No description provided for @filterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get filterFavorites;

  /// No description provided for @searchSignsHint.
  ///
  /// In en, this message translates to:
  /// **'Search road sign name, code, or meaning...'**
  String get searchSignsHint;

  /// No description provided for @signMeaningLabel.
  ///
  /// In en, this message translates to:
  /// **'Official Meaning'**
  String get signMeaningLabel;

  /// No description provided for @signExplanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Real-World Driving Rule'**
  String get signExplanationLabel;

  /// No description provided for @markLessonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark Lesson Completed'**
  String get markLessonCompleted;

  /// No description provided for @lessonCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get lessonCompletedBadge;

  /// No description provided for @examplesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Practical Examples'**
  String get examplesSectionTitle;

  /// No description provided for @importantRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'Important RTO Exam Note'**
  String get importantRuleTitle;

  /// No description provided for @relatedQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Related Practice Questions'**
  String get relatedQuestionsTitle;

  /// No description provided for @revealAnswerAction.
  ///
  /// In en, this message translates to:
  /// **'Show Answer'**
  String get revealAnswerAction;

  /// No description provided for @hideAnswerAction.
  ///
  /// In en, this message translates to:
  /// **'Hide Answer'**
  String get hideAnswerAction;

  /// No description provided for @tapToFlipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap card to reveal meaning'**
  String get tapToFlipHint;

  /// No description provided for @shuffleAction.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get shuffleAction;

  /// No description provided for @noMatchingSignsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Matching Traffic Signs'**
  String get noMatchingSignsTitle;

  /// No description provided for @noMatchingSignsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search query or switching the category filter.'**
  String get noMatchingSignsSubtitle;

  /// No description provided for @noMatchingTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Matching Topics'**
  String get noMatchingTopicsTitle;

  /// No description provided for @noMatchingTopicsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try searching with another traffic rule keyword.'**
  String get noMatchingTopicsSubtitle;

  /// No description provided for @practiceCentreTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Centre'**
  String get practiceCentreTitle;

  /// No description provided for @randomPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Random MCQ Practice'**
  String get randomPracticeTitle;

  /// No description provided for @randomPracticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mix questions across all Indian traffic rules and road signs.'**
  String get randomPracticeSubtitle;

  /// No description provided for @questionCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Session Length'**
  String get questionCountLabel;

  /// No description provided for @startRandomPracticeAction.
  ///
  /// In en, this message translates to:
  /// **'Start Random Practice'**
  String get startRandomPracticeAction;

  /// No description provided for @smartRevisionSetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Focused Review Sets'**
  String get smartRevisionSetsTitle;

  /// No description provided for @wrongAnswersSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong-Answer Notebook'**
  String get wrongAnswersSetTitle;

  /// No description provided for @bookmarkedSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked Questions'**
  String get bookmarkedSetTitle;

  /// No description provided for @topicWisePracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic-Wise Practice'**
  String get topicWisePracticeTitle;

  /// No description provided for @recentPracticeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Practice Sessions'**
  String get recentPracticeHistoryTitle;

  /// No description provided for @noPracticeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No Practice Sessions Yet'**
  String get noPracticeHistoryTitle;

  /// No description provided for @noPracticeHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete a topic-wise or random MCQ session to track your accuracy locally.'**
  String get noPracticeHistorySubtitle;

  /// No description provided for @questionProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgressLabel(int current, int total);

  /// No description provided for @correctFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer'**
  String get correctFeedbackTitle;

  /// No description provided for @incorrectFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Answer'**
  String get incorrectFeedbackTitle;

  /// No description provided for @explanationHeading.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationHeading;

  /// No description provided for @finishSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Finish Session'**
  String get finishSessionAction;

  /// No description provided for @practiceSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Summary'**
  String get practiceSummaryTitle;

  /// No description provided for @correctCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correctCountLabel;

  /// No description provided for @incorrectCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrectCountLabel;

  /// No description provided for @skippedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skippedCountLabel;

  /// No description provided for @retryIncorrectAction.
  ///
  /// In en, this message translates to:
  /// **'Retry Incorrect ({count})'**
  String retryIncorrectAction(int count);

  /// No description provided for @practiceAgainAction.
  ///
  /// In en, this message translates to:
  /// **'Practice Again'**
  String get practiceAgainAction;

  /// No description provided for @backToPracticeAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Practice'**
  String get backToPracticeAction;

  /// No description provided for @answerReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer Review'**
  String get answerReviewTitle;

  /// No description provided for @mockTestHubTitle.
  ///
  /// In en, this message translates to:
  /// **'RTO Mock Test'**
  String get mockTestHubTitle;

  /// No description provided for @customSimulationBadge.
  ///
  /// In en, this message translates to:
  /// **'Customizable Practice Simulation'**
  String get customSimulationBadge;

  /// No description provided for @examSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure Simulation Settings'**
  String get examSettingsTitle;

  /// No description provided for @examDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Limit'**
  String get examDurationLabel;

  /// No description provided for @passingBenchmarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Passing Benchmark'**
  String get passingBenchmarkLabel;

  /// No description provided for @ungradedPracticeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ungraded'**
  String get ungradedPracticeLabel;

  /// No description provided for @examInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Examination Instructions'**
  String get examInstructionsTitle;

  /// No description provided for @examInstruction1.
  ///
  /// In en, this message translates to:
  /// **'Questions and answer choices are randomized offline for each attempt.'**
  String get examInstruction1;

  /// No description provided for @examInstruction2.
  ///
  /// In en, this message translates to:
  /// **'Use the Question Palette to jump between questions or mark doubts for review.'**
  String get examInstruction2;

  /// No description provided for @examInstruction3.
  ///
  /// In en, this message translates to:
  /// **'Your test submits automatically if the countdown timer reaches 00:00.'**
  String get examInstruction3;

  /// No description provided for @examInstruction4.
  ///
  /// In en, this message translates to:
  /// **'All scores and history are calculated and stored privately on your device.'**
  String get examInstruction4;

  /// No description provided for @markForReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Mark for Review'**
  String get markForReviewAction;

  /// No description provided for @markedForReviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get markedForReviewLabel;

  /// No description provided for @clearAnswerAction.
  ///
  /// In en, this message translates to:
  /// **'Clear Answer'**
  String get clearAnswerAction;

  /// No description provided for @questionPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Question Palette'**
  String get questionPaletteTitle;

  /// No description provided for @answeredLegend.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answeredLegend;

  /// No description provided for @unansweredLegend.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unansweredLegend;

  /// No description provided for @reviewLegend.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewLegend;

  /// No description provided for @submitExamAction.
  ///
  /// In en, this message translates to:
  /// **'Submit Test'**
  String get submitExamAction;

  /// No description provided for @submitExamConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Mock Test?'**
  String get submitExamConfirmTitle;

  /// No description provided for @submitExamConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Review your attempt summary before submitting. Unanswered questions receive zero marks.'**
  String get submitExamConfirmBody;

  /// No description provided for @confirmSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm Submit'**
  String get confirmSubmitAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @leaveExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave Active Exam?'**
  String get leaveExamTitle;

  /// No description provided for @leaveExamBody.
  ///
  /// In en, this message translates to:
  /// **'Your current mock test answers will not be saved if you exit now.'**
  String get leaveExamBody;

  /// No description provided for @leaveExamAction.
  ///
  /// In en, this message translates to:
  /// **'Exit Exam'**
  String get leaveExamAction;

  /// No description provided for @stayInExamAction.
  ///
  /// In en, this message translates to:
  /// **'Continue Exam'**
  String get stayInExamAction;

  /// No description provided for @autoSubmittedNotice.
  ///
  /// In en, this message translates to:
  /// **'Time expired — test submitted automatically.'**
  String get autoSubmittedNotice;

  /// No description provided for @mockResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock Test Result'**
  String get mockResultTitle;

  /// No description provided for @passedStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Benchmark Cleared'**
  String get passedStatusLabel;

  /// No description provided for @failedStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Below Benchmark'**
  String get failedStatusLabel;

  /// No description provided for @simulationCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Simulation Completed'**
  String get simulationCompletedLabel;

  /// No description provided for @timeTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get timeTakenLabel;

  /// No description provided for @takeAnotherMockAction.
  ///
  /// In en, this message translates to:
  /// **'Take Another Mock Test'**
  String get takeAnotherMockAction;

  /// No description provided for @backToMockHubAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Mock Test'**
  String get backToMockHubAction;

  /// No description provided for @topicPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic-Wise Performance'**
  String get topicPerformanceTitle;

  /// No description provided for @shareResultAction.
  ///
  /// In en, this message translates to:
  /// **'Share Summary'**
  String get shareResultAction;

  /// No description provided for @resultCopiedNotice.
  ///
  /// In en, this message translates to:
  /// **'Test result summary copied to clipboard.'**
  String get resultCopiedNotice;

  /// No description provided for @analyticsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress & Analytics'**
  String get analyticsScreenTitle;

  /// No description provided for @totalTestsAttemptedLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Tests'**
  String get totalTestsAttemptedLabel;

  /// No description provided for @averageMockScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg Mock Score'**
  String get averageMockScoreLabel;

  /// No description provided for @performanceTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock Test Score Trend'**
  String get performanceTrendTitle;

  /// No description provided for @dailyActivityChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days Activity'**
  String get dailyActivityChartTitle;

  /// No description provided for @weakTopicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Topics to Strengthen'**
  String get weakTopicsTitle;

  /// No description provided for @noWeakTopicsNotice.
  ///
  /// In en, this message translates to:
  /// **'No weak topics detected yet. Keep practicing to build detailed topic insights.'**
  String get noWeakTopicsNotice;

  /// No description provided for @topicAccuracyTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic-Wise Accuracy'**
  String get topicAccuracyTitle;

  /// No description provided for @testHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Test History'**
  String get testHistoryTitle;

  /// No description provided for @practiceWeakTopicAction.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceWeakTopicAction;

  /// No description provided for @dailyChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallengeTitle;

  /// No description provided for @dailyChallengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'5 curated offline questions generated for today.'**
  String get dailyChallengeSubtitle;

  /// No description provided for @startDailyChallengeAction.
  ///
  /// In en, this message translates to:
  /// **'Start Today\'s Challenge'**
  String get startDailyChallengeAction;

  /// No description provided for @challengeCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed Today'**
  String get challengeCompletedBadge;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Milestones'**
  String get achievementsTitle;

  /// No description provided for @bookmarksNotebookTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks & Notebook'**
  String get bookmarksNotebookTitle;

  /// No description provided for @savedSignsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Signs'**
  String get savedSignsTabLabel;

  /// No description provided for @practiceAllAction.
  ///
  /// In en, this message translates to:
  /// **'Practice All ({count})'**
  String practiceAllAction(int count);

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @noWrongQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong-Answer Notebook is Clear'**
  String get noWrongQuestionsTitle;

  /// No description provided for @noWrongQuestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions you miss during practice or mock tests are saved here automatically for revision.'**
  String get noWrongQuestionsSubtitle;

  /// No description provided for @noBookmarkedQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Bookmarked Questions'**
  String get noBookmarkedQuestionsTitle;

  /// No description provided for @noBookmarkedQuestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any practice question to save it here.'**
  String get noBookmarkedQuestionsSubtitle;

  /// No description provided for @noSavedSignsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Saved Traffic Signs'**
  String get noSavedSignsTitle;

  /// No description provided for @noSavedSignsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any traffic sign to build your personal quick-reference list.'**
  String get noSavedSignsSubtitle;

  /// No description provided for @quickRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Revision'**
  String get quickRevisionTitle;

  /// No description provided for @preExamModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pre-Exam Readiness Drill'**
  String get preExamModeTitle;

  /// No description provided for @preExamModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rapid 10-question mixed revision covering signs, signals, and right-of-way.'**
  String get preExamModeSubtitle;

  /// No description provided for @startPreExamDrillAction.
  ///
  /// In en, this message translates to:
  /// **'Start 10-Q Pre-Exam Drill'**
  String get startPreExamDrillAction;

  /// No description provided for @quick5DrillAction.
  ///
  /// In en, this message translates to:
  /// **'Quick 5-Q Sprint'**
  String get quick5DrillAction;

  /// No description provided for @goldenTrafficRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Essential Traffic Rules'**
  String get goldenTrafficRulesTitle;

  /// No description provided for @roadSafetyRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Key Road Safety Rules'**
  String get roadSafetyRulesTitle;

  /// No description provided for @frequentlyPractisedTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently Practised Questions'**
  String get frequentlyPractisedTitle;

  /// No description provided for @masteredLabel.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get masteredLabel;

  /// No description provided for @stillLearningLabel.
  ///
  /// In en, this message translates to:
  /// **'Review Again'**
  String get stillLearningLabel;

  /// No description provided for @rtoGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'RTO Application Guide'**
  String get rtoGuideTitle;

  /// No description provided for @rtoGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learner\'s Licence documents, application workflow, and official portals.'**
  String get rtoGuideSubtitle;

  /// No description provided for @lastVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last verified: December 2026'**
  String get lastVerifiedLabel;

  /// No description provided for @rtoInfoChangeNotice.
  ///
  /// In en, this message translates to:
  /// **'Government fees, document rules, and contactless test eligibility may change per MoRTH / State Transport notifications. This app provides educational guidance only and does not submit applications or book RTO appointments.'**
  String get rtoInfoChangeNotice;

  /// No description provided for @requiredDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Required Documents'**
  String get requiredDocumentsTitle;

  /// No description provided for @applicationStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learner\'s Licence Application Steps'**
  String get applicationStepsTitle;

  /// No description provided for @importantInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Eligibility & Rules'**
  String get importantInstructionsTitle;

  /// No description provided for @examChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Preparation Checklist'**
  String get examChecklistTitle;

  /// No description provided for @officialPortalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Official Government Portals (Requires Internet)'**
  String get officialPortalsTitle;

  /// No description provided for @openPortalAction.
  ///
  /// In en, this message translates to:
  /// **'Open Portal'**
  String get openPortalAction;

  /// No description provided for @linkCopiedOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Browser unavailable or offline. Portal URL copied to clipboard.'**
  String get linkCopiedOfflineNotice;

  /// No description provided for @listenAloudAction.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenAloudAction;

  /// No description provided for @stopListeningAction.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListeningAction;

  /// No description provided for @offlineStorageStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Content Integrity'**
  String get offlineStorageStatusTitle;

  /// No description provided for @profileScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileScreenTitle;

  /// No description provided for @studyPreferencesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Study & Region Preferences'**
  String get studyPreferencesSectionTitle;

  /// No description provided for @appearanceSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Feedback'**
  String get appearanceSectionTitle;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeModeLabel;

  /// No description provided for @themeSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystemLabel;

  /// No description provided for @themeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLightLabel;

  /// No description provided for @themeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDarkLabel;

  /// No description provided for @hapticsFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticsFeedbackLabel;

  /// No description provided for @hapticsFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tactile feedback on answer selection and navigation'**
  String get hapticsFeedbackSubtitle;

  /// No description provided for @dataPrivacySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Storage & Data'**
  String get dataPrivacySectionTitle;

  /// No description provided for @resetProgressAction.
  ///
  /// In en, this message translates to:
  /// **'Reset Local Progress'**
  String get resetProgressAction;

  /// No description provided for @resetProgressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear completed lessons, attempts, notebook items, and history'**
  String get resetProgressSubtitle;

  /// No description provided for @resetProgressConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset All Local Progress?'**
  String get resetProgressConfirmTitle;

  /// No description provided for @resetProgressConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your completed lessons, mock & practice history, wrong answers, and daily streak on this device. Your language and state preferences remain intact.'**
  String get resetProgressConfirmBody;

  /// No description provided for @resetProgressSuccessNotice.
  ///
  /// In en, this message translates to:
  /// **'Local study progress has been reset.'**
  String get resetProgressSuccessNotice;

  /// No description provided for @aboutAppSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'About DriveReady India'**
  String get aboutAppSectionTitle;

  /// No description provided for @emptyStateDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing Here Yet'**
  String get emptyStateDefaultTitle;

  /// No description provided for @emptyStateDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start learning or practicing to see your progress recorded locally on this device.'**
  String get emptyStateDefaultSubtitle;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Preparing offline study material...'**
  String get loadingMessage;

  /// No description provided for @rtoDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Independent educational preparation app. Not affiliated with any RTO or government authority.'**
  String get rtoDisclaimer;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
