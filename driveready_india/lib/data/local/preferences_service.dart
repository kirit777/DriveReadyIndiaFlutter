import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyLanguageCode = 'selected_language_code';
  static const String _keyStateCode = 'selected_state_code';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyDailyGoal = 'daily_question_goal';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keyTtsEnabled = 'tts_enabled';
  static const String _keyRemindersEnabled = 'reminders_enabled';
  static const String _keyReminderHour = 'reminder_hour';
  static const String _keyReminderMinute = 'reminder_minute';
  static const String _keyUserName = 'user_display_name';

  bool get isOnboardingCompleted =>
      _prefs.getBool(_keyOnboardingCompleted) ?? false;

  Future<bool> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_keyOnboardingCompleted, value);

  String get languageCode =>
      _prefs.getString(_keyLanguageCode) ?? AppConstants.defaultLanguageCode;

  Future<bool> setLanguageCode(String code) =>
      _prefs.setString(_keyLanguageCode, code);

  String get stateCode =>
      _prefs.getString(_keyStateCode) ?? AppConstants.defaultStateCode;

  Future<bool> setStateCode(String code) =>
      _prefs.setString(_keyStateCode, code);

  ThemeMode get themeMode {
    final String? stored = _prefs.getString(_keyThemeMode);
    switch (stored) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    final String serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(_keyThemeMode, serialized);
  }

  int get dailyQuestionGoal =>
      _prefs.getInt(_keyDailyGoal) ?? AppConstants.defaultDailyQuestionGoal;

  Future<bool> setDailyQuestionGoal(int goal) =>
      _prefs.setInt(_keyDailyGoal, goal.clamp(5, 100));

  bool get isSoundEnabled => _prefs.getBool(_keySoundEnabled) ?? true;

  Future<bool> setSoundEnabled(bool enabled) =>
      _prefs.setBool(_keySoundEnabled, enabled);

  bool get isHapticsEnabled => _prefs.getBool(_keyHapticsEnabled) ?? true;

  Future<bool> setHapticsEnabled(bool enabled) =>
      _prefs.setBool(_keyHapticsEnabled, enabled);

  bool get isTtsEnabled => _prefs.getBool(_keyTtsEnabled) ?? false;

  Future<bool> setTtsEnabled(bool enabled) =>
      _prefs.setBool(_keyTtsEnabled, enabled);

  bool get isRemindersEnabled =>
      _prefs.getBool(_keyRemindersEnabled) ?? false;

  Future<bool> setRemindersEnabled(bool enabled) =>
      _prefs.setBool(_keyRemindersEnabled, enabled);

  int get reminderHour => _prefs.getInt(_keyReminderHour) ?? 19;

  int get reminderMinute => _prefs.getInt(_keyReminderMinute) ?? 0;

  Future<void> setReminderTime({required int hour, required int minute}) async {
    await _prefs.setInt(_keyReminderHour, hour);
    await _prefs.setInt(_keyReminderMinute, minute);
  }

  String get userDisplayName => _prefs.getString(_keyUserName) ?? 'Learner';

  Future<bool> setUserDisplayName(String name) =>
      _prefs.setString(_keyUserName, name.trim());

  Future<void> resetStudyPreferences() async {
    await _prefs.setInt(_keyDailyGoal, AppConstants.defaultDailyQuestionGoal);
  }
}
