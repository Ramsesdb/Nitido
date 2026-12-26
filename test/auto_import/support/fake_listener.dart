import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/auto_import/capture/native_capture.dart';

import 'pipeline.dart';

/// The side of Android of [NativeCapture]: the queue, the permission and what
/// it is allowed to read.
class FakeListener {
  /// Has to be called inside a test or a setUp.
  FakeListener() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(NativeCapture.channel, _handle);
    addTearDown(
      () => messenger.setMockMethodCallHandler(NativeCapture.channel, null),
    );
  }

  bool isGranted = true;
  bool isConnected = true;
  int reconnections = 0;

  Set<String> packages = {};
  Set<String> smsSenders = {};

  final queue = <Map<String, Object?>>[];
  int _lastId = 0;

  void add(
    String content, {
    String title = 'BDV',
    String sender = bdvPackage,
    bool isSms = false,
    Duration age = Duration.zero,
    Duration? failedAgo,
  }) {
    final now = DateTime.now();
    final time = now.subtract(age).millisecondsSinceEpoch;
    queue.add({
      'id': ++_lastId,
      'sender': sender,
      'isSms': isSms,
      'key': 'key$_lastId',
      'title': title,
      'content': content,
      'postTime': time,
      'failedAt': failedAgo == null
          ? null
          : now.subtract(failedAgo).millisecondsSinceEpoch,
    });
  }

  /// Android tells the app that there is something new.
  Future<void> notifyApp() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .handlePlatformMessage(
        NativeCapture.channel.name,
        NativeCapture.channel.codec.encodeMethodCall(
          const MethodCall('onChanged'),
        ),
        (_) {},
      );

  Future<Object?> _handle(MethodCall call) async {
    final args = call.arguments as Map<Object?, Object?>?;
    switch (call.method) {
      case 'configure':
        packages = (args!['packages'] as List).cast<String>().toSet();
        smsSenders = (args['smsSenders'] as List).cast<String>().toSet();
        if (packages.isEmpty && smsSenders.isEmpty) queue.clear();
      case 'pending':
        return [...queue];
      case 'acknowledge':
        queue.removeWhere((e) => (args!['ids'] as List).contains(e['id']));
      case 'failed':
        for (final event in queue) {
          if ((args!['ids'] as List).contains(event['id'])) {
            event['failedAt'] ??= DateTime.now().millisecondsSinceEpoch;
          }
        }
      case 'status':
        return {
          'isGranted': isGranted,
          'isConnected': isConnected,
          'lastEventAt': queue.isEmpty ? null : queue.last['postTime'],
        };
      case 'reconnect':
        reconnections++;
    }
    return null;
  }
}
