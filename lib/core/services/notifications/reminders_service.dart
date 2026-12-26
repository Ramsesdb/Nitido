import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:timezone/timezone.dart' as tz;

/// The payments of a day. The reminder leads to the recurring ones only if all
/// of them are recurring.
typedef _DuePayments = ({int count, bool areRecurring});

/// Schedules the reminders of the payments that are due and of the movements
/// left to review. They say neither names nor amounts, and the payments of the
/// accounts that the Hidden Mode hides are not counted.
///
/// Android shows them even with the app closed. They are replaced every time the
/// data or the settings change, and when the app comes back.
class RemindersService with WidgetsBindingObserver {
  RemindersService._();

  static final instance = RemindersService._();

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static const channelId = 'nitido_reminders';

  /// One notification per day of payments, this many days in advance. Their ids
  /// go from [firstPaymentsId] and are reused after that.
  static const daysAhead = 60;
  static const firstPaymentsId = 1000;
  static const reviewId = 2000;

  /// The id of the reminder of the payments of [day].
  static int paymentsId(DateTime day) =>
      firstPaymentsId +
      DateTime.utc(
            day.year,
            day.month,
            day.day,
          ).difference(DateTime.utc(2000)).inDays %
          daysAhead;

  /// Time of the day of the reminders.
  static TimeOfDay get time {
    final stored = appStateSettings[SettingKey.remindersTime]?.split(':');

    if (stored?.map(int.tryParse).toList() case [final hour?, final minute?]) {
      return TimeOfDay(hour: hour, minute: minute);
    }

    return const TimeOfDay(hour: 9, minute: 0);
  }

  static Future<void> setTime(TimeOfDay time) =>
      UserSettingService.instance.setItem(
        SettingKey.remindersTime,
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}',
      );

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  StreamSubscription<void>? _changes;

  /// One at a time.
  Future<void> _last = Future.value();

  /// The day of the reminder of the movements to review. Only the use of the app
  /// moves it: the data also changes without the user, as with what is captured
  /// while the app is in the background.
  DateTime? _reviewDay;

  FlutterLocalNotificationsPlugin get _plugin =>
      LocalNotificationService.instance.plugin;

  /// Called once, when the app has painted its first screen.
  void start() {
    if (!isSupported || _changes != null) return;
    WidgetsBinding.instance.addObserver(this);

    final db = AppDB.instance;
    _changes = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            db.transactions,
            db.accounts,
            db.userSettings,
            db.pendingImports,
          ]),
        )
        .debounceTime(const Duration(seconds: 1))
        .listen((_) => unawaited(sync()));

    unawaited(sync());
  }

  @visibleForTesting
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _changes?.cancel();
    _changes = null;
    _last = Future.value();
    _reviewDay = null;
    clock = DateTime.now;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Maybe it is another day. Also before the app is closed, to not miss the
    // last changes
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      // The app has just been used, so there is another day to review them
      _reviewDay = null;
      unawaited(sync());
    }
  }

  /// Replaces the scheduled reminders with the ones of the current data and
  /// settings. Those of a disabled reminder are removed.
  Future<void> sync() => _last = _last.then((_) async {
    if (!isSupported) return;

    try {
      final scheduled = {
        for (final request in await _plugin.pendingNotificationRequests())
          request.id,
      };
      await _syncPayments(scheduled);
      await _syncReview();
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Can not schedule the reminders');
    }
  });

  static bool _isOn(SettingKey key) => appStateSettings[key] == '1';

  DateTime _atTime(DateTime day) =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);

  Future<void> _syncPayments(Set<int> scheduled) async {
    final now = clock();
    final isOn = _isOn(SettingKey.pendingReminders);
    final byDay = isOn
        ? await _duePaymentsByDay(now)
        : <DateTime, _DuePayments>{};

    final kept = <int>{};
    for (final MapEntry(key: day, value: due) in byDay.entries) {
      // Today's is kept even if its time has passed: it is already shown, or
      // Android is about to show it
      kept.add(paymentsId(day));
      await _schedule(
        paymentsId(day),
        // With the date, as Android may show it later than that
        t.settings.reminders.due_on(
          n: due.count,
          date: DateFormat.MMMMd().format(day),
        ),
        date: _atTime(day),
        now: now,
        payload: due.areRecurring
            ? LocalNotificationService.recurringPaymentsPayload
            : LocalNotificationService.duePaymentsPayload,
      );
    }

    // The ones of what has been paid, moved or deleted
    for (final id in scheduled) {
      if (id >= firstPaymentsId &&
          id < firstPaymentsId + daysAhead &&
          !kept.contains(id)) {
        await _plugin.cancel(id);
      }
    }

    // The one of today may be shown already
    final today = DateUtils.dateOnly(now);
    if (!byDay.containsKey(today)) await _plugin.cancel(paymentsId(today));
  }

  /// One reminder, the day after the app was used for the last time. Or after the
  /// first movement, if there was none to review then.
  Future<void> _syncReview() async {
    final count = _isOn(SettingKey.reviewReminder)
        ? await PendingImportService.instance.countPending()
        : 0;

    if (count > 0) {
      final now = clock();
      // Once its time has passed, nothing is scheduled: it has rung already
      await _schedule(
        reviewId,
        t.settings.reminders.to_review(n: count),
        date: _atTime(
          _reviewDay ??= DateTime(now.year, now.month, now.day + 1),
        ),
        now: now,
        payload: LocalNotificationService.pendingImportsPayload,
      );
    } else {
      _reviewDay = null;
      // Also if it is already shown
      await _plugin.cancel(reviewId);
    }
  }

  /// The payments due on each of the next [daysAhead] days: every date of the
  /// recurring rules, and the transactions that are pending or in the future.
  Future<Map<DateTime, _DuePayments>> _duePaymentsByDay(DateTime now) async {
    final today = DateUtils.dateOnly(now);
    final end = DateTime(today.year, today.month, today.day + daysAhead);
    final byDay = <DateTime, _DuePayments>{};

    for (final transaction in await _unpaid(now)) {
      final isRecurring = transaction.recurrentInfo.isRecurrent;
      final dates = isRecurring
          ? transaction.getNextDatesOfRecurrency(untilDate: end)
          : [transaction.date];

      for (final date in dates.map(DateUtils.dateOnly)) {
        if (date.isBefore(today) || !date.isBefore(end)) continue;

        final due = byDay[date] ?? (count: 0, areRecurring: true);
        byDay[date] = (
          count: due.count + 1,
          areRecurring: due.areRecurring && isRecurring,
        );
      }
    }

    return byDay;
  }

  /// The expenses and transfers (the money that goes out) that are recurring,
  /// pending or dated after [now], and not voided.
  Future<List<MoneyTransaction>> _unpaid(DateTime now) async {
    // A notification is seen with the app locked, so what the Hidden Mode hides
    // then is left out, even if it is unlocked now
    final hidden = await HiddenModeService.instance.isEnabled()
        ? await AccountService.instance
              .getAccounts(
                predicate: (acc, _) => acc.type.equalsValue(AccountType.saving),
              )
              .first
        : const <Account>[];

    return AppDB.instance
        .getTransactionsWithFullData(
          predicate:
              TransactionFilterSet(
                excludeAccountsIDs: hidden.isEmpty
                    ? null
                    : hidden.map((account) => account.id),
              ).toTransactionExpression(
                extraFilters: (t, _, _, _, _, _, _) => [
                  t.type.equalsValue(TransactionType.transfer) |
                      t.value.isSmallerThanValue(0),
                  t.status.isNull() |
                      t.status.equalsValue(TransactionStatus.voided).not(),
                  t.intervalPeriod.isNotNull() |
                      t.status.equalsValue(TransactionStatus.pending) |
                      t.date.isBiggerThanValue(now),
                ],
              ),
          limit: (_, _, _, _, _, _, _) => Limit(-1, null),
        )
        .get();
  }

  Future<void> _schedule(
    int id,
    String body, {
    required DateTime date,
    required DateTime now,
    required String payload,
  }) async {
    // The plugin does not accept the dates of the past
    if (date.difference(now) < const Duration(seconds: 5)) return;

    final texts = t.settings.reminders;
    await _plugin.zonedSchedule(
      id,
      'Nitido',
      body,
      // Only the instant matters, so no time zone has to be looked up
      tz.TZDateTime.from(date, tz.UTC),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          texts.channel,
          channelDescription: texts.channel_descr,
          icon: 'ic_notification',
        ),
      ),
      payload: payload,
      // The minute does not matter, and the exact ones need a permission
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
