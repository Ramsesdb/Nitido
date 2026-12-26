import 'dart:developer' as developer;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show ValueNotifier, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Notification of the movements to review, and what the taps on it and on the
/// reminders open.
class LocalNotificationService {
  static const String pendingChannelId = 'nitido_pending';
  static const String pendingChannelName = 'Movimientos por revisar';
  static const String pendingChannelDesc =
      'Notificaciones cuando se capturan nuevos movimientos';

  /// Notification ID for the transient "pending imports" notification. The
  /// one that `PendingNotice.kt` shows while the app is closed has the same one.
  static const int pendingNotificationId = 8881;

  /// What a notification opens when it is tapped.
  static const pendingImportsPayload = 'pending_imports';
  static const duePaymentsPayload = 'due_payments';
  static const recurringPaymentsPayload = 'recurring_payments';

  static final LocalNotificationService instance = LocalNotificationService._();

  LocalNotificationService._();

  /// For testing: create an instance with a custom plugin.
  LocalNotificationService.forTesting({FlutterLocalNotificationsPlugin? plugin})
    : _pluginOverride = plugin;

  FlutterLocalNotificationsPlugin? _pluginOverride;
  FlutterLocalNotificationsPlugin? _plugin;

  FlutterLocalNotificationsPlugin get plugin =>
      _pluginOverride ?? (_plugin ??= FlutterLocalNotificationsPlugin());

  bool _initialized = false;

  /// The user has tapped the notification, maybe to open the app. Whoever opens
  /// the pending movements sets it to false again.
  final ValueNotifier<bool> isPendingTapped = ValueNotifier(false);

  /// The same for a reminder of payments, with its payload. Whoever opens the
  /// payments sets it to null again.
  final ValueNotifier<String?> tappedPayments = ValueNotifier(null);

  /// Initialize the local notifications plugin and create Android channels.
  ///
  /// Safe to call multiple times — subsequent calls are no-ops.
  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    try {
      await plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );

      // Create notification channels (Android only)
      if (Platform.isAndroid) {
        final androidPlugin = plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

        if (androidPlugin != null) {
          // Default-importance channel for pending import alerts
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              pendingChannelId,
              pendingChannelName,
              description: pendingChannelDesc,
              importance: Importance.defaultImportance,
              playSound: true,
              enableVibration: true,
              showBadge: true,
            ),
          );
        }
      }

      _initialized = true;

      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch != null && launch.didNotificationLaunchApp) {
        _handleNotificationResponse(launch.notificationResponse);
      }

      developer.log(
        'LocalNotificationService initialized',
        name: 'LocalNotificationService',
      );
    } catch (e) {
      developer.log(
        'Failed to initialize LocalNotificationService: $e',
        name: 'LocalNotificationService',
      );
    }
  }

  /// Show (or update) a transient notification about pending imports.
  ///
  /// [count] is the number of unreviewed pending imports. If 0, the
  /// notification is cancelled.
  Future<void> showNewPendingNotification(int count) async {
    if (!_initialized) return;
    if (count <= 0) {
      await plugin.cancel(pendingNotificationId);
      return;
    }

    final body = formatPendingMessage(count);

    const androidDetails = AndroidNotificationDetails(
      pendingChannelId,
      pendingChannelName,
      channelDescription: pendingChannelDesc,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      autoCancel: true,
      // Tapping opens the app — we handle navigation in the callback
    );

    await plugin.show(
      pendingNotificationId,
      'Nitido',
      body,
      const NotificationDetails(android: androidDetails),
      payload: pendingImportsPayload,
    );
  }

  static const String backupChannelId = 'nitido_backup';
  static const int backupFailedNotificationId = 8882;

  /// Tells the user that an automatic backup could not be saved
  Future<void> showBackupFailedNotification() async {
    if (!_initialized) return;

    // Android creates the channel the first time that it is used
    final androidDetails = AndroidNotificationDetails(
      backupChannelId,
      t.backup.auto.channel,
      autoCancel: true,
    );

    await plugin.show(
      backupFailedNotificationId,
      t.backup.auto.notification_title,
      t.backup.auto.notification_body,
      NotificationDetails(android: androidDetails),
    );
  }

  /// Format the notification body for a given pending count.
  ///
  /// Exposed as a static method for testability.
  static String formatPendingMessage(int count) {
    if (count == 1) {
      return '1 movimiento por revisar';
    }
    return '$count movimientos por revisar';
  }

  void _handleNotificationResponse(NotificationResponse? response) {
    final payload = response?.payload;
    if (payload == pendingImportsPayload) isPendingTapped.value = true;
    if (payload == duePaymentsPayload || payload == recurringPaymentsPayload) {
      tappedPayments.value = payload;
    }
  }
}
