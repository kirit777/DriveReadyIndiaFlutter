import '../../core/constants/indian_states.dart';

class RtoGuideSectionItem {
  const RtoGuideSectionItem({
    required this.title,
    required this.detail,
  });

  final String title;
  final String detail;
}

class RtoOfficialPortalLink {
  const RtoOfficialPortalLink({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.scopeBadge,
  });

  final String id;
  final String title;
  final String subtitle;
  final String url;
  final String scopeBadge;
}

class RtoChecklistItem {
  const RtoChecklistItem({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;
}

class RtoGuidanceContent {
  const RtoGuidanceContent({
    required this.lastVerifiedDate,
    required this.documents,
    required this.steps,
    required this.instructions,
    required this.checklist,
    required this.portals,
  });

  final String lastVerifiedDate;
  final List<RtoGuideSectionItem> documents;
  final List<RtoGuideSectionItem> steps;
  final List<String> instructions;
  final List<RtoChecklistItem> checklist;
  final List<RtoOfficialPortalLink> portals;
}

class RtoGuidanceData {
  RtoGuidanceData._();

  static RtoGuidanceContent forLocaleAndState({
    required String languageCode,
    required String stateCode,
  }) {
    final IndianStateInfo stateInfo = IndianRegions.findByCode(stateCode);

    final List<RtoOfficialPortalLink> portals = <RtoOfficialPortalLink>[
      const RtoOfficialPortalLink(
        id: 'parivahan_home',
        title: 'Parivahan Sewa (MoRTH Official Portal)',
        subtitle:
            'National transport services, licence status, and citizen guidelines.',
        url: 'https://parivahan.gov.in/',
        scopeBadge: 'All India',
      ),
      const RtoOfficialPortalLink(
        id: 'sarathi_ll',
        title: 'Sarathi Parivahan – Learner\'s Licence Services',
        subtitle:
            'Official online Learner\'s Licence application, fee payment, and Form 3 download.',
        url: 'https://sarathi.parivahan.gov.in/',
        scopeBadge: 'All India',
      ),
      if (stateInfo.code == 'GJ')
        const RtoOfficialPortalLink(
          id: 'gujarat_cot',
          title: 'Commissioner of Transport, Government of Gujarat',
          subtitle:
              'Gujarat RTO circulars, contactless LL guidelines, and state transport resources.',
          url: 'https://cot.gujarat.gov.in/',
          scopeBadge: 'Gujarat (GJ)',
        )
      else
        RtoOfficialPortalLink(
          id: 'gujarat_cot_ref',
          title: 'Gujarat Transport Department (COT Gujarat)',
          subtitle:
              'Official Gujarat state transport resource portal (selected state: ${stateInfo.name}).',
          url: 'https://cot.gujarat.gov.in/',
          scopeBadge: 'State Resource',
        ),
    ];

    if (languageCode == 'hi') {
      return RtoGuidanceContent(
        lastVerifiedDate: 'दिसंबर 2026',
        documents: const <RtoGuideSectionItem>[
          RtoGuideSectionItem(
            title: '1. आयु प्रमाण (Age Proof)',
            detail:
                'आधार कार्ड, जन्म प्रमाणपत्र, पैन कार्ड, पासपोर्ट या 10वीं कक्षा की अंकसूची (कम से कम 18 वर्ष; बिना गियर 50cc तक 16 वर्ष अभिभावक सहमति सहित)।',
          ),
          RtoGuideSectionItem(
            title: '2. पता प्रमाण (Address Proof)',
            detail:
                'आधार कार्ड, पासपोर्ट, मतदाता पहचान पत्र, राशन कार्ड या नवीनतम बिजली/पानी का बिल।',
          ),
          RtoGuideSectionItem(
            title: '3. स्व-घोषणा और चिकित्सा प्रमाणपत्र (Form 1 / Form 1A)',
            detail:
                'गैर-परिवहन वाहनों के लिए शारीरिक स्वस्थता का Form 1 स्व-घोषणा पत्र; 40 वर्ष से अधिक आयु या परिवहन श्रेणी के लिए पंजीकृत चिकित्सक द्वारा Form 1A आवश्यक।',
          ),
          RtoGuideSectionItem(
            title: '4. पासपोर्ट आकार की फोटो और हस्ताक्षर',
            detail:
                'हल्की पृष्ठभूमि वाली हाल की रंगीन पासपोर्ट फोटो और स्पष्ट स्कैन किए गए हस्ताक्षर (Aadhaar e-KYC में फोटो स्वतः प्राप्त हो सकती है)।',
          ),
        ],
        steps: <RtoGuideSectionItem>[
          RtoGuideSectionItem(
            title: 'चरण 1: Sarathi Parivahan पोर्टल खोलें',
            detail:
                'sarathi.parivahan.gov.in पर जाएँ और अपना राज्य (${stateInfo.name}) चुनें।',
          ),
          const RtoGuideSectionItem(
            title: 'चरण 2: "Apply for Learner Licence" चुनें',
            detail: 'वाहन श्रेणी (जैसे MCWG, LMV) चुनें और व्यक्तिगत विवरण भरें।',
          ),
          const RtoGuideSectionItem(
            title: 'चरण 3: Aadhaar e-KYC या दस्तावेज़ अपलोड करें',
            detail:
                'आधार-लिंक्ड मोबाइल OTP से घर बैठे सत्यापन चुनें या स्कैन किए गए दस्तावेज़ अपलोड करें।',
          ),
          const RtoGuideSectionItem(
            title: 'चरण 4: निर्धारित सरकारी शुल्क का भुगतान करें',
            detail:
                'ऑनलाइन भुगतान पूरा करें और आवेदन संख्या व रसीद सुरक्षित रखें।',
          ),
          const RtoGuideSectionItem(
            title: 'चरण 5: लर्नर लाइसेंस परीक्षा दें',
            detail:
                'पात्र राज्यों में वेबकैम के साथ ऑनलाइन घर से या निर्धारित RTO केंद्र पर कंप्यूटर-आधारित LL टेस्ट दें।',
          ),
          const RtoGuideSectionItem(
            title: 'चरण 6: Form 3 लर्नर लाइसेंस डाउनलोड करें',
            detail:
                'उत्तीर्ण होने पर Sarathi पोर्टल से डिजिटल Learner\'s Licence (Form 3) डाउनलोड करें।',
          ),
        ],
        instructions: const <String>[
          'लर्नर लाइसेंस जारी होने की तिथि से 6 महीने तक पूरे भारत में वैध रहता है।',
          'स्थायी ड्राइविंग लाइसेंस (DL) टेस्ट के लिए आप LL जारी होने के 30 दिन बाद आवेदन कर सकते हैं।',
          'वाहन चलाते समय आगे और पीछे लाल रंग का "L" चिह्न लगाना और साथ में वैध स्थायी DL धारक होना अनिवार्य है।',
          'सरकारी शुल्क और ऑनलाइन परीक्षा नियम राज्य परिवहन विभाग के अनुसार बदल सकते हैं।',
        ],
        checklist: const <RtoChecklistItem>[
          RtoChecklistItem(
            id: 'chk_docs',
            label: 'आयु और पते के मूल दस्तावेज़ व स्कैन कॉपी तैयार हैं',
          ),
          RtoChecklistItem(
            id: 'chk_mobile',
            label: 'आधार से लिंक सक्रिय मोबाइल नंबर OTP के लिए उपलब्ध है',
          ),
          RtoChecklistItem(
            id: 'chk_signs',
            label: 'अनिवार्य, चेतावनी और सूचनात्मक सड़क संकेत दोहरा लिए हैं',
          ),
          RtoChecklistItem(
            id: 'chk_mock',
            label: 'कम से कम 3 मॉक टेस्ट में 70% से अधिक स्कोर प्राप्त किया है',
          ),
        ],
        portals: portals,
      );
    }

    if (languageCode == 'gu') {
      return RtoGuidanceContent(
        lastVerifiedDate: 'ડિસેમ્બર 2026',
        documents: const <RtoGuideSectionItem>[
          RtoGuideSectionItem(
            title: '1. ઉંમરનો પુરાવો (Age Proof)',
            detail:
                'આધાર કાર્ડ, જન્મ પ્રમાણપત્ર, પાન કાર્ડ, પાસપોર્ટ અથવા ધોરણ 10ની માર્કશીટ (ઓછામાં ઓછી 18 વર્ષ; ગિયર વગર 50cc સુધી 16 વર્ષ વાલીની સંમતિ સાથે).',
          ),
          RtoGuideSectionItem(
            title: '2. રહેઠાણનો પુરાવો (Address Proof)',
            detail:
                'આધાર કાર્ડ, પાસપોર્ટ, ચૂંટણી કાર્ડ, રેશન કાર્ડ અથવા તાજેતરનું વીજળી/પાણીનું બિલ.',
          ),
          RtoGuideSectionItem(
            title: '3. સ્વ-ઘોષણા અને મેડિકલ પ્રમાણપત્ર (Form 1 / Form 1A)',
            detail:
                'નોન-ટ્રાન્સપોર્ટ વાહનો માટે શારીરિક તંદુરસ્તીનું Form 1 સ્વ-ઘોષણાપત્ર; 40 વર્ષથી વધુ ઉંમર અથવા ટ્રાન્સપોર્ટ કેટેગરી માટે રજિસ્ટર્ડ ડોક્ટરનું Form 1A જરૂરી.',
          ),
          RtoGuideSectionItem(
            title: '4. પાસપોર્ટ સાઇઝ ફોટો અને સહી',
            detail:
                'સ્પષ્ટ બેકગ્રાઉન્ડ સાથેનો તાજેતરનો કલર ફોટો અને સ્કેન કરેલી સહી (Aadhaar e-KYC માં ફોટો આપમેળે લેવામાં આવે છે).',
          ),
        ],
        steps: <RtoGuideSectionItem>[
          RtoGuideSectionItem(
            title: 'પગલું 1: Sarathi Parivahan પોર્ટલ ખોલો',
            detail:
                'sarathi.parivahan.gov.in પર જાઓ અને તમારું રાજ્ય (${stateInfo.name}) પસંદ કરો.',
          ),
          const RtoGuideSectionItem(
            title: 'પગલું 2: "Apply for Learner Licence" પસંદ કરો',
            detail: 'વાહનની શ્રેણી (જેમ કે MCWG, LMV) પસંદ કરો અને અરજી વિગતો ભરો.',
          ),
          const RtoGuideSectionItem(
            title: 'પગલું 3: Aadhaar e-KYC અથવા દસ્તાવેજ અપલોડ કરો',
            detail:
                'આધાર લિંક મોબાઇલ OTP દ્વારા ઘરેથી ચકાસણી પસંદ કરો અથવા દસ્તાવેજો અપલોડ કરો.',
          ),
          const RtoGuideSectionItem(
            title: 'પગલું 4: નિર્ધારિત સરકારી ફી ચૂકવો',
            detail:
                'ઓનલાઇન ફી ચુકવણી પૂર્ણ કરો અને એપ્લિકેશન નંબર તથા રસીદ સાચવી રાખો.',
          ),
          const RtoGuideSectionItem(
            title: 'પગલું 5: લર્નર લાયસન્સ કમ્પ્યુટર ટેસ્ટ આપો',
            detail:
                'પાત્ર રાજ્યોમાં વેબકેમ સાથે ઘરેથી ઓનલાઇન અથવા નિર્ધારિત RTO કચેરી ખાતે LL ટેસ્ટ આપો.',
          ),
          const RtoGuideSectionItem(
            title: 'પગલું 6: Form 3 લર્નર લાયસન્સ ડાઉનલોડ કરો',
            detail:
                'પરીક્ષા પાસ કર્યા બાદ Sarathi પોર્ટલ પરથી ડિજિટલ Learner\'s Licence (Form 3) ડાઉનલોડ કરો.',
          ),
        ],
        instructions: const <String>[
          'લર્નર લાયસન્સ ઇશ્યૂ થયાની તારીખથી 6 મહિના સુધી સમગ્ર ભારતમાં માન્ય રહે છે.',
          'કાયમી ડ્રાઇવિંગ લાયસન્સ (DL) ટેસ્ટ માટે LL ઇશ્યૂ થયાના 30 દિવસ પછી અરજી કરી શકાય છે.',
          'વાહન ચલાવતી વખતે આગળ અને પાછળ લાલ "L" નિશાન લગાવવું અને સાથે માન્ય કાયમી DL ધારક હોવું ફરજિયાત છે.',
          'સરકારી ફી અને ઓનલાઇન ટેસ્ટના નિયમો રાજ્ય પરિવહન વિભાગ મુજબ બદલાઈ શકે છે.',
        ],
        checklist: const <RtoChecklistItem>[
          RtoChecklistItem(
            id: 'chk_docs',
            label: 'ઉંમર અને સરનામાના અસલ દસ્તાવેજો અને સ્કેન કોપી તૈયાર છે',
          ),
          RtoChecklistItem(
            id: 'chk_mobile',
            label: 'આધાર સાથે લિંક થયેલ મોબાઇલ નંબર OTP માટે ચાલુ છે',
          ),
          RtoChecklistItem(
            id: 'chk_signs',
            label: 'ફરજિયાત, સાવચેતી અને માહિતીપ્રદ રોડ ચિહ્નોનું રિવિઝન પૂર્ણ છે',
          ),
          RtoChecklistItem(
            id: 'chk_mock',
            label: 'ઓછામાં ઓછા 3 મોક ટેસ્ટમાં 70% થી વધુ સ્કોર મેળવ્યો છે',
          ),
        ],
        portals: portals,
      );
    }

    return RtoGuidanceContent(
      lastVerifiedDate: 'December 2026',
      documents: const <RtoGuideSectionItem>[
        RtoGuideSectionItem(
          title: '1. Proof of Age',
          detail:
              'Aadhaar Card, Birth Certificate, PAN Card, Passport, or Class 10 Marksheet (Minimum 18 years; 16 years with guardian consent for gearless vehicles up to 50cc).',
        ),
        RtoGuideSectionItem(
          title: '2. Proof of Address',
          detail:
              'Aadhaar Card, Passport, Voter ID (EPIC), Ration Card, or recent Electricity/Water utility bill.',
        ),
        RtoGuideSectionItem(
          title: '3. Self-Declaration & Medical Certificate (Form 1 / Form 1A)',
          detail:
              'Form 1 physical fitness self-declaration for non-transport vehicles; Form 1A signed by a registered medical practitioner if aged 40+ or applying for transport categories.',
        ),
        RtoGuideSectionItem(
          title: '4. Passport Photograph & Specimen Signature',
          detail:
              'Recent colour passport-size photograph with light background and clear signature scan (auto-fetched when authenticating via Aadhaar e-KYC).',
        ),
      ],
      steps: <RtoGuideSectionItem>[
        RtoGuideSectionItem(
          title: 'Step 1: Visit Official Sarathi Parivahan Portal',
          detail:
              'Open sarathi.parivahan.gov.in in your browser and select your state (${stateInfo.name}).',
        ),
        const RtoGuideSectionItem(
          title: 'Step 2: Select "Apply for Learner Licence"',
          detail:
              'Choose your required vehicle class (e.g., MCWG, MCWOG, LMV) and enter applicant details.',
        ),
        const RtoGuideSectionItem(
          title: 'Step 3: Complete Aadhaar e-KYC or Document Upload',
          detail:
              'Authenticate via Aadhaar OTP for contactless processing (where supported) or upload self-attested document scans.',
        ),
        const RtoGuideSectionItem(
          title: 'Step 4: Pay Prescribed Application & Test Fee',
          detail:
              'Complete online fee payment through the government payment gateway and save your application number.',
        ),
        const RtoGuideSectionItem(
          title: 'Step 5: Appear for the Learner\'s Licence Test',
          detail:
              'Take the computer-based road signs and traffic rules test online with webcam proctoring (in eligible states) or at your booked RTO slot.',
        ),
        const RtoGuideSectionItem(
          title: 'Step 6: Download Digital Learner\'s Licence (Form 3)',
          detail:
              'Once approved, download your Form 3 Learner\'s Licence directly from Sarathi or access it in DigiLocker / mParivahan.',
        ),
      ],
      instructions: <String>[
        'A Learner\'s Licence is valid for 6 months from the date of issue across India.',
        'You may apply for a permanent Driving Licence (DL) skill test after 30 days of holding a valid Learner\'s Licence.',
        'Always display red "L" plates on front and rear and drive accompanied by a permanent DL holder.',
        'Official fees, Aadhaar e-KYC rules, and state procedures are governed by MoRTH and ${stateInfo.transportAuthority}.',
      ],
      checklist: const <RtoChecklistItem>[
        RtoChecklistItem(
          id: 'chk_docs',
          label: 'Original & scanned Proof of Age and Proof of Address ready',
        ),
        RtoChecklistItem(
          id: 'chk_mobile',
          label: 'Active mobile number linked with Aadhaar for OTP verification',
        ),
        RtoChecklistItem(
          id: 'chk_signs',
          label: 'Reviewed all 40 mandatory, cautionary, and informatory road signs',
        ),
        RtoChecklistItem(
          id: 'chk_mock',
          label: 'Scored 70%+ consistently across timed RTO mock simulations',
        ),
      ],
      portals: portals,
    );
  }
}
