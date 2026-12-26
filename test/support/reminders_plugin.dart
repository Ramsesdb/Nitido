import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// A notification that [FakeReminderPlugin] has scheduled.
typedef FakeReminder = ({
  String title,
  String body,
  String payload,
  DateTime date,
  Map<Object?, Object?> android,
});

/// The native side of flutter_local_notifications, that keeps what is scheduled
/// and shown as the real one does.
class FakeReminderPlugin {
  static const _channel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );

  final scheduled = <int, FakeReminder>{};

  /// The ones that are in the notification shade.
  final shown = <int, FakeReminder>{};

  bool areEnabled = true;

  void install() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, _handle);
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  }

  /// The alarm of [id] rings.
  void fire(int id) => shown[id] = scheduled.remove(id)!;

  Future<Object?> _handle(MethodCall call) async {
    switch (call.method) {
      case 'initialize':
        return true;
      case 'getNotificationAppLaunchDetails':
        return {'notificationLaunchedApp': false};
      case 'areNotificationsEnabled':
        return areEnabled;
      case 'zonedSchedule':
        final args = call.arguments as Map;
        scheduled[args['id'] as int] = (
          title: args['title'] as String,
          body: args['body'] as String,
          payload: args['payload'] as String,
          date: DateTime.parse(
            args['scheduledDateTimeISO8601'] as String,
          ).toLocal(),
          android: args['platformSpecifics'] as Map,
        );
      case 'cancel':
        final id = (call.arguments as Map)['id'] as int;
        scheduled.remove(id);
        shown.remove(id);
      case 'pendingNotificationRequests':
        return [
          for (final MapEntry(key: id, value: reminder) in scheduled.entries)
            {
              'id': id,
              'title': reminder.title,
              'body': reminder.body,
              'payload': reminder.payload,
            },
        ];
    }

    return null;
  }
}
