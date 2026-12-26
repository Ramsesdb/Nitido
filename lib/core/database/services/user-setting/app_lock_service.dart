import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/utils/logger.dart';

enum DeviceAuthResult {
  success,

  /// The user cancelled it, or something went wrong
  failed,

  /// The device has neither a screen lock nor biometrics, so there is no way to
  /// authenticate the user
  noCredentials,
}

/// Locks the app behind the credentials of the device (fingerprint, face, PIN,
/// pattern...). See [SettingKey.biometricEnabled].
class AppLockService {
  AppLockService._();
  static final AppLockService instance = AppLockService._();

  /// How long the app can be in the background without having to authenticate
  static const relockAfter = Duration(seconds: 30);

  static const _channel = MethodChannel('com.nitido.app/app_lock');

  final _auth = LocalAuthentication();

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  final ValueNotifier<bool> isLocked = ValueNotifier(false);

  /// When the user left the app, if it has not been authenticated since then
  DateTime? _awaySince;
  bool _isAuthenticating = false;

  /// There is nothing to protect until the user has a session.
  bool get isEnabled =>
      appStateSettings[SettingKey.biometricEnabled] == '1' &&
      appStateData[AppDataKey.onboarded] == '1';

  /// To call when the app starts.
  void lockIfEnabled() {
    isLocked.value = isEnabled;
    updateRecentsProtection();
  }

  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _awaySince ??= now();
      case AppLifecycleState.resumed:
        _relockIfNeeded();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  void _relockIfNeeded() {
    // The prompt of the system can send the app to the background. It is checked
    // when it ends.
    if (_isAuthenticating) return;

    final since = _awaySince;
    _awaySince = null;
    if (since == null || !isEnabled) return;

    final elapsed = now().difference(since);
    if (elapsed.isNegative || elapsed >= relockAfter) isLocked.value = true;
  }

  /// Whether the user can authenticate at all. Do not use `canCheckBiometrics`
  /// for this: it is only about the hardware, and it is true in a phone with a
  /// fingerprint reader but without a screen lock.
  Future<bool> canAuthenticate() async {
    try {
      return await _auth.isDeviceSupported();
    } on MissingPluginException {
      // A platform without this feature
      return false;
    }
  }

  Future<bool> hasBiometricReader() async {
    try {
      return await _auth.canCheckBiometrics;
    } on Exception {
      return false;
    }
  }

  /// Asks for the credentials of the device.
  Future<DeviceAuthResult> authenticate(String reason) async {
    _isAuthenticating = true;

    try {
      if (!await canAuthenticate()) return DeviceAuthResult.noCredentials;

      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
      if (!ok) return DeviceAuthResult.failed;

      _awaySince = null;
      return DeviceAuthResult.success;
    } on PlatformException catch (e) {
      Logger.printDebug('AppLockService: ${e.code}');

      // Any other error can be temporary, so it does not open the app
      return e.code == auth_error.passcodeNotSet
          ? DeviceAuthResult.noCredentials
          : DeviceAuthResult.failed;
    } finally {
      _isAuthenticating = false;
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _relockIfNeeded();
      }
    }
  }

  Future<void> setEnabled(bool value) async {
    await UserSettingService.instance.setItem(
      SettingKey.biometricEnabled,
      value ? '1' : '0',
    );
    await updateRecentsProtection();
  }

  /// Hides the content of the app in the list of recent apps of Android, only
  /// while the lock is enabled.
  Future<void> updateRecentsProtection() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await _channel.invokeMethod<void>('hideInRecents', isEnabled);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Recents not protected');
    }
  }
}
