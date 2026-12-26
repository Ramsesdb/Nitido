import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';

import '../../../support/app_database.dart';
import '../../../support/hidden_mode.dart';
import '../../../support/reminders_plugin.dart';

void main() {
  useAppDatabase();

  final service = RemindersService.instance;
  const due = LocalNotificationService.duePaymentsPayload;
  const recurring = LocalNotificationService.recurringPaymentsPayload;
  late FakeReminderPlugin plugin;

  // Far in the future, as the plugin refuses the dates of the past
  final year = DateTime.now().year + 2;
  DateTime at(int days, [int hour = 9, int minute = 0]) =>
      DateTime(year, 3, 10 + days, hour, minute);

  Future<void> setSetting(SettingKey key, String? value) =>
      UserSettingService.instance.setItem(key, value);

  /// Changes the fields of a transaction that [addTransaction] does not have.
  Future<void> edit(String id, TransactionsCompanion changes) => (db.update(
    db.transactions,
  )..where((t) => t.id.equals(id))).write(changes);

  Future<void> addExpense(
    String id, {
    required DateTime date,
    TransactionStatus? status,
    Periodicity? repeatEach,
  }) => addTransaction(
    id,
    -500,
    account: 'account',
    date: date,
    status: status,
    repeatEach: repeatEach,
  );

  /// The text of the reminder of the payments of a day of March or April.
  String dueOn(int days, [int count = 1]) {
    final day = at(days);
    final month = day.month == 3 ? 'March' : 'April';
    return count == 1
        ? '1 payment is due on $month ${day.day}'
        : '$count payments are due on $month ${day.day}';
  }

  /// The day, text and destination of each scheduled payment reminder.
  Map<DateTime, (String, String)> payments() => {
    for (final MapEntry(key: id, value: reminder) in plugin.scheduled.entries)
      if (id != RemindersService.reviewId)
        reminder.date: (reminder.body, reminder.payload),
  };

  setUp(() async {
    plugin = FakeReminderPlugin()..install();
    service.clock = () => at(0, 8);
    await db.delete(db.pendingImports).go();
    await addAccount('account');
    await setSetting(SettingKey.pendingReminders, '1');
    await setSetting(SettingKey.reviewReminder, null);
    await setSetting(SettingKey.remindersTime, null);
  });

  tearDown(service.dispose);

  test('nothing is scheduled until the user turns the reminders on', () async {
    await setSetting(SettingKey.pendingReminders, null);
    await addExpense('rent', date: at(2), repeatEach: Periodicity.month);
    await addPendingImport('import');

    await service.sync();

    expect(plugin.scheduled, isEmpty);
  });

  test('one reminder per day of payments, without names nor amounts', () async {
    await addAccount('savings');
    await addExpense('rent', date: at(2, 14), repeatEach: Periodicity.month);
    await edit(
      'rent',
      const TransactionsCompanion(
        title: Value('Landlord'),
        notes: Value('Secret note'),
      ),
    );
    await addExpense('pending', date: at(2), status: TransactionStatus.pending);
    await addExpense('scheduled', date: at(5));
    await addTransaction(
      'transfer',
      80,
      account: 'account',
      to: 'savings',
      date: at(6),
    );

    // None of these has to be paid
    await addTransaction('salary', 900, account: 'account', date: at(3));
    await addExpense('voided', date: at(4), status: TransactionStatus.voided);
    await addExpense('late', date: at(-3), status: TransactionStatus.pending);
    await addExpense('lunch', date: at(0, 7));

    await service.sync();

    expect(payments(), {
      at(2): (dueOn(2, 2), due),
      at(5): (dueOn(5), due),
      at(6): (dueOn(6), due),
      // The rent of the next month, a month later
      at(33): (dueOn(33), recurring),
    });
    for (final MapEntry(key: id, value: reminder) in plugin.scheduled.entries) {
      expect(id, RemindersService.paymentsId(reminder.date));
      expect(id, inInclusiveRange(1000, 1059));
      expect(reminder.title, 'Nitido');
      expect(reminder.android['channelId'], RemindersService.channelId);
      expect(reminder.android['icon'], 'ic_notification');
      expect(
        reminder.android['scheduleMode'],
        AndroidScheduleMode.inexactAllowWhileIdle.name,
      );
    }
  });

  test('what the Hidden Mode hides is not counted', () async {
    await addAccount('savings', type: AccountType.saving);
    await addExpense('gas', date: at(2), status: TransactionStatus.pending);
    await addTransaction(
      'saving',
      50,
      account: 'account',
      to: 'savings',
      date: at(2),
      repeatEach: Periodicity.month,
    );
    await addTransaction('fee', -1, account: 'savings', date: at(3));

    await service.sync();
    expect(payments(), {
      at(2): (dueOn(2, 2), due),
      at(3): (dueOn(3), due),
      at(33): (dueOn(33), recurring),
    });

    // Also while it is unlocked, as the notifications are seen later
    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
    await HiddenModeService.instance.unlock('123456');
    await service.sync();
    expect(payments(), {at(2): (dueOn(2), due)});
  });

  test('every date of a recurring payment, until it ends', () async {
    await addTransaction(
      'weekly',
      -10,
      account: 'account',
      date: at(1),
      repeatEach: Periodicity.week,
      endDate: at(15, 23),
    );
    await addTransaction(
      'daily',
      -1,
      account: 'account',
      date: at(-2),
      repeatEach: Periodicity.day,
      remainingTransactions: 4,
    );

    await service.sync();

    expect(payments(), {
      at(0): (dueOn(0), recurring),
      at(1): (dueOn(1, 2), recurring),
      at(8): (dueOn(8), recurring),
      at(15): (dueOn(15), recurring),
    });
  });

  // The screen let it be typed, and computing its dates never ended
  test('a rule every 0 months is treated as every month', () async {
    await addTransaction(
      'rent',
      -500,
      account: 'account',
      date: at(2),
      repeatEach: Periodicity.month,
      // A count of payments, so that this fails instead of hanging
      remainingTransactions: 1000,
    );
    await edit('rent', const TransactionsCompanion(intervalEach: Value(0)));

    await service.sync();

    expect(payments(), {
      at(2): (dueOn(2), recurring),
      at(33): (dueOn(33), recurring),
    });
  });

  test('the ones of 60 days, with a different id each one', () async {
    await addExpense('daily', date: at(0), repeatEach: Periodicity.day);

    await service.sync();

    expect(plugin.scheduled.keys.toSet(), {
      for (var id = 1000; id < 1060; id++) id,
    });
    expect(payments().keys, contains(at(59)));
  });

  test('a pending payment is due until it is accepted', () async {
    service.clock = () => at(0, 8, 30);
    await addExpense('gas', date: at(0, 8), status: TransactionStatus.pending);
    final today = RemindersService.paymentsId(at(0));
    await service.sync();
    expect(payments(), {at(0): (dueOn(0), due)});

    final gas = await TransactionService.instance
        .getTransactionById('gas')
        .first;
    await TransactionService.instance.acceptPendingTransaction(
      gas!,
      date: at(0, 8, 30),
    );
    await service.sync();

    expect(plugin.scheduled, isNot(contains(today)));
  });

  test('the one of today stays until there is nothing left to pay', () async {
    await addExpense('rent', date: at(0, 12), repeatEach: Periodicity.month);
    final today = RemindersService.paymentsId(at(0));
    await service.sync();
    plugin.fire(today);

    // It was shown at nine, and the app is opened later
    service.clock = () => at(0, 10);
    await service.sync();
    expect(plugin.shown, contains(today));
    expect(plugin.scheduled, isNot(contains(today)));

    final rent = await TransactionService.instance
        .getTransactionById('rent')
        .first;
    await TransactionService.instance.acceptNextPayment(rent!, date: at(0, 10));
    await service.sync();

    expect(plugin.shown, isEmpty);
    expect(payments().keys, [at(31)]);
  });

  test('an alarm that Android delays is not lost', () async {
    await addExpense('rent', date: at(0, 12), repeatEach: Periodicity.month);
    final today = RemindersService.paymentsId(at(0));
    await service.sync();

    // Android has not rung it yet
    service.clock = () => at(0, 9, 5);
    await service.sync();

    expect(plugin.scheduled, contains(today));
  });

  test('what is deleted or turned off is not reminded anymore', () async {
    await addExpense('rent', date: at(2), repeatEach: Periodicity.month);
    await addExpense('gas', date: at(3), status: TransactionStatus.pending);
    await service.sync();

    await TransactionService.instance.deleteTransaction('gas');
    await service.sync();
    expect(payments().keys, [at(2), at(33)]);

    await setSetting(SettingKey.pendingReminders, '0');
    await service.sync();
    expect(plugin.scheduled, isEmpty);
  });

  test('at the time that the user chooses', () async {
    await addExpense('gas', date: at(3), status: TransactionStatus.pending);

    await RemindersService.setTime(const TimeOfDay(hour: 18, minute: 5));
    await service.sync();
    expect(appStateSettings[SettingKey.remindersTime], '18:05');
    expect(payments().keys, [at(3, 18, 5)]);

    await setSetting(SettingKey.remindersTime, 'soon');
    await service.sync();
    expect(payments().keys, [at(3)]);
  });

  test('the movements to review, the next day until there are none', () async {
    await setSetting(SettingKey.pendingReminders, null);
    await setSetting(SettingKey.reviewReminder, '1');
    await addPendingImport('one');
    await addPendingImport('two');

    await service.sync();

    final reminder = plugin.scheduled[RemindersService.reviewId]!;
    expect(plugin.scheduled, hasLength(1));
    expect(reminder.date, at(1));
    expect(reminder.body, '2 movements to review');
    expect(reminder.payload, LocalNotificationService.pendingImportsPayload);

    await review('one');
    await service.sync();
    expect(
      plugin.scheduled[RemindersService.reviewId]?.body,
      '1 movement to review',
    );

    // Also the one that was already shown
    plugin.fire(RemindersService.reviewId);
    await review('two');
    await service.sync();
    expect(plugin.scheduled, isEmpty);
    expect(plugin.shown, isEmpty);
  });

  test('only the use of the app moves the reminder to review', () async {
    await setSetting(SettingKey.pendingReminders, null);
    await setSetting(SettingKey.reviewReminder, '1');
    FakeReminder? toReview() => plugin.scheduled[RemindersService.reviewId];
    await addPendingImport('one');
    await service.sync();
    expect(toReview()?.date, at(1));

    // Another one is captured before it rings, with the app in the background
    service.clock = () => at(1, 8);
    await addPendingImport('two');
    await service.sync();
    expect(toReview()?.date, at(1));
    expect(toReview()?.body, '2 movements to review');

    // Once it has rung, the next ones do not bring it back
    plugin.fire(RemindersService.reviewId);
    service.clock = () => at(1, 10);
    await addPendingImport('three');
    await service.sync();
    expect(toReview(), isNull);

    service.didChangeAppLifecycleState(AppLifecycleState.paused);
    await service.sync();
    expect(toReview()?.date, at(2));
    expect(toReview()?.body, '3 movements to review');
  });

  /// Waits for what a change does on its own, without asking for it.
  Future<void> until(bool Function() isDone) async {
    for (var i = 0; i < 100 && !isDone(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(isDone(), isTrue);
  }

  test('they are replaced when any of their data changes', () async {
    await addAccount('savings');
    await setSetting(SettingKey.reviewReminder, '1');
    service.start();
    await service.sync();
    expect(plugin.scheduled, isEmpty);
    bool isDueAt(List<DateTime> dates) =>
        listEquals(payments().keys.toList(), dates);

    // The transactions
    await addExpense('gas', date: at(3), status: TransactionStatus.pending);
    await until(() => isDueAt([at(3)]));

    // The settings
    await RemindersService.setTime(const TimeOfDay(hour: 18, minute: 0));
    await until(() => isDueAt([at(3, 18)]));

    // Without telling the database, as the time that goes by
    plugin.scheduled.clear();
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await until(() => isDueAt([at(3, 18)]));

    // The accounts. The Hidden Mode hides the savings ones
    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(isDueAt([at(3, 18)]), isTrue);
    await (db.update(db.accounts)..where((a) => a.id.equals('account'))).write(
      const AccountsCompanion(type: Value(AccountType.saving)),
    );
    await until(() => isDueAt([]));

    // The movements to review
    await addPendingImport('one');
    await until(() => plugin.scheduled.containsKey(RemindersService.reviewId));
  });

  test('a tap on a reminder is remembered until the app can show it', () async {
    for (final payload in [due, recurring]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('dexterous.com/flutter/local_notifications'),
            (call) async => switch (call.method) {
              'initialize' => true,
              'getNotificationAppLaunchDetails' => {
                'notificationLaunchedApp': true,
                'notificationResponse': {
                  'notificationId': 1000,
                  'notificationResponseType': 0,
                  'payload': payload,
                },
              },
              _ => null,
            },
          );
      final notifications = LocalNotificationService.forTesting(
        plugin: FlutterLocalNotificationsPlugin(),
      );

      await notifications.initialize();

      expect(notifications.tappedPayments.value, payload);
      expect(notifications.isPendingTapped.value, isFalse);
    }
  });
}

Future<void> addPendingImport(String id) =>
    PendingImportService.instance.insertPendingImport(
      TransactionProposal(
        id: id,
        amount: 1,
        currencyId: 'USD',
        date: DateTime.now(),
        type: TransactionType.expense,
        rawText: '',
        channel: CaptureChannel.notification,
        confidence: 1,
        parsedBySender: 'bank',
      ).toCompanion(status: TransactionProposalStatus.pending),
    );

Future<void> review(String id) => PendingImportService.instance.review(
  id,
  TransactionProposalStatus.rejected,
);
