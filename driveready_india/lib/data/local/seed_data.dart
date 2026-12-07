import 'dart:convert';
import 'package:sqflite/sqflite.dart';

typedef DbRow = Map<String, Object?>;

class SeedData {
  SeedData._();

  static Future<void> ensureSeeded(Database db) async {
    final int existingTopics =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM learning_topics'),
        ) ??
        0;
    final int existingQuestions =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM questions'),
        ) ??
        0;
    if (existingTopics >= _learningTopics.length &&
        existingQuestions >= _questions.length) {
      return;
    }

    final Batch batch = db.batch();
    for (final DbRow topic in _learningTopics) {
      batch.insert(
        'learning_topics',
        topic,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final DbRow sign in _trafficSigns) {
      batch.insert(
        'traffic_signs',
        sign,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    for (final DbRow question in _questions) {
      batch.insert(
        'questions',
        question,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  static String _encodeTopicPayload({
    required String explanationEn,
    required String explanationHi,
    required String explanationGu,
    required List<String> examplesEn,
    required List<String> examplesHi,
    required List<String> examplesGu,
    required String noteEn,
    required String noteHi,
    required String noteGu,
    required List<String> relatedSignIds,
  }) {
    return jsonEncode(<String, Object?>{
      'explanation': <String, String>{
        'en': explanationEn,
        'hi': explanationHi,
        'gu': explanationGu,
      },
      'examples': <String, List<String>>{
        'en': examplesEn,
        'hi': examplesHi,
        'gu': examplesGu,
      },
      'importantNote': <String, String>{
        'en': noteEn,
        'hi': noteHi,
        'gu': noteGu,
      },
      'relatedSignIds': relatedSignIds,
    });
  }

  static final List<DbRow> _learningTopics = <DbRow>[
    <String, Object?>{
      'id': 'topic_mandatory_signs',
      'category': 'Traffic Signs',
      'title_en': 'Mandatory Traffic Signs',
      'title_hi': 'अनिवार्य यातायात संकेत',
      'title_gu': 'ફરજિયાત ટ્રાફિક ચિહ્નો',
      'summary_en':
          'Legally binding road signs that every driver must obey without exception.',
      'summary_hi':
          'कानूनी रूप से बाध्यकारी सड़क संकेत जिनका पालन हर चालक के लिए अनिवार्य है।',
      'summary_gu':
          'કાયદેસર રીતે ફરજિયાત રોડ ચિહ્નો જેનું પાલન દરેક ડ્રાઇવરે કરવું અનિવાર્ય છે.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Mandatory signs regulate traffic movement and impose legal obligations under the Motor Vehicles Act. Most mandatory signs are circular with a red border and white background (prohibitory/restrictive) or blue background with white symbols (compulsory direction). Exceptions are the octagonal STOP sign and inverted triangular GIVE WAY sign.',
        explanationHi:
            'अनिवार्य संकेत यातायात को नियंत्रित करते हैं और मोटर वाहन अधिनियम के तहत कानूनी दायित्व लागू करते हैं। अधिकांश अनिवार्य संकेत लाल बॉर्डर वाले गोलाकार (निषेधात्मक) या नीले गोलाकार (अनिवार्य दिशा) होते हैं। STOP अष्टकोणीय और GIVE WAY उल्टे त्रिभुज के आकार का होता है।',
        explanationGu:
            'ફરજિયાત ચિહ્નો ટ્રાફિકનું નિયમન કરે છે અને મોટર વાહન અધિનિયમ હેઠળ કાયદેસર ફરજ લાદે છે. મોટાભાગના ફરજિયાત ચિહ્નો લાલ કિનારીવાળા ગોળાકાર અથવા વાદળી ગોળાકાર હોય છે. STOP અષ્ટકોણ અને GIVE WAY ઊંધા ત્રિકોણ આકારનું હોય છે.',
        examplesEn: <String>[
          'STOP sign: Bring the vehicle to a complete halt before the stop line.',
          'No Entry: Entry of all vehicles is strictly prohibited beyond this point.',
          'Compulsory Keep Left: Vehicles must stay to the left of the central divider or bollard.',
        ],
        examplesHi: <String>[
          'STOP संकेत: स्टॉप लाइन से पहले वाहन को पूरी तरह रोकें।',
          'प्रवेश निषेध (No Entry): इस बिंदु से आगे सभी वाहनों का प्रवेश वर्जित है।',
          'बाएँ चलना अनिवार्य: वाहनों को डिवाइडर के बाईं ओर ही रहना चाहिए।',
        ],
        examplesGu: <String>[
          'STOP ચિહ્ન: સ્ટોપ લાઇન પહેલાં વાહન સંપૂર્ણપણે ઊભું રાખો.',
          'પ્રવેશ નિષેધ: આ બિંદુથી આગળ તમામ વાહનોનો પ્રવેશ પ્રતિબંધિત છે.',
          'ડાબી બાજુ રાખવું ફરજિયાત: વાહનોએ ડિવાઇડરની ડાબી બાજુએ જ ચાલવું જોઈએ.',
        ],
        noteEn:
            'Violating a mandatory road sign is an offence under Section 119 / Section 177 of the Motor Vehicles Act, 1988.',
        noteHi:
            'अनिवार्य सड़क संकेत का उल्लंघन मोटर वाहन अधिनियम 1988 की धारा 119 / 177 के तहत दंडनीय अपराध है।',
        noteGu:
            'ફરજિયાત રોડ ચિહ્નનો ભંગ મોટર વાહન અધિનિયમ 1988ની કલમ 119 / 177 હેઠળ દંડનીય ગુનો છે.',
        relatedSignIds: <String>[
          'sign_stop',
          'sign_give_way',
          'sign_no_entry',
          'sign_compulsory_left',
        ],
      ),
      'sort_order': 1,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_cautionary_signs',
      'category': 'Traffic Signs',
      'title_en': 'Cautionary Traffic Signs',
      'title_hi': 'चेतावनी यातायात संकेत',
      'title_gu': 'સાવચેતી ટ્રાફિક ચિહ્નો',
      'summary_en':
          'Triangular warning signs alerting drivers to road hazards and layout changes ahead.',
      'summary_hi':
          'त्रिभुजाकार चेतावनी संकेत जो आगे आने वाले सड़क खतरों और मोड़ों की पूर्व सूचना देते हैं।',
      'summary_gu':
          'ત્રિકોણાકાર સાવચેતી ચિહ્નો જે આગળ આવતા રોડના જોખમો અને વળાંકોની અગાઉથી જાણ કરે છે.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Cautionary (warning) signs are shaped as equilateral triangles pointing upwards with a red border, white background, and black symbol. They warn drivers well in advance about sharp curves, narrow bridges, pedestrian crossings, school zones, or level crossings so you can reduce speed safely.',
        explanationHi:
            'चेतावनी संकेत ऊपर की ओर इशारा करते हुए समबाहु त्रिभुज के आकार के होते हैं, जिनमें लाल बॉर्डर, सफेद पृष्ठभूमि और काला प्रतीक होता है। ये तीखे मोड़, संकरे पुल, पैदल पारपथ या स्कूल क्षेत्र की अग्रिम चेतावनी देते हैं।',
        explanationGu:
            'સાવચેતી ચિહ્નો ઉપર તરફ નિર્દેશ કરતા સમબાજુ ત્રિકોણ આકારના હોય છે, જેમાં લાલ કિનારી, સફેદ પૃષ્ઠભૂમિ અને કાળું પ્રતીક હોય છે. તે તીવ્ર વળાંક, સાંકડો પુલ, ઝેબ્રા ક્રોસિંગ અથવા શાળા વિસ્તારની અગાઉથી ચેતવણી આપે છે.',
        examplesEn: <String>[
          'School Ahead: Slow down to 25 km/h or lower and watch for children crossing.',
          'Hair Pin Bend: Reduce speed before entering a sharp 180-degree mountain or Ghat turn.',
          'Unguarded Level Crossing: Stop, look both ways, and listen for approaching trains.',
        ],
        examplesHi: <String>[
          'आगे स्कूल है: गति धीमी करें और सड़क पार करते बच्चों पर ध्यान दें।',
          'हेयर पिन बेंड: तीखे 180-डिग्री मोड़ से पहले गति कम करें।',
          'बिना फाटक रेलवे क्रॉसिंग: रुकें, दोनों तरफ देखें और ट्रेन की आवाज सुनें।',
        ],
        examplesGu: <String>[
          'આગળ શાળા છે: ગતિ ધીમી કરો અને રસ્તો ઓળંગતા બાળકોનું ધ્યાન રાખો.',
          'હેર પિન બેન્ડ: તીવ્ર વળાંકમાં પ્રવેશતા પહેલાં ગતિ ઘટાડો.',
          'ફાટક વગરનું રેલવે ક્રોસિંગ: ઊભા રહો, બંને તરફ જુઓ અને ટ્રેનનો અવાજ સાંભળો.',
        ],
        noteEn:
            'Whenever you spot a red-bordered triangle, ease off the accelerator immediately and prepare to brake.',
        noteHi:
            'जब भी लाल बॉर्डर वाला त्रिभुज दिखे, तुरंत एक्सीलरेटर कम करें और ब्रेक लगाने के लिए तैयार रहें।',
        noteGu:
            'જ્યારે પણ લાલ કિનારીવાળો ત્રિકોણ દેખાય, તરત જ એક્સિલરેટર ઘટાડો અને બ્રેક મારવા તૈયાર રહો.',
        relatedSignIds: <String>[
          'sign_school_ahead',
          'sign_pedestrian_crossing',
          'sign_right_curve',
          'sign_level_crossing',
        ],
      ),
      'sort_order': 2,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_informatory_signs',
      'category': 'Traffic Signs',
      'title_en': 'Informatory Traffic Signs',
      'title_hi': 'सूचनात्मक यातायात संकेत',
      'title_gu': 'માહિતીપ્રદ ટ્રાફિક ચિહ્નો',
      'summary_en':
          'Rectangular signs guiding drivers on routes, distances, hospitals, fuel stations, and parking.',
      'summary_hi':
          'आयताकार संकेत जो मार्गों, दूरी, अस्पताल, पेट्रोल पंप और पार्किंग की जानकारी देते हैं।',
      'summary_gu':
          'લંબચોરસ ચિહ્નો જે માર્ગો, અંતર, હોસ્પિટલ, પેટ્રોલ પંપ અને પાર્કિંગની માહિતી આપે છે.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Informatory signs are rectangular boards designed to help drivers navigate efficiently and locate essential roadside facilities. Facility signs typically feature a blue background with a white square inset containing a black/red symbol (such as Hospital, Petrol Pump, or First Aid).',
        explanationHi:
            'सूचनात्मक संकेत आयताकार बोर्ड होते हैं जो चालकों को दिशा, दूरी और आवश्यक सुविधाओं (जैसे अस्पताल, पेट्रोल पंप, प्राथमिक उपचार) की जानकारी देते हैं। सुविधा संकेतों में आमतौर पर नीली पृष्ठभूमि पर सफेद वर्ग होता है।',
        explanationGu:
            'માહિતીપ્રદ ચિહ્નો લંબચોરસ બોર્ડ હોય છે જે ડ્રાઇવરોને દિશા, અંતર અને જરૂરી સુવિધાઓ (જેમ કે હોસ્પિટલ, પેટ્રોલ પંપ, પ્રાથમિક સારવાર) ની માહિતી આપે છે.',
        examplesEn: <String>[
          'Hospital Sign (Bed with Red Cross): Avoid unnecessary honking and drive smoothly.',
          'No Through Road (T-shaped red bar): Indicates a dead-end street ahead.',
          'Parking Both Sides: Authorized parking is permitted on either side of the road.',
        ],
        examplesHi: <String>[
          'अस्पताल संकेत: अनावश्यक हॉर्न न बजाएँ और शांत गति से वाहन चलाएँ।',
          'आगे बंद रास्ता (No Through Road): आगे रास्ता बंद है।',
          'दोनों तरफ पार्किंग: सड़क के दोनों ओर पार्किंग की अनुमति है।',
        ],
        examplesGu: <String>[
          'હોસ્પિટલ ચિહ્ન: બિનજરૂરી હોર્ન વગાડશો નહીં અને શાંતિથી વાહન ચલાવો.',
          'આગળ બંધ રસ્તો: આગળનો માર્ગ બંધ છે.',
          'બંને બાજુ પાર્કિંગ: રસ્તાની બંને બાજુ પાર્કિંગની મંજૂરી છે.',
        ],
        noteEn:
            'Green boards are used on National/State Highways, blue boards on city/major roads, and white boards for local directions.',
        noteHi:
            'राष्ट्रीय/राज्य राजमार्गों पर हरे बोर्ड, मुख्य शहरी सड़कों पर नीले बोर्ड और स्थानीय दिशाओं के लिए सफेद बोर्ड उपयोग होते हैं।',
        noteGu:
            'રાષ્ટ્રીય/રાજ્ય ધોરીમાર્ગો પર લીલા બોર્ડ, શહેરી મુખ્ય રસ્તાઓ પર વાદળી બોર્ડ અને સ્થાનિક દિશાઓ માટે સફેદ બોર્ડ વપરાય છે.',
        relatedSignIds: <String>[
          'sign_hospital',
          'sign_petrol_pump',
          'sign_no_through_road',
          'sign_parking_both',
        ],
      ),
      'sort_order': 3,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_traffic_signals',
      'category': 'Signals & Markings',
      'title_en': 'Traffic Signals & Hand Signals',
      'title_hi': 'ट्रैफ़िक सिग्नल और हस्त संकेत',
      'title_gu': 'ટ્રાફિક સિગ્નલ અને હાથના સંકેતો',
      'summary_en':
          'Light phases, flashing amber/red lights, and traffic police/driver hand signals.',
      'summary_hi':
          'ट्रैफ़िक लाइट के चरण, ब्लिंकिंग एम्बर/लाल लाइट और ट्रैफ़िक पुलिस व चालक के हाथ के संकेत।',
      'summary_gu':
          'ટ્રાફિક લાઇટના તબક્કા, ફ્લેશિંગ એમ્બર/લાલ લાઇટ અને ટ્રાફિક પોલીસ તથા ડ્રાઇવરના હાથના સંકેતો.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'A standard Indian traffic light cycles from Red (Stop before the stop line) to Green (Proceed with caution) to Amber (Clear the intersection if already crossed, or stop safely before the line). A flashing red light requires a full stop before proceeding; a flashing amber light means slow down and proceed with caution.',
        explanationHi:
            'मानक ट्रैफ़िक लाइट में लाल (स्टॉप लाइन से पहले रुकें), हरा (सावधानी से आगे बढ़ें) और एम्बर/पीला (चौराहा पार कर चुके हों तो खाली करें, अन्यथा लाइन से पहले रुकें) शामिल हैं। चमकती लाल बत्ती पर रुककर आगे बढ़ें और चमकती पीली बत्ती पर धीमे होकर सावधानी से बढ़ें।',
        explanationGu:
            'માનક ટ્રાફિક લાઇટમાં લાલ (સ્ટોપ લાઇન પહેલાં ઊભા રહો), લીલી (સાવચેતીપૂર્વક આગળ વધો) અને એમ્બર/પીળી (ચોક ઓળંગી ગયા હોવ તો ખાલી કરો, નહીંતર લાઇન પહેલાં ઊભા રહો) નો સમાવેશ થાય છે.',
        examplesEn: <String>[
          'Traffic Police Officer signals always override automated traffic lights.',
          'Right Arm Extended Horizontally (Palm Down): Driver intends to turn right.',
          'Right Arm Rotated Anti-Clockwise: Driver intends to turn left.',
        ],
        examplesHi: <String>[
          'ट्रैफ़िक पुलिस अधिकारी के संकेत हमेशा स्वचालित ट्रैफ़िक लाइट से ऊपर माने जाते हैं।',
          'दायाँ हाथ सीधा बाहर (हथेली नीचे): चालक दाईं ओर मुड़ना चाहता है।',
          'दायाँ हाथ वामावर्त घुमाना: चालक बाईं ओर मुड़ना चाहता है।',
        ],
        examplesGu: <String>[
          'ટ્રાફિક પોલીસ અધિકારીના સંકેતો હંમેશા ઓટોમેટિક ટ્રાફિક લાઇટ કરતાં સર્વોપરી ગણાય છે.',
          'જમણો હાથ સીધો બહાર (હથેળી નીચે): ડ્રાઇવર જમણી તરફ વળવા માંગે છે.',
          'જમણો હાથ ઘડિયાળની વિરુદ્ધ દિશામાં ફેરવવો: ડ્રાઇવર ડાબી તરફ વળવા માંગે છે.',
        ],
        noteEn:
            'Never stop your vehicle on top of a pedestrian zebra crossing while waiting at a red signal.',
        noteHi:
            'लाल बत्ती पर प्रतीक्षा करते समय अपना वाहन कभी भी ज़ेबरा क्रॉसिंग के ऊपर खड़ा न करें।',
        noteGu:
            'લાલ લાઇટ પર રાહ જોતી વખતે તમારું વાહન ક્યારેય ઝેબ્રા ક્રોસિંગની ઉપર ઊભું ન રાખો.',
        relatedSignIds: <String>['sign_stop', 'sign_pedestrian_crossing'],
      ),
      'sort_order': 4,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_road_markings',
      'category': 'Signals & Markings',
      'title_en': 'Road Markings & Lane Lines',
      'title_hi': 'सड़क चिह्न और लेन लाइनें',
      'title_gu': 'રોડ માર્કિંગ અને લેન લાઇન્સ',
      'summary_en':
          'Meaning of broken white lines, solid white/yellow lines, stop lines, and box junctions.',
      'summary_hi':
          'टूटी सफेद रेखा, ठोस सफेद/पीली रेखा, स्टॉप लाइन और बॉक्स जंक्शन का अर्थ।',
      'summary_gu':
          'તૂટક સફેદ રેખા, સળંગ સફેદ/પીળી રેખા, સ્ટોપ લાઇન અને બોક્સ જંક્શનનો અર્થ.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Road markings communicate lane discipline and overtaking boundaries directly on the carriageway. Broken white lines permit lane changes and overtaking when safe. A single solid white line discourages lane changes, while a continuous yellow line (or double solid yellow lines) strictly prohibits crossing into the opposing lane.',
        explanationHi:
            'सड़क चिह्न लेन अनुशासन और ओवरटेकिंग की सीमा बताते हैं। टूटी सफेद रेखा सुरक्षित होने पर लेन बदलने की अनुमति देती है। एकल ठोस सफेद रेखा लेन बदलने से रोकती है, जबकि निरंतर पीली रेखा (या दोहरी ठोस पीली रेखा) को पार करना सख्त वर्जित है।',
        explanationGu:
            'રોડ માર્કિંગ લેન શિસ્ત અને ઓવરટેકિંગની મર્યાદા દર્શાવે છે. તૂટક સફેદ રેખા સલામત હોય ત્યારે લેન બદલવાની પરવાનગી આપે છે. સળંગ પીળી રેખા (અથવા બેવડી સળંગ પીળી રેખા) ઓળંગવી સખત પ્રતિબંધિત છે.',
        examplesEn: <String>[
          'Broken White Line: You may change lanes after checking mirrors and signaling.',
          'Double Solid Yellow Line: Never cross to overtake under any circumstance.',
          'Yellow Box Junction: Do not enter the hatched yellow box unless your exit road is clear.',
        ],
        examplesHi: <String>[
          'टूटी सफेद रेखा: शीशे में देखकर और इंडिकेटर देकर लेन बदल सकते हैं।',
          'दोहरी ठोस पीली रेखा: किसी भी स्थिति में ओवरटेक करने के लिए पार न करें।',
          'पीला बॉक्स जंक्शन: जब तक आगे निकलने का रास्ता साफ न हो, बॉक्स में प्रवेश न करें।',
        ],
        examplesGu: <String>[
          'તૂટક સફેદ રેખા: અરીસામાં જોઈને અને ઇન્ડિકેટર આપીને લેન બદલી શકો છો.',
          'બેવડી સળંગ પીળી રેખા: કોઈપણ સંજોગોમાં ઓવરટેક કરવા માટે ઓળંગશો નહીં.',
          'પીળું બોક્સ જંક્શન: જ્યાં સુધી આગળ નીકળવાનો રસ્તો ખાલી ન હોય ત્યાં સુધી બોક્સમાં પ્રવેશશો નહીં.',
        ],
        noteEn:
            'Zebra crossings consist of alternate black and white stripes where pedestrians have absolute priority.',
        noteHi:
            'ज़ेबरा क्रॉसिंग पर पैदल यात्रियों को सर्वोच्च प्राथमिकता प्राप्त होती है।',
        noteGu:
            'ઝેબ્રા ક્રોસિંગ પર રાહદારીઓને સર્વોચ્ચ પ્રાથમિકતા મળે છે.',
        relatedSignIds: <String>[
          'sign_overtaking_prohibited',
          'sign_pedestrian_crossing',
        ],
      ),
      'sort_order': 5,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_general_rules',
      'category': 'Driving Rules',
      'title_en': 'General Traffic Rules & Documents',
      'title_hi': 'सामान्य यातायात नियम और दस्तावेज़',
      'title_gu': 'સામાન્ય ટ્રાફિક નિયમો અને દસ્તાવેજો',
      'summary_en':
          'Keep-left rule, speed discipline, helmets/seatbelts, and mandatory vehicle documents.',
      'summary_hi':
          'बाएँ चलने का नियम, गति सीमा, हेलमेट/सीटबेल्ट और अनिवार्य वाहन दस्तावेज़।',
      'summary_gu':
          'ડાબી બાજુ ચાલવાનો નિયમ, ગતિ મર્યાદા, હેલ્મેટ/સીટબેલ્ટ અને ફરજિયાત વાહન દસ્તાવેજો.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'In India, vehicles keep to the left side of the road and overtake from the right. Every driver must carry a valid Driving Licence (or Learner\'s Licence with an L-plate and licensed instructor), Registration Certificate (RC), valid Motor Insurance, and Pollution Under Control (PUC) certificate—either physically or digitally via DigiLocker / mParivahan.',
        explanationHi:
            'भारत में वाहन सड़क के बाईं ओर चलते हैं और दाईं ओर से ओवरटेक करते हैं। प्रत्येक चालक के पास वैध ड्राइविंग लाइसेंस, पंजीकरण प्रमाणपत्र (RC), बीमा (Insurance) और प्रदूषण नियंत्रण (PUC) प्रमाणपत्र होना अनिवार्य है।',
        explanationGu:
            'ભારતમાં વાહનો રસ્તાની ડાબી બાજુએ ચાલે છે અને જમણી બાજુથી ઓવરટેક કરે છે. દરેક ડ્રાઇવર પાસે માન્ય ડ્રાઇવિંગ લાયસન્સ, RC બુક, વીમો (Insurance) અને PUC પ્રમાણપત્ર હોવું ફરજિયાત છે.',
        examplesEn: <String>[
          'Learner\'s Licence holders must display red "L" plates on front and rear of the vehicle.',
          'Using a handheld mobile phone while driving is strictly prohibited.',
          'ISI-marked protective headgear is compulsory for both two-wheeler rider and pillion.',
        ],
        examplesHi: <String>[
          'लर्नर लाइसेंस धारकों को वाहन के आगे और पीछे लाल "L" प्लेट लगाना अनिवार्य है।',
          'वाहन चलाते समय मोबाइल फ़ोन का उपयोग सख्त वर्जित है।',
          'दोपहिया वाहन चालक और पीछे बैठने वाले दोनों के लिए ISI मार्क हेलमेट अनिवार्य है।',
        ],
        examplesGu: <String>[
          'લર્નર લાયસન્સ ધારકોએ વાહનની આગળ અને પાછળ લાલ "L" પ્લેટ લગાવવી ફરજિયાત છે.',
          'વાહન ચલાવતી વખતે મોબાઇલ ફોનનો ઉપયોગ સખત પ્રતિબંધિત છે.',
          'ટુ-વ્હીલર ચાલક અને પાછળ બેસનાર બંને માટે ISI માર્ક હેલ્મેટ ફરજિયાત છે.',
        ],
        noteEn:
            'A Learner\'s Licence is valid for 6 months from the date of issue across India.',
        noteHi:
            'लर्नर लाइसेंस जारी होने की तिथि से पूरे भारत में 6 महीने के लिए वैध होता है।',
        noteGu:
            'લર્નર લાયસન્સ ઇશ્યૂ થયાની તારીખથી સમગ્ર ભારતમાં 6 મહિના માટે માન્ય રહે છે.',
        relatedSignIds: <String>['sign_compulsory_left', 'sign_speed_limit_50'],
      ),
      'sort_order': 6,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_overtaking_rules',
      'category': 'Driving Rules',
      'title_en': 'Safe Overtaking Rules',
      'title_hi': 'सुरक्षित ओवरटेकिंग के नियम',
      'title_gu': 'સલામત ઓવરટેકિંગના નિયમો',
      'summary_en':
          'When overtaking is permitted, right-side passing, and zones where overtaking is banned.',
      'summary_hi':
          'ओवरटेकिंग की अनुमति कब है, दाईं ओर से पास करना और किन स्थानों पर ओवरटेकिंग वर्जित है।',
      'summary_gu':
          'ઓવરટેકિંગની મંજૂરી ક્યારે છે, જમણી બાજુથી પાસ કરવું અને કયા સ્થળોએ ઓવરટેકિંગ પ્રતિબંધિત છે.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Always overtake a moving vehicle from its right side after confirming clear visibility ahead, checking mirrors, and signaling. Overtaking from the left is permitted only if the vehicle ahead has signaled a right turn and moved to the center of the road. Never overtake on blind bends, hill crests, narrow bridges, intersections, or pedestrian crossings.',
        explanationHi:
            'हमेशा आगे स्पष्ट दृश्यता सुनिश्चित करने, शीशे देखने और इंडिकेटर देने के बाद वाहन के दाईं ओर से ओवरटेक करें। बाईं ओर से ओवरटेक केवल तभी करें जब आगे वाला वाहन दाएँ मुड़ने का संकेत देकर सड़क के बीच में आ गया हो।',
        explanationGu:
            'હંમેશા આગળનો રસ્તો સ્પષ્ટ દેખાતો હોય, અરીસામાં જોઈને અને ઇન્ડિકેટર આપ્યા પછી જ વાહનની જમણી બાજુથી ઓવરટેક કરો. અંધાળા વળાંક, સાંકડા પુલ, ચોક કે ઝેબ્રા ક્રોસિંગ પર ક્યારેય ઓવરટેક ન કરો.',
        examplesEn: <String>[
          'Never accelerate while another vehicle is overtaking you.',
          'Do not overtake near school zones, railway crossings, or hospitals.',
          'At night, dip headlights when approaching or following another vehicle.',
        ],
        examplesHi: <String>[
          'जब कोई दूसरा वाहन आपको ओवरटेक कर रहा हो तो अपनी गति न बढ़ाएँ।',
          'स्कूल क्षेत्र, रेलवे क्रॉसिंग या अस्पताल के पास ओवरटेक न करें।',
          'रात में दूसरे वाहन के पास पहुँचते समय हेडलाइट लो-बीम पर रखें।',
        ],
        examplesGu: <String>[
          'જ્યારે અન્ય વાહન તમને ઓવરટેક કરી રહ્યું હોય ત્યારે તમારી ગતિ વધારશો નહીં.',
          'શાળા વિસ્તાર, રેલવે ક્રોસિંગ અથવા હોસ્પિટલ પાસે ઓવરટેક ન કરો.',
          'રાત્રે અન્ય વાહનની નજીક પહોંચતી વખતે હેડલાઇટ લો-બીમ પર રાખો.',
        ],
        noteEn:
            'Overtaking on a blind curve or crest of a hill is one of the leading causes of head-on collisions.',
        noteHi:
            'अंधे मोड़ या चढ़ाई के शिखर पर ओवरटेक करना आमने-सामने की टक्कर का प्रमुख कारण है।',
        noteGu:
            'અંધાળા વળાંક કે ટેકરીના ઢાળ પર ઓવરટેક કરવું સામસામે અથડામણનું મુખ્ય કારણ છે.',
        relatedSignIds: <String>[
          'sign_overtaking_prohibited',
          'sign_narrow_bridge',
          'sign_right_curve',
        ],
      ),
      'sort_order': 7,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_parking_rules',
      'category': 'Driving Rules',
      'title_en': 'Parking & Stopping Rules',
      'title_hi': 'पार्किंग और रुकने के नियम',
      'title_gu': 'પાર્કિંગ અને ઊભા રહેવાના નિયમો',
      'summary_en':
          'Prohibited parking zones, No Parking vs No Stopping signs, and hill parking safety.',
      'summary_hi':
          'निषिद्ध पार्किंग क्षेत्र, नो पार्किंग बनाम नो स्टॉपिंग संकेत और ढलान पर पार्किंग सुरक्षा।',
      'summary_gu':
          'પ્રતિબંધિત પાર્કિંગ વિસ્તારો, નો પાર્કિંગ વિરુદ્ધ નો સ્ટોપિંગ ચિહ્નો અને ઢાળ પર પાર્કિંગ સુરક્ષા.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            '"No Parking" (single diagonal red bar) allows brief picking up or dropping off passengers, whereas "No Stopping / Standing" (red cross) prohibits halting even for a second. Never park near road junctions, pedestrian crossings, traffic signals, bus stops, school/hospital entrances, or on footpaths.',
        explanationHi:
            '"नो पार्किंग" (एक तिरछी लाल रेखा) में यात्रियों को उतारने/चढ़ाने के लिए क्षण भर रुक सकते हैं, जबकि "नो स्टॉपिंग" (लाल क्रॉस) में एक पल भी रुकना वर्जित है। चौराहों, ज़ेबरा क्रॉसिंग, बस स्टॉप, स्कूल/अस्पताल के गेट या फुटपाथ पर कभी पार्क न करें।',
        explanationGu:
            '"નો પાર્કિંગ" (એક ત્રાસી લાલ રેખા) માં મુસાફરોને ઉતારવા/બેસાડવા ક્ષણભર ઊભા રહી શકાય છે, જ્યારે "નો સ્ટોપિંગ" (લાલ ક્રોસ) માં એક ક્ષણ પણ ઊભા રહેવું પ્રતિબંધિત છે.',
        examplesEn: <String>[
          'Always engage the parking brake (handbrake) and shift into 1st or Reverse gear when parked.',
          'On a downhill slope, turn front wheels toward the roadside kerb.',
          'Never park opposite another parked vehicle on a narrow two-way road.',
        ],
        examplesHi: <String>[
          'पार्क करते समय हमेशा हैंडब्रेक लगाएँ और पहले या रिवर्स गियर में रखें।',
          'ढलान पर नीचे की ओर पार्क करते समय अगले पहियों को फुटपाथ की ओर मोड़ें।',
          'संकीर्ण दो-तरफा सड़क पर दूसरे खड़े वाहन के ठीक सामने पार्क न करें।',
        ],
        examplesGu: <String>[
          'પાર્ક કરતી વખતે હંમેશા હેન્ડબ્રેક લગાવો અને પહેલા અથવા રિવર્સ ગિયરમાં રાખો.',
          'ઢાળ પર નીચે તરફ પાર્ક કરતી વખતે આગળના પૈડાં ફૂટપાથ તરફ વાળો.',
          'સાંકડા બે-માર્ગી રસ્તા પર સામે ઊભેલા વાહનની બરાબર સામે પાર્ક ન કરો.',
        ],
        noteEn:
            'Vehicles parked in prohibited zones causing obstruction may be towed away and fined under the Motor Vehicles Act.',
        noteHi:
            'निषिद्ध क्षेत्र में बाधा उत्पन्न करने वाले पार्क किए गए वाहनों को टो किया जा सकता है और जुर्माना लगाया जा सकता है।',
        noteGu:
            'પ્રતિબંધિત વિસ્તારમાં અડચણરૂપ પાર્ક કરેલા વાહનોને ટો કરવામાં આવી શકે છે અને દંડ થઈ શકે છે.',
        relatedSignIds: <String>[
          'sign_no_parking',
          'sign_no_stopping',
          'sign_parking_both',
        ],
      ),
      'sort_order': 8,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_intersection_rules',
      'category': 'Driving Rules',
      'title_en': 'Intersection & Roundabout Rules',
      'title_hi': 'चौराहे और गोलचक्कर के नियम',
      'title_gu': 'ચોક અને રાઉન્ડઅબાઉટ (સર્કલ) ના નિયમો',
      'summary_en':
          'Approaching uncontrolled junctions, roundabout priority, and turning lane positioning.',
      'summary_hi':
          'अनियंत्रित चौराहों पर प्रवेश, गोलचक्कर प्राथमिकता और मुड़ने के लिए सही लेन स्थिति।',
      'summary_gu':
          'અનિયંત્રિત ચોક પર પ્રવેશ, રાઉન્ડઅબાઉટ પ્રાથમિકતા અને વળવા માટે યોગ્ય લેન સ્થિતિ.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'When approaching an intersection, slow down early, check all directions, and position your vehicle in the correct lane well in advance (left lane for left turns, right lane for right turns). At a roundabout (rotary), always yield to traffic already circulating inside the roundabout from your right.',
        explanationHi:
            'चौराहे के पास पहुँचते समय पहले से गति कम करें, सभी दिशाओं में देखें और समय रहते सही लेन में आएँ। गोलचक्कर (राउंडअबाउट) में प्रवेश करते समय पहले से दाईं ओर से घूम रहे यातायात को रास्ता दें।',
        explanationGu:
            'ચોક નજીક પહોંચતી વખતે અગાઉથી ગતિ ઘટાડો, બધી દિશામાં જુઓ અને સમયસર યોગ્ય લેનમાં આવો. રાઉન્ડઅબાઉટ (સર્કલ) માં પ્રવેશતી વખતે જમણી બાજુથી સર્કલમાં ફરતા ટ્રાફિકને પહેલા રસ્તો આપો.',
        examplesEn: <String>[
          'Give clear indicator signals at least 30–50 metres before turning.',
          'At an uncontrolled crossroad, give way to traffic approaching from your right.',
          'Never make a U-turn at a busy intersection or where prohibited by a sign.',
        ],
        examplesHi: <String>[
          'मुड़ने से कम से कम 30–50 मीटर पहले स्पष्ट इंडिकेटर दें।',
          'अनियंत्रित चौराहे पर अपनी दाईं ओर से आने वाले यातायात को रास्ता दें।',
          'व्यस्त चौराहे पर या जहाँ संकेत द्वारा मना हो, वहाँ यू-टर्न न लें।',
        ],
        examplesGu: <String>[
          'વળાંક લેતા ઓછામાં ઓછા 30–50 મીટર પહેલા સ્પષ્ટ ઇન્ડિકેટર આપો.',
          'અનિયંત્રિત ચોક પર તમારી જમણી બાજુથી આવતા ટ્રાફિકને રસ્તો આપો.',
          'વ્યસ્ત ચોક પર અથવા જ્યાં ચિહ્ન દ્વારા મનાઈ હોય ત્યાં યુ-ટર્ન ન લો.',
        ],
        noteEn:
            'Always watch out for pedestrians and cyclists when turning left or right at junctions.',
        noteHi:
            'चौराहों पर बाएँ या दाएँ मुड़ते समय हमेशा पैदल यात्रियों और साइकिल चालकों का ध्यान रखें।',
        noteGu:
            'ચોક પર ડાબી કે જમણી બાજુ વળતી વખતે હંમેશા રાહદારીઓ અને સાયકલ સવારોનું ધ્યાન રાખો.',
        relatedSignIds: <String>[
          'sign_roundabout',
          'sign_crossroads',
          'sign_give_way',
        ],
      ),
      'sort_order': 9,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_right_of_way',
      'category': 'Driving Rules',
      'title_en': 'Right-of-Way & Emergency Priority',
      'title_hi': 'राइट-ऑफ-वे और आपातकालीन प्राथमिकता',
      'title_gu': 'રાઇટ-ઓફ-વે અને કટોકટી પ્રાથમિકતા',
      'summary_en':
          'Priority for ambulances, fire brigades, pedestrians, main-road traffic, and uphill vehicles.',
      'summary_hi':
          'एम्बुलेंस, दमकल, पैदल यात्रियों, मुख्य सड़क यातायात और चढ़ाई पर चढ़ते वाहनों की प्राथमिकता।',
      'summary_gu':
          'એમ્બ્યુલન્સ, ફાયર બ્રિગેડ, રાહદારીઓ, મુખ્ય રસ્તાના ટ્રાફિક અને ચઢાણ ચઢતા વાહનોની પ્રાથમિકતા.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Emergency vehicles—Ambulances, Fire Service vehicles, and Police vehicles sounding sirens or flashing beacons—have unconditional right-of-way; pull safely to the left and stop if needed. Vehicles joining a main road from a side road must yield to main-road traffic. On steep hill roads, vehicles climbing uphill have right-of-way over vehicles descending downhill.',
        explanationHi:
            'सायरन बजाते या नीली/लाल बत्ती चमकाते आपातकालीन वाहनों (एम्बुलेंस, दमकल, पुलिस) को बिना शर्त रास्ता दें; सुरक्षित रूप से बाईं ओर हटें। साइड रोड से मुख्य सड़क पर आने वाले वाहनों को मुख्य सड़क के यातायात को रास्ता देना चाहिए। खड़ी चढ़ाई वाली पहाड़ी सड़कों पर ऊपर चढ़ते वाहन को प्राथमिकता मिलती है।',
        explanationGu:
            'સાયરન વગાડતા કે લાઇટ ફ્લેશ કરતા કટોકટી વાહનો (એમ્બ્યુલન્સ, ફાયર બ્રિગેડ, પોલીસ) ને બિનશરતી રસ્તો આપો; સલામત રીતે ડાબી બાજુ ખસો. ઢાળવાળા પહાડી રસ્તાઓ પર ઉપર ચઢતા વાહનને પ્રાથમિકતા મળે છે.',
        examplesEn: <String>[
          'Blocking an emergency vehicle is punishable under Section 194E of the Motor Vehicles Act.',
          'Pedestrians already on a zebra crossing always have right-of-way.',
          'When two vehicles meet on a narrow hill road, the downhill vehicle must stop and yield.',
        ],
        examplesHi: <String>[
          'आपातकालीन वाहन का रास्ता रोकना मोटर वाहन अधिनियम की धारा 194E के तहत दंडनीय है।',
          'ज़ेबरा क्रॉसिंग पर चल रहे पैदल यात्रियों को हमेशा प्राथमिकता मिलती है।',
          'संकीर्ण पहाड़ी सड़क पर नीचे उतरते वाहन को रुककर ऊपर चढ़ते वाहन को रास्ता देना चाहिए।',
        ],
        examplesGu: <String>[
          'કટોકટી વાહનનો રસ્તો રોકવો મોટર વાહન અધિનિયમની કલમ 194E હેઠળ દંડનીય છે.',
          'ઝેબ્રા ક્રોસિંગ પર ચાલતા રાહદારીઓને હંમેશા પ્રાથમિકતા મળે છે.',
          'સાંકડા પહાડી રસ્તા પર નીચે ઉતરતા વાહને ઊભા રહીને ઉપર ચઢતા વાહનને રસ્તો આપવો જોઈએ.',
        ],
        noteEn:
            'Right-of-way is a safety responsibility—never force your way even if you technically have priority.',
        noteHi:
            'राइट-ऑफ-वे सुरक्षा की जिम्मेदारी है—तकनीकी रूप से प्राथमिकता होने पर भी जबरदस्ती आगे न बढ़ें।',
        noteGu:
            'રાઇટ-ઓફ-વે સુરક્ષાની જવાબદારી છે—તકનીકી રીતે પ્રાથમિકતા હોય તો પણ બળજબરીથી આગળ ન વધો.',
        relatedSignIds: <String>['sign_give_way', 'sign_steep_ascent'],
      ),
      'sort_order': 10,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_road_safety',
      'category': 'Safety & Emergency',
      'title_en': 'Defensive Driving & Road Safety',
      'title_hi': 'रक्षात्मक ड्राइविंग और सड़क सुरक्षा',
      'title_gu': 'સુરક્ષિત ડ્રાઇવિંગ અને રોડ સેફ્ટી',
      'summary_en':
          'Following distance (2-second rule), blind spots, wet weather driving, and fatigue prevention.',
      'summary_hi':
          'सुरक्षित दूरी (2-सेकंड नियम), ब्लाइंड स्पॉट, बारिश में ड्राइविंग और थकान से बचाव।',
      'summary_gu':
          'સલામત અંતર (2-સેકન્ડ નિયમ), બ્લાઇન્ડ સ્પોટ, વરસાદમાં ડ્રાઇવિંગ અને થાક નિવારણ.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'Defensive driving means anticipating mistakes by other road users and maintaining a safe cushion around your vehicle. Follow the 2-second rule in dry conditions (4 seconds in rain or fog) so you have adequate stopping distance. Check side and rear mirrors every 5–8 seconds and glance over your shoulder to clear blind spots before changing lanes.',
        explanationHi:
            'रक्षात्मक ड्राइविंग का अर्थ है अन्य सड़क उपयोगकर्ताओं की संभावित गलतियों का पूर्वानुमान लगाना और सुरक्षित दूरी बनाए रखना। सामान्य मौसम में 2-सेकंड नियम (बारिश या कोहरे में 4 सेकंड) का पालन करें। लेन बदलने से पहले दर्पण और ब्लाइंड स्पॉट की जाँच करें।',
        explanationGu:
            'સુરક્ષિત ડ્રાઇવિંગ એટલે અન્ય વાહનચાલકોની સંભવિત ભૂલોનો અંદાજ લગાવવો અને સલામત અંતર જાળવવું. સામાન્ય હવામાનમાં 2-સેકન્ડ નિયમ (વરસાદ કે ધુમ્મસમાં 4 સેકન્ડ) નું પાલન કરો.',
        examplesEn: <String>[
          'In heavy rain or fog, switch on low-beam headlights and hazard/fog lamps as appropriate.',
          'Never drive under the influence of alcohol or intoxicating substances (Section 185).',
          'Take a 15-minute rest break every 2 hours during long highway journeys.',
        ],
        examplesHi: <String>[
          'तेज बारिश या कोहरे में लो-बीम हेडलाइट और फॉग लैंप का उपयोग करें।',
          'शराब या नशीले पदार्थों के प्रभाव में कभी वाहन न चलाएँ (धारा 185)।',
          'लंबी राजमार्ग यात्रा में हर 2 घंटे बाद 15 मिनट का विश्राम करें।',
        ],
        examplesGu: <String>[
          'ભારે વરસાદ કે ધુમ્મસમાં લો-બીમ હેડલાઇટ અને ફોગ લેમ્પનો ઉપયોગ કરો.',
          'દારૂ કે નશાકારક પદાર્થોના પ્રભાવ હેઠળ ક્યારેય વાહન ન ચલાવો (કલમ 185).',
          'લાંબી હાઇવે મુસાફરી દરમિયાન દર 2 કલાકે 15 મિનિટનો વિરામ લો.',
        ],
        noteEn:
            'Stopping distance equals Thinking Distance plus Braking Distance—doubling your speed quadruples braking distance.',
        noteHi:
            'रुकने की दूरी = सोचने की दूरी + ब्रेक लगाने की दूरी; गति दोगुनी करने पर ब्रेकिंग दूरी चार गुना हो जाती है।',
        noteGu:
            'ઊભા રહેવાનું અંતર = વિચારવાનું અંતર + બ્રેક મારવાનું અંતર; ગતિ બમણી કરવાથી બ્રેકિંગ અંતર ચાર ગણું થઈ જાય છે.',
        relatedSignIds: <String>['sign_slippery_road', 'sign_speed_limit_50'],
      ),
      'sort_order': 11,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
    <String, Object?>{
      'id': 'topic_emergency_situations',
      'category': 'Safety & Emergency',
      'title_en': 'Emergency Situations & Good Samaritan Law',
      'title_hi': 'आपातकालीन स्थितियाँ और नेक नागरिक कानून',
      'title_gu': 'કટોકટીની પરિસ્થિતિઓ અને ગુડ સમરિટન કાયદો',
      'summary_en':
          'Handling tyre blowouts, brake failure, road accidents, and emergency helpline numbers.',
      'summary_hi':
          'टायर फटने, ब्रेक फेल होने, सड़क दुर्घटना और आपातकालीन हेल्पलाइन नंबरों की जानकारी।',
      'summary_gu':
          'ટાયર ફાટવું, બ્રેક ફેલ થવી, રોડ અકસ્માત અને કટોકટી હેલ્પલાઇન નંબરોની માહિતી.',
      'content_json': _encodeTopicPayload(
        explanationEn:
            'In a tyre blowout, grip the steering wheel firmly, do NOT slam the brakes, ease off the accelerator gently, and steer straight until speed drops safely. If brakes fail, pump the brake pedal rapidly, downshift sequentially to lower gears, and use the handbrake gradually. Under Section 134A (Good Samaritan protection), bystanders who help accident victims are legally protected from harassment.',
        explanationHi:
            'टायर फटने पर स्टीयरिंग को मजबूती से पकड़ें, अचानक ब्रेक न लगाएँ, धीरे-धीरे एक्सीलरेटर छोड़ें और गति कम होने पर वाहन को बाईं ओर रोकें। दुर्घटना की स्थिति में 112 (आपातकालीन), 108 (एम्बुलेंस) या 1033 (राजमार्ग हेल्पलाइन) पर कॉल करें। धारा 134A के तहत मददगार नागरिक कानूनी रूप से सुरक्षित हैं।',
        explanationGu:
            'ટાયર ફાટે ત્યારે સ્ટીયરિંગ મજબૂતીથી પકડો, અચાનક બ્રેક ન મારો, ધીમેથી એક્સિલરેટર છોડો અને ગતિ ઘટ્યા પછી વાહન ડાબી બાજુ ઊભું રાખો. કટોકટીમાં 112, 108 (એમ્બ્યુલન્સ) અથવા 1033 (હાઇવે હેલ્પલાઇન) પર કોલ કરો.',
        examplesEn: <String>[
          'National Emergency Number: 112 | Ambulance: 108 | National Highway Helpline: 1033.',
          'Place a reflective red warning triangle 50 metres behind a broken-down vehicle.',
          'Do not move a severely injured victim with suspected spinal injury unless there is immediate fire/traffic danger.',
        ],
        examplesHi: <String>[
          'राष्ट्रीय आपातकालीन नंबर: 112 | एम्बुलेंस: 108 | राजमार्ग हेल्पलाइन: 1033।',
          'खराब हुए वाहन के 50 मीटर पीछे परावर्तक लाल चेतावनी त्रिभुज रखें।',
          'रीढ़ की चोट की आशंका होने पर घायल व्यक्ति को बिना आवश्यकता न हिलाएँ।',
        ],
        examplesGu: <String>[
          'રાષ્ટ્રીય કટોકટી નંબર: 112 | એમ્બ્યુલન્સ: 108 | હાઇવે હેલ્પલાઇન: 1033.',
          'બગડેલા વાહનની 50 મીટર પાછળ પરાવર્તક લાલ ચેતવણી ત્રિકોણ મૂકો.',
          'કરોડરજ્જુની ઈજાની શંકા હોય તો તાત્કાલિક આગ કે ટ્રાફિકનો ભય ન હોય ત્યાં સુધી ઘાયલ વ્યક્તિને હલાવશો નહીં.',
        ],
        noteEn:
            'Every vehicle should carry a basic first-aid kit, reflective warning triangle, and functional spare wheel/inflator.',
        noteHi:
            'प्रत्येक वाहन में प्राथमिक उपचार किट, परावर्तक चेतावनी त्रिभुज और सही स्थिति में स्पेयर टायर होना चाहिए।',
        noteGu:
            'દરેક વાહનમાં પ્રાથમિક સારવાર કીટ, પરાવર્તક ચેતવણી ત્રિકોણ અને યોગ્ય સ્થિતિમાં સ્પેર વ્હીલ હોવું જોઈએ.',
        relatedSignIds: <String>['sign_first_aid', 'sign_hospital'],
      ),
      'sort_order': 12,
      'is_completed': 0,
      'progress_percent': 0.0,
    },
  ];

  static DbRow _sign({
    required String id,
    required String code,
    required String category,
    required String nameEn,
    required String nameHi,
    required String nameGu,
    required String meaningEn,
    required String meaningHi,
    required String meaningGu,
    required String explanationEn,
    required String explanationHi,
    required String explanationGu,
  }) {
    return <String, Object?>{
      'id': id,
      'code': code,
      'category': category,
      'name_en': nameEn,
      'name_hi': nameHi,
      'name_gu': nameGu,
      'meaning_en': meaningEn,
      'meaning_hi': meaningHi,
      'meaning_gu': meaningGu,
      'explanation_en': explanationEn,
      'explanation_hi': explanationHi,
      'explanation_gu': explanationGu,
      'asset_path': 'vector://$id',
      'is_bookmarked': 0,
    };
  }

  static final List<DbRow> _trafficSigns = <DbRow>[
    // 17 Mandatory Signs (IRC:67)
    _sign(
      id: 'sign_stop',
      code: 'IRC-M01',
      category: 'mandatory',
      nameEn: 'Stop',
      nameHi: 'रुकिए (STOP)',
      nameGu: 'ઊભા રહો (STOP)',
      meaningEn: 'Bring your vehicle to a complete stop before entering the intersection.',
      meaningHi: 'चौराहे में प्रवेश करने से पहले अपने वाहन को पूरी तरह रोकें।',
      meaningGu: 'ચોકમાં પ્રવેશતા પહેલાં તમારા વાહનને સંપૂર્ણપણે ઊભું રાખો.',
      explanationEn: 'Halt behind the white stop line, check cross traffic in both directions, and proceed only when safe.',
      explanationHi: 'सफेद स्टॉप लाइन के पीछे रुकें, दोनों दिशाओं में यातायात जाँचें और सुरक्षित होने पर ही आगे बढ़ें।',
      explanationGu: 'સફેદ સ્ટોપ લાઇન પાછળ ઊભા રહો, બંને દિશામાં ટ્રાફિક તપાસો અને સલામત હોય ત્યારે જ આગળ વધો.',
    ),
    _sign(
      id: 'sign_give_way',
      code: 'IRC-M02',
      category: 'mandatory',
      nameEn: 'Give Way',
      nameHi: 'रास्ता दें (Give Way)',
      nameGu: 'રસ્તો આપો (Give Way)',
      meaningEn: 'Yield right-of-way to traffic on the main road ahead.',
      meaningHi: 'आगे मुख्य सड़क पर चल रहे यातायात को रास्ता दें।',
      meaningGu: 'આગળ મુખ્ય રસ્તા પર ચાલતા ટ્રાફિકને રસ્તો આપો.',
      explanationEn: 'Slow down as you approach the junction and stop if necessary so vehicles on the major road pass without interruption.',
      explanationHi: 'चौराहे के पास गति धीमी करें और आवश्यकता हो तो रुकें ताकि मुख्य सड़क के वाहन बिना रुकावट निकल सकें।',
      explanationGu: 'ચોક નજીક ગતિ ધીમી કરો અને જરૂર પડે તો ઊભા રહો જેથી મુખ્ય રસ્તાના વાહનો અવરોધ વગર પસાર થઈ શકે.',
    ),
    _sign(
      id: 'sign_no_entry',
      code: 'IRC-M03',
      category: 'mandatory',
      nameEn: 'No Entry',
      nameHi: 'प्रवेश निषेध',
      nameGu: 'પ્રવેશ નિષેધ',
      meaningEn: 'Entry of all vehicles is prohibited beyond this sign.',
      meaningHi: 'इस संकेत से आगे सभी वाहनों का प्रवेश वर्जित है।',
      meaningGu: 'આ ચિહ્નથી આગળ તમામ વાહનોનો પ્રવેશ પ્રતિબંધિત છે.',
      explanationEn: 'Commonly placed at the exit end of one-way streets or restricted pedestrian zones.',
      explanationHi: 'आमतौर पर एकतरफा सड़कों के निकास छोर या प्रतिबंधित क्षेत्रों में लगाया जाता है।',
      explanationGu: 'સામાન્ય રીતે વન-વે રસ્તાના બહાર નીકળવાના છેડે અથવા પ્રતિબંધિત વિસ્તારોમાં મૂકવામાં આવે છે.',
    ),
    _sign(
      id: 'sign_straight_prohibited',
      code: 'IRC-M04',
      category: 'mandatory',
      nameEn: 'Straight Prohibited',
      nameHi: 'सीधा जाना मना है',
      nameGu: 'સીધા જવાની મનાઈ છે',
      meaningEn: 'Vehicles are not permitted to proceed straight ahead.',
      meaningHi: 'वाहनों को सीधे आगे जाने की अनुमति नहीं है।',
      meaningGu: 'વાહનોને સીધા આગળ જવાની પરવાનગી નથી.',
      explanationEn: 'You must turn left or right at the intersection where permitted.',
      explanationHi: 'आपको चौराहे पर अनुमति के अनुसार बाएँ या दाएँ मुड़ना होगा।',
      explanationGu: 'તમારે ચોક પર પરવાનગી મુજબ ડાબી કે જમણી બાજુ વળવું પડશે.',
    ),
    _sign(
      id: 'sign_one_way',
      code: 'IRC-M05',
      category: 'mandatory',
      nameEn: 'One Way',
      nameHi: 'एकतरफा रास्ता (One Way)',
      nameGu: 'એકમાર્ગી રસ્તો (One Way)',
      meaningEn: 'Traffic is permitted to move in one direction only.',
      meaningHi: 'यातायात को केवल एक ही दिशा में चलने की अनुमति है।',
      meaningGu: 'ટ્રાફિકને માત્ર એક જ દિશામાં ચાલવાની પરવાનગી છે.',
      explanationEn: 'Never reverse or drive against the indicated arrow direction on a one-way road.',
      explanationHi: 'एकतरफा सड़क पर कभी भी विपरीत दिशा में वाहन न चलाएँ और न ही रिवर्स करें।',
      explanationGu: 'એકમાર્ગી રસ્તા પર ક્યારેય વિરુદ્ધ દિશામાં વાહન ન ચલાવો કે રિવર્સ ન કરો.',
    ),
    _sign(
      id: 'sign_right_turn_prohibited',
      code: 'IRC-M06',
      category: 'mandatory',
      nameEn: 'Right Turn Prohibited',
      nameHi: 'दाएँ मुड़ना मना है',
      nameGu: 'જમણી બાજુ વળવાની મનાઈ છે',
      meaningEn: 'Turning to the right is strictly prohibited.',
      meaningHi: 'दाईं ओर मुड़ना सख्त वर्जित है।',
      meaningGu: 'જમણી તરફ વળવું સખત પ્રતિબંધિત છે.',
      explanationEn: 'Used at busy junctions to prevent cross-traffic congestion and collisions.',
      explanationHi: 'व्यस्त चौराहों पर यातायात जाम और दुर्घटनाओं को रोकने के लिए लगाया जाता है।',
      explanationGu: 'વ્યસ્ત ચોક પર ટ્રાફિક જામ અને અકસ્માતો રોકવા માટે મૂકવામાં આવે છે.',
    ),
    _sign(
      id: 'sign_left_turn_prohibited',
      code: 'IRC-M07',
      category: 'mandatory',
      nameEn: 'Left Turn Prohibited',
      nameHi: 'बाएँ मुड़ना मना है',
      nameGu: 'ડાબી બાજુ વળવાની મનાઈ છે',
      meaningEn: 'Turning to the left is strictly prohibited.',
      meaningHi: 'बाईं ओर मुड़ना सख्त वर्जित है।',
      meaningGu: 'ડાબી તરફ વળવું સખત પ્રતિબંધિત છે.',
      explanationEn: 'Proceed straight or follow the permitted detour route.',
      explanationHi: 'सीधे आगे बढ़ें या अनुमत वैकल्पिक मार्ग का पालन करें।',
      explanationGu: 'સીધા આગળ વધો અથવા માન્ય વૈકલ્પિક માર્ગનો ઉપયોગ કરો.',
    ),
    _sign(
      id: 'sign_uturn_prohibited',
      code: 'IRC-M08',
      category: 'mandatory',
      nameEn: 'U-Turn Prohibited',
      nameHi: 'यू-टर्न मना है',
      nameGu: 'યુ-ટર્ન લેવાની મનાઈ છે',
      meaningEn: 'Making a U-turn is prohibited on this stretch.',
      meaningHi: 'इस मार्ग पर यू-टर्न लेना वर्जित है।',
      meaningGu: 'આ માર્ગ પર યુ-ટર્ન લેવો પ્રતિબંધિત છે.',
      explanationEn: 'Continue ahead to a designated U-turn opening or roundabout.',
      explanationHi: 'निर्धारित यू-टर्न स्थान या गोलचक्कर तक आगे बढ़ें।',
      explanationGu: 'નિર્ધારિત યુ-ટર્ન સ્થાન અથવા રાઉન્ડઅબાઉટ સુધી આગળ વધો.',
    ),
    _sign(
      id: 'sign_overtaking_prohibited',
      code: 'IRC-M09',
      category: 'mandatory',
      nameEn: 'Overtaking Prohibited',
      nameHi: 'ओवरटेकिंग निषेध',
      nameGu: 'ઓવરટેકિંગ પ્રતિબંધિત',
      meaningEn: 'Overtaking other moving motor vehicles is banned.',
      meaningHi: 'अन्य चलते मोटर वाहनों को ओवरटेक करना प्रतिबंधित है।',
      meaningGu: 'અન્ય ચાલતા મોટર વાહનોને ઓવરટેક કરવાની મનાઈ છે.',
      explanationEn: 'Placed on narrow roads, sharp curves, and bridges where passing is unsafe.',
      explanationHi: 'संकीर्ण सड़कों, तीखे मोड़ों और पुलों पर लगाया जाता है जहाँ पास करना असुरक्षित है।',
      explanationGu: 'સાંકડા રસ્તાઓ, તીવ્ર વળાંકો અને પુલો પર મૂકવામાં આવે છે જ્યાં ઓવરટેક કરવું અસુરક્ષિત છે.',
    ),
    _sign(
      id: 'sign_horn_prohibited',
      code: 'IRC-M10',
      category: 'mandatory',
      nameEn: 'Horn Prohibited',
      nameHi: 'हॉर्न बजाना मना है',
      nameGu: 'હોર્ન વગાડવાની મનાઈ છે',
      meaningEn: 'Do not sound your horn in this silence zone.',
      meaningHi: 'इस शांत क्षेत्र में हॉर्न न बजाएँ।',
      meaningGu: 'આ શાંત વિસ્તારમાં હોર્ન વગાડશો નહીં.',
      explanationEn: 'Enforced near hospitals, schools, courts, and designated silence zones.',
      explanationHi: 'अस्पतालों, स्कूलों, न्यायालयों और शांत क्षेत्रों के पास लागू होता है।',
      explanationGu: 'હોસ્પિટલો, શાળાઓ, અદાલતો અને શાંત વિસ્તારોની નજીક લાગુ પડે છે.',
    ),
    _sign(
      id: 'sign_speed_limit_50',
      code: 'IRC-M11',
      category: 'mandatory',
      nameEn: 'Speed Limit 50 km/h',
      nameHi: 'गति सीमा 50 किमी/घंटा',
      nameGu: 'ગતિ મર્યાદા 50 કિમી/કલાક',
      meaningEn: 'Maximum permitted speed is 50 km/h.',
      meaningHi: 'अधिकतम अनुमत गति 50 किमी/घंटा है।',
      meaningGu: 'મહત્તમ માન્ય ગતિ 50 કિમી/કલાક છે.',
      explanationEn: 'Never exceed the posted numeric speed even when traffic is light.',
      explanationHi: 'यातायात कम होने पर भी निर्धारित गति सीमा से अधिक तेज़ न चलें।',
      explanationGu: 'ટ્રાફિક ઓછો હોય ત્યારે પણ દર્શાવેલ ગતિ મર્યાદા કરતાં વધુ ઝડપે ન ચલાવો.',
    ),
    _sign(
      id: 'sign_no_parking',
      code: 'IRC-M12',
      category: 'mandatory',
      nameEn: 'No Parking',
      nameHi: 'पार्किंग निषेध (No Parking)',
      nameGu: 'પાર્કિંગ નિષેધ (No Parking)',
      meaningEn: 'Parking of vehicles is prohibited along this kerb.',
      meaningHi: 'इस सड़क किनारे वाहनों की पार्किंग वर्जित है।',
      meaningGu: 'આ રસ્તાની કિનારી પર વાહનો પાર્ક કરવાની મનાઈ છે.',
      explanationEn: 'Brief halting to drop or pick up passengers is permitted only if it does not obstruct traffic.',
      explanationHi: 'यात्रियों को उतारने या चढ़ाने के लिए क्षणिक रुकना तभी अनुमत है जब यातायात बाधित न हो।',
      explanationGu: 'મુસાફરોને ઉતારવા કે બેસાડવા ક્ષણભર ઊભા રહેવાની પરવાનગી ત્યારે જ છે જો ટ્રાફિક અવરોધાય નહીં.',
    ),
    _sign(
      id: 'sign_no_stopping',
      code: 'IRC-M13',
      category: 'mandatory',
      nameEn: 'No Stopping or Standing',
      nameHi: 'रुकना या खड़ा होना मना है',
      nameGu: 'ઊભા રહેવાની સંપૂર્ણ મનાઈ',
      meaningEn: 'Vehicles must not stop or stand even momentarily.',
      meaningHi: 'वाहनों को एक पल के लिए भी रुकना या खड़ा होना मना है।',
      meaningGu: 'વાહનોને એક ક્ષણ માટે પણ ઊભા રહેવાની મનાઈ છે.',
      explanationEn: 'Used on high-speed corridors, bridges, tunnels, and critical bottlenecks.',
      explanationHi: 'तेज़ गति वाले मार्गों, पुलों, सुरंगों और व्यस्त चौराहों पर लगाया जाता है।',
      explanationGu: 'ઝડપી માર્ગો, પુલો, ટનલ અને મહત્વના ચોક પર મૂકવામાં આવે છે.',
    ),
    _sign(
      id: 'sign_compulsory_left',
      code: 'IRC-M14',
      category: 'mandatory',
      nameEn: 'Compulsory Keep Left',
      nameHi: 'बाएँ चलना अनिवार्य',
      nameGu: 'ડાબી બાજુ રાખવું ફરજિયાત',
      meaningEn: 'Drivers must keep their vehicle to the left of the sign.',
      meaningHi: 'चालकों को अपना वाहन संकेत के बाईं ओर रखना अनिवार्य है।',
      meaningGu: 'ડ્રાઇવરોએ પોતાનું વાહન ચિહ્નની ડાબી બાજુએ રાખવું ફરજિયાત છે.',
      explanationEn: 'Placed on traffic islands, central medians, and road works.',
      explanationHi: 'ट्रैफ़िक आइलैंड, डिवाइडर और सड़क निर्माण स्थलों पर लगाया जाता है।',
      explanationGu: 'ટ્રાફિક આઇલેન્ડ, ડિવાઇડર અને રસ્તાના સમારકામ સ્થળોએ મૂકવામાં આવે છે.',
    ),
    _sign(
      id: 'sign_compulsory_ahead',
      code: 'IRC-M15',
      category: 'mandatory',
      nameEn: 'Compulsory Ahead Only',
      nameHi: 'केवल सीधा चलना अनिवार्य',
      nameGu: 'માત્ર સીધા જવું ફરજિયાત',
      meaningEn: 'Vehicles must move straight ahead; turning is prohibited.',
      meaningHi: 'वाहनों को केवल सीधा आगे बढ़ना अनिवार्य है; मुड़ना वर्जित है।',
      meaningGu: 'વાહનોએ માત્ર સીધા આગળ વધવું ફરજિયાત છે; વળવાની મનાઈ છે.',
      explanationEn: 'Blue circular sign with an upward white arrow indicates mandatory forward movement.',
      explanationHi: 'ऊपर की ओर सफेद तीर वाला नीला गोलाकार संकेत अनिवार्य सीधी दिशा दर्शाता है।',
      explanationGu: 'ઉપર તરફ સફેદ તીર ધરાવતું વાદળી ગોળાકાર ચિહ્ન ફરજિયાત સીધી દિશા દર્શાવે છે.',
    ),
    _sign(
      id: 'sign_compulsory_turn_right',
      code: 'IRC-M16',
      category: 'mandatory',
      nameEn: 'Compulsory Turn Right',
      nameHi: 'दाएँ मुड़ना अनिवार्य',
      nameGu: 'જમણી બાજુ વળવું ફરજિયાત',
      meaningEn: 'Drivers must turn right at this junction.',
      meaningHi: 'चालकों को इस चौराहे पर दाईं ओर मुड़ना अनिवार्य है।',
      meaningGu: 'ડ્રાઇવરોએ આ ચોક પર જમણી બાજુ વળવું ફરજિયાત છે.',
      explanationEn: 'Indicates a mandatory right turn due to one-way routing or road closure ahead.',
      explanationHi: 'आगे एकतरफा मार्ग या रास्ता बंद होने के कारण अनिवार्य दायाँ मोड़ दर्शाता है।',
      explanationGu: 'આગળ એકમાર્ગી રસ્તો અથવા રસ્તો બંધ હોવાને કારણે ફરજિયાત જમણો વળાંક દર્શાવે છે.',
    ),
    _sign(
      id: 'sign_compulsory_horn',
      code: 'IRC-M17',
      category: 'mandatory',
      nameEn: 'Compulsory Sound Horn',
      nameHi: 'हॉर्न बजाना अनिवार्य',
      nameGu: 'હોર્ન વગાડવું ફરજિયાત',
      meaningEn: 'Sound your horn to alert oncoming traffic around blind turns.',
      meaningHi: 'अंधे मोड़ों पर सामने से आने वाले यातायात को सचेत करने के लिए हॉर्न बजाएँ।',
      meaningGu: 'અંધાળા વળાંકો પર સામેથી આવતા ટ્રાફિકને સાવચેત કરવા હોર્ન વગાડો.',
      explanationEn: 'Commonly installed on sharp mountain blind curves where visibility is obstructed.',
      explanationHi: 'पहाड़ी सड़कों के तीखे अंधे मोड़ों पर लगाया जाता है जहाँ दृश्यता सीमित होती है।',
      explanationGu: 'પહાડી રસ્તાઓના તીવ્ર અંધાળા વળાંકો પર મૂકવામાં આવે છે જ્યાં દૃશ્યતા મર્યાદિત હોય છે.',
    ),

    // 13 Cautionary Signs (IRC:67)
    _sign(
      id: 'sign_right_curve',
      code: 'IRC-C01',
      category: 'cautionary',
      nameEn: 'Right Hand Curve',
      nameHi: 'दायाँ मोड़',
      nameGu: 'જમણી બાજુ વળાંક',
      meaningEn: 'Road curves sharply to the right ahead.',
      meaningHi: 'आगे सड़क दाईं ओर मुड़ती है।',
      meaningGu: 'આગળ રસ્તો જમણી બાજુ વળે છે.',
      explanationEn: 'Reduce speed before entering the curve, stay in your lane, and avoid overtaking.',
      explanationHi: 'मोड़ में प्रवेश करने से पहले गति कम करें, अपनी लेन में रहें और ओवरटेक न करें।',
      explanationGu: 'વળાંકમાં પ્રવેશતા પહેલાં ગતિ ઘટાડો, તમારી લેનમાં રહો અને ઓવરટેક ન કરો.',
    ),
    _sign(
      id: 'sign_left_curve',
      code: 'IRC-C02',
      category: 'cautionary',
      nameEn: 'Left Hand Curve',
      nameHi: 'बायाँ मोड़',
      nameGu: 'ડાબી બાજુ વળાંક',
      meaningEn: 'Road curves sharply to the left ahead.',
      meaningHi: 'आगे सड़क बाईं ओर मुड़ती है।',
      meaningGu: 'આગળ રસ્તો ડાબી બાજુ વળે છે.',
      explanationEn: 'Brake gently on the straight approach and accelerate smoothly only as the road straightens.',
      explanationHi: 'सीधे मार्ग पर ही धीरे से ब्रेक लगाएँ और सड़क सीधी होने पर ही गति बढ़ाएँ।',
      explanationGu: 'સીધા રસ્તા પર જ ધીમેથી બ્રેક લગાવો અને રસ્તો સીધો થાય ત્યારે જ ગતિ વધારો.',
    ),
    _sign(
      id: 'sign_hairpin_right',
      code: 'IRC-C03',
      category: 'cautionary',
      nameEn: 'Right Hair Pin Bend',
      nameHi: 'दायाँ हेयर पिन मोड़',
      nameGu: 'જમણો હેર પિન વળાંક',
      meaningEn: 'Extremely sharp U-shaped bend to the right ahead.',
      meaningHi: 'आगे दाईं ओर अत्यंत तीखा यू-आकार का मोड़ है।',
      meaningGu: 'આગળ જમણી બાજુ અત્યંત તીવ્ર U-આકારનો વળાંક છે.',
      explanationEn: 'Shift to a lower gear before the bend and keep well to the left of the carriageway.',
      explanationHi: 'मोड़ से पहले निचले गियर में आएँ और सड़क के बाईं ओर ही रहें।',
      explanationGu: 'વળાંક પહેલાં નીચા ગિયરમાં આવો અને રસ્તાની ડાબી બાજુએ જ રહો.',
    ),
    _sign(
      id: 'sign_narrow_road',
      code: 'IRC-C04',
      category: 'cautionary',
      nameEn: 'Narrow Road Ahead',
      nameHi: 'आगे संकरी सड़क है',
      nameGu: 'આગળ સાંકડો રસ્તો છે',
      meaningEn: 'Carriageway width decreases ahead.',
      meaningHi: 'आगे सड़क की चौड़ाई कम हो जाती है।',
      meaningGu: 'આગળ રસ્તાની પહોળાઈ ઘટે છે.',
      explanationEn: 'Slow down and be prepared to yield to oncoming traffic.',
      explanationHi: 'गति धीमी करें और सामने से आने वाले यातायात को रास्ता देने के लिए तैयार रहें।',
      explanationGu: 'ગતિ ધીમી કરો અને સામેથી આવતા ટ્રાફિકને રસ્તો આપવા તૈયાર રહો.',
    ),
    _sign(
      id: 'sign_narrow_bridge',
      code: 'IRC-C05',
      category: 'cautionary',
      nameEn: 'Narrow Bridge',
      nameHi: 'आगे संकरा पुल है',
      nameGu: 'આગળ સાંકડો પુલ છે',
      meaningEn: 'Bridge ahead is narrower than the approach road.',
      meaningHi: 'आगे का पुल मुख्य सड़क की तुलना में संकरा है।',
      meaningGu: 'આગળનો પુલ મુખ્ય રસ્તા કરતાં સાંકડો છે.',
      explanationEn: 'Never overtake on a narrow bridge; wait if a heavy vehicle is already crossing.',
      explanationHi: 'संकरे पुल पर कभी ओवरटेक न करें; यदि भारी वाहन पार कर रहा हो तो प्रतीक्षा करें।',
      explanationGu: 'સાંકડા પુલ પર ક્યારેય ઓવરટેક ન કરો; જો ભારે વાહન પસાર થઈ રહ્યું હોય તો રાહ જુઓ.',
    ),
    _sign(
      id: 'sign_slippery_road',
      code: 'IRC-C06',
      category: 'cautionary',
      nameEn: 'Slippery Road',
      nameHi: 'फिसलन भरी सड़क',
      nameGu: 'લપસણો રસ્તો',
      meaningEn: 'Road surface ahead may be slippery due to water, oil, or mud.',
      meaningHi: 'आगे पानी, तेल या कीचड़ के कारण सड़क फिसलन भरी हो सकती है।',
      meaningGu: 'આગળ પાણી, તેલ અથવા કાદવને કારણે રસ્તો લપસણો હોઈ શકે છે.',
      explanationEn: 'Avoid sudden braking or sharp steering movements to prevent skidding.',
      explanationHi: 'फिसलने से बचने के लिए अचानक ब्रेक लगाने या तेज़ी से स्टीयरिंग मोड़ने से बचें।',
      explanationGu: 'લપસવાથી બચવા માટે અચાનક બ્રેક મારવાનું કે ઝડપથી સ્ટીયરિંગ ફેરવવાનું ટાળો.',
    ),
    _sign(
      id: 'sign_pedestrian_crossing',
      code: 'IRC-C07',
      category: 'cautionary',
      nameEn: 'Pedestrian Crossing Ahead',
      nameHi: 'आगे पैदल पारपथ है',
      nameGu: 'આગળ રાહદારી ક્રોસિંગ છે',
      meaningEn: 'Zebra crossing ahead where pedestrians cross the road.',
      meaningHi: 'आगे ज़ेबरा क्रॉसिंग है जहाँ पैदल यात्री सड़क पार करते हैं।',
      meaningGu: 'આગળ ઝેબ્રા ક્રોસિંગ છે જ્યાં રાહદારીઓ રસ્તો ઓળંગે છે.',
      explanationEn: 'Slow down and stop before the stop line if pedestrians are crossing.',
      explanationHi: 'गति धीमी करें और यदि पैदल यात्री सड़क पार कर रहे हों तो स्टॉप लाइन से पहले रुकें।',
      explanationGu: 'ગતિ ધીમી કરો અને જો રાહદારીઓ રસ્તો ઓળંગતા હોય તો સ્ટોપ લાઇન પહેલાં ઊભા રહો.',
    ),
    _sign(
      id: 'sign_school_ahead',
      code: 'IRC-C08',
      category: 'cautionary',
      nameEn: 'School Ahead',
      nameHi: 'आगे स्कूल है',
      nameGu: 'આગળ શાળા છે',
      meaningEn: 'School zone ahead; watch carefully for children.',
      meaningHi: 'आगे स्कूल क्षेत्र है; बच्चों का विशेष ध्यान रखें।',
      meaningGu: 'આગળ શાળા વિસ્તાર છે; બાળકોનું ખાસ ધ્યાન રાખો.',
      explanationEn: 'Reduce speed to 25 km/h or lower and be ready to stop suddenly.',
      explanationHi: 'गति घटाकर 25 किमी/घंटा या उससे कम रखें और अचानक रुकने के लिए तैयार रहें।',
      explanationGu: 'ગતિ ઘટાડીને 25 કિમી/કલાક કે તેથી ઓછી રાખો અને અચાનક ઊભા રહેવા તૈયાર રહો.',
    ),
    _sign(
      id: 'sign_men_at_work',
      code: 'IRC-C09',
      category: 'cautionary',
      nameEn: 'Men at Work',
      nameHi: 'आगे सड़क पर काम चल रहा है',
      nameGu: 'આગળ રસ્તા પર કામ ચાલુ છે',
      meaningEn: 'Road maintenance or construction workers are present ahead.',
      meaningHi: 'आगे सड़क मरम्मत या निर्माण कार्य चल रहा है।',
      meaningGu: 'આગળ રસ્તાનું સમારકામ અથવા બાંધકામ ચાલી રહ્યું છે.',
      explanationEn: 'Slow down, follow temporary diversions, and maintain safe clearance from workers.',
      explanationHi: 'गति धीमी करें, अस्थायी मार्ग संकेतों का पालन करें और श्रमिकों से सुरक्षित दूरी रखें।',
      explanationGu: 'ગતિ ધીમી કરો, હંગામી ડાયવર્ઝનનું પાલન કરો અને કામદારોથી સલામત અંતર રાખો.',
    ),
    _sign(
      id: 'sign_roundabout',
      code: 'IRC-C10',
      category: 'cautionary',
      nameEn: 'Roundabout Ahead',
      nameHi: 'आगे गोलचक्कर है',
      nameGu: 'આગળ રાઉન્ડઅબાઉટ (સર્કલ) છે',
      meaningEn: 'Circular traffic rotary intersection ahead.',
      meaningHi: 'आगे गोलाकार ट्रैफ़िक चौराहा (गोलचक्कर) है।',
      meaningGu: 'આગળ ગોળાકાર ટ્રાફિક ચોક (સર્કલ) છે.',
      explanationEn: 'Slow down and yield to vehicles already circulating inside the roundabout from your right.',
      explanationHi: 'गति धीमी करें और गोलचक्कर में पहले से दाईं ओर से आ रहे वाहनों को रास्ता दें।',
      explanationGu: 'ગતિ ધીમી કરો અને સર્કલમાં અગાઉથી જમણી બાજુથી આવતા વાહનોને રસ્તો આપો.',
    ),
    _sign(
      id: 'sign_crossroads',
      code: 'IRC-C11',
      category: 'cautionary',
      nameEn: 'Crossroads Ahead',
      nameHi: 'आगे चौराहा है',
      nameGu: 'આગળ ચાર રસ્તા (ચોક) છે',
      meaningEn: 'Major intersection crossing ahead.',
      meaningHi: 'आगे प्रमुख चौराहा है।',
      meaningGu: 'આગળ મુખ્ય ચાર રસ્તા છે.',
      explanationEn: 'Reduce speed, scan left and right, and do not overtake near the intersection.',
      explanationHi: 'गति कम करें, बाएँ और दाएँ देखें और चौराहे के पास ओवरटेक न करें।',
      explanationGu: 'ગતિ ઘટાડો, ડાબી અને જમણી બાજુ જુઓ અને ચોક નજીક ઓવરટેક ન કરો.',
    ),
    _sign(
      id: 'sign_steep_ascent',
      code: 'IRC-C12',
      category: 'cautionary',
      nameEn: 'Steep Ascent',
      nameHi: 'तीव्र चढ़ाई',
      nameGu: 'તીવ્ર ચઢાણ',
      meaningEn: 'Road climbs steeply upward ahead.',
      meaningHi: 'आगे सड़क पर खड़ी चढ़ाई है।',
      meaningGu: 'આગળ રસ્તા પર સીધું ચઢાણ છે.',
      explanationEn: 'Engage a lower gear early to maintain engine torque; uphill vehicles have right-of-way.',
      explanationHi: 'पर्याप्त शक्ति बनाए रखने के लिए पहले से निचला गियर लगाएँ; चढ़ते वाहनों को प्राथमिकता मिलती है।',
      explanationGu: 'પૂરતી શક્તિ જાળવવા અગાઉથી નીચું ગિયર લગાવો; ચઢતા વાહનોને પ્રાથમિકતા મળે છે.',
    ),
    _sign(
      id: 'sign_level_crossing',
      code: 'IRC-C13',
      category: 'cautionary',
      nameEn: 'Unguarded Level Crossing',
      nameHi: 'बिना फाटक रेलवे क्रॉसिंग',
      nameGu: 'ફાટક વગરનું રેલવે ક્રોસિંગ',
      meaningEn: 'Railway track crossing without gates ahead (200m / 100m).',
      meaningHi: 'आगे बिना फाटक वाला रेलवे क्रॉसिंग है।',
      meaningGu: 'આગળ ફાટક વગરનું રેલવે ક્રોસિંગ છે.',
      explanationEn: 'Stop completely before the track, look both ways, and cross only when no train is approaching.',
      explanationHi: 'पटरी से पहले पूरी तरह रुकें, दोनों तरफ देखें और कोई ट्रेन न आ रही हो तभी पार करें।',
      explanationGu: 'પાટા પહેલાં સંપૂર્ણ ઊભા રહો, બંને તરફ જુઓ અને કોઈ ટ્રેન ન આવતી હોય ત્યારે જ ઓળંગો.',
    ),

    // 10 Informatory Signs (IRC:67)
    _sign(
      id: 'sign_public_telephone',
      code: 'IRC-I01',
      category: 'informatory',
      nameEn: 'Public Telephone',
      nameHi: 'सार्वजनिक टेलीफ़ोन',
      nameGu: 'જાહેર ટેલિફોન',
      meaningEn: 'Public telephone booth or emergency call facility nearby.',
      meaningHi: 'पास में सार्वजनिक टेलीफ़ोन सुविधा उपलब्ध है।',
      meaningGu: 'નજીકમાં જાહેર ટેલિફોન સુવિધા ઉપલબ્ધ છે.',
      explanationEn: 'Helpful on highways where mobile network coverage may be intermittent.',
      explanationHi: 'राजमार्गों पर उपयोगी जहाँ मोबाइल नेटवर्क सीमित हो सकता है।',
      explanationGu: 'હાઇવે પર ઉપયોગી જ્યાં મોબાઇલ નેટવર્ક મર્યાદિત હોઈ શકે છે.',
    ),
    _sign(
      id: 'sign_petrol_pump',
      code: 'IRC-I02',
      category: 'informatory',
      nameEn: 'Petrol Pump / Fuel Station',
      nameHi: 'पेट्रोल पंप',
      nameGu: 'પેટ્રોલ પંપ',
      meaningEn: 'Fuel filling station is located ahead or at the indicated distance.',
      meaningHi: 'आगे या दर्शाई गई दूरी पर पेट्रोल पंप स्थित है।',
      meaningGu: 'આગળ અથવા દર્શાવેલ અંતરે પેટ્રોલ પંપ આવેલો છે.',
      explanationEn: 'Switch off your engine and avoid using mobile phones or open flames inside fuel stations.',
      explanationHi: 'पेट्रोल पंप परिसर में इंजन बंद रखें और मोबाइल फ़ोन या आग का उपयोग न करें।',
      explanationGu: 'પેટ્રોલ પંપ પરિસરમાં એન્જિન બંધ રાખો અને મોબાઇલ ફોન કે ખુલ્લી જ્યોતનો ઉપયોગ ન કરો.',
    ),
    _sign(
      id: 'sign_hospital',
      code: 'IRC-I03',
      category: 'informatory',
      nameEn: 'Hospital',
      nameHi: 'अस्पताल (Hospital)',
      nameGu: 'હોસ્પિટલ (Hospital)',
      meaningEn: 'Medical hospital facility is located nearby.',
      meaningHi: 'पास में अस्पताल की सुविधा उपलब्ध है।',
      meaningGu: 'નજીકમાં હોસ્પિટલની સુવિધા ઉપલબ્ધ છે.',
      explanationEn: 'Do not blow horn unnecessarily and give way to ambulances entering or exiting.',
      explanationHi: 'अनावश्यक हॉर्न न बजाएँ और अंदर-बाहर आने वाली एम्बुलेंस को रास्ता दें।',
      explanationGu: 'બિનજરૂરી હોર્ન વગાડશો નહીં અને અંદર-બહાર આવતી એમ્બ્યુલન્સને રસ્તો આપો.',
    ),
    _sign(
      id: 'sign_first_aid',
      code: 'IRC-I04',
      category: 'informatory',
      nameEn: 'First Aid Post',
      nameHi: 'प्राथमिक उपचार केंद्र',
      nameGu: 'પ્રાથમિક સારવાર કેન્દ્ર',
      meaningEn: 'Emergency first-aid medical post is available nearby.',
      meaningHi: 'आपातकालीन प्राथमिक उपचार केंद्र पास में उपलब्ध है।',
      meaningGu: 'કટોકટી પ્રાથમિક સારવાર કેન્દ્ર નજીકમાં ઉપલબ્ધ છે.',
      explanationEn: 'Provides immediate basic medical care for minor road injuries on highways.',
      explanationHi: 'राजमार्गों पर चोट लगने की स्थिति में त्वरित प्राथमिक चिकित्सा प्रदान करता है।',
      explanationGu: 'હાઇવે પર ઈજા થવાની સ્થિતિમાં તાત્કાલિક પ્રાથમિક સારવાર પૂરી પાડે છે.',
    ),
    _sign(
      id: 'sign_eating_place',
      code: 'IRC-I05',
      category: 'informatory',
      nameEn: 'Eating Place',
      nameHi: 'भोजनालय / जलपान गृह',
      nameGu: 'ભોજનાલય / નાસ્તા ગૃહ',
      meaningEn: 'Restaurant or refreshment facility available ahead.',
      meaningHi: 'आगे भोजनालय या जलपान की सुविधा उपलब्ध है।',
      meaningGu: 'આગળ ભોજનાલય અથવા નાસ્તાની સુવિધા ઉપલબ્ધ છે.',
      explanationEn: 'Park only in the designated parking bay off the main highway carriageway.',
      explanationHi: 'केवल मुख्य राजमार्ग से हटकर निर्धारित पार्किंग स्थान पर ही वाहन खड़ा करें।',
      explanationGu: 'માત્ર મુખ્ય હાઇવેથી દૂર નિર્ધારિત પાર્કિંગ જગ્યામાં જ વાહન પાર્ક કરો.',
    ),
    _sign(
      id: 'sign_resting_place',
      code: 'IRC-I06',
      category: 'informatory',
      nameEn: 'Resting Place',
      nameHi: 'विश्राम गृह',
      nameGu: 'વિશ્રામ ગૃહ',
      meaningEn: 'Rest house or motel facility for fatigued travellers.',
      meaningHi: 'थके हुए यात्रियों के लिए विश्राम गृह उपलब्ध है।',
      meaningGu: 'થાકેલા મુસાફરો માટે વિશ્રામ ગૃહ ઉપલબ્ધ છે.',
      explanationEn: 'Stop and rest whenever you experience drowsiness during long-distance driving.',
      explanationHi: 'लंबी दूरी की ड्राइविंग के दौरान नींद या थकान महसूस होने पर रुककर विश्राम करें।',
      explanationGu: 'લાંબા અંતરના ડ્રાઇવિંગ દરમિયાન ઊંઘ કે થાક અનુભવાય ત્યારે ઊભા રહીને આરામ કરો.',
    ),
    _sign(
      id: 'sign_no_through_road',
      code: 'IRC-I07',
      category: 'informatory',
      nameEn: 'No Through Road',
      nameHi: 'आगे बंद रास्ता',
      nameGu: 'આગળ બંધ રસ્તો',
      meaningEn: 'Dead-end street ahead with no exit for through traffic.',
      meaningHi: 'आगे बंद गली है; आगे निकलने का कोई रास्ता नहीं है।',
      meaningGu: 'આગળ બંધ શેરી છે; આગળ નીકળવાનો કોઈ રસ્તો નથી.',
      explanationEn: 'Enter only if your destination lies on this street.',
      explanationHi: 'तभी प्रवेश करें जब आपका गंतव्य इसी सड़क पर स्थित हो।',
      explanationGu: 'તમારું ગંતવ્ય આ જ રસ્તા પર હોય તો જ પ્રવેશ કરો.',
    ),
    _sign(
      id: 'sign_parking_both',
      code: 'IRC-I08',
      category: 'informatory',
      nameEn: 'Parking Both Sides',
      nameHi: 'दोनों तरफ पार्किंग',
      nameGu: 'બંને બાજુ પાર્કિંગ',
      meaningEn: 'Authorized parking is allowed on both sides of the road.',
      meaningHi: 'सड़क के दोनों ओर पार्किंग की अनुमति है।',
      meaningGu: 'રસ્તાની બંને બાજુ પાર્કિંગની પરવાનગી છે.',
      explanationEn: 'Park neatly within marked bays without blocking driveways.',
      explanationHi: 'निजी प्रवेश द्वारों को अवरुद्ध किए बिना चिह्नित स्थान में व्यवस्थित रूप से पार्क करें।',
      explanationGu: 'પ્રવેશદ્વાર અવરોધ્યા વિના ચિહ્નિત જગ્યામાં વ્યવસ્થિત રીતે પાર્ક કરો.',
    ),
    _sign(
      id: 'sign_bus_stop',
      code: 'IRC-I09',
      category: 'informatory',
      nameEn: 'Bus Stop',
      nameHi: 'बस स्टॉप',
      nameGu: 'બસ સ્ટોપ',
      meaningEn: 'Designated public bus boarding and alighting stop.',
      meaningHi: 'सार्वजनिक बसों के रुकने का निर्धारित स्थान।',
      meaningGu: 'જાહેર બસો ઊભા રહેવાનું નિર્ધારિત સ્થાન.',
      explanationEn: 'Do not park private vehicles at a bus stop and watch for passengers crossing.',
      explanationHi: 'बस स्टॉप पर निजी वाहन पार्क न करें और सड़क पार करते यात्रियों का ध्यान रखें।',
      explanationGu: 'બસ સ્ટોપ પર ખાનગી વાહન પાર્ક ન કરો અને રસ્તો ઓળંગતા મુસાફરોનું ધ્યાન રાખો.',
    ),
    _sign(
      id: 'sign_pedestrian_subway',
      code: 'IRC-I10',
      category: 'informatory',
      nameEn: 'Pedestrian Subway',
      nameHi: 'पैदल भूमिगत मार्ग (Subway)',
      nameGu: 'રાહદારી ભોંયરું (Subway)',
      meaningEn: 'Underground walkway for pedestrians to cross safely.',
      meaningHi: 'पैदल यात्रियों के सुरक्षित पार करने के लिए भूमिगत मार्ग।',
      meaningGu: 'રાહદારીઓને સલામત રીતે રસ્તો ઓળંગવા માટે ભોંયરું.',
      explanationEn: 'Pedestrians should use the subway rather than crossing high-speed lanes.',
      explanationHi: 'पैदल यात्रियों को तेज़ गति वाली सड़कों के बजाय भूमिगत मार्ग का उपयोग करना चाहिए।',
      explanationGu: 'રાહદારીઓએ ઝડપી રસ્તાઓ ઓળંગવાને બદલે ભોંયરાનો ઉપયોગ કરવો જોઈએ.',
    ),
  ];

  static DbRow _question({
    required String id,
    required String topicId,
    required String questionEn,
    required String questionHi,
    required String questionGu,
    required List<String> optionsEn,
    required List<String> optionsHi,
    required List<String> optionsGu,
    required int correctIndex,
    required String explanationEn,
    required String explanationHi,
    required String explanationGu,
    String difficulty = 'standard',
    String? signId,
  }) {
    return <String, Object?>{
      'id': id,
      'topic_id': topicId,
      'question_en': questionEn,
      'question_hi': questionHi,
      'question_gu': questionGu,
      'options_en': jsonEncode(optionsEn),
      'options_hi': jsonEncode(optionsHi),
      'options_gu': jsonEncode(optionsGu),
      'correct_index': correctIndex,
      'explanation_en': explanationEn,
      'explanation_hi': explanationHi,
      'explanation_gu': explanationGu,
      'difficulty': difficulty,
      'sign_id': signId,
      'provenance': 'bundled_curated',
    };
  }

  static final List<DbRow> _questions = <DbRow>[
    _question(
      id: 'q_mand_1',
      topicId: 'topic_mandatory_signs',
      signId: 'sign_stop',
      questionEn: 'What shape is an Indian STOP traffic sign?',
      questionHi: 'भारतीय STOP यातायात संकेत का आकार क्या होता है?',
      questionGu: 'ભારતીય STOP ટ્રાફિક ચિહ્નનો આકાર કેવો હોય છે?',
      optionsEn: <String>[
        'Octagonal (8-sided) in red with white border',
        'Inverted triangle in yellow',
        'Blue square with white border',
        'Circular in green',
      ],
      optionsHi: <String>[
        'लाल रंग में सफेद बॉर्डर वाला अष्टकोण (8-भुजा)',
        'पीले रंग का उल्टा त्रिभुज',
        'सफेद बॉर्डर वाला नीला वर्ग',
        'हरे रंग का वृत्त',
      ],
      optionsGu: <String>[
        'લાલ રંગમાં સફેદ કિનારી સાથે અષ્ટકોણ (8-બાજુ)',
        'પીળા રંગનો ઊંધો ત્રિકોણ',
        'સફેદ કિનારી સાથે વાદળી ચોરસ',
        'લીલા રંગનું વર્તુળ',
      ],
      correctIndex: 0,
      explanationEn:
          'Under IRC:67, the STOP sign is uniquely octagonal (8-sided) with a red background so drivers can recognize it even from behind.',
      explanationHi:
          'IRC:67 के तहत STOP संकेत अद्वितीय रूप से अष्टकोणीय (8-भुजा) होता है ताकि चालक इसे पीछे से भी पहचान सकें।',
      explanationGu:
          'IRC:67 હેઠળ STOP ચિહ્ન અષ્ટકોણ (8-બાજુ) આકારનું હોય છે જેથી ડ્રાઇવરો તેને પાછળથી પણ ઓળખી શકે.',
    ),
    _question(
      id: 'q_mand_2',
      topicId: 'topic_mandatory_signs',
      signId: 'sign_give_way',
      questionEn: 'What does an inverted red-bordered triangle sign indicate?',
      questionHi: 'लाल बॉर्डर वाला उल्टा त्रिभुज संकेत क्या दर्शाता है?',
      questionGu: 'લાલ કિનારીવાળો ઊંધો ત્રિકોણ ચિહ્ન શું દર્શાવે છે?',
      optionsEn: <String>[
        'Give Way to traffic on the major road',
        'Hospital ahead',
        'Steep descent ahead',
        'Parking allowed',
      ],
      optionsHi: <String>[
        'मुख्य सड़क के यातायात को रास्ता दें (Give Way)',
        'आगे अस्पताल है',
        'आगे तीव्र ढलान है',
        'पार्किंग की अनुमति है',
      ],
      optionsGu: <String>[
        'મુખ્ય રસ્તાના ટ્રાફિકને રસ્તો આપો (Give Way)',
        'આગળ હોસ્પિટલ છે',
        'આગળ તીવ્ર ઢાળ છે',
        'પાર્કિંગની મંજૂરી છે',
      ],
      correctIndex: 0,
      explanationEn:
          'The inverted triangle is the mandatory Give Way sign requiring you to yield to main-road traffic.',
      explanationHi:
          'उल्टा त्रिभुज अनिवार्य Give Way संकेत है जो मुख्य सड़क के यातायात को रास्ता देने का निर्देश देता है।',
      explanationGu:
          'ઊંધો ત્રિકોણ ફરજિયાત Give Way ચિહ્ન છે જે મુખ્ય રસ્તાના ટ્રાફિકને રસ્તો આપવાનો નિર્દેશ આપે છે.',
    ),
    _question(
      id: 'q_caut_1',
      topicId: 'topic_cautionary_signs',
      signId: 'sign_school_ahead',
      questionEn: 'Cautionary traffic signs in India are displayed inside which geometric shape?',
      questionHi: 'भारत में चेतावनी यातायात संकेत किस ज्यामितीय आकार में प्रदर्शित किए जाते हैं?',
      questionGu: 'ભારતમાં સાવચેતી ટ્રાફિક ચિહ્નો કયા ભૌમિતિક આકારમાં દર્શાવવામાં આવે છે?',
      optionsEn: <String>[
        'Upward-pointing triangle with red border',
        'Blue circle',
        'Green rectangle',
        'Red octagon',
      ],
      optionsHi: <String>[
        'लाल बॉर्डर वाला ऊपर की ओर त्रिभुज',
        'नीला वृत्त',
        'हरा आयत',
        'लाल अष्टकोण',
      ],
      optionsGu: <String>[
        'લાલ કિનારીવાળો ઉપર તરફનો ત્રિકોણ',
        'વાદળી વર્તુળ',
        'લીલો લંબચોરસ',
        'લાલ અષ્ટકોણ',
      ],
      correctIndex: 0,
      explanationEn:
          'All cautionary (warning) signs use an upward-pointing equilateral triangle with a red border.',
      explanationHi:
          'सभी चेतावनी संकेत लाल बॉर्डर वाले ऊपर की ओर इंगित समबाहु त्रिभुज में होते हैं।',
      explanationGu:
          'તમામ સાવચેતી ચિહ્નો લાલ કિનારીવાળા ઉપર તરફ નિર્દેશ કરતા સમબાજુ ત્રિકોણમાં હોય છે.',
    ),
    _question(
      id: 'q_info_1',
      topicId: 'topic_informatory_signs',
      signId: 'sign_hospital',
      questionEn: 'What should you do when you see a Hospital informatory sign?',
      questionHi: 'अस्पताल का सूचनात्मक संकेत दिखने पर आपको क्या करना चाहिए?',
      questionGu: 'હોસ્પિટલનું માહિતીપ્રદ ચિહ્ન દેખાય ત્યારે તમારે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Avoid honking and drive carefully',
        'Increase speed to pass quickly',
        'Sound horn continuously',
        'Park in front of the hospital gate',
      ],
      optionsHi: <String>[
        'हॉर्न न बजाएँ और सावधानी से वाहन चलाएँ',
        'जल्दी निकलने के लिए गति बढ़ाएँ',
        'लगातार हॉर्न बजाएँ',
        'अस्पताल के गेट के सामने पार्क करें',
      ],
      optionsGu: <String>[
        'હોર્ન વગાડવાનું ટાળો અને સાવચેતીથી વાહન ચલાવો',
        'ઝડપથી પસાર થવા ગતિ વધારો',
        'સતત હોર્ન વગાડો',
        'હોસ્પિટલના ગેટ સામે પાર્ક કરો',
      ],
      correctIndex: 0,
      explanationEn:
          'Hospitals are silence zones; avoid honking and yield to ambulances.',
      explanationHi:
          'अस्पताल शांत क्षेत्र होते हैं; हॉर्न न बजाएँ और एम्बुलेंस को रास्ता दें।',
      explanationGu:
          'હોસ્પિટલો શાંત વિસ્તારો છે; હોર્ન ન વગાડો અને એમ્બ્યુલન્સને રસ્તો આપો.',
    ),
    _question(
      id: 'q_sig_1',
      topicId: 'topic_traffic_signals',
      questionEn: 'What does a flashing amber traffic light at an intersection mean?',
      questionHi: 'चौराहे पर चमकती एम्बर (पीली) ट्रैफ़िक लाइट का क्या अर्थ है?',
      questionGu: 'ચોક પર ઝબકતી એમ્બર (પીળી) ટ્રાફિક લાઇટનો શું અર્થ થાય છે?',
      optionsEn: <String>[
        'Slow down and proceed with caution',
        'Accelerate before light turns red',
        'Road is closed permanently',
        'Only heavy vehicles may pass',
      ],
      optionsHi: <String>[
        'गति धीमी करें और सावधानी से आगे बढ़ें',
        'लाल बत्ती होने से पहले गति बढ़ाएँ',
        'सड़क स्थायी रूप से बंद है',
        'केवल भारी वाहन निकल सकते हैं',
      ],
      optionsGu: <String>[
        'ગતિ ધીમી કરો અને સાવચેતીપૂર્વક આગળ વધો',
        'લાલ લાઇટ થાય તે પહેલાં ગતિ વધારો',
        'રસ્તો કાયમી ધોરણે બંધ છે',
        'માત્ર ભારે વાહનો પસાર થઈ શકે છે',
      ],
      correctIndex: 0,
      explanationEn:
          'A flashing amber light warns drivers to reduce speed and cross the junction cautiously.',
      explanationHi:
          'चमकती एम्बर लाइट चालकों को गति कम करने और सावधानी से चौराहा पार करने की चेतावनी देती है।',
      explanationGu:
          'ઝબકતી એમ્બર લાઇટ ડ્રાઇવરોને ગતિ ઘટાડવા અને સાવચેતીપૂર્વક ચોક ઓળંગવાની ચેતવણી આપે છે.',
    ),
    _question(
      id: 'q_mark_1',
      topicId: 'topic_road_markings',
      questionEn: 'When is it permissible to cross a broken white centre line?',
      questionHi: 'टूटी सफेद मध्य रेखा को पार करना कब अनुमत है?',
      questionGu: 'તૂટક સફેદ મધ્ય રેખા ઓળંગવાની પરવાનગી ક્યારે હોય છે?',
      optionsEn: <String>[
        'When overtaking or changing lanes safely after signaling',
        'Never under any condition',
        'Only at night',
        'Only on blind curves',
      ],
      optionsHi: <String>[
        'संकेत देकर सुरक्षित रूप से ओवरटेक या लेन बदलते समय',
        'किसी भी स्थिति में नहीं',
        'केवल रात में',
        'केवल अंधे मोड़ों पर',
      ],
      optionsGu: <String>[
        'ઇન્ડિકેટર આપીને સલામત રીતે ઓવરટેક કે લેન બદલતી વખતે',
        'કોઈપણ સંજોગોમાં નહીં',
        'માત્ર રાત્રે',
        'માત્ર અંધાળા વળાંકો પર',
      ],
      correctIndex: 0,
      explanationEn:
          'Broken white lines allow lane changes and overtaking when the road ahead is clear and safe.',
      explanationHi:
          'टूटी सफेद रेखाएँ आगे रास्ता साफ और सुरक्षित होने पर लेन बदलने व ओवरटेक करने की अनुमति देती हैं।',
      explanationGu:
          'તૂટક સફેદ રેખાઓ આગળનો રસ્તો ખાલી અને સલામત હોય ત્યારે લેન બદલવાની અને ઓવરટેક કરવાની પરવાનગી આપે છે.',
    ),
    _question(
      id: 'q_gen_1',
      topicId: 'topic_general_rules',
      questionEn: 'How long is an Indian Learner\'s Licence valid from its date of issue?',
      questionHi: 'भारतीय लर्नर लाइसेंस जारी होने की तिथि से कितने समय तक वैध रहता है?',
      questionGu: 'ભારતીય લર્નર લાયસન્સ ઇશ્યૂ થયાની તારીખથી કેટલા સમય સુધી માન્ય રહે છે?',
      optionsEn: <String>[
        '6 months',
        '1 month',
        '1 year',
        '5 years',
      ],
      optionsHi: <String>[
        '6 महीने',
        '1 महीना',
        '1 वर्ष',
        '5 वर्ष',
      ],
      optionsGu: <String>[
        '6 મહિના',
        '1 મહિનો',
        '1 વર્ષ',
        '5 વર્ષ',
      ],
      correctIndex: 0,
      explanationEn:
          'A Learner\'s Licence is valid for 6 months; you may apply for a permanent driving test after 30 days.',
      explanationHi:
          'लर्नर लाइसेंस 6 महीने के लिए वैध होता है; 30 दिनों के बाद आप स्थायी ड्राइविंग टेस्ट के लिए आवेदन कर सकते हैं।',
      explanationGu:
          'લર્નર લાયસન્સ 6 મહિના માટે માન્ય રહે છે; 30 દિવસ પછી તમે કાયમી ડ્રાઇવિંગ ટેસ્ટ માટે અરજી કરી શકો છો.',
    ),
    _question(
      id: 'q_over_1',
      topicId: 'topic_overtaking_rules',
      signId: 'sign_overtaking_prohibited',
      questionEn: 'From which side should you normally overtake a moving vehicle in India?',
      questionHi: 'भारत में सामान्यतः चलते वाहन को किस ओर से ओवरटेक करना चाहिए?',
      questionGu: 'ભારતમાં સામાન્ય રીતે ચાલતા વાહનને કઈ બાજુથી ઓવરટેક કરવું જોઈએ?',
      optionsEn: <String>[
        'From the right side',
        'From the left side',
        'From either side using the shoulder',
        'By flashing high-beam continuously',
      ],
      optionsHi: <String>[
        'दाईं ओर से',
        'बाईं ओर से',
        'सड़क किनारे से किसी भी तरफ',
        'लगातार हाई-बीम चमकाकर',
      ],
      optionsGu: <String>[
        'જમણી બાજુથી',
        'ડાબી બાજુથી',
        'રસ્તાની કિનારી પરથી કોઈપણ બાજુ',
        'સતત હાઈ-બીમ ફ્લેશ કરીને',
      ],
      correctIndex: 0,
      explanationEn:
          'In right-hand-drive traffic keeping left, overtaking is performed from the right side.',
      explanationHi:
          'बाईं ओर चलने वाले यातायात में ओवरटेकिंग हमेशा दाईं ओर से की जाती है।',
      explanationGu:
          'ડાબી બાજુ ચાલતા ટ્રાફિકમાં ઓવરટેકિંગ હંમેશા જમણી બાજુથી કરવામાં આવે છે.',
    ),
    _question(
      id: 'q_park_1',
      topicId: 'topic_parking_rules',
      signId: 'sign_no_parking',
      questionEn: 'Where is parking strictly prohibited even if no sign board is posted?',
      questionHi: 'कोई संकेत बोर्ड न लगे होने पर भी कहाँ पार्किंग सख्त वर्जित है?',
      questionGu: 'કોઈ ચિહ્ન બોર્ડ ન લગાવ્યું હોય તો પણ ક્યાં પાર્કિંગ સખત પ્રતિબંધિત છે?',
      optionsEn: <String>[
        'On a footpath, zebra crossing, or near a road intersection',
        'In an authorized parking lot',
        'On a wide residential service lane with no markings',
        'Inside a private garage',
      ],
      optionsHi: <String>[
        'फुटपाथ, ज़ेबरा क्रॉसिंग या चौराहे के पास',
        'अधिकृत पार्किंग स्थल में',
        'चौड़ी आवासीय सर्विस लेन में',
        'निजी गैराज के अंदर',
      ],
      optionsGu: <String>[
        'ફૂટપાથ, ઝેબ્રા ક્રોસિંગ અથવા ચોકની નજીક',
        'અધિકૃત પાર્કિંગ સ્થળમાં',
        'પહોળી રહેણાંક સર્વિસ લેનમાં',
        'ખાનગી ગેરેજની અંદર',
      ],
      correctIndex: 0,
      explanationEn:
          'Parking on footpaths, pedestrian crossings, bridges, or close to junctions obstructs visibility and safety.',
      explanationHi:
          'फुटपाथ, ज़ेबरा क्रॉसिंग, पुल या चौराहे के पास पार्किंग करना यातायात और सुरक्षा में बाधा डालता है।',
      explanationGu:
          'ફૂટપાથ, ઝેબ્રા ક્રોસિંગ, પુલ કે ચોક નજીક પાર્કિંગ કરવું ટ્રાફિક અને સુરક્ષામાં અવરોધ ઊભો કરે છે.',
    ),
    _question(
      id: 'q_int_1',
      topicId: 'topic_intersection_rules',
      signId: 'sign_roundabout',
      questionEn: 'Who has right-of-way when you are entering a roundabout?',
      questionHi: 'गोलचक्कर (राउंडअबाउट) में प्रवेश करते समय किसको रास्ता देने का अधिकार होता है?',
      questionGu: 'રાઉન્ડઅબાઉટ (સર્કલ) માં પ્રવેશતી વખતે કોને રસ્તો મેળવવાનો અધિકાર હોય છે?',
      optionsEn: <String>[
        'Traffic already circulating inside the roundabout from your right',
        'Vehicles entering from the left',
        'Fastest approaching vehicle',
        'Vehicles honking first',
      ],
      optionsHi: <String>[
        'गोलचक्कर में पहले से दाईं ओर से घूम रहा यातायात',
        'बाईं ओर से प्रवेश करने वाले वाहन',
        'सबसे तेज़ आने वाला वाहन',
        'पहले हॉर्न बजाने वाला वाहन',
      ],
      optionsGu: <String>[
        'સર્કલમાં અગાઉથી જમણી બાજુથી ફરતો ટ્રાફિક',
        'ડાબી બાજુથી પ્રવેશતા વાહનો',
        'સૌથી ઝડપી આવતું વાહન',
        'પહેલા હોર્ન વગાડતું વાહન',
      ],
      correctIndex: 0,
      explanationEn:
          'Always yield to vehicles already inside the rotary approaching from your right.',
      explanationHi:
          'गोलचक्कर के अंदर दाईं ओर से आ रहे वाहनों को हमेशा पहले निकलने दें।',
      explanationGu:
          'સર્કલની અંદર જમણી બાજુથી આવતા વાહનોને હંમેશા પહેલા પસાર થવા દો.',
    ),
    _question(
      id: 'q_row_1',
      topicId: 'topic_right_of_way',
      signId: 'sign_steep_ascent',
      questionEn: 'On a narrow steep hill road, which vehicle has the right-of-way?',
      questionHi: 'संकीर्ण खड़ी पहाड़ी सड़क पर किस वाहन को प्राथमिकता (राइट-ऑफ-वे) होती है?',
      questionGu: 'સાંકડા સીધા પહાડી રસ્તા પર કયા વાહનને પ્રાથમિકતા (રાઇટ-ઓફ-વે) હોય છે?',
      optionsEn: <String>[
        'The vehicle climbing uphill',
        'The vehicle descending downhill',
        'The smaller vehicle',
        'The vehicle carrying luggage',
      ],
      optionsHi: <String>[
        'ऊपर चढ़ाई पर चढ़ता हुआ वाहन',
        'नीचे ढलान पर उतरता हुआ वाहन',
        'छोटा वाहन',
        'सामान ले जाने वाला वाहन',
      ],
      optionsGu: <String>[
        'ઉપર ચઢાણ ચઢતું વાહન',
        'નીચે ઢાળ ઉતરતું વાહન',
        'નાનું વાહન',
        'સામાન લઈ જતું વાહન',
      ],
      correctIndex: 0,
      explanationEn:
          'Restarting on a steep incline is harder; downhill traffic must stop and give way to uphill vehicles.',
      explanationHi:
          'खड़ी चढ़ाई पर रुककर दोबारा चलना कठिन होता है; इसलिए उतरते वाहन को रुककर चढ़ते वाहन को रास्ता देना चाहिए।',
      explanationGu:
          'તીવ્ર ચઢાણ પર ઊભા રહીને ફરી ચાલવું મુશ્કેલ હોય છે; તેથી ઉતરતા વાહને ઊભા રહીને ચઢતા વાહનને રસ્તો આપવો જોઈએ.',
    ),
    _question(
      id: 'q_safe_1',
      topicId: 'topic_road_safety',
      signId: 'sign_slippery_road',
      questionEn: 'Why should you maintain a greater following distance in rain or fog?',
      questionHi: 'बारिश या कोहरे में आगे वाले वाहन से अधिक दूरी क्यों रखनी चाहिए?',
      questionGu: 'વરસાદ કે ધુમ્મસમાં આગળના વાહનથી વધુ અંતર શા માટે રાખવું જોઈએ?',
      optionsEn: <String>[
        'Wet roads reduce tyre grip and increase braking distance',
        'To save fuel only',
        'Because headlights stop working in rain',
        'To allow overtaking from the left',
      ],
      optionsHi: <String>[
        'गीली सड़क पर टायर की पकड़ कम हो जाती है और रुकने की दूरी बढ़ जाती है',
        'केवल ईंधन बचाने के लिए',
        'क्योंकि बारिश में हेडलाइट काम नहीं करती',
        'बाईं ओर से ओवरटेक करने के लिए',
      ],
      optionsGu: <String>[
        'ભીના રસ્તા પર ટાયરની પકડ ઘટે છે અને બ્રેક મારવાનું અંતર વધી જાય છે',
        'માત્ર ઇંધણ બચાવવા માટે',
        'કારણ કે વરસાદમાં હેડલાઇટ કામ કરતી નથી',
        'ડાબી બાજુથી ઓવરટેક કરવા માટે',
      ],
      correctIndex: 0,
      explanationEn:
          'Reduced friction on wet asphalt significantly increases stopping distance; use the 4-second rule.',
      explanationHi:
          'गीली सड़क पर घर्षण कम होने से रुकने की दूरी काफी बढ़ जाती है; 4-सेकंड नियम का पालन करें।',
      explanationGu:
          'ભીના રસ્તા પર ઘર્ષણ ઘટવાથી ઊભા રહેવાનું અંતર નોંધપાત્ર રીતે વધી જાય છે; 4-સેકન્ડ નિયમનું પાલન કરો.',
    ),
    _question(
      id: 'q_emerg_1',
      topicId: 'topic_emergency_situations',
      signId: 'sign_first_aid',
      questionEn: 'What is the immediate correct action if a front tyre bursts while driving?',
      questionHi: 'वाहन चलाते समय अगला टायर फट जाने पर तुरंत सही कार्रवाई क्या है?',
      questionGu: 'વાહન ચલાવતી વખતે આગળનું ટાયર ફાટી જાય તો તાત્કાલિક યોગ્ય પગલું શું છે?',
      optionsEn: <String>[
        'Grip the steering firmly, ease off the accelerator, and do not brake suddenly',
        'Slam the brake pedal immediately',
        'Turn the steering sharply to the right',
        'Switch off the ignition instantly while at high speed',
      ],
      optionsHi: <String>[
        'स्टीयरिंग को मजबूती से पकड़ें, एक्सीलरेटर धीरे छोड़ें और अचानक ब्रेक न लगाएँ',
        'तुरंत जोर से ब्रेक दबाएँ',
        'स्टीयरिंग को तेज़ी से दाईं ओर मोड़ें',
        'तेज़ गति पर तुरंत इग्निशन बंद कर दें',
      ],
      optionsGu: <String>[
        'સ્ટીયરિંગ મજબૂતીથી પકડો, એક્સિલરેટર ધીમેથી છોડો અને અચાનક બ્રેક ન મારો',
        'તરત જ જોરથી બ્રેક દબાવો',
        'સ્ટીયરિંગ ઝડપથી જમણી બાજુ ફેરવો',
        'ઝડપી ગતિએ તરત જ ઇગ્નિશન બંધ કરી દો',
      ],
      correctIndex: 0,
      explanationEn:
          'Sudden braking during a blowout causes loss of directional control; let engine braking slow the vehicle safely.',
      explanationHi:
          'टायर फटने पर अचानक ब्रेक लगाने से वाहन अनियंत्रित हो सकता है; इंजन ब्रेकिंग से गति कम होने दें।',
      explanationGu:
          'ટાયર ફાટતી વખતે અચાનક બ્રેક મારવાથી વાહન પરનું નિયંત્રણ ગુમાવી શકાય છે; એન્જિન બ્રેકિંગથી ગતિ ધીમી થવા દો.',
    ),
    _question(
      id: 'q_mand_3',
      topicId: 'topic_mandatory_signs',
      signId: 'sign_horn_prohibited',
      questionEn: 'Where is sounding the horn strictly prohibited?',
      questionHi: 'हॉर्न बजाना कहाँ सख्त वर्जित है?',
      questionGu: 'હોર્ન વગાડવું ક્યાં સખત પ્રતિબંધિત છે?',
      optionsEn: <String>[
        'Near hospitals, schools, courts, and silence zones',
        'On mountain blind curves',
        'Before overtaking on an open highway',
        'At unmanned railway crossings',
      ],
      optionsHi: <String>[
        'अस्पतालों, स्कूलों, न्यायालयों और शांत क्षेत्रों के पास',
        'पहाड़ी अंधे मोड़ों पर',
        'खुले राजमार्ग पर ओवरटेक करने से पहले',
        'बिना फाटक रेलवे क्रॉसिंग पर',
      ],
      optionsGu: <String>[
        'હોસ્પિટલો, શાળાઓ, અદાલતો અને શાંત વિસ્તારોની નજીક',
        'પહાડી અંધાળા વળાંકો પર',
        'ખુલ્લા હાઇવે પર ઓવરટેક કરતા પહેલાં',
        'ફાટક વગરના રેલવે ક્રોસિંગ પર',
      ],
      correctIndex: 0,
      explanationEn:
          'Hospitals, educational institutions, and courts are designated silence zones where honking is prohibited.',
      explanationHi:
          'अस्पताल, शिक्षण संस्थान और न्यायालय शांत क्षेत्र होते हैं जहाँ हॉर्न बजाना प्रतिबंधित है।',
      explanationGu:
          'હોસ્પિટલો, શૈક્ષણિક સંસ્થાઓ અને અદાલતો શાંત વિસ્તારો છે જ્યાં હોર્ન વગાડવાની મનાઈ છે.',
    ),
    _question(
      id: 'q_caut_2',
      topicId: 'topic_cautionary_signs',
      signId: 'sign_level_crossing',
      questionEn: 'What must a driver do before crossing an unguarded railway level crossing?',
      questionHi: 'बिना फाटक वाले रेलवे क्रॉसिंग को पार करने से पहले चालक को क्या करना चाहिए?',
      questionGu: 'ફાટક વગરનું રેલવે ક્રોસિંગ ઓળંગતા પહેલાં ડ્રાઇવરે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Stop the vehicle, look both ways, and ensure no train is approaching',
        'Accelerate rapidly across the tracks without stopping',
        'Sound the horn continuously and drive across',
        'Follow the vehicle ahead closely without looking',
      ],
      optionsHi: <String>[
        'वाहन रोकें, दोनों तरफ देखें और सुनिश्चित करें कि कोई ट्रेन नहीं आ रही है',
        'बिना रुके तेज़ी से पटरी पार करें',
        'लगातार हॉर्न बजाते हुए पार करें',
        'बिना देखे आगे वाले वाहन के पीछे चलें',
      ],
      optionsGu: <String>[
        'વાહન ઊભું રાખો, બંને તરફ જુઓ અને ખાતરી કરો કે કોઈ ટ્રેન આવતી નથી',
        'ઊભા રહ્યા વિના ઝડપથી પાટા ઓળંગો',
        'સતત હોર્ન વગાડતા પસાર થાઓ',
        'જોયા વિના આગળના વાહનની પાછળ ચાલો',
      ],
      correctIndex: 0,
      explanationEn:
          'At an unguarded level crossing, stopping and visually confirming both directions is mandatory for safety.',
      explanationHi:
          'बिना फाटक रेलवे क्रॉसिंग पर रुककर दोनों दिशाओं में देखना सुरक्षा के लिए अनिवार्य है।',
      explanationGu:
          'ફાટક વગરના રેલવે ક્રોસિંગ પર ઊભા રહીને બંને દિશામાં જોવું સુરક્ષા માટે ફરજિયાત છે.',
    ),
    _question(
      id: 'q_caut_3',
      topicId: 'topic_cautionary_signs',
      signId: 'sign_narrow_bridge',
      questionEn: 'When approaching a narrow bridge sign and another vehicle is already on the bridge, you should:',
      questionHi: 'संकरा पुल संकेत दिखने पर यदि पुल पर पहले से कोई वाहन हो, तो आपको:',
      questionGu: 'સાંકડો પુલ ચિહ્ન દેખાય અને પુલ પર અગાઉથી કોઈ વાહન હોય, તો તમારે:',
      optionsEn: <String>[
        'Wait until the oncoming vehicle has cleared the bridge',
        'Flash headlights and enter the bridge first',
        'Overtake slowly on the bridge',
        'Drive on the bridge parapet',
      ],
      optionsHi: <String>[
        'सामने वाले वाहन के पुल पार करने तक प्रतीक्षा करें',
        'हेडलाइट चमकाकर पहले पुल में प्रवेश करें',
        'पुल पर धीरे से ओवरटेक करें',
        'पुल के किनारे पर चलाएँ',
      ],
      optionsGu: <String>[
        'સામેથી આવતું વાહન પુલ ઓળંગી લે ત્યાં સુધી રાહ જોવી',
        'હેડલાઇટ ફ્લેશ કરીને પહેલા પુલમાં પ્રવેશવું',
        'પુલ પર ધીમેથી ઓવરટેક કરવું',
        'પુલની કિનારી પર ચલાવવું',
      ],
      correctIndex: 0,
      explanationEn:
          'Narrow bridges cannot safely accommodate two wide vehicles side by side; wait until the bridge clears.',
      explanationHi:
          'संकरे पुल पर दो बड़े वाहन एक साथ सुरक्षित रूप से नहीं निकल सकते; पुल खाली होने तक प्रतीक्षा करें।',
      explanationGu:
          'સાંકડા પુલ પર બે મોટા વાહનો એકસાથે સલામત રીતે પસાર થઈ શકતા નથી; પુલ ખાલી થાય ત્યાં સુધી રાહ જુઓ.',
    ),
    _question(
      id: 'q_info_2',
      topicId: 'topic_informatory_signs',
      signId: 'sign_no_through_road',
      questionEn: 'What does a blue rectangular sign with a white vertical bar topped by a red horizontal bar signify?',
      questionHi: 'ऊपर लाल क्षैतिज पट्टी और नीचे सफेद खड़ी पट्टी वाला नीला आयताकार संकेत क्या दर्शाता है?',
      questionGu: 'ઉપર લાલ આડી પટ્ટી અને નીચે સફેદ ઊભી પટ્ટી ધરાવતું વાદળી લંબચોરસ ચિહ્ન શું દર્શાવે છે?',
      optionsEn: <String>[
        'No Through Road (dead-end street ahead)',
        'Hospital ahead',
        'One-way highway',
        'Parking prohibited',
      ],
      optionsHi: <String>[
        'आगे बंद रास्ता (No Through Road)',
        'आगे अस्पताल है',
        'एकतरफा राजमार्ग',
        'पार्किंग निषेध',
      ],
      optionsGu: <String>[
        'આગળ બંધ રસ્તો (No Through Road)',
        'આગળ હોસ્પિટલ છે',
        'એકમાર્ગી હાઇવે',
        'પાર્કિંગ નિષેધ',
      ],
      correctIndex: 0,
      explanationEn:
          'The T-shaped bar symbol indicates a dead-end road with no outlet for through traffic.',
      explanationHi:
          'T-आकार का चिह्न दर्शाता है कि आगे रास्ता बंद है और निकलने का मार्ग नहीं है।',
      explanationGu:
          'T-આકારનું પ્રતીક દર્શાવે છે કે આગળ રસ્તો બંધ છે અને બહાર નીકળવાનો માર્ગ નથી.',
    ),
    _question(
      id: 'q_info_3',
      topicId: 'topic_informatory_signs',
      signId: 'sign_petrol_pump',
      questionEn: 'Informatory road signs in India are generally shaped as:',
      questionHi: 'भारत में सूचनात्मक सड़क संकेत सामान्यतः किस आकार के होते हैं?',
      questionGu: 'ભારતમાં માહિતીપ્રદ રોડ ચિહ્નો સામાન્ય રીતે કયા આકારના હોય છે?',
      optionsEn: <String>[
        'Rectangles or squares',
        'Equilateral triangles',
        'Octagons',
        'Inverted triangles',
      ],
      optionsHi: <String>[
        'आयताकार या वर्गाकार',
        'समबाहु त्रिभुजाकार',
        'अष्टकोणीय',
        'उल्टे त्रिभुज',
      ],
      optionsGu: <String>[
        'લંબચોરસ અથવા ચોરસ',
        'સમબાજુ ત્રિકોણાકાર',
        'અષ્ટકોણ',
        'ઊંધા ત્રિકોણ',
      ],
      correctIndex: 0,
      explanationEn:
          'Informatory signs use rectangular or square boards so route names, distances, and facility icons remain clearly legible.',
      explanationHi:
          'सूचनात्मक संकेत आयताकार या वर्गाकार होते हैं ताकि दिशा, दूरी और सुविधा चिह्न स्पष्ट पढ़े जा सकें।',
      explanationGu:
          'માહિતીપ્રદ ચિહ્નો લંબચોરસ અથવા ચોરસ હોય છે જેથી દિશા, અંતર અને સુવિધા પ્રતીકો સ્પષ્ટ વાંચી શકાય.',
    ),
    _question(
      id: 'q_sig_2',
      topicId: 'topic_traffic_signals',
      questionEn: 'If a Traffic Police officer gives a signal that conflicts with an automated traffic light, you must follow:',
      questionHi: 'यदि ट्रैफ़िक पुलिस अधिकारी का संकेत स्वचालित ट्रैफ़िक लाइट से भिन्न हो, तो आपको किसका पालन करना चाहिए?',
      questionGu: 'જો ટ્રાફિક પોલીસ અધિકારીનો સંકેત ઓટોમેટિક ટ્રાફિક લાઇટથી અલગ હોય, તો તમારે કોનું પાલન કરવું જોઈએ?',
      optionsEn: <String>[
        'The Traffic Police officer\'s hand signal',
        'The automated green traffic light',
        'The vehicle ahead of you',
        'Your own preference',
      ],
      optionsHi: <String>[
        'ट्रैफ़िक पुलिस अधिकारी के हस्त संकेत का',
        'स्वचालित हरी ट्रैफ़िक लाइट का',
        'आगे चल रहे वाहन का',
        'अपनी इच्छा का',
      ],
      optionsGu: <String>[
        'ટ્રાફિક પોલીસ અધિકારીના હાથના સંકેતનું',
        'ઓટોમેટિક લીલી ટ્રાફિક લાઇટનું',
        'આગળ ચાલતા વાહનનું',
        'તમારી પોતાની પસંદગીનું',
      ],
      correctIndex: 0,
      explanationEn:
          'Manual traffic control signals by an authorized Traffic Police officer always take precedence over automated lights.',
      explanationHi:
          'अधिकृत ट्रैफ़िक पुलिस अधिकारी के संकेत हमेशा स्वचालित ट्रैफ़िक लाइट से ऊपर होते हैं।',
      explanationGu:
          'અધિકૃત ટ્રાફિક પોલીસ અધિકારીના સંકેતો હંમેશા ઓટોમેટિક ટ્રાફિક લાઇટ કરતાં સર્વોપરી હોય છે.',
    ),
    _question(
      id: 'q_sig_3',
      topicId: 'topic_traffic_signals',
      questionEn: 'What does extending your right arm horizontally outside the vehicle with palm facing downward indicate?',
      questionHi: 'वाहन के बाहर दायाँ हाथ सीधा फैलाना (हथेली नीचे की ओर) क्या दर्शाता है?',
      questionGu: 'વાહનની બહાર જમણો હાથ સીધો ફેલાવવો (હથેળી નીચે તરફ) શું દર્શાવે છે?',
      optionsEn: <String>[
        'Intention to turn right',
        'Intention to turn left',
        'Intention to slow down',
        'Permission to overtake',
      ],
      optionsHi: <String>[
        'दाईं ओर मुड़ने का संकेत',
        'बाईं ओर मुड़ने का संकेत',
        'गति धीमी करने का संकेत',
        'ओवरटेक करने की अनुमति',
      ],
      optionsGu: <String>[
        'જમણી બાજુ વળવાનો સંકેત',
        'ડાબી બાજુ વળવાનો સંકેત',
        'ગતિ ધીમી કરવાનો સંકેત',
        'ઓવરટેક કરવાની પરવાનગી',
      ],
      correctIndex: 0,
      explanationEn:
          'Right arm held straight out horizontally with palm down signals a right turn or lane shift to the right.',
      explanationHi:
          'दायाँ हाथ सीधा बाहर रखना (हथेली नीचे) दाईं ओर मुड़ने का मानक हस्त संकेत है।',
      explanationGu:
          'જમણો હાથ સીધો બહાર રાખવો (હથેળી નીચે) જમણી તરફ વળવાનો માનક હાથનો સંકેત છે.',
    ),
    _question(
      id: 'q_mark_2',
      topicId: 'topic_road_markings',
      questionEn: 'What do continuous double solid yellow lines along the centre of a road indicate?',
      questionHi: 'सड़क के बीच में लगातार दोहरी ठोस पीली रेखाएँ क्या दर्शाती हैं?',
      questionGu: 'રસ્તાની વચ્ચે સળંગ બેવડી પીળી રેખાઓ શું દર્શાવે છે?',
      optionsEn: <String>[
        'Crossing the line to overtake or make a U-turn is strictly prohibited',
        'Overtaking is permitted from either side',
        'Dedicated bicycle parking lane',
        'One-way expressway ahead',
      ],
      optionsHi: <String>[
        'ओवरटेक करने या यू-टर्न लेने के लिए रेखा पार करना सख्त वर्जित है',
        'दोनों ओर से ओवरटेकिंग की अनुमति है',
        'साइकिल पार्किंग लेन',
        'आगे एकतरफा एक्सप्रेसवे है',
      ],
      optionsGu: <String>[
        'ઓવરટેક કરવા કે યુ-ટર્ન લેવા માટે રેખા ઓળંગવી સખત પ્રતિબંધિત છે',
        'બંને બાજુથી ઓવરટેકિંગની મંજૂરી છે',
        'સાયકલ પાર્કિંગ લેન',
        'આગળ એકમાર્ગી એક્સપ્રેસવે છે',
      ],
      correctIndex: 0,
      explanationEn:
          'Double solid yellow lines mark high-risk two-way stretches where crossing the centre line is banned.',
      explanationHi:
          'दोहरी ठोस पीली रेखाएँ जोखिम भरे दो-तरफा मार्गों पर मध्य रेखा पार करने पर पूर्ण प्रतिबंध लगाती हैं।',
      explanationGu:
          'બેવડી સળંગ પીળી રેખાઓ જોખમી બે-માર્ગી રસ્તાઓ પર મધ્ય રેખા ઓળંગવા પર સંપૂર્ણ પ્રતિબંધ મૂકે છે.',
    ),
    _question(
      id: 'q_mark_3',
      topicId: 'topic_road_markings',
      questionEn: 'When may you enter a yellow hatched box junction?',
      questionHi: 'आप पीले बॉक्स जंक्शन में कब प्रवेश कर सकते हैं?',
      questionGu: 'તમે પીળા બોક્સ જંક્શનમાં ક્યારે પ્રવેશ કરી શકો છો?',
      optionsEn: <String>[
        'Only when your exit road beyond the box is clear',
        'Whenever the traffic light is amber',
        'At any time to wait inside the box',
        'Only during peak traffic hours',
      ],
      optionsHi: <String>[
        'केवल तभी जब बॉक्स के आगे निकलने का रास्ता साफ हो',
        'जब भी ट्रैफ़िक लाइट पीली हो',
        'बॉक्स के अंदर रुककर प्रतीक्षा करने के लिए',
        'केवल व्यस्त समय में',
      ],
      optionsGu: <String>[
        'માત્ર ત્યારે જ જ્યારે બોક્સની આગળ નીકળવાનો રસ્તો ખાલી હોય',
        'જ્યારે પણ ટ્રાફિક લાઇટ પીળી હોય',
        'બોક્સની અંદર ઊભા રહીને રાહ જોવા માટે',
        'માત્ર ભીડના સમયે',
      ],
      correctIndex: 0,
      explanationEn:
          'Yellow box junctions keep intersections gridlock-free; never enter unless you can clear the box without stopping.',
      explanationHi:
          'पीला बॉक्स जंक्शन चौराहे को जाम से मुक्त रखने के लिए होता है; बिना रुके पार कर सकें तभी प्रवेश करें।',
      explanationGu:
          'પીળું બોક્સ જંક્શન ચોકને ટ્રાફિક જામથી મુક્ત રાખવા માટે હોય છે; ઊભા રહ્યા વિના પસાર થઈ શકો તો જ પ્રવેશો.',
    ),
    _question(
      id: 'q_gen_2',
      topicId: 'topic_general_rules',
      questionEn: 'Which set of documents must a driver carry (physically or in DigiLocker/mParivahan) while driving?',
      questionHi: 'वाहन चलाते समय चालक के पास कौन-से दस्तावेज़ (भौतिक या DigiLocker/mParivahan में) होना अनिवार्य है?',
      questionGu: 'વાહન ચલાવતી વખતે ડ્રાઇવર પાસે કયા દસ્તાવેજો (ભૌતિક અથવા DigiLocker/mParivahan માં) હોવા ફરજિયાત છે?',
      optionsEn: <String>[
        'Driving Licence, Registration Certificate (RC), Insurance, and PUC certificate',
        'Only Aadhaar card and fuel receipt',
        'Only vehicle purchase invoice',
        'No documents are required within city limits',
      ],
      optionsHi: <String>[
        'ड्राइविंग लाइसेंस, पंजीकरण प्रमाणपत्र (RC), बीमा (Insurance) और PUC प्रमाणपत्र',
        'केवल आधार कार्ड और ईंधन की रसीद',
        'केवल वाहन खरीद बिल',
        'शहर की सीमा में किसी दस्तावेज़ की आवश्यकता नहीं है',
      ],
      optionsGu: <String>[
        'ડ્રાઇવિંગ લાયસન્સ, RC બુક, વીમો (Insurance) અને PUC પ્રમાણપત્ર',
        'માત્ર આધાર કાર્ડ અને ઇંધણની રસીદ',
        'માત્ર વાહન ખરીદીનું બિલ',
        'શહેરની હદમાં કોઈ દસ્તાવેજ જરૂરી નથી',
      ],
      correctIndex: 0,
      explanationEn:
          'Valid DL, RC, Motor Insurance, and PUC are mandatory under the Motor Vehicles Act and are legally valid in DigiLocker/mParivahan.',
      explanationHi:
          'वैध DL, RC, बीमा और PUC मोटर वाहन अधिनियम के तहत अनिवार्य हैं और DigiLocker/mParivahan में मान्य हैं।',
      explanationGu:
          'માન્ય DL, RC, વીમો અને PUC મોટર વાહન અધિનિયમ હેઠળ ફરજિયાત છે અને DigiLocker/mParivahan માં માન્ય છે.',
    ),
    _question(
      id: 'q_gen_3',
      topicId: 'topic_general_rules',
      questionEn: 'What is the rule regarding displaying an "L" sign for a Learner\'s Licence holder?',
      questionHi: 'लर्नर लाइसेंस धारक के लिए "L" चिह्न प्रदर्शित करने का क्या नियम है?',
      questionGu: 'લર્નર લાયસન્સ ધારક માટે "L" ચિહ્ન લગાવવાનો શું નિયમ છે?',
      optionsEn: <String>[
        'Red "L" on a white background must be displayed on both front and rear of the vehicle',
        'Green "L" on the rear window only',
        'Required only on national highways',
        'Optional if driving with headlights on',
      ],
      optionsHi: <String>[
        'वाहन के आगे और पीछे दोनों ओर सफेद पृष्ठभूमि पर लाल "L" प्रदर्शित करना अनिवार्य है',
        'केवल पीछे की खिड़की पर हरा "L"',
        'केवल राष्ट्रीय राजमार्गों पर आवश्यक',
        'हेडलाइट चालू होने पर वैकल्पिक',
      ],
      optionsGu: <String>[
        'વાહનની આગળ અને પાછળ બંને બાજુ સફેદ પૃષ્ઠભૂમિ પર લાલ "L" લગાવવું ફરજિયાત છે',
        'માત્ર પાછળની બારી પર લીલો "L"',
        'માત્ર રાષ્ટ્રીય ધોરીમાર્ગો પર જરૂરી',
        'હેડલાઇટ ચાલુ હોય તો વૈકલ્પિક',
      ],
      correctIndex: 0,
      explanationEn:
          'Central Motor Vehicles Rules require a red "L" on a white plate at front and rear, accompanied by a permanent licence holder.',
      explanationHi:
          'केंद्रीय मोटर वाहन नियम के अनुसार वाहन के आगे व पीछे सफेद प्लेट पर लाल "L" लगाना और स्थायी लाइसेंस धारक साथ होना अनिवार्य है।',
      explanationGu:
          'કેન્દ્રીય મોટર વાહન નિયમ મુજબ વાહનની આગળ અને પાછળ સફેદ પ્લેટ પર લાલ "L" લગાવવું અને કાયમી લાયસન્સ ધારક સાથે હોવું ફરજિયાત છે.',
    ),
    _question(
      id: 'q_over_2',
      topicId: 'topic_overtaking_rules',
      questionEn: 'When another vehicle signals and begins overtaking your vehicle, what should you do?',
      questionHi: 'जब कोई दूसरा वाहन संकेत देकर आपके वाहन को ओवरटेक करना शुरू करे, तो आपको क्या करना चाहिए?',
      questionGu: 'જ્યારે અન્ય વાહન સંકેત આપીને તમારા વાહનને ઓવરટેક કરવાનું શરૂ કરે, ત્યારે તમારે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Do not increase your speed and keep safely to the left',
        'Accelerate to prevent it from passing',
        'Swerve toward the centre of the road',
        'Brake abruptly in the middle of the lane',
      ],
      optionsHi: <String>[
        'अपनी गति न बढ़ाएँ और सुरक्षित रूप से बाईं ओर रहें',
        'उसे आगे निकलने से रोकने के लिए गति बढ़ाएँ',
        'सड़क के बीच की ओर मुड़ें',
        'लेन के बीच में अचानक ब्रेक लगाएँ',
      ],
      optionsGu: <String>[
        'તમારી ગતિ વધારશો નહીં અને સલામત રીતે ડાબી બાજુ રહો',
        'તેને આગળ નીકળતું રોકવા ગતિ વધારો',
        'રસ્તાની વચ્ચે તરફ વાળો',
        'લેનની વચ્ચે અચાનક બ્રેક મારો',
      ],
      correctIndex: 0,
      explanationEn:
          'Never race or speed up when being overtaken; maintain steady speed and keep left so the pass finishes quickly.',
      explanationHi:
          'ओवरटेक किए जाते समय कभी गति न बढ़ाएँ; स्थिर गति रखें और बाईं ओर रहें ताकि दूसरा वाहन सुरक्षित निकल सके।',
      explanationGu:
          'ઓવરટેક થતી વખતે ક્યારેય ગતિ ન વધારો; સ્થિર ગતિ રાખો અને ડાબી બાજુ રહો જેથી બીજું વાહન સલામત રીતે પસાર થઈ શકે.',
    ),
    _question(
      id: 'q_over_3',
      topicId: 'topic_overtaking_rules',
      signId: 'sign_right_curve',
      questionEn: 'In which of the following situations is overtaking strictly prohibited?',
      questionHi: 'निम्नलिखित में से किस स्थिति में ओवरटेकिंग सख्त वर्जित है?',
      questionGu: 'નીચેનામાંથી કઈ પરિસ્થિતિમાં ઓવરટેકિંગ સખત પ્રતિબંધિત છે?',
      optionsEn: <String>[
        'Near a blind bend, hill crest, or pedestrian crossing',
        'On a straight multi-lane highway with clear visibility',
        'When the road ahead is clear and marked with broken white lines',
        'After checking mirrors and signaling right',
      ],
      optionsHi: <String>[
        'अंधे मोड़, चढ़ाई के शिखर या पैदल पारपथ के पास',
        'स्पष्ट दृश्यता वाले सीधे मल्टी-लेन राजमार्ग पर',
        'जब आगे रास्ता साफ हो और टूटी सफेद रेखा हो',
        'दर्पण देखने और दायाँ संकेत देने के बाद',
      ],
      optionsGu: <String>[
        'અંધાળા વળાંક, ટેકરીના ઢાળ કે રાહદારી ક્રોસિંગ નજીક',
        'સ્પષ્ટ દૃશ્યતા ધરાવતા સીધા મલ્ટી-લેન હાઇવે પર',
        'જ્યારે આગળનો રસ્તો ખાલી હોય અને તૂટક સફેદ રેખા હોય',
        'અરીસામાં જોઈને અને જમણો સંકેત આપ્યા પછી',
      ],
      correctIndex: 0,
      explanationEn:
          'Overtaking where forward sight distance is obstructed (bends, hill crests, crossings) risks head-on crashes.',
      explanationHi:
          'जहाँ आगे की दृश्यता बाधित हो (अंधे मोड़, चढ़ाई का शिखर, क्रॉसिंग), वहाँ ओवरटेकिंग से आमने-सामने टक्कर का खतरा रहता है।',
      explanationGu:
          'જ્યાં આગળની દૃશ્યતા અવરોધાયેલી હોય (અંધાળા વળાંક, ટેકરીનો ઢાળ, ક્રોસિંગ), ત્યાં ઓવરટેકિંગથી સામસામે અથડામણનું જોખમ રહે છે.',
    ),
    _question(
      id: 'q_park_2',
      topicId: 'topic_parking_rules',
      signId: 'sign_no_stopping',
      questionEn: 'How does a "No Stopping or Standing" sign differ from a "No Parking" sign?',
      questionHi: '"नो स्टॉपिंग या स्टैंडिंग" संकेत "नो पार्किंग" संकेत से किस प्रकार भिन्न है?',
      questionGu: '"નો સ્ટોપિંગ અથવા સ્ટેન્ડિંગ" ચિહ્ન "નો પાર્કિંગ" ચિહ્નથી કેવી રીતે અલગ છે?',
      optionsEn: <String>[
        'No Stopping prohibits halting even momentarily to pick up or drop passengers',
        'No Stopping allows 15 minutes of waiting',
        'No Stopping applies only to heavy trucks',
        'Both signs have the exact same meaning',
      ],
      optionsHi: <String>[
        'नो स्टॉपिंग में यात्रियों को उतारने/चढ़ाने के लिए क्षण भर रुकना भी मना है',
        'नो स्टॉपिंग में 15 मिनट प्रतीक्षा की अनुमति है',
        'नो स्टॉपिंग केवल भारी ट्रकों पर लागू होता है',
        'दोनों संकेतों का अर्थ बिल्कुल समान है',
      ],
      optionsGu: <String>[
        'નો સ્ટોપિંગમાં મુસાફરોને ઉતારવા/બેસાડવા ક્ષણભર ઊભા રહેવાની પણ મનાઈ છે',
        'નો સ્ટોપિંગમાં 15 મિનિટ રાહ જોવાની પરવાનગી છે',
        'નો સ્ટોપિંગ માત્ર ભારે ટ્રકોને લાગુ પડે છે',
        'બંને ચિહ્નોનો અર્થ બિલકુલ સમાન છે',
      ],
      correctIndex: 0,
      explanationEn:
          'A red cross (No Stopping) bans any halt whatsoever, whereas a single diagonal bar (No Parking) permits brief passenger drop-off.',
      explanationHi:
          'लाल क्रॉस (नो स्टॉपिंग) किसी भी प्रकार से रुकने पर रोक लगाता है, जबकि एक तिरछी रेखा (नो पार्किंग) में क्षण भर रुक सकते हैं।',
      explanationGu:
          'લાલ ક્રોસ (નો સ્ટોપિંગ) કોઈપણ પ્રકારે ઊભા રહેવા પર પ્રતિબંધ મૂકે છે, જ્યારે એક ત્રાસી રેખા (નો પાર્કિંગ) માં ક્ષણભર ઊભા રહી શકાય છે.',
    ),
    _question(
      id: 'q_park_3',
      topicId: 'topic_parking_rules',
      questionEn: 'Before leaving a parked car, the driver must:',
      questionHi: 'पार्क की गई कार से बाहर निकलने से पहले चालक को क्या करना चाहिए?',
      questionGu: 'પાર્ક કરેલી કારમાંથી બહાર નીકળતા પહેલાં ડ્રાઇવરે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Switch off the engine, engage the handbrake, and check mirrors before opening the door',
        'Leave the engine idling in neutral',
        'Open the driver door suddenly without looking back',
        'Leave hazard lights on permanently',
      ],
      optionsHi: <String>[
        'इंजन बंद करें, हैंडब्रेक लगाएँ और दरवाजा खोलने से पहले पीछे देखें',
        'इंजन को न्यूट्रल में चालू छोड़ दें',
        'पीछे देखे बिना अचानक दरवाजा खोलें',
        'हैज़र्ड लाइट हमेशा चालू छोड़ दें',
      ],
      optionsGu: <String>[
        'એન્જિન બંધ કરો, હેન્ડબ્રેક લગાવો અને દરવાજો ખોલતા પહેલાં પાછળ જુઓ',
        'એન્જિન ન્યુટ્રલમાં ચાલુ છોડી દો',
        'પાછળ જોયા વિના અચાનક દરવાજો ખોલો',
        'હેઝાર્ડ લાઇટ કાયમ ચાલુ રાખો',
      ],
      correctIndex: 0,
      explanationEn:
          'Securing the parking brake and checking for cyclists/motorbikes before opening doors prevents rollaways and dooring accidents.',
      explanationHi:
          'हैंडब्रेक लगाना और दरवाजा खोलने से पहले पीछे देखना वाहन लुढ़कने और दुर्घटनाओं को रोकता है।',
      explanationGu:
          'હેન્ડબ્રેક લગાવવી અને દરવાજો ખોલતા પહેલાં પાછળ જોવું વાહન સરકતું અને અકસ્માતો અટકાવે છે.',
    ),
    _question(
      id: 'q_int_2',
      topicId: 'topic_intersection_rules',
      signId: 'sign_crossroads',
      questionEn: 'At an uncontrolled crossroad without traffic lights or signs, you must yield to:',
      questionHi: 'बिना ट्रैफ़िक लाइट या संकेत वाले अनियंत्रित चौराहे पर आपको किसे रास्ता देना चाहिए?',
      questionGu: 'ટ્રાફિક લાઇટ કે ચિહ્ન વગરના અનિયંત્રિત ચોક પર તમારે કોને રસ્તો આપવો જોઈએ?',
      optionsEn: <String>[
        'Vehicles approaching from your right',
        'Vehicles approaching from your left only',
        'Vehicles behind you',
        'No one; accelerate through quickly',
      ],
      optionsHi: <String>[
        'आपकी दाईं ओर से आ रहे वाहनों को',
        'केवल बाईं ओर से आ रहे वाहनों को',
        'आपके पीछे आ रहे वाहनों को',
        'किसी को नहीं; तेज़ी से निकल जाएँ',
      ],
      optionsGu: <String>[
        'તમારી જમણી બાજુથી આવતા વાહનોને',
        'માત્ર ડાબી બાજુથી આવતા વાહનોને',
        'તમારી પાછળ આવતા વાહનોને',
        'કોઈને નહીં; ઝડપથી નીકળી જાઓ',
      ],
      correctIndex: 0,
      explanationEn:
          'Under Indian right-of-way rules, at uncontrolled intersections traffic approaching from the right has priority.',
      explanationHi:
          'भारतीय यातायात नियमों के अनुसार अनियंत्रित चौराहों पर दाईं ओर से आने वाले यातायात को प्राथमिकता मिलती है।',
      explanationGu:
          'ભારતીય ટ્રાફિક નિયમો મુજબ અનિયંત્રિત ચોક પર જમણી બાજુથી આવતા ટ્રાફિકને પ્રાથમિકતા મળે છે.',
    ),
    _question(
      id: 'q_int_3',
      topicId: 'topic_intersection_rules',
      questionEn: 'Which lane should you position your vehicle in well before turning left at an intersection?',
      questionHi: 'चौराहे पर बाएँ मुड़ने से पहले आपको अपना वाहन किस लेन में रखना चाहिए?',
      questionGu: 'ચોક પર ડાબી બાજુ વળતા પહેલાં તમારે તમારું વાહન કઈ લેનમાં રાખવું જોઈએ?',
      optionsEn: <String>[
        'The leftmost lane',
        'The rightmost lane',
        'The oncoming lane',
        'Any lane at the last moment',
      ],
      optionsHi: <String>[
        'सबसे बाईं लेन में',
        'सबसे दाईं लेन में',
        'विपरीत दिशा की लेन में',
        'अंतिम क्षण में किसी भी लेन में',
      ],
      optionsGu: <String>[
        'સૌથી ડાબી લેનમાં',
        'સૌથી જમણી લેનમાં',
        'સામેની દિશાની લેનમાં',
        'છેલ્લી ઘડીએ કોઈપણ લેનમાં',
      ],
      correctIndex: 0,
      explanationEn:
          'Move into the leftmost lane early and signal left so you do not cut across straight-moving traffic.',
      explanationHi:
          'पहले से सबसे बाईं लेन में आएँ और बायाँ इंडिकेटर दें ताकि सीधे जाने वाले यातायात का रास्ता न कटे।',
      explanationGu:
          'અગાઉથી સૌથી ડાબી લેનમાં આવો અને ડાબો ઇન્ડિકેટર આપો જેથી સીધા જતા ટ્રાફિકનો રસ્તો ન કપાય.',
    ),
    _question(
      id: 'q_row_2',
      topicId: 'topic_right_of_way',
      questionEn: 'What must you do when an ambulance with flashing lights and siren approaches from behind?',
      questionHi: 'जब पीछे से सायरन और चमकती बत्ती के साथ एम्बुलेंस आ रही हो, तो आपको क्या करना चाहिए?',
      questionGu: 'જ્યારે પાછળથી સાયરન અને ફ્લેશિંગ લાઇટ સાથે એમ્બ્યુલન્સ આવી રહી હોય, ત્યારે તમારે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Pull safely to the left side of the road and stop if necessary to give clear passage',
        'Speed up ahead of the ambulance',
        'Follow directly behind the ambulance at high speed',
        'Stop in the middle of the road',
      ],
      optionsHi: <String>[
        'सड़क के बाईं ओर सुरक्षित रूप से हटें और आवश्यकता हो तो रुककर स्पष्ट रास्ता दें',
        'एम्बुलेंस से आगे तेज़ गति से चलें',
        'तेज़ गति से एम्बुलेंस के ठीक पीछे चलें',
        'सड़क के बीच में रुक जाएँ',
      ],
      optionsGu: <String>[
        'રસ્તાની ડાબી બાજુ સલામત રીતે ખસો અને જરૂર પડે તો ઊભા રહીને સ્પષ્ટ રસ્તો આપો',
        'એમ્બ્યુલન્સની આગળ ઝડપથી ચલાવો',
        'ઝડપથી એમ્બ્યુલન્સની બરાબર પાછળ ચલાવો',
        'રસ્તાની વચ્ચે ઊભા રહી જાઓ',
      ],
      correctIndex: 0,
      explanationEn:
          'Emergency vehicles have absolute right-of-way; failing to yield is an offence under Section 194E of the MV Act.',
      explanationHi:
          'आपातकालीन वाहनों को सर्वोच्च प्राथमिकता है; रास्ता न देना मोटर वाहन अधिनियम की धारा 194E के तहत अपराध है।',
      explanationGu:
          'કટોકટી વાહનોને સર્વોચ્ચ પ્રાથમિકતા છે; રસ્તો ન આપવો મોટર વાહન અધિનિયમની કલમ 194E હેઠળ ગુનો છે.',
    ),
    _question(
      id: 'q_row_3',
      topicId: 'topic_right_of_way',
      signId: 'sign_pedestrian_crossing',
      questionEn: 'When pedestrians are waiting or crossing at an unsignalized zebra crossing, the driver must:',
      questionHi: 'बिना सिग्नल वाली ज़ेबरा क्रॉसिंग पर पैदल यात्रियों के पार करते समय चालक को:',
      questionGu: 'સિગ્નલ વગરના ઝેબ્રા ક્રોસિંગ પર રાહદારીઓ રસ્તો ઓળંગતા હોય ત્યારે ડ્રાઇવરે:',
      optionsEn: <String>[
        'Slow down and stop before the stop line until pedestrians have crossed safely',
        'Honk loudly so pedestrians run across',
        'Weave around pedestrians without stopping',
        'Stop directly on top of the zebra stripes',
      ],
      optionsHi: <String>[
        'गति धीमी करें और पैदल यात्रियों के सुरक्षित पार करने तक स्टॉप लाइन से पहले रुकें',
        'जोर से हॉर्न बजाएँ ताकि पैदल यात्री दौड़कर पार करें',
        'बिना रुके पैदल यात्रियों के बगल से निकल जाएँ',
        'ज़ेबरा पट्टियों के ठीक ऊपर रुकें',
      ],
      optionsGu: <String>[
        'ગતિ ધીમી કરો અને રાહદારીઓ સલામત રીતે ઓળંગી લે ત્યાં સુધી સ્ટોપ લાઇન પહેલાં ઊભા રહો',
        'જોરથી હોર્ન વગાડો જેથી રાહદારીઓ દોડીને પસાર થાય',
        'ઊભા રહ્યા વિના રાહદારીઓની બાજુમાંથી નીકળી જાઓ',
        'ઝેબ્રા પટ્ટાઓની બરાબર ઉપર ઊભા રહો',
      ],
      correctIndex: 0,
      explanationEn:
          'Pedestrians have right-of-way at zebra crossings; always stop behind the white stop line.',
      explanationHi:
          'ज़ेबरा क्रॉसिंग पर पैदल यात्रियों को प्राथमिकता होती है; हमेशा सफेद स्टॉप लाइन के पीछे रुकें।',
      explanationGu:
          'ઝેબ્રા ક્રોસિંગ પર રાહદારીઓને પ્રાથમિકતા હોય છે; હંમેશા સફેદ સ્ટોપ લાઇન પાછળ ઊભા રહો.',
    ),
    _question(
      id: 'q_safe_2',
      topicId: 'topic_road_safety',
      questionEn: 'At night, when another vehicle approaches from the opposite direction, you should:',
      questionHi: 'रात में विपरीत दिशा से दूसरा वाहन आने पर आपको क्या करना चाहिए?',
      questionGu: 'રાત્રે સામેની દિશામાંથી અન્ય વાહન આવે ત્યારે તમારે શું કરવું જોઈએ?',
      optionsEn: <String>[
        'Switch headlights from high beam to low beam (dipped beam)',
        'Keep high beam on full brightness',
        'Turn off all headlights completely',
        'Turn on interior cabin lights',
      ],
      optionsHi: <String>[
        'हेडलाइट को हाई बीम से लो बीम (डिप) पर करें',
        'हाई बीम पूरी चमक पर रखें',
        'सभी हेडलाइट पूरी तरह बंद कर दें',
        'केबिन की अंदरूनी लाइट चालू करें',
      ],
      optionsGu: <String>[
        'હેડલાઇટને હાઈ બીમમાંથી લો બીમ (ડિપ) પર કરો',
        'હાઈ બીમ પૂરા પ્રકાશ પર રાખો',
        'તમામ હેડલાઇટ સંપૂર્ણ બંધ કરી દો',
        'કેબિનની અંદરની લાઇટ ચાલુ કરો',
      ],
      correctIndex: 0,
      explanationEn:
          'Dipping headlights prevents temporary glare blindness for oncoming drivers.',
      explanationHi:
          'हेडलाइट लो बीम करने से सामने वाले चालक की आँखों में चकाचौंध नहीं होती।',
      explanationGu:
          'હેડલાઇટ લો બીમ કરવાથી સામેના ડ્રાઇવરની આંખો અંજાઈ જતી અટકે છે.',
    ),
    _question(
      id: 'q_safe_3',
      topicId: 'topic_road_safety',
      questionEn: 'What is the legal blood alcohol limit for driving a motor vehicle in India under Section 185?',
      questionHi: 'धारा 185 के तहत भारत में मोटर वाहन चलाने के लिए कानूनी रक्त अल्कोहल सीमा क्या है?',
      questionGu: 'કલમ 185 હેઠળ ભારતમાં મોટર વાહન ચલાવવા માટે કાયદેસર બ્લડ આલ્કોહોલ મર્યાદા શું છે?',
      optionsEn: <String>[
        '30 mg of alcohol per 100 ml of blood (zero alcohol is safest)',
        '100 mg per 100 ml of blood',
        '150 mg per 100 ml of blood',
        'There is no legal limit',
      ],
      optionsHi: <String>[
        'प्रति 100 मिली रक्त में 30 मिलीग्राम अल्कोहल (शून्य अल्कोहल सबसे सुरक्षित है)',
        'प्रति 100 मिली रक्त में 100 मिलीग्राम',
        'प्रति 100 मिली रक्त में 150 मिलीग्राम',
        'कोई कानूनी सीमा नहीं है',
      ],
      optionsGu: <String>[
        'પ્રતિ 100 મિલી લોહીમાં 30 મિલિગ્રામ આલ્કોહોલ (શૂન્ય આલ્કોહોલ સૌથી સુરક્ષિત છે)',
        'પ્રતિ 100 મિલી લોહીમાં 100 મિલિગ્રામ',
        'પ્રતિ 100 મિલી લોહીમાં 150 મિલિગ્રામ',
        'કોઈ કાયદેસર મર્યાદા નથી',
      ],
      correctIndex: 0,
      explanationEn:
          'Exceeding 30 mg per 100 ml of blood is a serious criminal offence under Section 185 of the Motor Vehicles Act.',
      explanationHi:
          'प्रति 100 मिली रक्त में 30 मिलीग्राम से अधिक अल्कोहल मोटर वाहन अधिनियम की धारा 185 के तहत गंभीर अपराध है।',
      explanationGu:
          'પ્રતિ 100 મિલી લોહીમાં 30 મિલિગ્રામથી વધુ આલ્કોહોલ મોટર વાહન અધિનિયમની કલમ 185 હેઠળ ગંભીર ગુનો છે.',
    ),
    _question(
      id: 'q_emerg_2',
      topicId: 'topic_emergency_situations',
      questionEn: 'Which toll-free number connects to the National Emergency Response Support System across India?',
      questionHi: 'भारत भर में राष्ट्रीय आपातकालीन सहायता प्रणाली से जुड़ने वाला टोल-फ़्री नंबर कौन-सा है?',
      questionGu: 'સમગ્ર ભારતમાં રાષ્ટ્રીય કટોકટી સહાય પ્રણાલી સાથે જોડાતો ટોલ-ફ્રી નંબર કયો છે?',
      optionsEn: <String>[
        '112 (and 108 for Ambulance)',
        '199',
        '144',
        '180',
      ],
      optionsHi: <String>[
        '112 (और एम्बुलेंस के लिए 108)',
        '199',
        '144',
        '180',
      ],
      optionsGu: <String>[
        '112 (અને એમ્બ્યુલન્સ માટે 108)',
        '199',
        '144',
        '180',
      ],
      correctIndex: 0,
      explanationEn:
          '112 is India\'s unified emergency helpline for Police, Fire, and Medical emergencies, alongside 108 for Ambulance.',
      explanationHi:
          '112 पुलिस, अग्निशमन और चिकित्सा आपातकाल के लिए भारत का एकीकृत हेल्पलाइन नंबर है, साथ ही एम्बुलेंस के लिए 108 है।',
      explanationGu:
          '112 પોલીસ, ફાયર અને તબીબી કટોકટી માટે ભારતનો એકીકૃત હેલ્પલાઇન નંબર છે, સાથે એમ્બ્યુલન્સ માટે 108 છે.',
    ),
    _question(
      id: 'q_emerg_3',
      topicId: 'topic_emergency_situations',
      questionEn: 'How does Section 134A of the Motor Vehicles Act protect a Good Samaritan who helps a road accident victim?',
      questionHi: 'मोटर वाहन अधिनियम की धारा 134A सड़क दुर्घटना पीड़ित की मदद करने वाले नेक नागरिक (Good Samaritan) की रक्षा कैसे करती है?',
      questionGu: 'મોટર વાહન અધિનિયમની કલમ 134A રોડ અકસ્માત પીડિતની મદદ કરનાર નેક નાગરિક (Good Samaritan) નું રક્ષણ કેવી રીતે કરે છે?',
      optionsEn: <String>[
        'Protects them from civil or criminal liability and unnecessary police/hospital detention',
        'Requires them to pay hospital admission fees',
        'Forces them to remain at the police station for 24 hours',
        'Applies only to government officials',
      ],
      optionsHi: <String>[
        'उन्हें दीवानी या आपराधिक दायित्व तथा अनावश्यक पुलिस/अस्पताल पूछताछ से सुरक्षा प्रदान करती है',
        'उन्हें अस्पताल का शुल्क भरना अनिवार्य करती है',
        'उन्हें 24 घंटे थाने में रुकने के लिए बाध्य करती है',
        'केवल सरकारी अधिकारियों पर लागू होती है',
      ],
      optionsGu: <String>[
        'તેમને દીવાની કે ફોજદારી જવાબદારી અને બિનજરૂરી પોલીસ/હોસ્પિટલ અટકાયતથી રક્ષણ આપે છે',
        'તેમને હોસ્પિટલની ફી ભરવી ફરજિયાત બનાવે છે',
        'તેમને 24 કલાક પોલીસ સ્ટેશનમાં રોકાવાની ફરજ પાડે છે',
        'માત્ર સરકારી અધિકારીઓને જ લાગુ પડે છે',
      ],
      correctIndex: 0,
      explanationEn:
          'Good Samaritans who render emergency aid in good faith are legally shielded from harassment or liability.',
      explanationHi:
          'सद्भावना से आपातकालीन सहायता करने वाले नागरिकों को कानूनी उत्पीड़न या दायित्व से सुरक्षा प्राप्त है।',
      explanationGu:
          'સદ્ભાવનાથી કટોકટી મદદ કરનાર નાગરિકોને કાયદેસર હેરાનગતિ કે જવાબદારીથી રક્ષણ મળેલું છે.',
    ),
  ];
}
