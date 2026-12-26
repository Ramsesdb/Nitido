import 'package:nitido/core/models/auto_import/raw_capture_event.dart';

/// Something that delivers movements of the banks.
abstract class CaptureSource {
  /// Receives each movement. It returns whether it is safe in the database (or
  /// there was nothing to save), so it does not have to be delivered again.
  Future<bool> Function(RawCaptureEvent event)? onEvent;

  /// Called when it has delivered everything that there was. `isAllDone` is false
  /// if something has to be delivered again later.
  Future<void> Function(bool isAllDone)? onIdle;

  /// Starts to deliver movements. It can be called again while it is running.
  Future<void> start();

  Future<void> stop();
}
