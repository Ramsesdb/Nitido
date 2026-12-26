import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nitido/core/services/auto_import/capture/device_quirks_service.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';

/// Snapshot of every permission that the capture pipeline needs.
@immutable
class CapturePermissionsState {
  /// NotificationListenerService binding — the core permission.
  final bool notificationListener;

  /// POST_NOTIFICATIONS runtime permission (Android 13+).
  final bool postNotifications;

  /// OEM-specific autostart. We cannot programmatically verify this on
  /// MIUI, so we rely on a "I did it" flag persisted in SharedPreferences.
  /// `null` on OEMs where autostart is not a concern.
  final bool? autostartUserConfirmed;

  /// Extra OEM battery tweaks (e.g. MIUI Security → Battery → Unrestricted).
  /// Same caveat: user-confirmed flag.
  final bool? oemBatteryUserConfirmed;

  /// Detected OEM — dictates which extra steps are shown to the user.
  final OemQuirk quirk;

  /// Whether the OS-level "Allow restricted settings" AppOps gate is open.
  /// On API 31+ sideloaded installs, Android grays out the notification
  /// listener toggle until the user explicitly allows restricted settings
  /// from the App Info kebab menu. `true` means the gate is open (or N/A:
  /// non-Android, pre-API-31, or detection failed — fail-open).
  final bool restrictedSettingsAllowed;

  const CapturePermissionsState({
    required this.notificationListener,
    required this.postNotifications,
    required this.autostartUserConfirmed,
    required this.oemBatteryUserConfirmed,
    required this.quirk,
    this.restrictedSettingsAllowed = true,
  });

  factory CapturePermissionsState.initial() => const CapturePermissionsState(
    notificationListener: false,
    postNotifications: false,
    autostartUserConfirmed: null,
    oemBatteryUserConfirmed: null,
    quirk: OemQuirk.none,
    restrictedSettingsAllowed: true,
  );

  /// Without the access to the notifications nothing is captured. The other one
  /// is only to tell the user about it.
  bool get allCriticalGranted => notificationListener && postNotifications;

  /// Whether every OEM-specific step the user confirmed manually is done.
  bool get allQuirksConfirmed {
    final a = autostartUserConfirmed;
    final b = oemBatteryUserConfirmed;
    return (a == null || a == true) && (b == null || b == true);
  }

  CapturePermissionsState copyWith({
    bool? notificationListener,
    bool? postNotifications,
    bool? autostartUserConfirmed,
    bool? oemBatteryUserConfirmed,
    OemQuirk? quirk,
    bool? restrictedSettingsAllowed,
  }) {
    return CapturePermissionsState(
      notificationListener: notificationListener ?? this.notificationListener,
      postNotifications: postNotifications ?? this.postNotifications,
      autostartUserConfirmed:
          autostartUserConfirmed ?? this.autostartUserConfirmed,
      oemBatteryUserConfirmed:
          oemBatteryUserConfirmed ?? this.oemBatteryUserConfirmed,
      quirk: quirk ?? this.quirk,
      restrictedSettingsAllowed:
          restrictedSettingsAllowed ?? this.restrictedSettingsAllowed,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CapturePermissionsState &&
        other.notificationListener == notificationListener &&
        other.postNotifications == postNotifications &&
        other.autostartUserConfirmed == autostartUserConfirmed &&
        other.oemBatteryUserConfirmed == oemBatteryUserConfirmed &&
        other.quirk == quirk &&
        other.restrictedSettingsAllowed == restrictedSettingsAllowed;
  }

  @override
  int get hashCode => Object.hash(
    notificationListener,
    postNotifications,
    autostartUserConfirmed,
    oemBatteryUserConfirmed,
    quirk,
    restrictedSettingsAllowed,
  );
}

/// Singleton that evaluates every permission the capture pipeline depends on
/// and exposes it as a reactive [ValueNotifier] so UI can show the same
/// everywhere.
class PermissionCoordinator {
  static final PermissionCoordinator instance = PermissionCoordinator._();

  PermissionCoordinator._();

  static const String _prefsAutostartConfirmed =
      'capture_perms_autostart_confirmed';
  static const String _prefsOemBatteryConfirmed =
      'capture_perms_oem_battery_confirmed';

  final ValueNotifier<CapturePermissionsState> _stateNotifier =
      ValueNotifier<CapturePermissionsState>(CapturePermissionsState.initial());

  ValueListenable<CapturePermissionsState> get stateNotifier => _stateNotifier;
  CapturePermissionsState get state => _stateNotifier.value;

  bool _checking = false;

  /// Re-evaluate every permission and push the new snapshot to listeners.
  Future<CapturePermissionsState> check() async {
    if (_checking) return _stateNotifier.value;
    _checking = true;
    try {
      if (!NativeCapture.isSupported) {
        // iOS / desktop: most of this doesn't apply. Report as "granted"
        // so the capture pipeline isn't artificially flagged red.
        final safe = const CapturePermissionsState(
          notificationListener: true,
          postNotifications: true,
          autostartUserConfirmed: null,
          oemBatteryUserConfirmed: null,
          quirk: OemQuirk.none,
        );
        _setState(safe);
        return safe;
      }

      final prefs = await SharedPreferences.getInstance();
      final quirk = await DeviceQuirksService.instance.detect();

      final notifListener = await _safe(
        () async => (await NativeCapture.instance.status()).isGranted,
        fallback: false,
      );
      final postNotif = await _safe(
        () async => (await Permission.notification.status).isGranted,
        fallback: false,
      );
      bool? autostart;
      bool? oemBattery;
      final quirkInstructions = DeviceQuirksService.instance.instructionsFor(
        quirk,
      );
      for (final ins in quirkInstructions) {
        if (ins.id == 'miui_autostart' ||
            ins.id == 'huawei_protected' ||
            ins.id == 'oppo_autostart' ||
            ins.id == 'vivo_autostart') {
          autostart = prefs.getBool(_prefsAutostartConfirmed) ?? false;
        }
        if (ins.id == 'miui_battery_app' || ins.id == 'samsung_unrestricted') {
          oemBattery = prefs.getBool(_prefsOemBatteryConfirmed) ?? false;
        }
      }

      final snapshot = CapturePermissionsState(
        notificationListener: notifListener,
        postNotifications: postNotif,
        autostartUserConfirmed: autostart,
        oemBatteryUserConfirmed: oemBattery,
        quirk: quirk,
      );
      _setState(snapshot);
      return snapshot;
    } finally {
      _checking = false;
    }
  }

  /// Alias of [check] — used by UI callers that want a more explicit name
  /// (e.g. "pull-to-refresh" or `AppLifecycleState.resumed`).
  Future<CapturePermissionsState> refresh() => check();

  /// Persist the user's "I already enabled autostart" self-report.
  Future<void> setAutostartConfirmed(bool confirmed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsAutostartConfirmed, confirmed);
    } catch (e) {
      debugPrint('PermissionCoordinator: setAutostartConfirmed error: $e');
    }
    await check();
  }

  /// Persist the user's "I already enabled the OEM battery option" self-report.
  Future<void> setOemBatteryConfirmed(bool confirmed) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsOemBatteryConfirmed, confirmed);
    } catch (e) {
      debugPrint('PermissionCoordinator: setOemBatteryConfirmed error: $e');
    }
    await check();
  }

  /// Opens the system screen of the access to notifications. The answer of the
  /// user is known when the app comes back: `AutoImportController` looks at it.
  ///
  /// Returns false if the screen could not be opened.
  Future<bool> requestNotificationListener() async {
    try {
      await DeviceQuirksService.instance.openNotificationListenerSettings();
      return true;
    } catch (e) {
      debugPrint(
        'PermissionCoordinator: requestNotificationListener error: $e',
      );
      return false;
    }
  }

  /// Request POST_NOTIFICATIONS runtime permission (Android 13+).
  Future<bool> requestPostNotifications() async {
    if (!NativeCapture.isSupported) return true;
    try {
      final status = await Permission.notification.request();
      await check();
      return status.isGranted;
    } catch (e) {
      debugPrint('PermissionCoordinator: requestPostNotifications error: $e');
      return false;
    }
  }

  void _setState(CapturePermissionsState next) {
    if (_stateNotifier.value == next) return;
    _stateNotifier.value = next;
  }

  static Future<T> _safe<T>(
    Future<T> Function() op, {
    required T fallback,
  }) async {
    try {
      return await op();
    } catch (e) {
      debugPrint('PermissionCoordinator: safe() caught $e');
      return fallback;
    }
  }
}
