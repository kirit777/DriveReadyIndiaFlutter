import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/indian_states.dart';
import '../../core/services/app_providers.dart';
import 'database/app_database.dart';
import 'seed_data.dart';

typedef DbRow = Map<String, Object?>;

class OfflineValidationReport {
  const OfflineValidationReport({
    required this.isValid,
    required this.databaseVersion,
    required this.topicsCount,
    required this.signsCount,
    required this.questionsCount,
    required this.statesCount,
    required this.supportedLocales,
    required this.issues,
  });

  final bool isValid;
  final int databaseVersion;
  final int topicsCount;
  final int signsCount;
  final int questionsCount;
  final int statesCount;
  final List<String> supportedLocales;
  final List<String> issues;
}

class OfflineDataValidator {
  const OfflineDataValidator({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

  Future<OfflineValidationReport> validate({
    bool checkAssetBundles = true,
  }) async {
    final List<String> issues = <String>[];
    final Database db = await _database.database;
    await SeedData.ensureSeeded(db);

    if (checkAssetBundles) {
      try {
        final String manifestStr = await rootBundle.loadString(
          AppConstants.manifestAssetPath,
        );
        final Map<String, dynamic> manifest =
            jsonDecode(manifestStr) as Map<String, dynamic>;
        if (manifest['requiresBackend'] != false) {
          issues.add('Manifest requiresBackend flag must be false.');
        }
        final String catalogStr = await rootBundle.loadString(
          'assets/content/traffic_signs_catalog.json',
        );
        final Map<String, dynamic> catalog =
            jsonDecode(catalogStr) as Map<String, dynamic>;
        if (catalog['offlineBundled'] != true) {
          issues.add('Traffic sign catalog must declare offlineBundled=true.');
        }
      } catch (e) {
        issues.add('Bundled JSON asset verification failed: $e');
      }
    }

    final List<DbRow> topicRows = await db.query('learning_topics');
    if (topicRows.length < 12) {
      issues.add('Expected at least 12 learning topics, found ${topicRows.length}.');
    }
    for (final DbRow row in topicRows) {
      for (final String lang in <String>['en', 'hi', 'gu']) {
        final String title = (row['title_$lang'] as String? ?? '').trim();
        final String summary = (row['summary_$lang'] as String? ?? '').trim();
        if (title.isEmpty || summary.isEmpty) {
          issues.add('Topic ${row['id']} missing $lang localization.');
        }
      }
    }

    final List<DbRow> signRows = await db.query('traffic_signs');
    if (signRows.length < 40) {
      issues.add('Expected 40 traffic signs, found ${signRows.length}.');
    }
    for (final DbRow row in signRows) {
      for (final String lang in <String>['en', 'hi', 'gu']) {
        final String name = (row['name_$lang'] as String? ?? '').trim();
        final String meaning = (row['meaning_$lang'] as String? ?? '').trim();
        if (name.isEmpty || meaning.isEmpty) {
          issues.add('Sign ${row['id']} missing $lang localization.');
        }
      }
    }

    final List<DbRow> questionRows = await db.query('questions');
    if (questionRows.length < 36) {
      issues.add('Expected at least 36 questions, found ${questionRows.length}.');
    }
    for (final DbRow row in questionRows) {
      final int correctIndex = row['correct_index'] as int? ?? -1;
      for (final String lang in <String>['en', 'hi', 'gu']) {
        final String qText = (row['question_$lang'] as String? ?? '').trim();
        final String expText =
            (row['explanation_$lang'] as String? ?? '').trim();
        final List<dynamic> opts =
            jsonDecode(row['options_$lang'] as String? ?? '[]')
                as List<dynamic>;
        if (qText.isEmpty || expText.isEmpty) {
          issues.add('Question ${row['id']} missing $lang text or explanation.');
        }
        if (correctIndex < 0 || correctIndex >= opts.length) {
          issues.add(
            'Question ${row['id']} has out-of-range correct_index $correctIndex for $lang.',
          );
        }
      }
    }

    if (IndianRegions.statesAndUTs.length < 36) {
      issues.add('Expected all 36 Indian States & Union Territories.');
    }

    return OfflineValidationReport(
      isValid: issues.isEmpty,
      databaseVersion: AppConstants.databaseVersion,
      topicsCount: topicRows.length,
      signsCount: signRows.length,
      questionsCount: questionRows.length,
      statesCount: IndianRegions.statesAndUTs.length,
      supportedLocales: const <String>['en', 'hi', 'gu'],
      issues: issues,
    );
  }
}

final Provider<OfflineDataValidator> offlineDataValidatorProvider =
    Provider<OfflineDataValidator>((Ref ref) {
      return OfflineDataValidator(database: ref.watch(appDatabaseProvider));
    });

final FutureProvider<OfflineValidationReport> offlineValidationReportProvider =
    FutureProvider<OfflineValidationReport>((Ref ref) async {
      final OfflineDataValidator validator = ref.watch(
        offlineDataValidatorProvider,
      );
      return validator.validate();
    });
