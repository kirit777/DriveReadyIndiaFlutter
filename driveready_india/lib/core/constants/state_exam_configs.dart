import 'indian_states.dart';

class StateExamConfig {
  const StateExamConfig({
    required this.stateCode,
    required this.stateName,
    required this.transportAuthority,
    required this.defaultQuestionCount,
    required this.defaultDurationMinutes,
    required this.referencePassingPercent,
    required this.isCustomizableSimulation,
    required this.simulationNoticeEn,
    required this.simulationNoticeHi,
    required this.simulationNoticeGu,
  });

  final String stateCode;
  final String stateName;
  final String transportAuthority;
  final int defaultQuestionCount;
  final int defaultDurationMinutes;
  final int referencePassingPercent;
  final bool isCustomizableSimulation;
  final String simulationNoticeEn;
  final String simulationNoticeHi;
  final String simulationNoticeGu;

  String localizedNotice(String languageCode) {
    return switch (languageCode) {
      'hi' => simulationNoticeHi,
      'gu' => simulationNoticeGu,
      _ => simulationNoticeEn,
    };
  }
}

class StateExamConfigs {
  StateExamConfigs._();

  static const Map<String, ({int questions, int minutes, int passPct})>
  _statePresets =
      <String, ({int questions, int minutes, int passPct})>{
        'GJ': (questions: 15, minutes: 10, passPct: 60),
        'MH': (questions: 15, minutes: 10, passPct: 60),
        'DL': (questions: 20, minutes: 15, passPct: 60),
        'KA': (questions: 15, minutes: 10, passPct: 60),
        'TN': (questions: 20, minutes: 15, passPct: 60),
        'RJ': (questions: 15, minutes: 10, passPct: 60),
        'UP': (questions: 15, minutes: 10, passPct: 60),
        'MP': (questions: 20, minutes: 15, passPct: 60),
        'KL': (questions: 20, minutes: 15, passPct: 60),
        'TG': (questions: 20, minutes: 15, passPct: 60),
        'AP': (questions: 20, minutes: 15, passPct: 60),
      };

  static StateExamConfig forState(String stateCode) {
    final IndianStateInfo stateInfo = IndianRegions.findByCode(stateCode);
    final ({int questions, int minutes, int passPct}) preset =
        _statePresets[stateInfo.code] ??
        (questions: 15, minutes: 10, passPct: 60);

    return StateExamConfig(
      stateCode: stateInfo.code,
      stateName: stateInfo.name,
      transportAuthority: stateInfo.transportAuthority,
      defaultQuestionCount: preset.questions,
      defaultDurationMinutes: preset.minutes,
      referencePassingPercent: preset.passPct,
      isCustomizableSimulation: true,
      simulationNoticeEn:
          'Customizable Practice Simulation for ${stateInfo.name} (${stateInfo.code}). Official Sarathi RTO question counts, per-question timers, and pass marks vary by state and may change; adjust settings below as needed.',
      simulationNoticeHi:
          '${stateInfo.name} (${stateInfo.code}) के लिए अनुकूलन योग्य अभ्यास सिमुलेशन। आधिकारिक सारथी RTO प्रश्न संख्या, समय सीमा और उत्तीर्ण अंक राज्य के अनुसार भिन्न हो सकते हैं; नीचे अपनी आवश्यकतानुसार सेटिंग चुनें।',
      simulationNoticeGu:
          '${stateInfo.name} (${stateInfo.code}) માટે કસ્ટમાઇઝ કરી શકાય તેવું પ્રેક્ટિસ સિમ્યુલેશન. સત્તાવાર સારથી RTO પ્રશ્નોની સંખ્યા, સમય મર્યાદા અને પાસ ગુણ રાજ્ય મુજબ બદલાઈ શકે છે; નીચે મુજબ સેટિંગ પસંદ કરો.',
    );
  }
}
