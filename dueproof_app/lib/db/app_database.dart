import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/due.dart';
import '../models/reminder.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = p.join(directory.path, 'dueproof.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE dues(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            party_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            amount REAL NOT NULL,
            paid_amount REAL DEFAULT 0,
            due_date TEXT NOT NULL,
            status TEXT NOT NULL,
            bill_image_path TEXT,
            notes TEXT,
            created_at TEXT NOT NULL,
            paid_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE reminders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            due_id INTEGER NOT NULL,
            stage TEXT NOT NULL,
            scheduled_at TEXT NOT NULL,
            is_sent INTEGER DEFAULT 0,
            is_cancelled INTEGER DEFAULT 0,
            FOREIGN KEY(due_id) REFERENCES dues(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE settings(
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<int> addDue(Due due, List<DueReminder> reminders) async {
    final db = await database;
    return db.transaction((txn) async {
      final dueId = await txn.insert('dues', due.toMap());
      for (final reminder in reminders) {
        await txn.insert(
          'reminders',
          reminder
              .toMap()
              .cast<String, Object?>()
              .map((key, value) => MapEntry(key, key == 'due_id' ? dueId : value)),
        );
      }
      return dueId;
    });
  }

  Future<List<Due>> getDues() async {
    final db = await database;
    final rows = await db.query('dues', orderBy: 'due_date ASC');
    return rows.map(Due.fromMap).toList();
  }

  Future<Due?> getDue(int id) async {
    final db = await database;
    final rows = await db.query('dues', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Due.fromMap(rows.first);
  }

  Future<List<DueReminder>> getReminders(int dueId) async {
    final db = await database;
    final rows = await db.query(
      'reminders',
      where: 'due_id = ?',
      whereArgs: [dueId],
      orderBy: 'scheduled_at ASC',
    );
    return rows.map(DueReminder.fromMap).toList();
  }

  Future<void> markPaid(int dueId) async {
    final db = await database;
    final due = await getDue(dueId);
    if (due == null) return;
    await db.transaction((txn) async {
      await txn.update(
        'dues',
        {
          'status': 'PAID',
          'paid_amount': due.amount,
          'paid_at': DateTime.now().toUtc().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [dueId],
      );
      await txn.update(
        'reminders',
        {'is_cancelled': 1},
        where: 'due_id = ? AND is_cancelled = 0',
        whereArgs: [dueId],
      );
    });
  }

  Future<void> undoPaid(int dueId, Due previousDue) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'dues',
        previousDue.toMap(),
        where: 'id = ?',
        whereArgs: [dueId],
      );
      await txn.update(
        'reminders',
        {'is_cancelled': 0},
        where: 'due_id = ?',
        whereArgs: [dueId],
      );
    });
  }

  Future<void> recordPartialPayment(int dueId, double receivedAmount) async {
    final db = await database;
    final due = await getDue(dueId);
    if (due == null) return;
    final paidAmount = (due.paidAmount + receivedAmount).clamp(0, due.amount);
    final isPaid = paidAmount >= due.amount;
    await db.update(
      'dues',
      {
        'paid_amount': paidAmount,
        'status': isPaid ? 'PAID' : 'DUE',
        'paid_at': isPaid ? DateTime.now().toUtc().toIso8601String() : null,
      },
      where: 'id = ?',
      whereArgs: [dueId],
    );
    if (isPaid) {
      await db.update(
        'reminders',
        {'is_cancelled': 1},
        where: 'due_id = ? AND is_cancelled = 0',
        whereArgs: [dueId],
      );
    }
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows =
        await db.query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> exportJson() async {
    final db = await database;
    final dues = await db.query('dues', orderBy: 'id ASC');
    final reminders = await db.query('reminders', orderBy: 'id ASC');
    final settings = await db.query('settings', orderBy: 'key ASC');
    return const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'dues': dues,
      'reminders': reminders,
      'settings': settings,
    });
  }

  Future<void> importJson(String jsonText) async {
    final data = jsonDecode(jsonText) as Map<String, dynamic>;
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('reminders');
      await txn.delete('dues');
      await txn.delete('settings');
      for (final row in data['dues'] as List<dynamic>) {
        final map = Map<String, Object?>.from(row as Map);
        await txn.insert('dues', map);
      }
      for (final row in data['reminders'] as List<dynamic>) {
        await txn.insert(
          'reminders',
          Map<String, Object?>.from(row as Map),
        );
      }
      for (final row in data['settings'] as List<dynamic>) {
        await txn.insert(
          'settings',
          Map<String, Object?>.from(row as Map),
        );
      }
    });
  }

  Future<File> createSqliteBackup() async {
    final db = await database;
    await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
    final directory = await getApplicationDocumentsDirectory();
    final source = File(p.join(directory.path, 'dueproof.db'));
    final backup = File(
      p.join(
        directory.path,
        'dueproof_backup_${DateTime.now().millisecondsSinceEpoch}.db',
      ),
    );
    return source.copy(backup.path);
  }

  Future<int> activeDueCount() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) AS count FROM dues WHERE status = 'DUE'",
    );
    return (result.first['count'] as int?) ?? 0;
  }
}
