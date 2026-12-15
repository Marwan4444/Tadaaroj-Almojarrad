import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import 'app.dart';
import 'services/database_service.dart';
import 'services/installation_sync_service.dart';

var uuid = const Uuid();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Date formatting for Arabic locale
  await initializeDateFormatting('ar', null);

  // Initialize SQLite FFI for both Mobile & Desktop via sqlite3_flutter_libs
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // Initialize local database
  await DatabaseService().database;
  await DatabaseService().resetStaleInstallationSendMarkers();

  // --- Installation setup (local, no Supabase Auth) ---
  final installation = await DatabaseService().getAppInstallation();

  String? existingInstallId = installation?['install_id'] as String?;
  String installId = (existingInstallId != null && existingInstallId.isNotEmpty)
      ? existingInstallId
      : uuid.v4();

  // Collect device info
  String platform = Platform.isAndroid
      ? 'Android'
      : (Platform.isWindows ? 'Windows' : 'Other');
  String? manufacturer;
  String? model;
  String? osVersion;

  try {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      manufacturer = androidInfo.manufacturer;
      model = androidInfo.model;
      osVersion = androidInfo.version.release;
    } else if (Platform.isWindows) {
      // معلومات Windows يمكن إضافتها لاحقاً عند الحاجة؛ يُترك فارغاً للمرحلة الحالية
      manufacturer = null;
      model = null;
      osVersion = null;
    }
  } catch (e) {
    debugPrint('Device info collection failed: $e');
  }

  // App version
  String appVersion = '1.1.0';
  try {
    final packageInfo = await PackageInfo.fromPlatform();
    appVersion = packageInfo.version;
  } catch (e) {
    debugPrint('Package info collection failed: $e');
  }

  // Save installation locally
  await DatabaseService().saveAppInstallation(
    installId: installId,
    displayName: installation?['display_name'] ?? '',
    platform: platform,
    manufacturer: manufacturer,
    model: model,
    osVersion: osVersion,
    appVersion: appVersion,
    status: (installation?['status'] as String?) ?? 'allowed',
  );

  // Apply the last known server decision before rendering any app screen.
  InstallationSyncService.useCachedStatus(installation);

  runApp(const SalaryApp());
  // Upload pending registration and refresh the access decision in background.
  InstallationSyncService.sync();
}
