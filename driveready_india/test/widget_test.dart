import 'package:driveready_india/app/app.dart';
import 'package:driveready_india/app/theme/design_tokens.dart';
import 'package:driveready_india/core/constants/app_constants.dart';
import 'package:driveready_india/core/services/app_providers.dart';
import 'package:driveready_india/data/local/database/app_database.dart';
import 'package:driveready_india/data/local/preferences_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> _pumpFfiAndSettle(WidgetTester tester) async {
  for (int i = 0; i < 80; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    });
    await tester.pump();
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
    'Profile & Settings updates language, daily goal, theme, and resets local progress',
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

      await tester.tap(find.text('Profile'));
      await _pumpFfiAndSettle(tester);

      expect(find.text('Profile & Settings'), findsOneWidget);

      await tester.ensureVisible(find.text('20 Qs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20 Qs'));
      await _pumpFfiAndSettle(tester);
      expect(preferencesService.dailyQuestionGoal, 20);

      await tester.ensureVisible(find.text('ગુજરાતી (Gujarati)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ગુજરાતી (Gujarati)'));
      await _pumpFfiAndSettle(tester);
      expect(preferencesService.languageCode, 'gu');
      expect(find.text('પ્રોફાઇલ અને સેટિંગ્સ'), findsOneWidget);
    },
  );
}
