import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';

class AppDatabase {
  AppDatabase({this.inMemory = false});

  final bool inMemory;
  Database? _database;
  Future<Database>? _openFuture;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _openFuture ??= _open();
    try {
      _database = await _openFuture!;
      return _database!;
    } finally {
      _openFuture = null;
    }
  }

  Future<Database> _open() async {
    try {
      final String path = inMemory
          ? inMemoryDatabasePath
          : p.join(await getDatabasesPath(), AppConstants.databaseName);

      return await openDatabase(
        path,
        version: AppConstants.databaseVersion,
        singleInstance: !inMemory,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (error) {
      throw LocalStorageException(
        message: 'Failed to initialize local SQLite database.',
        cause: error,
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE learning_topics (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        title_en TEXT NOT NULL,
        title_hi TEXT NOT NULL,
        title_gu TEXT NOT NULL,
        summary_en TEXT NOT NULL,
        summary_hi TEXT NOT NULL,
        summary_gu TEXT NOT NULL,
        content_json TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        progress_percent REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE traffic_signs (
        id TEXT PRIMARY KEY,
        code TEXT NOT NULL,
        category TEXT NOT NULL,
        name_en TEXT NOT NULL,
        name_hi TEXT NOT NULL,
        name_gu TEXT NOT NULL,
        meaning_en TEXT NOT NULL,
        meaning_hi TEXT NOT NULL,
        meaning_gu TEXT NOT NULL,
        explanation_en TEXT NOT NULL,
        explanation_hi TEXT NOT NULL,
        explanation_gu TEXT NOT NULL,
        asset_path TEXT NOT NULL,
        is_bookmarked INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE questions (
        id TEXT PRIMARY KEY,
        topic_id TEXT NOT NULL,
        question_en TEXT NOT NULL,
        question_hi TEXT NOT NULL,
        question_gu TEXT NOT NULL,
        options_en TEXT NOT NULL,
        options_hi TEXT NOT NULL,
        options_gu TEXT NOT NULL,
        correct_index INTEGER NOT NULL,
        explanation_en TEXT NOT NULL,
        explanation_hi TEXT NOT NULL,
        explanation_gu TEXT NOT NULL,
        difficulty TEXT NOT NULL DEFAULT 'standard',
        sign_id TEXT,
        provenance TEXT NOT NULL DEFAULT 'bundled_curated'
      )
    ''');

    await db.execute('''
      CREATE TABLE user_question_progress (
        question_id TEXT PRIMARY KEY,
        attempts INTEGER NOT NULL DEFAULT 0,
        correct_attempts INTEGER NOT NULL DEFAULT 0,
        last_answered_correctly INTEGER NOT NULL DEFAULT 0,
        is_bookmarked INTEGER NOT NULL DEFAULT 0,
        in_wrong_notebook INTEGER NOT NULL DEFAULT 0,
        last_attempted_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE test_attempts (
        id TEXT PRIMARY KEY,
        mode TEXT NOT NULL,
        state_code TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        incorrect_count INTEGER NOT NULL,
        unanswered_count INTEGER NOT NULL,
        score_percent REAL NOT NULL,
        passed INTEGER,
        time_taken_seconds INTEGER NOT NULL,
        topic_breakdown_json TEXT NOT NULL,
        answers_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_activity (
        date_key TEXT PRIMARY KEY,
        questions_answered INTEGER NOT NULL DEFAULT 0,
        correct_answers INTEGER NOT NULL DEFAULT 0,
        mock_tests_completed INTEGER NOT NULL DEFAULT 0,
        daily_challenge_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_questions_topic_id ON questions(topic_id)',
    );
    await db.execute(
      'CREATE INDEX idx_traffic_signs_category ON traffic_signs(category)',
    );
    await db.execute(
      'CREATE INDEX idx_test_attempts_created_at ON test_attempts(created_at)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 1) {
      throw DatabaseMigrationException(
        message: 'Unsupported database version $oldVersion -> $newVersion',
      );
    }
  }

  Future<void> resetAllUserData() async {
    final Database db = await database;
    final Batch batch = db.batch();
    batch.delete('user_question_progress');
    batch.delete('test_attempts');
    batch.delete('daily_activity');
    batch.update(
      'learning_topics',
      <String, Object?>{'is_completed': 0, 'progress_percent': 0.0},
    );
    batch.update(
      'traffic_signs',
      <String, Object?>{'is_bookmarked': 0},
    );
    await batch.commit(noResult: true);
  }


  Future<void> resetLocalProgress() async {
    final Database db = await database;
    await db.transaction((Transaction txn) async {
      await txn.delete('test_attempts');
      await txn.delete('user_question_progress');
      await txn.delete('daily_activity');
      await txn.update(
        'learning_topics',
        <String, Object?>{
          'is_completed': 0,
          'completed_at': null,
        },
      );
      await txn.update(
        'traffic_signs',
        <String, Object?>{'is_bookmarked': 0},
      );
    });
  }

  Future<void> close() async {
    _openFuture = null;
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
