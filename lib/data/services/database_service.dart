import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/feedback_entry.dart';

class DatabaseService {
  Database? _database;

  Future<void> initialize() async {
    _database = await _open();
  }

  Database get _db {
    final db = _database;
    if (db == null) {
      throw StateError('DatabaseService has not been initialized');
    }
    return db;
  }

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      p.join(directory, 'nudge.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE feedback (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            owner_email TEXT NOT NULL,
            user_name TEXT NOT NULL,
            user_email TEXT NOT NULL,
            user_contact TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            device_info TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE feedback_media (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            feedback_id INTEGER NOT NULL,
            path TEXT NOT NULL,
            is_video INTEGER NOT NULL,
            FOREIGN KEY (feedback_id) REFERENCES feedback (id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_media_feedback ON feedback_media (feedback_id)',
        );
      },
    );
  }

  Future<int> insertFeedback(FeedbackEntry entry) {
    return _db.transaction((txn) async {
      final id = await txn.insert('feedback', entry.toMap());
      for (final item in entry.media) {
        await txn.insert('feedback_media', item.toMap(id));
      }
      return id;
    });
  }

  Future<List<FeedbackEntry>> getAllFeedback() async {
    final rows = await _db.query('feedback', orderBy: 'created_at ASC, id ASC');
    final entries = <FeedbackEntry>[];
    for (final row in rows) {
      final mediaRows = await _db.query(
        'feedback_media',
        where: 'feedback_id = ?',
        whereArgs: [row['id']],
        orderBy: 'id ASC',
      );
      entries.add(
        FeedbackEntry.fromMap(
          row,
          mediaRows.map(MediaAttachment.fromMap).toList(),
        ),
      );
    }
    return entries;
  }

  Future<int> countFeedback() async {
    final result = await _db.rawQuery('SELECT COUNT(*) FROM feedback');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
