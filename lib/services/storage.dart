import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';

import '../models/notification_rule.dart';
import '../models/weather.dart';
import '../data/locations.dart';

class Storage {
  final Database db;
  Storage(this.db);

  static Future<Storage> open({DatabaseFactory? factory, String? path}) async {
    final engine = factory ?? databaseFactory;
    final file =
        path ??
        (kIsWeb
            ? 'bandung_weather.db'
            : '${await engine.getDatabasesPath()}/bandung_weather.db');
    return Storage(
      await engine.openDatabase(
        file,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''CREATE TABLE rules(
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, location TEXT NOT NULL,
          conditions TEXT NOT NULL, start TEXT NOT NULL, duration TEXT NOT NULL,
          lastAlert INTEGER, revision INTEGER NOT NULL DEFAULT 0)''');
            await db.execute('CREATE TABLE watched(location TEXT PRIMARY KEY)');
            await db.execute(
              'CREATE TABLE preferences(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
            );
            await db.execute('''CREATE TABLE readings(
          location TEXT, time TEXT, temp REAL, humidity REAL, wind REAL, rain REAL,
          low REAL, high REAL, code INTEGER, PRIMARY KEY(location,time))''');
            for (final d in allLocations.take(4)) {
              await db.insert('watched', {'location': d.name});
            }
          },
        ),
      ),
    );
  }

  Future<List<NotificationRule>> rules() async => (await db.query(
    'rules',
    orderBy: 'id DESC',
  )).map(NotificationRule.fromRow).toList();

  Future<int> save(NotificationRule rule) async {
    if (rule.id == null) return db.insert('rules', rule.toRow());
    final n = await db.update(
      'rules',
      {
        ...rule.toRow(),
        'lastAlert': null,
        'revision': DateTime.now().microsecondsSinceEpoch,
      },
      where: 'id=?',
      whereArgs: [rule.id],
    );
    if (n != 1) throw StateError('Aturan tidak ditemukan');
    return rule.id!;
  }

  Future<void> remove(int id) async {
    await db.delete('rules', where: 'id=?', whereArgs: [id]);
  }

  Future<List<String>> watched() async => (await db.query(
    'watched',
    orderBy: 'rowid',
  )).map((row) => row['location'] as String).toList();
  Future<void> watch(String name, bool add) async {
    if (add) {
      await db.insert('watched', {
        'location': name,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete('watched', where: 'location=?', whereArgs: [name]);
    }
  }

  Future<String?> read(String key) async {
    final rows = await db.query(
      'preferences',
      where: 'key=?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> write(String key, String value) async {
    await db.insert('preferences', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> record(Iterable<Weather> data) async {
    final batch = db.batch();
    for (final w in data) {
      batch.insert(
        'readings',
        w.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    batch.rawDelete(
      'DELETE FROM readings WHERE rowid NOT IN (SELECT rowid FROM readings ORDER BY time DESC LIMIT 500)',
    );
    await batch.commit(noResult: true);
  }

  Future<List<Weather>> history() async => (await db.query(
    'readings',
    orderBy: 'time DESC,location',
  )).map(Weather.fromRow).toList();
}
