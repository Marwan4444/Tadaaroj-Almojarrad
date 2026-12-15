import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/employee.dart';
import '../models/progression_history_item.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    // ملاحظة: sqfliteFfiInit() و databaseFactory تُهيَّآن مرة واحدة فقط في main.dart

    final docsDir = await getApplicationDocumentsDirectory();
    // مجلد مستقل تماماً عن تطبيق "تدرج المرتب" حتى لا يتشارك سجل التدرجات
    final dbDir = Directory(join(docsDir.path, 'TadaarojAlmojarrad'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    final dbPath = join(dbDir.path, 'salary_system.db');
    final dbFile = File(dbPath);

    // If DB does not exist or is smaller than 1MB (corrupt/empty), copy from asset
    bool shouldCopy = true;
    if (await dbFile.exists()) {
      final fileLength = await dbFile.length();
      if (fileLength > 1000000) {
        shouldCopy = false;
      }
    }

    if (shouldCopy) {
      try {
        final byteData = await rootBundle.load(
          'assets/database/salary_system.db',
        );
        final buffer = byteData.buffer;
        await dbFile.writeAsBytes(
          buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
          flush: true,
        );
      } catch (e) {
        // If asset copy fails, create empty DB with tables
        final db = await openDatabase(dbPath, version: 1);
        await _createTables(db);
        return db;
      }
    }

    final db = await openDatabase(dbPath, version: 1);
    await _createTables(db);
    return db;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS employees (
        sap_id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        hire_date TEXT,
        birth_date TEXT,
        region TEXT,
        sector TEXT,
        job_title TEXT
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_emp_name ON employees(name);',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS progression_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sap_id INTEGER NOT NULL UNIQUE,
        employee_name TEXT NOT NULL,
        job_title TEXT,
        initial_basic REAL NOT NULL DEFAULT 40.0,
        special_events_json TEXT,
        timestamp TEXT NOT NULL
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_history_timestamp ON progression_history(timestamp DESC);',
    );

    // Safe migrations if table already existed
    try {
      await db.execute(
        'ALTER TABLE progression_history ADD COLUMN initial_basic REAL NOT NULL DEFAULT 40.0;',
      );
    } catch (_) {}
    try {
      await db.execute(
        'ALTER TABLE progression_history ADD COLUMN special_events_json TEXT;',
      );
    } catch (_) {}

    // --- App Installation Table (for Supabase device management) ---
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_installation (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        install_id TEXT NOT NULL UNIQUE,
        display_name TEXT,
        platform TEXT,
        manufacturer TEXT,
        model TEXT,
        os_version TEXT,
        app_version TEXT,
        status TEXT DEFAULT 'allowed',
        sent_to_server INTEGER DEFAULT 0,
        display_name_synced INTEGER NOT NULL DEFAULT 0,
        sync_state_version INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
      );
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_app_installation_install_id ON app_installation(install_id);',
    );
    try {
      await db.execute(
        'ALTER TABLE app_installation ADD COLUMN sync_state_version INTEGER NOT NULL DEFAULT 0;',
      );
    } catch (_) {}
    try {
      await db.execute(
        'ALTER TABLE app_installation ADD COLUMN display_name_synced INTEGER NOT NULL DEFAULT 0;',
      );
    } catch (_) {}
  }

  // --- Employee Queries ---

  Future<Employee?> getEmployeeBySap(int sapId) async {
    final db = await database;
    final res = await db.query(
      'employees',
      where: 'sap_id = ?',
      whereArgs: [sapId],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return Employee.fromMap(res.first);
    }
    return null;
  }

  Future<List<Employee>> searchEmployeesByName(
    String query, {
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return [];
    final db = await database;
    final res = await db.query(
      'employees',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      limit: limit,
    );
    return res.map((m) => Employee.fromMap(m)).toList();
  }

  Future<int> getEmployeeCount() async {
    final db = await database;
    final res = await db.rawQuery('SELECT count(*) as count FROM employees');
    return (res.first['count'] as num?)?.toInt() ?? 0;
  }

  Future<void> updateEmployeeHireDate(int sapId, String newHireDate) async {
    final db = await database;
    await db.update(
      'employees',
      {'hire_date': newHireDate},
      where: 'sap_id = ?',
      whereArgs: [sapId],
    );
  }

  // --- Progression History Queries ---

  Future<void> insertOrUpdateHistory(ProgressionHistoryItem item) async {
    final db = await database;
    await _createTables(db);

    // Upsert (insert or update on duplicate sap_id)
    await db.insert(
      'progression_history',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Auto-trim: maintain maximum 50 records by deleting older ones
    await db.rawDelete('''
      DELETE FROM progression_history
      WHERE id NOT IN (
        SELECT id FROM progression_history
        ORDER BY timestamp DESC
        LIMIT 50
      )
    ''');
  }

  Future<List<ProgressionHistoryItem>> getHistory({int limit = 50}) async {
    final db = await database;
    await _createTables(db);
    final res = await db.query(
      'progression_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return res.map((m) => ProgressionHistoryItem.fromMap(m)).toList();
  }

  Future<void> deleteHistoryItem(int sapId) async {
    final db = await database;
    await db.delete(
      'progression_history',
      where: 'sap_id = ?',
      whereArgs: [sapId],
    );
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('progression_history');
  }

  // --- App Installation Queries ---

  Future<Map<String, dynamic>?> getAppInstallation() async {
    final db = await database;
    final res = await db.query('app_installation', limit: 1);
    if (res.isNotEmpty) return res.first;
    return null;
  }

  Future<void> saveAppInstallation({
    required String installId,
    required String displayName,
    required String platform,
    String? manufacturer,
    String? model,
    String? osVersion,
    String? appVersion,
    String status = 'allowed',
  }) async {
    final db = await database;
    final existing = await getAppInstallation();

    final data = <String, dynamic>{
      'install_id': installId,
      'display_name': displayName.trim(),
      'platform': platform,
      'manufacturer': manufacturer,
      'model': model,
      'os_version': osVersion,
      'app_version': appVersion,
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (existing != null) {
      final existingName = (existing['display_name'] ?? '').toString().trim();
      if (existingName != displayName.trim()) {
        data['display_name_synced'] = 0;
      }
      await db.update(
        'app_installation',
        data,
        where: 'id = ?',
        whereArgs: [existing['id']],
      );
    } else {
      data['created_at'] = DateTime.now().toIso8601String();
      data['sent_to_server'] = 0;
      data['display_name_synced'] = 0;
      data['sync_state_version'] = 1;
      await db.insert('app_installation', data);
    }
  }

  Future<void> updateInstallationStatus(String status) async {
    final db = await database;
    await db.update('app_installation', {
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> markInstallationSent() async {
    final db = await database;
    await db.update('app_installation', {
      'sent_to_server': 1,
      'sync_state_version': 1,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> markInstallationNameSynced() async {
    final db = await database;
    await db.update('app_installation', {
      'display_name_synced': 1,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> isInstallationNameSynced() async {
    final installation = await getAppInstallation();
    return installation?['display_name_synced'] == 1;
  }

  /// Resets old markers once because earlier code marked failed HTTP requests
  /// as sent. Successful rows are safely re-submitted with ignore-duplicates.
  Future<void> resetStaleInstallationSendMarkers() async {
    final db = await database;
    await db.update('app_installation', {
      'sent_to_server': 0,
      'sync_state_version': 1,
    }, where: 'sync_state_version = 0');
  }

  Future<bool> isInstallationSentToServer() async {
    final installation = await getAppInstallation();
    if (installation == null) return false;
    return installation['sent_to_server'] == 1;
  }
}
