import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Updates are delivered exclusively through Google Play (Play policy forbids
/// apps from downloading/installing their own updates). This service only
/// detects that the app was updated so local caches can be soft-reset.
class AppUpdateService {
  static const String _prefVersionKey = 'last_run_version_code';

  /// Returns true if the version code changed since the last run.
  Future<bool> checkIfAppRecentlyUpdated() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersionCode = int.parse(packageInfo.buildNumber);

      final prefs = await SharedPreferences.getInstance();
      final lastRunVersion = prefs.getInt(_prefVersionKey) ?? 0;

      if (currentVersionCode > lastRunVersion) {
        await prefs.setInt(_prefVersionKey, currentVersionCode);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error checking app version change: $e');
      return false;
    }
  }
}
