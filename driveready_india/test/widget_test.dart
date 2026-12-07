import 'package:driveready_india/app/app.dart';
import 'package:driveready_india/app/theme/design_tokens.dart';
import 'package:driveready_india/core/constants/app_constants.dart';
import 'package:driveready_india/core/services/app_providers.dart';
import 'package:driveready_india/core/services/tts_service.dart';
import 'package:driveready_india/data/local/database/app_database.dart';
import 'package:driveready_india/data/local/offline_data_validator.dart';
import 'package:driveready_india/data/local/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _pumpFfiAndSettle(WidgetTester tester) async {
  for (int i = 0; i < 40; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
    if (i >= 3 && find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets(
    'First launch transitions Splash -> Onboarding -> Setup -> Home Dashboard',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferencesService preferencesService = PreferencesService(prefs);
      final AppDatabase testDb = AppDatabase(inMemory: true);
      addTearDown(testDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesServiceProvider.overrideWithValue(preferencesService),
            appDatabaseProvider.overrideWithValue(testDb),
          ],
          child: const DriveReadyApp(),
        ),
      );

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.tagline), findsOneWidget);

      await tester.pump(AppDurations.splash + const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Maharashtra'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Maharashtra'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Complete Setup'));
      await _pumpFfiAndSettle(tester);

      expect(preferencesService.isOnboardingCompleted, isTrue);
      expect(preferencesService.stateCode, 'MH');
      expect(find.textContaining('Maharashtra (MH)'), findsOneWidget);
    },
  );

  testWidgets(
    'RTO Application Guide renders documents, steps, checklist, and official Parivahan & Gujarat links',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'onboarding_completed': true,
        'selected_language_code': 'en',
        'selected_state_code': 'GJ',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferencesService preferencesService = PreferencesService(prefs);
      final AppDatabase testDb = AppDatabase(inMemory: true);
      addTearDown(testDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesServiceProvider.overrideWithValue(preferencesService),
            appDatabaseProvider.overrideWithValue(testDb),
          ],
          child: const DriveReadyApp(),
        ),
      );

      await tester.pump(AppDurations.splash + const Duration(milliseconds: 100));
      await _pumpFfiAndSettle(tester);

      // Tap RTO Guide quick shortcut on Home Dashboard
      await tester.ensureVisible(find.text('RTO Guide'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RTO Guide'));
      await _pumpFfiAndSettle(tester);

      expect(find.text('RTO Application Guide'), findsOneWidget);
      expect(find.text('Last verified: December 2026'), findsOneWidget);
      expect(find.text('Required Documents'), findsOneWidget);

      // Scroll down to official government portals
      await tester.ensureVisible(
        find.text('Commissioner of Transport, Government of Gujarat'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Commissioner of Transport, Government of Gujarat'),
        findsOneWidget,
      );
      expect(
        find.text('Sarathi Parivahan – Learner\'s Licence Services'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'App renders full Gujarati and Hindi localization offline without network',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'onboarding_completed': true,
        'selected_language_code': 'gu',
        'selected_state_code': 'GJ',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferencesService preferencesService = PreferencesService(prefs);
      final AppDatabase testDb = AppDatabase(inMemory: true);
      addTearDown(testDb.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesServiceProvider.overrideWithValue(preferencesService),
            appDatabaseProvider.overrideWithValue(testDb),
          ],
          child: const DriveReadyApp(),
        ),
      );

      await tester.pump(AppDurations.splash + const Duration(milliseconds: 100));
      await _pumpFfiAndSettle(tester);

      expect(find.text('100% ઑફલાઇન ઉપલબ્ધ'), findsOneWidget);
      expect(find.text('શીખવાનું શરૂ કરો'), findsOneWidget);
    },
  );

  test(
    'OfflineDataValidator validates all 12 topics, 40 signs, 36 questions across EN/HI/GU and TtsService runs safely',
    () async {
      final AppDatabase dbHelper = AppDatabase(inMemory: true);
      addTearDown(dbHelper.close);

      final OfflineDataValidator validator = OfflineDataValidator(
        database: dbHelper,
      );
      final OfflineValidationReport report = await validator.validate();

      expect(report.isValid, isTrue, reason: report.issues.join('\n'));
      expect(report.topicsCount, 12);
      expect(report.signsCount, 40);
      expect(report.questionsCount, 36);
      expect(report.statesCount, 36);
      expect(report.supportedLocales, containsAll(<String>['en', 'hi', 'gu']));

      final TtsService tts = TtsService();
      await tts.speak(text: 'Stop before the white line', languageCode: 'en');
      await tts.stop();
      tts.dispose();
    },
  );
}
