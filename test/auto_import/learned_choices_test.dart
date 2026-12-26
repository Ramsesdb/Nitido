import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import 'support/catch_up.dart';
import 'support/pipeline.dart' show withFakeAi;

Future<LearnedChoice?> learned(
  String counterparty, {
  TransactionType type = TransactionType.expense,
  String currency = 'USD',
  String? sender = 'com.bancodevenezuela.bdvdigital',
  String rawText = 'Compra',
}) async => (await LearnedChoices.instance.load()).find(
  type: type,
  counterparty: counterparty,
  currencyId: currency,
  sender: sender,
  rawText: rawText,
);

Future<void> confirmed(
  String counterparty,
  String category, {
  String account = 'bank',
  TransactionType type = TransactionType.expense,
  String raw = 'Compra',
}) async {
  // Confirmations are told apart by their time
  await Future<void>.delayed(const Duration(milliseconds: 2));
  await confirmAs(
    await addCaptured(
      counterparty: counterparty,
      account: account,
      type: type,
      raw: raw,
      category: null,
    ),
    account: account,
    category: category,
  );
}

void main() {
  useCatchUpDatabase();

  setUp(() async {
    await addAccount('bank');
    await addAccount('other');
    await addCategory('food');
    await addCategory('health');
  });

  test(
    'proposes what was confirmed for the same payee, however it is written',
    () async {
      await confirmed('Farmatodo, C.A.', 'health');

      final choice = await learned('FARMATODO CA');
      expect(choice?.categoryId, 'health');
      expect(choice?.accountId, 'bank');

      expect(await learned('Farmacia'), isNull);
      // The other direction of the money is another thing
      expect(
        await learned('Farmatodo CA', type: TransactionType.income),
        isNull,
      );
      // The account is only for the same bank and currency
      expect(
        (await learned('Farmatodo CA', sender: 'com.banesco'))?.accountId,
        isNull,
      );
      expect(
        (await learned('Farmatodo CA', currency: 'VES'))?.accountId,
        isNull,
      );
    },
  );

  test('the last choice wins, also a later edit of the transaction', () async {
    await confirmed('Panaderia', 'food');
    await confirmed('Panaderia', 'health', account: 'other');

    var choice = await learned('panaderia');
    expect(choice?.categoryId, 'health');
    expect(choice?.accountId, 'other');

    final latest = (await savedTransactions()).firstWhere(
      (t) => t.categoryID == 'health',
    );
    await TransactionService.instance.updateTransaction(
      latest.copyWith(categoryID: const Value('food')),
    );

    choice = await learned('panaderia');
    expect(choice?.categoryId, 'food');
  });

  test('payments to a person need two equal choices', () async {
    await confirmed('0412-0000009', 'food');
    expect((await learned('0412-0000009'))?.categoryId, isNull);

    await confirmed('0412-0000009', 'food');
    expect((await learned('0412-0000009'))?.categoryId, 'food');

    await confirmed('0412-0000009', 'health');
    expect((await learned('0412-0000009'))?.categoryId, isNull);

    // A name is of a person too when it is a mobile payment or a transfer
    const mobile = 'Realizaste un PagomovilBDV por Bs. 10,00';
    await confirmed('Maria Perez', 'food', raw: mobile);
    expect(await learned('Maria Perez', rawText: mobile), isNull);
  });

  test('payments sent to a name by an app are of a person too', () async {
    for (final (name, raw) in [
      ('Ana Lopez', r'Enviaste $10 a Ana Lopez'),
      ('Luis Diaz', r'Luis Diaz te envió $10'),
      ('Eva Ruiz', r'Zelle: $10 to Eva Ruiz'),
    ]) {
      await confirmed(name, 'food', raw: raw);
      expect(await learned(name, rawText: raw), isNull, reason: raw);

      await confirmed(name, 'food', raw: raw);
      expect((await learned(name, rawText: raw))?.categoryId, 'food');
    }
  });

  test('a category of an AI, saved as it was, does not replace the one that '
      'the user chose', () async {
    /// Saves what an AI proposed, in [saved] if the user changed it.
    Future<void> fromAi(
      String counterparty,
      String category, {
      String? saved,
    }) async {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      final pending = await addCaptured(
        counterparty: counterparty,
        account: 'bank',
        category: category,
        channel: CaptureChannel.ai,
      );
      await confirmAs(pending, account: 'bank', category: saved ?? category);
    }

    // Without a choice of the user, the one of the AI is what there is
    await fromAi('Kiosco', 'food');
    expect((await learned('Kiosco'))?.categoryId, 'food');

    await confirmed('Farmatodo', 'health');
    await fromAi('Farmatodo', 'food');
    expect((await learned('Farmatodo'))?.categoryId, 'health');

    // Changed by the user: the last one wins
    await fromAi('Farmatodo', 'health', saved: 'food');
    expect((await learned('Farmatodo'))?.categoryId, 'food');

    // For a person, an AI that says the same still agrees with the user
    await confirmed('0412-0000009', 'health');
    await fromAi('0412-0000009', 'health');
    expect((await learned('0412-0000009'))?.categoryId, 'health');
    await fromAi('0412-0000009', 'food');
    expect((await learned('0412-0000009'))?.categoryId, 'health');
  });

  test('forgets, and learns again from the next choice', () async {
    await confirmed('Farmatodo', 'health');
    await LearnedChoices.instance.forget(TransactionType.expense, 'Farmatodo');
    expect(await learned('Farmatodo'), isNull);

    await confirmed('Farmatodo', 'food');
    expect((await learned('Farmatodo'))?.categoryId, 'food');
  });

  test('does not learn what the user did not choose or can not use', () async {
    // The neutral category is what is saved when nothing is chosen
    await confirmed('Kiosco', 'C19');
    expect((await learned('Kiosco'))?.categoryId, isNull);

    await confirmed('Gym', 'health');
    await (db.delete(db.categories)..where((c) => c.id.equals('health'))).go();
    expect((await learned('Gym'))?.categoryId, isNull);

    await confirmed('Cine', 'food', account: 'other');
    await db.customStatement(
      "UPDATE accounts SET closingDate = '2024-01-01' WHERE id = 'other'",
    );
    final choice = await learned('Cine');
    expect(choice?.categoryId, 'food');
    expect(choice?.accountId, isNull);
  });

  test('a subcategory has the type of its parent', () async {
    await addCategory('income', type: CategoryType.I);
    await addCategory('salary', type: null, parent: 'income');

    await confirmed('Empresa', 'salary', type: TransactionType.income);

    expect(
      (await learned('Empresa', type: TransactionType.income))?.categoryId,
      'salary',
    );
  });

  test('rejected, pending and deleted ones do not teach', () async {
    await addCaptured(counterparty: 'Tienda', account: 'bank');
    await addCaptured(
      counterparty: 'Tienda',
      account: 'bank',
      status: TransactionProposalStatus.rejected,
    );
    expect(await learned('Tienda'), isNull);

    await confirmed('Tienda', 'food');
    final transaction = (await savedTransactions()).single;
    await TransactionService.instance.deleteTransaction(transaction.id);

    expect(await learned('Tienda'), isNull);
  });

  test('does not propose an account while it is hidden', () async {
    await HiddenModeService.instance.init(); // Off: nothing is hidden
    await addAccount('savings', type: AccountType.saving);
    await confirmed('Tienda', 'food', account: 'savings');
    expect((await learned('Tienda'))?.accountId, 'savings');

    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

    final choice = await learned('Tienda');
    expect((choice?.categoryId, choice?.accountId), ('food', null));
  });

  group('in the next capture', () {
    setUp(() async {
      await db.delete(db.accounts).go();
      await addAccount('Banco de Venezuela', currency: 'VES');
      await addAccount('BDV Nomina', currency: 'VES');
      FlutterSecureStorage.setMockInitialValues({
        'ai_credentials_nexus': '{"apiKey":"k"}',
      });
    });

    Future<void> purchase(String ref) => catchUpCapture().handleEvent(
      RawCaptureEvent(
        rawText:
            'Operaciones\nRealizaste un consumo de FARMATODO por '
            'Bs. 1.200,00 Ref: $ref',
        sender: 'com.bancodevenezuela.bdvdigital',
        receivedAt: DateTime.now(),
        channel: CaptureChannel.notification,
      ),
    );

    test('proposes what the user chose without asking the AI, and keeps the '
        'account of the bank', () async {
      appStateSettings[SettingKey.nexusAiEnabled] = '1';
      appStateSettings[SettingKey.aiCategorizationEnabled] = '1';

      final firstSent = await withFakeAi(() async {
        await purchase('111111111111');
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }, answer: {'categoryId': 'food', 'confidence': 0.9});
      expect(firstSent, hasLength(1));
      final first = (await proposals()).single;
      expect(first.accountId, 'Banco de Venezuela');
      expect(first.counterpartyName, isNotNull);
      await confirmAs(first, account: 'BDV Nomina', category: 'health');

      final sent = await withFakeAi(() async {
        await purchase('222222222222');
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }, answer: {'categoryId': 'food', 'confidence': 0.9});

      expect(sent, isEmpty);
      final second = (await proposals()).firstWhere((p) => p.id != first.id);
      // The review and the batch propose what was learned
      expect(second.accountId, 'Banco de Venezuela');
      final choice = await learned(
        second.counterpartyName!,
        currency: 'VES',
        rawText: second.rawText,
      );
      expect((choice?.categoryId, choice?.accountId), ('health', 'BDV Nomina'));
    });
  });
}
