import 'package:flutter/foundation.dart';

import 'database_service.dart';
import 'supabase_service.dart';

/// Keeps the server access decision cached locally so it also applies offline.
class InstallationSyncService {
  InstallationSyncService._();

  static final ValueNotifier<bool> isBlocked = ValueNotifier<bool>(false);
  static bool _syncInProgress = false;

  static void useCachedStatus(Map<String, dynamic>? installation) {
    isBlocked.value = installation?['status'] == 'blocked';
  }

  static Future<void> sync() async {
    if (_syncInProgress || !SupabaseService.isConfigured) return;
    _syncInProgress = true;
    try {
      final database = DatabaseService();
      final installation = await database.getAppInstallation();
      if (installation == null) return;

      final installId = installation['install_id'] as String?;
      if (installId == null || installId.isEmpty) return;

      final displayName = (installation['display_name'] ?? '')
          .toString()
          .trim();
      // Do not create a blank server row before the required name is entered.
      if (displayName.isEmpty) return;

      if (installation['sent_to_server'] != 1) {
        final sent = await SupabaseService.sendInstallationDataSafe({
          'install_id': installId,
          'display_name': displayName,
          'platform': installation['platform'] ?? 'Other',
          'manufacturer': installation['manufacturer'],
          'model': installation['model'],
          'os_version': installation['os_version'],
          'app_version': installation['app_version'],
        });
        if (sent) await database.markInstallationSent();
      }

      if (!await database.isInstallationNameSynced()) {
        final nameSynced = await SupabaseService.updateInstallationDisplayName(
          installId,
          displayName,
        );
        if (nameSynced) await database.markInstallationNameSynced();
      }

      final blocked = await SupabaseService.fetchInstallationBlocked(installId);
      if (blocked == null) return;

      final status = blocked ? 'blocked' : 'allowed';
      await database.updateInstallationStatus(status);
      isBlocked.value = blocked;
    } catch (error) {
      // Keep the last known local status if offline or if the server is down.
      debugPrint('Installation sync failed: $error');
    } finally {
      _syncInProgress = false;
    }
  }
}
