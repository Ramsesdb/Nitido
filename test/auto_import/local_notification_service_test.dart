import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalNotificationService', () {
    test('instance is a singleton', () {
      final a = LocalNotificationService.instance;
      final b = LocalNotificationService.instance;
      expect(identical(a, b), isTrue);
    });

    test('forTesting constructor does not throw', () {
      final service = LocalNotificationService.forTesting();
      expect(service, isNotNull);
    });

    test('formatPendingMessage for count=1 uses singular', () {
      final message = LocalNotificationService.formatPendingMessage(1);
      expect(message, equals('1 movimiento por revisar'));
    });

    test('formatPendingMessage for count=5 uses plural', () {
      final message = LocalNotificationService.formatPendingMessage(5);
      expect(message, equals('5 movimientos por revisar'));
    });

    test('formatPendingMessage for count=0 uses plural', () {
      final message = LocalNotificationService.formatPendingMessage(0);
      expect(message, equals('0 movimientos por revisar'));
    });

    test('formatPendingMessage for count=100 uses plural', () {
      final message = LocalNotificationService.formatPendingMessage(100);
      expect(message, equals('100 movimientos por revisar'));
    });

    test('the notice of the native code is the same one', () {
      final notice = File(
        'android/app/src/main/kotlin/com/nitido/app/PendingNotice.kt',
      ).readAsStringSync();
      final app = File(
        'android/app/src/main/kotlin/com/nitido/app/NitidoApplication.kt',
      ).readAsStringSync();

      expect(
        notice,
        contains(
          'NOTIFICATION_ID = ${LocalNotificationService.pendingNotificationId}',
        ),
      );
      expect(notice, contains('"SELECT_NOTIFICATION"'));
      expect(notice, contains('"pending_imports"'));
      expect(
        app,
        contains(
          'PENDING_CHANNEL_ID = "${LocalNotificationService.pendingChannelId}"',
        ),
      );
    });
  });

  group('opening the app from the notification', () {
    Future<bool> launchWith(Map<String, Object?> details) async {
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => switch (call.method) {
          'initialize' => true,
          'getNotificationAppLaunchDetails' => details,
          _ => null,
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      AndroidFlutterLocalNotificationsPlugin.registerWith();

      final service = LocalNotificationService.forTesting(
        plugin: FlutterLocalNotificationsPlugin(),
      );
      await service.initialize();
      return service.isPendingTapped.value;
    }

    test('it is remembered until the app can show it', () async {
      expect(
        await launchWith({
          'notificationLaunchedApp': true,
          'notificationResponse': {
            'notificationId': LocalNotificationService.pendingNotificationId,
            'notificationResponseType': 0,
            'payload': 'pending_imports',
          },
        }),
        isTrue,
      );
    });

    test('nothing happens if it was opened from its icon', () async {
      expect(await launchWith({'notificationLaunchedApp': false}), isFalse);
    });
  });
}
