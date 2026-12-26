import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';

/// Turns on the Hidden Mode, and leaves it locked. While it is off, `lock()`
/// does nothing.
Future<void> enableHiddenMode() {
  FlutterSecureStorage.setMockInitialValues({});
  return HiddenModeService.instance.setPin('123456');
}

/// The visible accounts are listened during the whole life of the app. Starts
/// it outside of the fake clock and of the interceptors of a test, or the next
/// ones would never get the events.
void listenVisibleAccounts() =>
    HiddenModeService.instance.visibleAccountIdsStream.listen((_) {});
