import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';

/// What the listener of notifications is really doing.
enum ListenerState {
  /// The user has not turned on anything that needs it.
  off,

  /// Android does not let the app read the notifications. It also happens after
  /// updating from a version with another listener.
  noPermission,

  /// Android has the permission, but it is not running the listener.
  disconnected,

  connected,
}

typedef AutoImportState = ({ListenerState listener, DateTime? lastEventAt});

/// The only one that turns the auto-import on and off.
///
/// The screens save the settings with [setSetting], or call [refresh] if they
/// have changed something else. It also follows the app: when it comes back, it
/// reads what has arrived.
class AutoImportController with WidgetsBindingObserver {
  AutoImportController._();

  static final instance = AutoImportController._();

  final _state = ValueNotifier<AutoImportState>((
    listener: ListenerState.off,
    lastEventAt: null,
  ));

  ValueListenable<AutoImportState> get state => _state;

  bool get isEnabled => appStateSettings[SettingKey.autoImportEnabled] == '1';

  /// One change at a time.
  Future<void> _last = Future.value();

  /// Called once, when the app has painted its first screen.
  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    CaptureOrchestrator.instance.onNewPendingImport =
        LocalNotificationService.instance.showNewPendingNotification;
    NativeCapture.instance.onChanged = _onListenerChanged;

    // Before adding new events to it
    await CaptureEventLog.instance.hydrate();
    // Before the user can write something by hand in the Binance account
    try {
      await BinanceBalance(AppDB.instance).adoptOldBalance();
    } catch (e) {
      debugPrint('AutoImportController: error reading the old balance: $e');
    }
    await refresh();
    await _forgetOldThings();
  }

  @visibleForTesting
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    NativeCapture.instance.onChanged = null;
    _last = Future.value();
  }

  Future<void> setEnabled(bool isEnabled) =>
      setSetting(SettingKey.autoImportEnabled, isEnabled);

  /// Saves a setting of the auto-import and applies it now.
  Future<void> setSetting(SettingKey key, bool value) async {
    await UserSettingService.instance.setItem(
      key,
      value ? '1' : '0',
      updateGlobalState: true,
    );
    await refresh();
  }

  /// The user has given the access to read the notifications of the banks. Their
  /// SMS come from there too, unless the user had turned them off.
  Future<void> enableNotifications() async {
    final settings = UserSettingService.instance;
    await settings.setItem(SettingKey.notifListenerEnabled, '1');
    if (appStateSettings[SettingKey.smsImportEnabled] == null) {
      await settings.setItem(SettingKey.smsImportEnabled, '1');
    }
    await setEnabled(true);
  }

  /// Applies the current settings and permissions, and starts to read what is
  /// new. [isNewBinanceKey] when the user has changed the one that was used.
  Future<void> refresh({bool isNewBinanceKey = false}) =>
      _last = _last.then((_) async {
        try {
          await CaptureOrchestrator.instance.applySettings(
            isNewBinanceKey: isNewBinanceKey,
          );
        } catch (e) {
          debugPrint('AutoImportController: error applying the settings: $e');
        }
        await _updateState();
      });

  Future<void> _updateState() async {
    try {
      final status = await NativeCapture.instance.status();
      final isNeeded =
          NativeCapture.isSupported &&
          (allowedNotificationPackages().isNotEmpty ||
              allowedSmsSenders().isNotEmpty);

      final listener = switch (status) {
        _ when !isNeeded => ListenerState.off,
        (isGranted: false, isConnected: _, lastEventAt: _) =>
          ListenerState.noPermission,
        (isGranted: _, isConnected: false, lastEventAt: _) =>
          ListenerState.disconnected,
        _ => ListenerState.connected,
      };
      _state.value = (listener: listener, lastEventAt: status.lastEventAt);

      if (listener == ListenerState.disconnected) {
        await NativeCapture.instance.reconnect();
      }
    } catch (e) {
      debugPrint('AutoImportController: error reading the state: $e');
    }
  }

  Future<void> _onListenerChanged() async {
    try {
      await CaptureOrchestrator.instance.readNotifications();
    } catch (e) {
      debugPrint('AutoImportController: error reading the queue: $e');
    }
    await _updateState();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) await refresh();

    if (state == AppLifecycleState.paused) {
      // Whatever changed in other screens, such as the AI, is applied before
      // the app closes
      await refresh();
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        CaptureOrchestrator.instance.pause();
      }
    }
  }

  Future<void> _forgetOldThings() async {
    try {
      await FingerprintRegistry.instance.pruneOlderThan(
        const Duration(days: 30),
      );
      await PendingImportService.instance.forgetOldTexts();
    } catch (e) {
      debugPrint('AutoImportController: error in the housekeeping: $e');
    }
  }
}
