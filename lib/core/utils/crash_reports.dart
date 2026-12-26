import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether error reports are sent to Google (Firebase Crashlytics). The choice
/// is kept out of the database because it is read before opening it.
class CrashReports {
  static const _key = 'sendCrashReports';

  static bool _isEnabled = true;
  static bool get isEnabled => _isEnabled;

  /// Call it once Firebase is initialized.
  static Future<void> load() async {
    final choice = (await SharedPreferences.getInstance()).getBool(_key);

    // Deleting the data of the app removes the choice, but not what Crashlytics
    // keeps of it (which is always off in debug)
    _isEnabled =
        choice ??
        (kDebugMode ||
            FirebaseCrashlytics.instance.isCrashlyticsCollectionEnabled);

    await _apply();
  }

  static Future<void> setEnabled(bool value) async {
    _isEnabled = value;
    await (await SharedPreferences.getInstance()).setBool(_key, value);
    await _apply();
  }

  static Future<void> _apply() async {
    if (Firebase.apps.isEmpty) return;
    final crashlytics = FirebaseCrashlytics.instance;

    // Debug builds never send, to avoid noise
    await crashlytics.setCrashlyticsCollectionEnabled(
      _isEnabled && !kDebugMode,
    );
    // Nor is what was kept to send later
    if (!_isEnabled) await crashlytics.deleteUnsentReports();
  }
}
