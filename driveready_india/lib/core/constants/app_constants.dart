import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'DriveReady India';
  static const String tagline = 'Learn. Practice. Pass.';
  static const String packageId = 'com.driveready.driveready_india';
  static const String manifestAssetPath = 'assets/content/app_manifest.json';
  static const String databaseName = 'driveready_india.db';
  static const int databaseVersion = 1;

  static const int defaultDailyQuestionGoal = 15;
  static const String defaultLanguageCode = 'en';
  static const String defaultStateCode = 'GJ';

  static const Color primaryColor = Color(0xFF14243A);
  static const Color accentColor = Color(0xFF20B486);
  static const Color backgroundLight = Color(0xFFF6F8FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF17212F);
  static const Color textSecondaryLight = Color(0xFF75808D);
}
