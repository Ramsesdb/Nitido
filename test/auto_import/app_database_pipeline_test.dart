import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import 'support/pipeline.dart';

void main() {
  useAppDatabase();

  setUp(() async {
    await db.delete(db.pendingImports).go();
    await addAccount('Banco de Venezuela', currency: 'VES');
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_nexus': '{"apiKey":"k"}',
    });
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
    appStateSettings[SettingKey.aiCategorizationEnabled] = '1';
  });

  Future<bool> pay({String ref = '4321'}) =>
      CaptureOrchestrator.instance.handleEvent(
        RawCaptureEvent(
          rawText:
              'Operaciones por Punto de venta / BiopagoBDV\n'
              'Pago sin contacto realizado en punto de venta por Bs. 4.500,00, '
              'bajo el #$ref, disp. 100.000,50 el 06-04-26 a las 15:20.',
          sender: bdvPackage,
          receivedAt: DateTime.now(),
          channel: CaptureChannel.notification,
        ),
      );

  test('the proposal does not wait for the category', () async {
    final sent = await withFakeAi(
      () async {
        expect(await pay(), isTrue);
        final saved = await db.select(db.pendingImports).getSingle();
        expect(saved.proposedCategoryId, isNull);

        await Future<void>.delayed(const Duration(milliseconds: 3200));
      },
      delay: const Duration(milliseconds: 2500),
      answer: {'categoryId': 'category', 'confidence': 0.9},
    );

    expect(sent, hasLength(1));
    final saved = await db.select(db.pendingImports).getSingle();
    expect(saved.proposedCategoryId, 'category');
  });

  test('nothing of a hidden account goes to the AI while locked', () async {
    await db.delete(db.accounts).go();
    await addAccount(
      'Banco de Venezuela',
      currency: 'VES',
      type: AccountType.saving,
    );
    await enableHiddenMode();
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
    FlutterSecureStorage.setMockInitialValues({
      ...await const FlutterSecureStorage().readAll(),
      'ai_credentials_nexus': '{"apiKey":"k"}',
    });

    final sent = await withFakeAi(() async {
      await pay(ref: '8765');
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }, answer: {'categoryId': 'category', 'confidence': 0.9});

    final saved = await db.select(db.pendingImports).getSingle();
    expect(saved.accountId, 'Banco de Venezuela');
    // Not a repeated one, which is not sent either
    expect(saved.status, TransactionProposalStatus.pending.dbValue);
    expect(sent, isEmpty);
  });

  test('a late category does not change what the user has decided', () async {
    final service = PendingImportService.instance;
    final proposal = TransactionProposal.newProposal(
      amount: 1,
      currencyId: 'VES',
      date: DateTime.now(),
      type: TransactionType.expense,
      rawText: 'x',
      channel: CaptureChannel.sms,
      confidence: 1,
    );
    await service.insertPendingImport(
      proposal.toCompanion(status: TransactionProposalStatus.rejected),
    );
    await service.suggestCategory(proposal.id, 'category');

    final saved = await db.select(db.pendingImports).getSingle();
    expect(saved.proposedCategoryId, isNull);
  });

  // The database of the app is in another isolate, where the errors are not the
  // ones of an in-memory database
  test('a repeated reference is ignored instead of throwing', () async {
    Future<int?> insert() => PendingImportService.instance.insertPendingImport(
      TransactionProposal.newProposal(
        accountId: 'Banco de Venezuela',
        amount: 1,
        currencyId: 'VES',
        date: DateTime.now(),
        type: TransactionType.expense,
        rawText: 'x',
        channel: CaptureChannel.sms,
        confidence: 1,
        bankRef: '1',
      ).toCompanion(status: TransactionProposalStatus.pending),
    );

    expect(await insert(), isNotNull);
    expect(await insert(), isNull);
    expect(await db.select(db.pendingImports).get(), hasLength(1));
  });
}
