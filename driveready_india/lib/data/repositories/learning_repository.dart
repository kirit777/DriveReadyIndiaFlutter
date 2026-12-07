import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/services/app_providers.dart';
import '../local/database/app_database.dart';
import '../local/seed_data.dart';
import '../models/learning_models.dart';

typedef DbRow = Map<String, Object?>;

class LearningRepository {
  const LearningRepository({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

  Future<Database> _seededDb() async {
    final Database db = await _database.database;
    await SeedData.ensureSeeded(db);
    return db;
  }

  Future<List<LearningTopicItem>> getAllTopics({
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final List<DbRow> rows = await db.query(
      'learning_topics',
      orderBy: 'sort_order ASC',
    );
    return rows
        .map((DbRow row) => _mapTopicRow(row, languageCode))
        .toList();
  }

  Future<LearningTopicItem?> getTopicById({
    required String topicId,
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final List<DbRow> rows = await db.query(
      'learning_topics',
      where: 'id = ?',
      whereArgs: <Object?>[topicId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return _mapTopicRow(rows.first, languageCode);
  }

  Future<void> setTopicCompleted({
    required String topicId,
    required bool completed,
  }) async {
    final Database db = await _seededDb();
    await db.update(
      'learning_topics',
      <String, Object?>{
        'is_completed': completed ? 1 : 0,
        'progress_percent': completed ? 100.0 : 0.0,
      },
      where: 'id = ?',
      whereArgs: <Object?>[topicId],
    );
  }

  Future<List<StudyQuestionItem>> getQuestionsForTopic({
    required String topicId,
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final List<DbRow> rows = await db.query(
      'questions',
      where: 'topic_id = ?',
      whereArgs: <Object?>[topicId],
    );
    return rows
        .map((DbRow row) => _mapQuestionRow(row, languageCode))
        .toList();
  }

  Future<List<TrafficSignItem>> getAllSigns({
    required String languageCode,
  }) async {
    final Database db = await _seededDb();
    final List<DbRow> rows = await db.query(
      'traffic_signs',
      orderBy:
          "CASE category WHEN 'mandatory' THEN 1 WHEN 'cautionary' THEN 2 ELSE 3 END, code ASC",
    );
    return rows
        .map((DbRow row) => _mapSignRow(row, languageCode))
        .toList();
  }

  Future<void> toggleSignBookmark({
    required String signId,
    required bool isBookmarked,
  }) async {
    final Database db = await _seededDb();
    await db.update(
      'traffic_signs',
      <String, Object?>{'is_bookmarked': isBookmarked ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[signId],
    );
  }

  LearningTopicItem _mapTopicRow(DbRow row, String languageCode) {
    final String lang = _normalizeLang(languageCode);
    final String titleCol = 'title_$lang';
    final String summaryCol = 'summary_$lang';

    final Map<String, dynamic> payload =
        jsonDecode(row['content_json'] as String) as Map<String, dynamic>;
    final Map<String, dynamic> explanations =
        payload['explanation'] as Map<String, dynamic>;
    final Map<String, dynamic> examplesMap =
        payload['examples'] as Map<String, dynamic>;
    final Map<String, dynamic> notes =
        payload['importantNote'] as Map<String, dynamic>;
    final List<dynamic> rawSignIds =
        (payload['relatedSignIds'] as List<dynamic>?) ?? <dynamic>[];

    final List<dynamic> rawExamples =
        (examplesMap[lang] as List<dynamic>?) ??
        (examplesMap['en'] as List<dynamic>);

    return LearningTopicItem(
      id: row['id'] as String,
      category: row['category'] as String,
      title: (row[titleCol] as String?) ?? (row['title_en'] as String),
      summary: (row[summaryCol] as String?) ?? (row['summary_en'] as String),
      explanation:
          (explanations[lang] as String?) ?? (explanations['en'] as String),
      examples: rawExamples.map((dynamic e) => e.toString()).toList(),
      importantNote: (notes[lang] as String?) ?? (notes['en'] as String),
      sortOrder: row['sort_order'] as int? ?? 0,
      isCompleted: (row['is_completed'] as int? ?? 0) == 1,
      progressPercent: (row['progress_percent'] as num?)?.toDouble() ?? 0.0,
      relatedSignIds: rawSignIds.map((dynamic e) => e.toString()).toList(),
    );
  }

  TrafficSignItem _mapSignRow(DbRow row, String languageCode) {
    final String lang = _normalizeLang(languageCode);
    return TrafficSignItem(
      id: row['id'] as String,
      code: row['code'] as String,
      category: SignCategory.fromKey(row['category'] as String),
      name: (row['name_$lang'] as String?) ?? (row['name_en'] as String),
      meaning:
          (row['meaning_$lang'] as String?) ?? (row['meaning_en'] as String),
      explanation:
          (row['explanation_$lang'] as String?) ??
          (row['explanation_en'] as String),
      assetPath: row['asset_path'] as String,
      isBookmarked: (row['is_bookmarked'] as int? ?? 0) == 1,
    );
  }

  StudyQuestionItem _mapQuestionRow(DbRow row, String languageCode) {
    final String lang = _normalizeLang(languageCode);
    final String rawOptions =
        (row['options_$lang'] as String?) ?? (row['options_en'] as String);
    final List<dynamic> decoded = jsonDecode(rawOptions) as List<dynamic>;

    return StudyQuestionItem(
      id: row['id'] as String,
      topicId: row['topic_id'] as String,
      questionText:
          (row['question_$lang'] as String?) ?? (row['question_en'] as String),
      options: decoded.map((dynamic e) => e.toString()).toList(),
      correctIndex: row['correct_index'] as int? ?? 0,
      explanation:
          (row['explanation_$lang'] as String?) ??
          (row['explanation_en'] as String),
      difficulty: row['difficulty'] as String? ?? 'standard',
      signId: row['sign_id'] as String?,
      provenance: row['provenance'] as String? ?? 'bundled_curated',
    );
  }

  String _normalizeLang(String code) {
    return switch (code) {
      'hi' => 'hi',
      'gu' => 'gu',
      _ => 'en',
    };
  }
}

final Provider<LearningRepository> learningRepositoryProvider =
    Provider<LearningRepository>((Ref ref) {
      return LearningRepository(database: ref.watch(appDatabaseProvider));
    });

final FutureProvider<List<LearningTopicItem>> learningTopicsProvider =
    FutureProvider<List<LearningTopicItem>>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final LearningRepository repo = ref.watch(learningRepositoryProvider);
      return repo.getAllTopics(languageCode: settings.languageCode);
    });

final FutureProvider<List<TrafficSignItem>> trafficSignsProvider =
    FutureProvider<List<TrafficSignItem>>((Ref ref) async {
      final AppSettingsState settings = ref.watch(appSettingsProvider);
      final LearningRepository repo = ref.watch(learningRepositoryProvider);
      return repo.getAllSigns(languageCode: settings.languageCode);
    });
