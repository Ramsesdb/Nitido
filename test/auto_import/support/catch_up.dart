import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';

import '../../support/app_database.dart';

/// For the tests of the catch-up features, with the database of the app.
void useCatchUpDatabase() {
  useAppDatabase();

  setUp(() async {
    await db.delete(db.pendingImports).go();
    await db.delete(db.appData).go();
    await FingerprintRegistry.instance.clear();
    appStateSettings[SettingKey.nexusAiEnabled] = '0';
  });
}

/// The capture of the app, with the database of the app.
CaptureOrchestrator catchUpCapture() => CaptureOrchestrator.forTesting(
  db: db,
  pendingImportService: PendingImportService.instance,
  dedupeChecker: DedupeChecker.instance,
);

/// A P2P order as Binance tells it, seen by the next poll.
Future<bool> captureP2pOrder(
  CaptureOrchestrator orchestrator,
  String orderNumber, {
  required DateTime at,
  bool isSale = true,
  double amount = 10,
  double total = 5000,
  String asset = 'USDT',
  String fiat = 'VES',
  double? commission,
}) => orchestrator.handleEvent(
  RawCaptureEvent(
    rawText: jsonEncode({
      'orderNumber': orderNumber,
      'tradeType': isSale ? 'SELL' : 'BUY',
      'asset': asset,
      'fiat': fiat,
      'amount': '$amount',
      'totalPrice': '$total',
      'commission': ?commission?.toString(),
      'counterPartNickName': 'comprador',
      'createTime': at.millisecondsSinceEpoch,
      'orderStatus': 'COMPLETED',
    }),
    sender: 'binance:c2c_p2p',
    receivedAt: DateTime.now(),
    channel: CaptureChannel.api,
  ),
);

String _bs(double amount) => NumberFormat('#,##0.00', 'es_VE').format(amount);

/// The SMS of BDV for a mobile payment received.
Future<bool> captureBankIncome(
  CaptureOrchestrator orchestrator,
  String ref, {
  required DateTime at,
  double amount = 5000,
  String phone = '0412-0000001',
}) => orchestrator.handleEvent(
  RawCaptureEvent(
    rawText:
        'Recibiste un PagomovilBDV por Bs.${_bs(amount)} del $phone '
        'Ref: $ref en fecha: ${DateFormat('dd-MM-yy').format(at)} '
        'hora: ${DateFormat('HH:mm').format(at)}.',
    sender: '2661',
    receivedAt: at,
    channel: CaptureChannel.sms,
  ),
);

/// The notification of BDV for a mobile payment received, the other message of
/// [captureBankIncome].
Future<bool> captureBankNotice(
  CaptureOrchestrator orchestrator,
  String ref, {
  required DateTime at,
  double amount = 5000,
}) => orchestrator.handleEvent(
  RawCaptureEvent(
    rawText:
        'PagomovilBDV\nRecibiste un PagomovilBDV por Bs. ${_bs(amount)} del '
        '0412-0000001 Ref: $ref',
    sender: 'com.bancodevenezuela.bdvdigital',
    receivedAt: at,
    channel: CaptureChannel.notification,
  ),
);

/// The notification of BDV for a mobile payment sent.
Future<bool> captureBankPayment(
  CaptureOrchestrator orchestrator,
  String ref, {
  required DateTime at,
  double amount = 5000,
}) => orchestrator.handleEvent(
  RawCaptureEvent(
    rawText:
        'PagomovilBDV\nRealizaste un pago móvil por Bs. ${_bs(amount)} al '
        '0412-0000002 Ref: $ref',
    sender: 'com.bancodevenezuela.bdvdigital',
    receivedAt: at,
    channel: CaptureChannel.notification,
  ),
);

/// The notification of BDV for such a movement, which its parser reads the same:
/// the batch reads the messages again.
String _bankNotice(TransactionType type, String currency, double amount) {
  final money = '${currency == 'VES' ? 'Bs.' : r'$.'} ${_bs(amount)}';
  // Not a mobile payment: what is learned treats those as sent to a person
  return type == TransactionType.income
      ? 'BDV\nRecibiste un abono por $money'
      : 'BDV\nRealizaste un consumo por $money';
}

/// A proposal that is already in the inbox.
Future<PendingImportInDB> addCaptured({
  double amount = 25,
  String currency = 'USD',
  TransactionType type = TransactionType.expense,
  String? account,
  String? category = 'category',
  String? counterparty,
  String? ref,
  String sender = 'com.bancodevenezuela.bdvdigital',
  CaptureChannel channel = CaptureChannel.notification,
  String? raw,
  DateTime? date,
  TransactionProposalStatus status = TransactionProposalStatus.pending,
}) async {
  final proposal = TransactionProposal.newProposal(
    accountId: account,
    amount: amount,
    currencyId: currency,
    date: date ?? DateTime.now().subtract(const Duration(hours: 1)),
    type: type,
    counterpartyName: counterparty,
    bankRef: ref,
    rawText: raw ?? _bankNotice(type, currency, amount),
    channel: channel,
    sender: sender,
    confidence: 0.9,
    proposedCategoryId: category,
  );
  await PendingImportService.instance.insertPendingImport(
    proposal.toCompanion(status: status),
  );
  return proposalById(proposal.id);
}

/// Confirms [pending] as the review page does, and returns the transaction.
Future<TransactionInDB> confirmAs(
  PendingImportInDB pending, {
  required String account,
  String? category,
}) async {
  final type = TransactionType.values.firstWhere(
    (t) => t.databaseValue == pending.type,
  );
  final transaction = importedTransaction(
    type: type,
    accountId: account,
    amount: pending.amount,
    date: pending.date,
    title: pending.counterpartyName,
    notes: importNotes(pending),
    categoryId: category ?? 'category',
  );
  expect(await saveImported(pending, transaction), isTrue);
  return transaction;
}

Future<PendingImportInDB> proposalById(String id) =>
    (db.select(db.pendingImports)..where((p) => p.id.equals(id))).getSingle();

Future<List<PendingImportInDB>> proposals() =>
    db.select(db.pendingImports).get();

Future<List<TransactionInDB>> savedTransactions() =>
    db.select(db.transactions).get();

Future<double> balanceOf(String accountId) => AccountService.instance
    .getAccountsMoney(
      accountIds: [accountId],
      convertToPreferredCurrency: false,
    )
    .first;

Future<void> addCategory(
  String id, {
  CategoryType? type = CategoryType.B,
  String? parent,
}) => db
    .into(db.categories)
    .insertOnConflictUpdate(
      CategoryInDB(
        id: id,
        name: id,
        iconId: 'wallet',
        color: parent == null ? '4385be' : null,
        type: type,
        parentCategoryID: parent,
        displayOrder: 0,
      ),
    );
