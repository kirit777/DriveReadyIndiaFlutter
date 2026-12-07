class SupportedLanguageOption {
  const SupportedLanguageOption({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.scriptBadge,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final String scriptBadge;
}

class IndianStateInfo {
  const IndianStateInfo({
    required this.code,
    required this.name,
    required this.isUnionTerritory,
    required this.transportAuthority,
  });

  final String code;
  final String name;
  final bool isUnionTerritory;
  final String transportAuthority;
}

class IndianRegions {
  IndianRegions._();

  static const List<SupportedLanguageOption> supportedLanguages =
      <SupportedLanguageOption>[
        SupportedLanguageOption(
          code: 'en',
          englishName: 'English',
          nativeName: 'English',
          scriptBadge: 'EN',
        ),
        SupportedLanguageOption(
          code: 'hi',
          englishName: 'Hindi',
          nativeName: 'हिन्दी',
          scriptBadge: 'हि',
        ),
        SupportedLanguageOption(
          code: 'gu',
          englishName: 'Gujarati',
          nativeName: 'ગુજરાતી',
          scriptBadge: 'ગુ',
        ),
      ];

  static const List<IndianStateInfo> statesAndUTs = <IndianStateInfo>[
    IndianStateInfo(
      code: 'GJ',
      name: 'Gujarat',
      isUnionTerritory: false,
      transportAuthority: 'Commissioner of Transport, Gujarat (COT)',
    ),
    IndianStateInfo(
      code: 'MH',
      name: 'Maharashtra',
      isUnionTerritory: false,
      transportAuthority: 'Motor Vehicles Department, Maharashtra',
    ),
    IndianStateInfo(
      code: 'DL',
      name: 'Delhi (NCT)',
      isUnionTerritory: true,
      transportAuthority: 'Transport Department, Govt. of NCT of Delhi',
    ),
    IndianStateInfo(
      code: 'KA',
      name: 'Karnataka',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Karnataka',
    ),
    IndianStateInfo(
      code: 'TN',
      name: 'Tamil Nadu',
      isUnionTerritory: false,
      transportAuthority: 'State Transport Authority, Tamil Nadu',
    ),
    IndianStateInfo(
      code: 'RJ',
      name: 'Rajasthan',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Rajasthan',
    ),
    IndianStateInfo(
      code: 'UP',
      name: 'Uttar Pradesh',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Uttar Pradesh',
    ),
    IndianStateInfo(
      code: 'MP',
      name: 'Madhya Pradesh',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Madhya Pradesh',
    ),
    IndianStateInfo(
      code: 'WB',
      name: 'West Bengal',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, West Bengal',
    ),
    IndianStateInfo(
      code: 'TG',
      name: 'Telangana',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Telangana',
    ),
    IndianStateInfo(
      code: 'AP',
      name: 'Andhra Pradesh',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Andhra Pradesh',
    ),
    IndianStateInfo(
      code: 'KL',
      name: 'Kerala',
      isUnionTerritory: false,
      transportAuthority: 'Motor Vehicles Department, Kerala',
    ),
    IndianStateInfo(
      code: 'PB',
      name: 'Punjab',
      isUnionTerritory: false,
      transportAuthority: 'Department of Transport, Punjab',
    ),
    IndianStateInfo(
      code: 'HR',
      name: 'Haryana',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Haryana',
    ),
    IndianStateInfo(
      code: 'BR',
      name: 'Bihar',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Bihar',
    ),
    IndianStateInfo(
      code: 'OD',
      name: 'Odisha',
      isUnionTerritory: false,
      transportAuthority: 'State Transport Authority, Odisha',
    ),
    IndianStateInfo(
      code: 'AS',
      name: 'Assam',
      isUnionTerritory: false,
      transportAuthority: 'Commissioner of Transport, Assam',
    ),
    IndianStateInfo(
      code: 'JH',
      name: 'Jharkhand',
      isUnionTerritory: false,
      transportAuthority: 'Department of Transport, Jharkhand',
    ),
    IndianStateInfo(
      code: 'CG',
      name: 'Chhattisgarh',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Chhattisgarh',
    ),
    IndianStateInfo(
      code: 'UK',
      name: 'Uttarakhand',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Uttarakhand',
    ),
    IndianStateInfo(
      code: 'HP',
      name: 'Himachal Pradesh',
      isUnionTerritory: false,
      transportAuthority: 'Department of Transport, Himachal Pradesh',
    ),
    IndianStateInfo(
      code: 'GA',
      name: 'Goa',
      isUnionTerritory: false,
      transportAuthority: 'Directorate of Transport, Goa',
    ),
    IndianStateInfo(
      code: 'CH',
      name: 'Chandigarh',
      isUnionTerritory: true,
      transportAuthority: 'Registering & Licensing Authority, Chandigarh',
    ),
    IndianStateInfo(
      code: 'JK',
      name: 'Jammu & Kashmir',
      isUnionTerritory: true,
      transportAuthority: 'Transport Department, J&K',
    ),
    IndianStateInfo(
      code: 'LA',
      name: 'Ladakh',
      isUnionTerritory: true,
      transportAuthority: 'Transport Department, UT Ladakh',
    ),
    IndianStateInfo(
      code: 'PY',
      name: 'Puducherry',
      isUnionTerritory: true,
      transportAuthority: 'Transport Department, Puducherry',
    ),
    IndianStateInfo(
      code: 'DD',
      name: 'Dadra & Nagar Haveli and Daman & Diu',
      isUnionTerritory: true,
      transportAuthority: 'Transport Department, DNH & DD',
    ),
    IndianStateInfo(
      code: 'AN',
      name: 'Andaman & Nicobar Islands',
      isUnionTerritory: true,
      transportAuthority: 'Directorate of Transport, A&N Islands',
    ),
    IndianStateInfo(
      code: 'LD',
      name: 'Lakshadweep',
      isUnionTerritory: true,
      transportAuthority: 'Department of Port, Shipping & Aviation',
    ),
    IndianStateInfo(
      code: 'AR',
      name: 'Arunachal Pradesh',
      isUnionTerritory: false,
      transportAuthority: 'Directorate of Transport, Arunachal Pradesh',
    ),
    IndianStateInfo(
      code: 'MN',
      name: 'Manipur',
      isUnionTerritory: false,
      transportAuthority: 'Directorate of Transport, Manipur',
    ),
    IndianStateInfo(
      code: 'ML',
      name: 'Meghalaya',
      isUnionTerritory: false,
      transportAuthority: 'Commissioner of Transport, Meghalaya',
    ),
    IndianStateInfo(
      code: 'MZ',
      name: 'Mizoram',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Mizoram',
    ),
    IndianStateInfo(
      code: 'NL',
      name: 'Nagaland',
      isUnionTerritory: false,
      transportAuthority: 'Motor Vehicles Department, Nagaland',
    ),
    IndianStateInfo(
      code: 'SK',
      name: 'Sikkim',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Sikkim',
    ),
    IndianStateInfo(
      code: 'TR',
      name: 'Tripura',
      isUnionTerritory: false,
      transportAuthority: 'Transport Department, Tripura',
    ),
  ];

  static IndianStateInfo findByCode(String code) {
    return statesAndUTs.firstWhere(
      (IndianStateInfo item) => item.code.toUpperCase() == code.toUpperCase(),
      orElse: () => statesAndUTs.first,
    );
  }
}
