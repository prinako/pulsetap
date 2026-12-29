import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/click_script.dart';

abstract class ScriptStore {
  Future<List<ClickScript>> loadScripts();
  Future<void> saveScript(ClickScript script);
  Future<void> deleteScript(String id);

  Future<List<NotificationRule>> loadNotificationRules();
  Future<void> saveNotificationRule(NotificationRule rule);
  Future<void> deleteNotificationRule(String id);

  Future<List<ScheduledTask>> loadSchedules();
  Future<void> saveSchedule(ScheduledTask schedule);
  Future<void> deleteSchedule(String id);

  Future<List<ExecutionLogEntry>> loadLogs({int limit = 200});
  Future<void> insertLog(ExecutionLogEntry entry);
  Future<void> clearLogs();

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}

class SqliteScriptRepository implements ScriptStore {
  static const int _maxStoredLogs = 500;
  Database? _db;
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'pulsetap.db');
    _db = await openDatabase(
      dbPath,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scripts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            payload TEXT NOT NULL,
            updated_at_ms INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_scripts_updated_at ON scripts(updated_at_ms DESC)',
        );
        await db.execute('''
          CREATE TABLE execution_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp_ms INTEGER NOT NULL,
            level TEXT NOT NULL,
            message TEXT NOT NULL,
            script_id TEXT NOT NULL,
            script_name TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_logs_timestamp ON execution_logs(timestamp_ms DESC)',
        );
        await _createAutomationTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_scripts_updated_at ON scripts(updated_at_ms DESC)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_logs_timestamp ON execution_logs(timestamp_ms DESC)',
          );
        }
        if (oldVersion < 3) {
          await _createAutomationTables(db);
        }
      },
    );
    return _db!;
  }

  Future<void> _createAutomationTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notification_rules (
        id TEXT PRIMARY KEY,
        payload TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS scheduled_tasks (
        id TEXT PRIMARY KEY,
        payload TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<List<ClickScript>> loadScripts() async {
    final db = await _database;
    final rows = await db.query(
      'scripts',
      orderBy: 'updated_at_ms DESC',
    );
    return rows
        .map((r) => ClickScript.fromJsonString(r['payload'] as String))
        .toList();
  }

  @override
  Future<void> saveScript(ClickScript script) async {
    final db = await _database;
    final stamped = script.copyWith(
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await db.insert(
      'scripts',
      {
        'id': stamped.id,
        'name': stamped.name,
        'payload': stamped.toJsonString(),
        'updated_at_ms': stamped.updatedAtMs,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteScript(String id) async {
    final db = await _database;
    await db.delete('scripts', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<NotificationRule>> loadNotificationRules() async {
    final db = await _database;
    final rows = await db.query('notification_rules');
    return rows
        .map(
          (r) => NotificationRule.fromJson(
            jsonDecode(r['payload'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<void> saveNotificationRule(NotificationRule rule) async {
    final db = await _database;
    await db.insert(
      'notification_rules',
      {'id': rule.id, 'payload': jsonEncode(rule.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteNotificationRule(String id) async {
    final db = await _database;
    await db.delete('notification_rules', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<ScheduledTask>> loadSchedules() async {
    final db = await _database;
    final rows = await db.query('scheduled_tasks');
    return rows
        .map(
          (r) => ScheduledTask.fromJson(
            jsonDecode(r['payload'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<void> saveSchedule(ScheduledTask schedule) async {
    final db = await _database;
    await db.insert(
      'scheduled_tasks',
      {'id': schedule.id, 'payload': jsonEncode(schedule.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteSchedule(String id) async {
    final db = await _database;
    await db.delete('scheduled_tasks', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<ExecutionLogEntry>> loadLogs({int limit = 200}) async {
    final db = await _database;
    final rows = await db.query(
      'execution_logs',
      orderBy: 'timestamp_ms DESC',
      limit: limit,
    );
    return rows.map(ExecutionLogEntry.fromDbMap).toList();
  }

  @override
  Future<void> insertLog(ExecutionLogEntry entry) async {
    final db = await _database;
    await db.insert('execution_logs', entry.toDbMap());
    await db.execute('''
      DELETE FROM execution_logs
      WHERE id NOT IN (
        SELECT id FROM execution_logs
        ORDER BY timestamp_ms DESC
        LIMIT $_maxStoredLogs
      )
    ''');
  }

  @override
  Future<void> clearLogs() async {
    final db = await _database;
    await db.delete('execution_logs');
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _preferences;
    return AppSettings(
      defaultDelayMs: prefs.getInt('defaultDelayMs') ?? 300,
      defaultTapDurationMs: prefs.getInt('defaultTapDurationMs') ?? 50,
      defaultSwipeDurationMs: prefs.getInt('defaultSwipeDurationMs') ?? 300,
      defaultRandomRadiusPx: prefs.getDouble('defaultRandomRadiusPx') ?? 0,
      markerSizeDp: prefs.getInt('markerSizeDp') ?? 44,
      markerOpacity: prefs.getDouble('markerOpacity') ?? 0.85,
      localeCode: prefs.getString('localeCode') ?? 'system',
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _preferences;
    await prefs.setInt('defaultDelayMs', settings.defaultDelayMs);
    await prefs.setInt('defaultTapDurationMs', settings.defaultTapDurationMs);
    await prefs.setInt('defaultSwipeDurationMs', settings.defaultSwipeDurationMs);
    await prefs.setDouble('defaultRandomRadiusPx', settings.defaultRandomRadiusPx);
    await prefs.setInt('markerSizeDp', settings.markerSizeDp);
    await prefs.setDouble('markerOpacity', settings.markerOpacity);
    await prefs.setString('localeCode', settings.localeCode);
  }
}

class InMemoryScriptRepository implements ScriptStore {
  final List<ClickScript> _scripts = [];
  final List<NotificationRule> _rules = [];
  final List<ScheduledTask> _schedules = [];
  final List<ExecutionLogEntry> _logs = [];
  AppSettings _settings = const AppSettings();

  @override
  Future<List<ClickScript>> loadScripts() async => List.unmodifiable(_scripts);

  @override
  Future<void> saveScript(ClickScript script) async {
    _scripts.removeWhere((s) => s.id == script.id);
    _scripts.insert(0, script);
  }

  @override
  Future<void> deleteScript(String id) async {
    _scripts.removeWhere((s) => s.id == id);
  }

  @override
  Future<List<NotificationRule>> loadNotificationRules() async =>
      List.unmodifiable(_rules);

  @override
  Future<void> saveNotificationRule(NotificationRule rule) async {
    _rules.removeWhere((r) => r.id == rule.id);
    _rules.insert(0, rule);
  }

  @override
  Future<void> deleteNotificationRule(String id) async {
    _rules.removeWhere((r) => r.id == id);
  }

  @override
  Future<List<ScheduledTask>> loadSchedules() async =>
      List.unmodifiable(_schedules);

  @override
  Future<void> saveSchedule(ScheduledTask schedule) async {
    _schedules.removeWhere((s) => s.id == schedule.id);
    _schedules.insert(0, schedule);
  }

  @override
  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
  }

  @override
  Future<List<ExecutionLogEntry>> loadLogs({int limit = 200}) async =>
      _logs.take(limit).toList();

  @override
  Future<void> insertLog(ExecutionLogEntry entry) async {
    _logs.insert(0, entry);
  }

  @override
  Future<void> clearLogs() async {
    _logs.clear();
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
}
