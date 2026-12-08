// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'DriveReady India';

  @override
  String get appTagline => 'सीखें. अभ्यास करें. पास हों.';

  @override
  String get navHome => 'होम';

  @override
  String get navLearn => 'सीखें';

  @override
  String get navPractice => 'अभ्यास';

  @override
  String get navMockTest => 'मॉक टेस्ट';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get offlineReadyBadge => '100% ऑफ़लाइन उपलब्ध';

  @override
  String get continueAction => 'आगे बढ़ें';

  @override
  String get skipAction => 'छोड़ें';

  @override
  String get nextAction => 'अगला';

  @override
  String get previousAction => 'पिछला';

  @override
  String get getStartedAction => 'शुरू करें';

  @override
  String get onboardingTitle1 => 'भारतीय यातायात संकेत सीखें';

  @override
  String get onboardingDesc1 =>
      'अनिवार्य, चेतावनी और सूचनात्मक सड़क संकेतों, ट्रैफ़िक सिग्नल और सड़क चिह्नों को स्पष्ट उदाहरणों के साथ समझें।';

  @override
  String get onboardingTitle2 => 'विषय-वार प्रश्नों का अभ्यास करें';

  @override
  String get onboardingDesc2 =>
      'लर्नर लाइसेंस के महत्वपूर्ण प्रश्नों, त्वरित उत्तर जांच, विस्तृत व्याख्या और बुकमार्क के साथ तैयारी मजबूत करें।';

  @override
  String get onboardingTitle3 => 'वास्तविक RTO मॉक टेस्ट दें';

  @override
  String get onboardingDesc3 =>
      'टाइमर, प्रश्न पैलेट और विस्तृत परिणाम विश्लेषण के साथ कंप्यूटर-आधारित लर्नर लाइसेंस परीक्षा का अभ्यास करें।';

  @override
  String get setupStepBadge => 'अपनी तैयारी चुनें';

  @override
  String get selectLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get selectLanguageSubtitle =>
      'सभी यातायात नियम, सड़क संकेत और अभ्यास प्रश्न आपकी चुनी हुई भाषा में ऑफ़लाइन उपलब्ध हैं।';

  @override
  String get selectStateTitle => 'अपना राज्य / केंद्र शासित प्रदेश चुनें';

  @override
  String get selectStateSubtitle =>
      'RTO लर्नर लाइसेंस नियमों और राज्य-विशिष्ट मार्गदर्शन के लिए उपयोग किया जाता है।';

  @override
  String get searchStateHint => 'राज्य या RTO कोड खोजें (जैसे Gujarat, GJ)...';

  @override
  String get completeSetupAction => 'सेटअप पूरा करें';

  @override
  String get greetingMorning => 'सुप्रभात';

  @override
  String get greetingAfternoon => 'नमस्कार';

  @override
  String get greetingEvening => 'शुभ संध्या';

  @override
  String get dailyGoalTitle => 'दैनिक अध्ययन लक्ष्य';

  @override
  String questionsTodayLabel(int done, int goal) {
    return 'आज $done / $goal प्रश्न पूरे किए';
  }

  @override
  String dayStreakLabel(int days) {
    return '$days दिन की स्ट्रीक';
  }

  @override
  String get startMockTestTitle => 'RTO लर्नर लाइसेंस मॉक टेस्ट';

  @override
  String startMockTestSubtitle(String stateName) {
    return '$stateName के लिए समय-बद्ध कंप्यूटर आधारित अभ्यास परीक्षा।';
  }

  @override
  String get startMockTestAction => 'मॉक टेस्ट शुरू करें';

  @override
  String get continueLearningTitle => 'सीखना जारी रखें';

  @override
  String get recommendedNextTitle => 'अगला सुझाव';

  @override
  String get recommendedNewUserTitle =>
      'यातायात संकेत और सड़क नियमों से शुरुआत करें';

  @override
  String get recommendedNewUserSubtitle =>
      'मॉक टेस्ट देने से पहले अनिवार्य संकेत, सिग्नल और राइट-ऑफ-वे नियम समझें।';

  @override
  String get startLearningAction => 'सीखना शुरू करें';

  @override
  String get quickAccessTitle => 'त्वरित विकल्प';

  @override
  String get quickTrafficSigns => 'यातायात संकेत';

  @override
  String get quickTrafficSignsSub => 'संकेत लाइब्रेरी';

  @override
  String get quickPractice => 'विषय अभ्यास';

  @override
  String get quickPracticeSub => 'व्याख्या सहित प्रश्न';

  @override
  String get quickMockExam => 'मॉक परीक्षा';

  @override
  String get quickMockExamSub => 'समय-बद्ध RTO अभ्यास';

  @override
  String get quickRtoGuide => 'RTO गाइड';

  @override
  String get quickRtoGuideSub => 'आवेदन चेकलिस्ट';

  @override
  String get yourProgressTitle => 'आपकी प्रगति';

  @override
  String get viewAnalyticsAction => 'विश्लेषण देखें';

  @override
  String get statLearningProgress => 'अध्ययन प्रगति';

  @override
  String get statQuestionsAttempted => 'हल किए गए प्रश्न';

  @override
  String get statAccuracy => 'सटीकता';

  @override
  String get statMockTests => 'मॉक टेस्ट पूरे';

  @override
  String get latestTestTitle => 'नवीनतम टेस्ट परिणाम';

  @override
  String get noTestsEmptyTitle => 'अभी कोई मॉक टेस्ट नहीं दिया गया';

  @override
  String get noTestsEmptySubtitle =>
      'अपना स्कोर और तैयारी देखने के लिए पहला समय-बद्ध लर्नर लाइसेंस मॉक टेस्ट दें।';

  @override
  String get recentActivityTitle => 'हाल की गतिविधि';

  @override
  String get noActivityEmptyTitle => 'कोई हालिया गतिविधि नहीं';

  @override
  String get noActivityEmptySubtitle =>
      'आपके पूरे किए गए पाठ, अभ्यास सत्र और मॉक टेस्ट यहाँ अपने आप दिखाई देंगे।';

  @override
  String get learningCentreTitle => 'अध्ययन केंद्र';

  @override
  String get searchTopicsHint => 'यातायात नियम, सिग्नल, रोड मार्किंग खोजें...';

  @override
  String get trafficSignExplorerTitle => 'ट्रैफ़िक साइन एक्सप्लोरर';

  @override
  String get trafficSignExplorerSub =>
      'अर्थ और फ़्लैशकार्ड सहित 40 भारतीय सड़क संकेत';

  @override
  String get openSignLibraryAction => 'संकेत देखें';

  @override
  String get flashcardModeTitle => 'फ़्लैशकार्ड';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterMandatory => 'अनिवार्य';

  @override
  String get filterCautionary => 'चेतावनी';

  @override
  String get filterInformatory => 'सूचनात्मक';

  @override
  String get filterFavorites => 'पसंदीदा';

  @override
  String get searchSignsHint => 'सड़क संकेत का नाम, कोड या अर्थ खोजें...';

  @override
  String get signMeaningLabel => 'आधिकारिक अर्थ';

  @override
  String get signExplanationLabel => 'व्यावहारिक ड्राइविंग नियम';

  @override
  String get markLessonCompleted => 'पाठ पूरा चिह्नित करें';

  @override
  String get lessonCompletedBadge => 'पूर्ण';

  @override
  String get examplesSectionTitle => 'व्यावहारिक उदाहरण';

  @override
  String get importantRuleTitle => 'महत्वपूर्ण RTO परीक्षा नोट';

  @override
  String get relatedQuestionsTitle => 'संबंधित अभ्यास प्रश्न';

  @override
  String get revealAnswerAction => 'उत्तर देखें';

  @override
  String get hideAnswerAction => 'उत्तर छिपाएँ';

  @override
  String get tapToFlipHint => 'अर्थ देखने के लिए कार्ड पर टैप करें';

  @override
  String get shuffleAction => 'क्रम बदलें';

  @override
  String get noMatchingSignsTitle => 'कोई मिलता-जुलता संकेत नहीं मिला';

  @override
  String get noMatchingSignsSubtitle =>
      'खोज शब्द हटाएँ या श्रेणी फ़िल्टर बदलें।';

  @override
  String get noMatchingTopicsTitle => 'कोई विषय नहीं मिला';

  @override
  String get noMatchingTopicsSubtitle =>
      'किसी अन्य यातायात नियम शब्द से खोजें।';

  @override
  String get practiceCentreTitle => 'अभ्यास केंद्र';

  @override
  String get randomPracticeTitle => 'रैंडम MCQ अभ्यास';

  @override
  String get randomPracticeSubtitle =>
      'सभी भारतीय यातायात नियमों और सड़क संकेतों के मिश्रित प्रश्न हल करें।';

  @override
  String get questionCountLabel => 'प्रश्नों की संख्या';

  @override
  String get startRandomPracticeAction => 'रैंडम अभ्यास शुरू करें';

  @override
  String get smartRevisionSetsTitle => 'विशेष रिवीजन सेट';

  @override
  String get wrongAnswersSetTitle => 'गलत उत्तर नोटबुक';

  @override
  String get bookmarkedSetTitle => 'बुकमार्क किए गए प्रश्न';

  @override
  String get topicWisePracticeTitle => 'विषय-वार अभ्यास';

  @override
  String get recentPracticeHistoryTitle => 'हाल के अभ्यास सत्र';

  @override
  String get noPracticeHistoryTitle => 'अभी कोई अभ्यास सत्र नहीं';

  @override
  String get noPracticeHistorySubtitle =>
      'अपनी सटीकता ट्रैक करने के लिए विषय-वार या रैंडम अभ्यास पूरा करें।';

  @override
  String questionProgressLabel(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get correctFeedbackTitle => 'सही उत्तर';

  @override
  String get incorrectFeedbackTitle => 'गलत उत्तर';

  @override
  String get explanationHeading => 'व्याख्या';

  @override
  String get finishSessionAction => 'सत्र समाप्त करें';

  @override
  String get practiceSummaryTitle => 'अभ्यास सारांश';

  @override
  String get correctCountLabel => 'सही';

  @override
  String get incorrectCountLabel => 'गलत';

  @override
  String get skippedCountLabel => 'छोड़े गए';

  @override
  String retryIncorrectAction(int count) {
    return 'गलत प्रश्न दोहराएँ ($count)';
  }

  @override
  String get practiceAgainAction => 'फिर से अभ्यास करें';

  @override
  String get backToPracticeAction => 'अभ्यास केंद्र पर लौटें';

  @override
  String get answerReviewTitle => 'उत्तर समीक्षा';

  @override
  String get mockTestHubTitle => 'RTO मॉक टेस्ट';

  @override
  String get customSimulationBadge => 'अनुकूलन योग्य अभ्यास सिमुलेशन';

  @override
  String get examSettingsTitle => 'सिमुलेशन सेटिंग्स चुनें';

  @override
  String get examDurationLabel => 'समय सीमा';

  @override
  String get passingBenchmarkLabel => 'उत्तीर्ण मानदंड';

  @override
  String get ungradedPracticeLabel => 'बिना ग्रेड';

  @override
  String get examInstructionsTitle => 'परीक्षा निर्देश';

  @override
  String get examInstruction1 =>
      'प्रत्येक प्रयास के लिए प्रश्न और उत्तर विकल्प ऑफ़लाइन रैंडम किए जाते हैं।';

  @override
  String get examInstruction2 =>
      'प्रश्नों पर जाने या समीक्षा के लिए चिह्नित करने हेतु प्रश्न पैलेट का उपयोग करें।';

  @override
  String get examInstruction3 =>
      'काउंटडाउन टाइमर 00:00 होने पर परीक्षा स्वतः सबमिट हो जाएगी।';

  @override
  String get examInstruction4 =>
      'सभी स्कोर और इतिहास आपके डिवाइस पर सुरक्षित रूप से सहेजे जाते हैं।';

  @override
  String get markForReviewAction => 'समीक्षा के लिए चिह्नित करें';

  @override
  String get markedForReviewLabel => 'चिह्नित';

  @override
  String get clearAnswerAction => 'उत्तर हटाएँ';

  @override
  String get questionPaletteTitle => 'प्रश्न पैलेट';

  @override
  String get answeredLegend => 'उत्तरित';

  @override
  String get unansweredLegend => 'अनुत्तरित';

  @override
  String get reviewLegend => 'समीक्षा';

  @override
  String get submitExamAction => 'टेस्ट सबमिट करें';

  @override
  String get submitExamConfirmTitle => 'मॉक टेस्ट सबमिट करें?';

  @override
  String get submitExamConfirmBody =>
      'सबमिट करने से पहले अपने प्रयास का सारांश जाँच लें। अनुत्तरित प्रश्नों को शून्य अंक मिलेंगे।';

  @override
  String get confirmSubmitAction => 'सबमिट करें';

  @override
  String get cancelAction => 'रद्द करें';

  @override
  String get leaveExamTitle => 'परीक्षा छोड़ें?';

  @override
  String get leaveExamBody =>
      'यदि आप अभी बाहर निकलते हैं तो आपके वर्तमान उत्तर सहेजे नहीं जाएंगे।';

  @override
  String get leaveExamAction => 'परीक्षा छोड़ें';

  @override
  String get stayInExamAction => 'परीक्षा जारी रखें';

  @override
  String get autoSubmittedNotice =>
      'समय समाप्त — परीक्षा स्वतः सबमिट कर दी गई।';

  @override
  String get mockResultTitle => 'मॉक टेस्ट परिणाम';

  @override
  String get passedStatusLabel => 'मानदंड उत्तीर्ण';

  @override
  String get failedStatusLabel => 'मानदंड से कम';

  @override
  String get simulationCompletedLabel => 'सिमुलेशन पूर्ण';

  @override
  String get timeTakenLabel => 'लिया गया समय';

  @override
  String get takeAnotherMockAction => 'एक और मॉक टेस्ट दें';

  @override
  String get backToMockHubAction => 'मॉक टेस्ट पर लौटें';

  @override
  String get topicPerformanceTitle => 'विषय-वार प्रदर्शन';

  @override
  String get shareResultAction => 'परिणाम साझा करें';

  @override
  String get resultCopiedNotice =>
      'टेस्ट परिणाम सारांश क्लिपबोर्ड पर कॉपी हो गया।';

  @override
  String get analyticsScreenTitle => 'प्रगति और विश्लेषण';

  @override
  String get totalTestsAttemptedLabel => 'कुल टेस्ट';

  @override
  String get averageMockScoreLabel => 'औसत मॉक स्कोर';

  @override
  String get performanceTrendTitle => 'मॉक टेस्ट स्कोर रुझान';

  @override
  String get dailyActivityChartTitle => 'पिछले 7 दिनों की गतिविधि';

  @override
  String get weakTopicsTitle => 'सुधार योग्य विषय';

  @override
  String get noWeakTopicsNotice =>
      'अभी कोई कमज़ोर विषय नहीं मिला। विस्तृत विश्लेषण के लिए अभ्यास जारी रखें।';

  @override
  String get topicAccuracyTitle => 'विषय-वार सटीकता';

  @override
  String get testHistoryTitle => 'संपूर्ण टेस्ट इतिहास';

  @override
  String get practiceWeakTopicAction => 'अभ्यास';

  @override
  String get dailyChallengeTitle => 'दैनिक चुनौती';

  @override
  String get dailyChallengeSubtitle => 'आज के लिए चुने गए 5 ऑफ़लाइन प्रश्न।';

  @override
  String get startDailyChallengeAction => 'आज की चुनौती शुरू करें';

  @override
  String get challengeCompletedBadge => 'आज पूर्ण';

  @override
  String get achievementsTitle => 'स्थानीय उपलब्धियाँ';

  @override
  String get bookmarksNotebookTitle => 'बुकमार्क और नोटबुक';

  @override
  String get savedSignsTabLabel => 'सहेजे गए संकेत';

  @override
  String practiceAllAction(int count) {
    return 'सभी का अभ्यास करें ($count)';
  }

  @override
  String get removeAction => 'हटाएँ';

  @override
  String get noWrongQuestionsTitle => 'गलत उत्तर नोटबुक खाली है';

  @override
  String get noWrongQuestionsSubtitle =>
      'अभ्यास या मॉक टेस्ट में गलत हुए प्रश्न पुनरावृत्ति के लिए यहाँ स्वतः सहेजे जाते हैं।';

  @override
  String get noBookmarkedQuestionsTitle => 'कोई बुकमार्क प्रश्न नहीं';

  @override
  String get noBookmarkedQuestionsSubtitle =>
      'किसी भी प्रश्न को सहेजने के लिए बुकमार्क आइकन पर टैप करें।';

  @override
  String get noSavedSignsTitle => 'कोई सहेजा गया संकेत नहीं';

  @override
  String get noSavedSignsSubtitle =>
      'त्वरित संदर्भ सूची बनाने के लिए किसी भी सड़क संकेत पर हृदय आइकन दबाएँ।';

  @override
  String get quickRevisionTitle => 'त्वरित रिवीजन';

  @override
  String get preExamModeTitle => 'परीक्षा-पूर्व तैयारी ड्रिल';

  @override
  String get preExamModeSubtitle =>
      'संकेत, सिग्नल और नियमों का तेज़ 10-प्रश्न रिवीजन।';

  @override
  String get startPreExamDrillAction =>
      '10-प्रश्न प्री-एग्ज़ाम ड्रिल शुरू करें';

  @override
  String get quick5DrillAction => 'त्वरित 5-प्रश्न स्प्रिंट';

  @override
  String get goldenTrafficRulesTitle => 'महत्वपूर्ण यातायात नियम';

  @override
  String get roadSafetyRulesTitle => 'प्रमुख सड़क सुरक्षा नियम';

  @override
  String get frequentlyPractisedTitle => 'अक्सर अभ्यास किए गए प्रश्न';

  @override
  String get masteredLabel => 'याद हो गया';

  @override
  String get stillLearningLabel => 'दोबारा देखें';

  @override
  String get rtoGuideTitle => 'RTO आवेदन मार्गदर्शिका';

  @override
  String get rtoGuideSubtitle =>
      'लर्नर लाइसेंस दस्तावेज़, आवेदन प्रक्रिया और आधिकारिक वेबसाइटें।';

  @override
  String get lastVerifiedLabel => 'अंतिम सत्यापन: दिसंबर 2026';

  @override
  String get rtoInfoChangeNotice =>
      'सरकारी शुल्क, दस्तावेज़ नियम और ऑनलाइन टेस्ट पात्रता MoRTH / राज्य परिवहन अधिसूचनाओं के अनुसार बदल सकते हैं। यह ऐप केवल शैक्षिक मार्गदर्शन प्रदान करता है और आवेदन जमा या अपॉइंटमेंट बुक नहीं करता।';

  @override
  String get requiredDocumentsTitle => 'आवश्यक दस्तावेज़';

  @override
  String get applicationStepsTitle => 'लर्नर लाइसेंस आवेदन चरण';

  @override
  String get importantInstructionsTitle => 'महत्वपूर्ण पात्रता और नियम';

  @override
  String get examChecklistTitle => 'परीक्षा तैयारी चेकलिस्ट';

  @override
  String get officialPortalsTitle => 'आधिकारिक सरकारी पोर्टल (इंटरनेट आवश्यक)';

  @override
  String get openPortalAction => 'पोर्टल खोलें';

  @override
  String get linkCopiedOfflineNotice =>
      'ब्राउज़र उपलब्ध नहीं है या ऑफ़लाइन हैं। पोर्टल URL क्लिपबोर्ड पर कॉपी किया गया।';

  @override
  String get listenAloudAction => 'सुनें';

  @override
  String get stopListeningAction => 'रोकें';

  @override
  String get offlineStorageStatusTitle => 'ऑफ़लाइन सामग्री स्थिति';

  @override
  String get profileScreenTitle => 'प्रोफ़ाइल और सेटिंग्स';

  @override
  String get studyPreferencesSectionTitle => 'अध्ययन और क्षेत्र प्राथमिकताएँ';

  @override
  String get appearanceSectionTitle => 'दिखावट और फ़ीडबैक';

  @override
  String get themeModeLabel => 'थीम मोड';

  @override
  String get themeSystemLabel => 'सिस्टम';

  @override
  String get themeLightLabel => 'लाइट';

  @override
  String get themeDarkLabel => 'डार्क';

  @override
  String get hapticsFeedbackLabel => 'हैप्टिक फ़ीडबैक';

  @override
  String get hapticsFeedbackSubtitle =>
      'उत्तर चयन और नेविगेशन पर स्पर्श प्रतिक्रिया';

  @override
  String get dataPrivacySectionTitle => 'ऑफ़लाइन संग्रहण और डेटा';

  @override
  String get resetProgressAction => 'स्थानीय प्रगति रीसेट करें';

  @override
  String get resetProgressSubtitle =>
      'पूर्ण पाठ, प्रयास इतिहास, नोटबुक और स्ट्रीक साफ़ करें';

  @override
  String get resetProgressConfirmTitle =>
      'क्या सभी स्थानीय प्रगति रीसेट करनी है?';

  @override
  String get resetProgressConfirmBody =>
      'यह इस डिवाइस पर आपके पूर्ण पाठ, मॉक और अभ्यास इतिहास, गलत उत्तर और दैनिक स्ट्रीक को स्थायी रूप से हटा देगा। भाषा और राज्य सेटिंग्स सुरक्षित रहेंगी।';

  @override
  String get resetProgressSuccessNotice =>
      'स्थानीय अध्ययन प्रगति रीसेट कर दी गई है।';

  @override
  String get aboutAppSectionTitle => 'DriveReady India के बारे में';

  @override
  String get emptyStateDefaultTitle => 'अभी कोई डेटा नहीं है';

  @override
  String get emptyStateDefaultSubtitle =>
      'इस डिवाइस पर अपनी प्रगति देखने के लिए सीखना या अभ्यास शुरू करें।';

  @override
  String get loadingMessage => 'ऑफ़लाइन अध्ययन सामग्री तैयार की जा रही है...';

  @override
  String get rtoDisclaimer =>
      'स्वतंत्र शैक्षिक तैयारी ऐप। किसी भी RTO या सरकारी प्राधिकरण से संबद्ध नहीं है।';
}
