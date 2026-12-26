import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/accounts/all_accounts_page.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_form.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'support/app_database.dart';

const pin = '123456';

void main() {
  useAppDatabase();
  final service = HiddenModeService.instance;

  setUpAll(() {
    // Out of the fake clock of the first testWidgets
    service.visibleAccountIdsStream.listen((_) {});
  });

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await LocaleSettings.setLocale(AppLocale.en);
    appStateSettings[SettingKey.font] = '0';
    await addAccount('Wallet');
    await addAccount('Savings', type: AccountType.saving);
    await service.setPin(pin);
  });

  Future<void> tick() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  void goToBackgroundAndBack() => [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(service.didChangeAppLifecycleState);

  group('the service', () {
    test('locks when leaving the app, only while the feature is on', () async {
      expect(await service.unlock(pin), isTrue);
      goToBackgroundAndBack();
      expect(service.isLocked, isTrue);

      await service.disableHiddenMode(pin);
      goToBackgroundAndBack();
      expect(service.isLocked, isFalse);
      expect(await service.visibleAccounts().first, hasLength(2));
    });

    test('with the feature off since the start, it never locks', () async {
      await service.disableHiddenMode(pin);
      await service.init();
      goToBackgroundAndBack();
      service.lock();
      expect(service.isLocked, isFalse);
    });

    test('the visible accounts are still updated after a while without '
        'listeners', () async {
      final own = HiddenModeService.forTesting(
        storage: const FlutterSecureStorage(),
        initialEnabled: true,
      );
      await own.init();
      expect(await own.unlock(pin), isTrue);
      await own.visibleAccountIdsStream.first;
      await tick();

      var visible = <String>[];
      final sub = own.visibleAccountIdsStream.listen((ids) => visible = ids);
      await addAccount('New');
      await tick();
      expect(visible, unorderedEquals(['Wallet', 'Savings', 'New']));

      own.lock();
      await tick();
      expect(visible, unorderedEquals(['Wallet', 'New']));
      await sub.cancel();
      await own.dispose();
    });

    test('stays locked if the PIN can not be read', () async {
      final own = HiddenModeService.forTesting(
        storage: const _BrokenStorage(),
        initialEnabled: true,
      );
      await own.init();
      expect(own.isLocked, isTrue);
      expect(await own.isEnabled(), isTrue);

      // The user can still get out with the credentials of the phone
      await own.disableWithDeviceAuth();
      expect(own.isLocked, isFalse);
      expect(await own.isEnabled(), isFalse);
      await own.dispose();
    });

    test('notices a change of the flag from outside, as in a backup', () async {
      await UserSettingService.instance.setItem(
        SettingKey.hiddenModeEnabled,
        '0',
      );
      await service.reloadIfChanged();
      expect(service.isLocked, isFalse);
      goToBackgroundAndBack();
      expect(service.isLocked, isFalse);
    });

    test('the flag that is downloaded before the PIN stays on', () async {
      await service.disableHiddenMode(pin);

      await UserSettingService.instance.setItem(
        SettingKey.hiddenModeEnabled,
        '1',
      );
      await service.reloadIfChanged();
      expect(await service.isEnabled(), isTrue);

      await service.writePinHashAndSalt('hash', 'salt');
      await service.init();
      expect(await service.isEnabled(), isTrue);
      expect(service.isLocked, isTrue);
    });

    test(
      'the PIN of the cloud does not replace the one of the device',
      () async {
        final oldHash = (await service.readPinHash())!;
        final oldSalt = (await service.readPinSalt())!;

        // As when the PIN was forgotten
        await service.setPin('654321');
        await service.writePinHashAndSalt(oldHash, oldSalt);

        expect(await service.unlock(pin), isFalse);
        expect(await service.unlock('654321'), isTrue);
      },
    );

    test('the filters leave out what touches a hidden account', () async {
      await addTransaction('own', -10, account: 'Wallet');
      await addTransaction('hidden', -10, account: 'Savings');
      await addTransaction('transfer', 10, account: 'Wallet', to: 'Savings');

      Future<List<String>> ids() async {
        final filters = await service
            .applyTo(const TransactionFilterSet())
            .first;
        final transactions = await TransactionService.instance
            .getTransactions(filters: filters)
            .first;
        return transactions.map((e) => e.id).toList();
      }

      expect(await ids(), ['own']);
      await service.unlock(pin);
      expect(await ids(), unorderedEquals(['own', 'hidden', 'transfer']));
    });
  });

  group('while it is locked,', () {
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 15; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> pump(WidgetTester tester, Widget page) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: Builder(
            builder: (context) => MaterialApp(
              locale: TranslationProvider.of(context).flutterLocale,
              supportedLocales: AppLocaleUtils.supportedLocales,
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              scaffoldMessengerKey: snackbarKey,
              theme: getThemeData(
                context,
                isDark: false,
                amoledMode: false,
                lightDynamic: null,
                darkDynamic: null,
                accentColor: '4385be',
              ),
              home: page,
            ),
          ),
        ),
      );
      await settle(tester);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    }

    testWidgets('the list of accounts does not show the savings', (
      tester,
    ) async {
      await pump(tester, const AllAccountsPage());
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Savings'), findsNothing);

      await tester.runAsync(() => service.unlock(pin));
      await settle(tester);
      expect(find.text('Savings'), findsOneWidget);

      service.lock();
      await settle(tester);
      expect(find.text('Savings'), findsNothing);
      await close(tester);
    });

    testWidgets('the account selector does not show the savings', (
      tester,
    ) async {
      await pump(
        tester,
        const Scaffold(
          body: AccountSelectorModal(
            allowMultiSelection: true,
            filterSavingAccounts: false,
          ),
        ),
      );
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Savings'), findsNothing);
      await close(tester);
    });

    testWidgets('the filters do not name the savings', (tester) async {
      await pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: TransactionFilterForm(
              filter: const TransactionFilterSet(
                accountsIDs: ['Wallet', 'Savings'],
              ),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      expect(find.textContaining('Wallet'), findsOneWidget);
      expect(find.textContaining('Savings'), findsNothing);
      await close(tester);
    });

    testWidgets('an open account is covered until it is unlocked', (
      tester,
    ) async {
      final account = await tester.runAsync(
        () => AccountService.instance.getAccountById('Savings').first,
      );
      await pump(
        tester,
        AccountDetailsPage(account: account!, accountIconHeroTag: null),
      );
      expect(find.text('This account is hidden'), findsOneWidget);
      expect(find.text('Savings'), findsNothing);

      await tester.runAsync(() => service.unlock(pin));
      await settle(tester);
      expect(find.text('Savings'), findsOneWidget);
      await close(tester);
    });

    testWidgets('the recurring payments leave out the savings', (tester) async {
      await tester.runAsync(() async {
        for (final account in ['Wallet', 'Savings']) {
          await addTransaction(
            'recurrent-$account',
            -10,
            account: account,
            repeatEach: Periodicity.month,
          );
        }
      });
      await pump(tester, const RecurrentTransactionPage());
      expect(
        find.textContaining(RegExp('1 transaction', caseSensitive: false)),
        findsOneWidget,
      );

      await tester.runAsync(() => service.unlock(pin));
      await settle(tester);
      expect(
        find.textContaining(RegExp('2 transactions', caseSensitive: false)),
        findsOneWidget,
      );
      await close(tester);
    });

    testWidgets('exporting asks for the PIN', (tester) async {
      await pump(tester, const ExportDataPage());
      await tester.tap(find.byIcon(Icons.share_rounded));
      await settle(tester);
      expect(find.byType(PinModal), findsOneWidget);
      await close(tester);
    });
  });
}

class _BrokenStorage extends FlutterSecureStorage {
  const _BrokenStorage();

  Never _fail() => throw PlatformException(code: 'AEADBadTagException');

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();
}
