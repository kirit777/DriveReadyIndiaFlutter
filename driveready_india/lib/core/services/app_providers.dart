import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/database/app_database.dart';
import '../../data/local/preferences_service.dart';

final Provider<PreferencesService> preferencesServiceProvider =
    Provider<PreferencesService>((Ref ref) {
      throw UnimplementedError(
        'preferencesServiceProvider must be overridden in ProviderScope',
      );
    });

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((
  Ref ref,
) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

class AppSettingsState {
  const AppSettingsState({
    required this.onboardingCompleted,
    required this.languageCode,
    required this.stateCode,
    required this.themeMode,
    required this.dailyGoal,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.ttsEnabled,
  });

  final bool onboardingCompleted;
  final String languageCode;
  final String stateCode;
  final ThemeMode themeMode;
  final int dailyGoal;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool ttsEnabled;

  Locale get locale => Locale(languageCode);

  AppSettingsState copyWith({
    bool? onboardingCompleted,
    String? languageCode,
    String? stateCode,
    ThemeMode? themeMode,
    int? dailyGoal,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? ttsEnabled,
  }) {
    return AppSettingsState(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      languageCode: languageCode ?? this.languageCode,
      stateCode: stateCode ?? this.stateCode,
      themeMode: themeMode ?? this.themeMode,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    return AppSettingsState(
      onboardingCompleted: prefs.isOnboardingCompleted,
      languageCode: prefs.languageCode,
      stateCode: prefs.stateCode,
      themeMode: prefs.themeMode,
      dailyGoal: prefs.dailyQuestionGoal,
      soundEnabled: prefs.isSoundEnabled,
      hapticsEnabled: prefs.isHapticsEnabled,
      ttsEnabled: prefs.isTtsEnabled,
    );
  }

  Future<void> completeOnboarding() async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setOnboardingCompleted(true);
    state = state.copyWith(onboardingCompleted: true);
  }

  Future<void> setLanguage(String code) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setLanguageCode(code);
    state = state.copyWith(languageCode: code);
  }

  Future<void> setIndianState(String code) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setStateCode(code);
    state = state.copyWith(stateCode: code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setDailyGoal(int goal) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setDailyQuestionGoal(goal);
    state = state.copyWith(dailyGoal: goal);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setSoundEnabled(enabled);
    state = state.copyWith(soundEnabled: enabled);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setHapticsEnabled(enabled);
    state = state.copyWith(hapticsEnabled: enabled);
  }

  Future<void> setTtsEnabled(bool enabled) async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    await prefs.setTtsEnabled(enabled);
    state = state.copyWith(ttsEnabled: enabled);
  }
}

final NotifierProvider<AppSettingsNotifier, AppSettingsState>
appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
