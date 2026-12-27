import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';

/// An AI only has the day right: what it wrote is compared by day.
bool _isAiMessage(PendingImportInDB p) =>
    p.channel == CaptureChannel.ai.dbValue;

bool _isAiMovement(TransactionInDB t) =>
    t.notes?.startsWith('[auto:ai:') ?? false;

/// A P2P order and the bank movement that can be its other side. Uniting them
/// makes a single transfer between the two accounts.
class P2pCandidate {
  P2pCandidate({
    required this.order,
    required this.details,
    this.bankProposal,
    this.saved,
    this.isOrderSaved = false,
  }) : assert(bankProposal != null || saved != null);

  /// The order as it was captured, waiting for the user or already confirmed.
  final PendingImportInDB order;
  final P2pOrder details;

  /// The message of the bank movement still to review, if there is one.
  final PendingImportInDB? bankProposal;

  /// The transaction already saved: from the order, or with the money of the
  /// bank, and then [bankProposal] tells about that same money.
  final TransactionInDB? saved;

  /// Whether [saved] comes from the order.
  final bool isOrderSaved;

  TransactionInDB? get _savedMoney => isOrderSaved ? null : saved;

  /// The date of the bank money as it was captured or written.
  DateTime get _writtenDate => _savedMoney?.date ?? bankProposal!.date;

  /// When the bank money moved. An AI may have made up the hour, and that money
  /// does not move before its order.
  DateTime get date {
    final money = _savedMoney;
    final isFromAi = money == null
        ? _isAiMessage(bankProposal!)
        : _isAiMovement(money);
    return isFromAi && _writtenDate.isBefore(order.date)
        ? order.date
        : _writtenDate;
  }

  double get fiatAmount => switch (_savedMoney) {
    final money? => _leg(money, isFiat: true),
    null => bankProposal!.amount,
  };

  double get cryptoAmount {
    final saved = this.saved;
    if (saved != null && saved.type == TransactionType.transfer) {
      return _leg(saved, isFiat: false);
    }
    return isOrderSaved ? saved!.value.abs() : details.cryptoAmount;
  }

  /// One side of a saved transaction: the bank one or the coins one.
  double _leg(TransactionInDB t, {required bool isFiat}) {
    final isSource = isFiat != details.isSale;
    return t.type != TransactionType.transfer || isSource
        ? t.value.abs()
        : (t.valueInDestiny ?? t.value).abs();
  }
}

/// What [P2pUnion.join] did, to undo it.
class P2pJoin {
  P2pJoin._(
    this.transfer,
    this._order,
    this._bankProposal,
    this._savedBefore,
    this._shifted,
  );

  /// The transfer as it was left.
  final TransactionInDB transfer;
  final PendingImportInDB _order;
  final PendingImportInDB? _bankProposal;
  final TransactionInDB? _savedBefore;

  /// What was added to corrections of the balance, by their id.
  final Map<String, double> _shifted;
}

/// Unites the sales and purchases of Binance P2P with the money of the bank,
/// which arrive as two separate movements. It never does it alone: it only
/// offers the [candidatesFor] a proposal.
class P2pUnion {
  P2pUnion._();
  static final P2pUnion instance = P2pUnion._();

  AppDB get _db => AppDB.instance;
  PendingImportService get _service => PendingImportService.instance;

  /// The bank movement comes after the order, but some clocks and manual
  /// entries are not exact.
  static bool _isNear(
    DateTime bank,
    DateTime order, {
    required bool isFromAi,
  }) =>
      isFromAi && DateUtils.isSameDay(bank.toLocal(), order.toLocal()) ||
      !bank.isBefore(order.subtract(const Duration(hours: 1))) &&
          !bank.isAfter(order.add(const Duration(hours: 12)));

  static bool _isSameAmount(double a, double b) => (a - b).abs() < 0.01;

  static bool _isToReview(String? status) =>
      status == TransactionProposalStatus.pending.dbValue ||
      status == TransactionProposalStatus.duplicate.dbValue;

  /// What [proposal] could be united with, the closest in time first.
  Future<List<P2pCandidate>> candidatesFor(PendingImportInDB proposal) async {
    if (!_isToReview(proposal.status)) return const [];

    final List<P2pCandidate> found;
    if (proposal.sender == kP2pSender) {
      final details = P2pOrder.tryParse(proposal.rawText);
      // The coins side is saved in dollars
      if (details == null || !details.isDollar) return const [];
      found = await _bankSide(proposal, details);
    } else if (proposal.channel != CaptureChannel.api.dbValue &&
        proposal.type != TransactionType.transfer.databaseValue) {
      found = await _orderSide(proposal);
    } else {
      return const [];
    }

    // What is saved in an account that can not be shown now is not offered
    final hidden = {
      for (final a in await _db.select(_db.accounts).get())
        if (HiddenModeService.instance.isHidden(a)) a.id,
    };

    return found
        .where(
          (c) =>
              !hidden.contains(c.saved?.accountID) &&
              !hidden.contains(c.saved?.receivingAccountID),
        )
        .sortedBy((c) => c._writtenDate.difference(c.order.date).abs());
  }

  /// The ids of [proposals] that can be united with something.
  Future<Set<String>> withCandidates(
    Iterable<PendingImportInDB> proposals,
  ) async => {
    for (final p in proposals)
      if ((await candidatesFor(p)).isNotEmpty) p.id,
  };

  /// The links of the confirmed proposals to their transactions, of the P2P
  /// orders or of the rest.
  Future<Set<String>> _linked({required bool toOrders}) async {
    final rows =
        await (_db.select(_db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.createdTransactionId.isNotNull(),
                toOrders
                    ? p.sender.equals(kP2pSender)
                    : p.sender.isNull() | p.sender.equals(kP2pSender).not(),
              ]),
            ))
            .get();
    return {for (final p in rows) p.createdTransactionId!};
  }

  Future<Map<String, AccountInDB>> _openAccounts() async => {
    for (final a in await (_db.select(
      _db.accounts,
    )..where((a) => a.closingDate.isNull())).get())
      a.id: a,
  };

  /// The bank movements that can be the other side of the order [proposal].
  Future<List<P2pCandidate>> _bankSide(
    PendingImportInDB proposal,
    P2pOrder details,
  ) async {
    final type = details.isSale
        ? TransactionType.income
        : TransactionType.expense;

    final proposals =
        await (_db.select(_db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.type.equals(type.databaseValue),
                p.channel.equals(CaptureChannel.api.dbValue).not(),
                p.status.isIn([
                  TransactionProposalStatus.pending.dbValue,
                  TransactionProposalStatus.duplicate.dbValue,
                ]),
              ]),
            ))
            .get();

    final accounts = await _openAccounts();
    final ofOrders = await _linked(toOrders: true);
    // A wider window: [_isNear] tells the exact one
    final transactions =
        await (_db.select(_db.transactions)..where(
              (t) => t.date.isBetweenValues(
                proposal.date.subtract(const Duration(days: 1)),
                proposal.date.add(const Duration(days: 2)),
              ),
            ))
            .get();
    final saved = [
      for (final t in transactions)
        if (!ofOrders.contains(t.id) &&
            _isOtherSide(t, proposal, details, accounts))
          t,
    ];

    final candidates = <P2pCandidate>[];
    // The saved ones that are offered with their message
    final told = <String>{};

    for (final p in proposals) {
      if (p.sender == kP2pSender ||
          capturedCurrency(p.currencyId) != details.fiat ||
          !_isSameAmount(p.amount, details.total) ||
          !_isNear(p.date, proposal.date, isFromAi: _isAiMessage(p))) {
        continue;
      }

      final registered = await _registered(p, accounts);
      if (registered.isEmpty) {
        candidates.add(
          P2pCandidate(order: proposal, details: details, bankProposal: p),
        );
        continue;
      }
      // Its money is saved already: it is not added again
      for (final t in saved) {
        if (registered.contains(t.id) && told.add(t.id)) {
          candidates.add(
            P2pCandidate(
              order: proposal,
              details: details,
              bankProposal: p,
              saved: t,
            ),
          );
        }
      }
    }

    return [
      ...candidates,
      for (final t in saved)
        if (!told.contains(t.id))
          P2pCandidate(order: proposal, details: details, saved: t),
    ];
  }

  /// Whether the saved [t] has the money of the bank of the [order], or the
  /// whole exchange written by hand.
  bool _isOtherSide(
    TransactionInDB t,
    PendingImportInDB order,
    P2pOrder details,
    Map<String, AccountInDB> accounts,
  ) {
    if (t.intervalPeriod != null ||
        t.debtId != null ||
        t.status == TransactionStatus.voided ||
        !_isNear(t.date, order.date, isFromAi: _isAiMovement(t))) {
      return false;
    }

    bool isFiat(String? id) => accounts[id]?.currencyId == details.fiat;
    bool isCrypto(String? id) => accounts[id]?.currencyId == 'USD';

    final isBankMoney =
        t.type ==
            (details.isSale
                ? TransactionType.income
                : TransactionType.expense) &&
        isFiat(t.accountID);
    // Or both sides written by hand, with the coins of this order: with or
    // without its commission
    final written = P2pCandidate(order: order, details: details, saved: t);
    final isWholeTransfer =
        t.type == TransactionType.transfer &&
        (details.isSale
            ? isCrypto(t.accountID) && isFiat(t.receivingAccountID)
            : isFiat(t.accountID) && isCrypto(t.receivingAccountID)) &&
        (written.cryptoAmount - details.cryptoAmount).abs() <=
            details.cryptoAmount * 0.02;
    return (isBankMoney || isWholeTransfer) &&
        _isSameAmount(written.fiatAmount, details.total);
  }

  /// The saved transactions that may already have the money of the message [p].
  Future<Set<String>> _registered(
    PendingImportInDB p,
    Map<String, AccountInDB> accounts,
  ) async {
    final learned = await LearnedChoices.instance.load();
    var accountIds = {?p.accountId, ?learned.forPending(p)?.accountId};
    // Without an account, it can be in any of its currency
    if (accountIds.isEmpty) {
      accountIds = {
        for (final a in accounts.values)
          if (a.currencyId == capturedCurrency(p.currencyId)) a.id,
      };
    }

    final found = await DedupeChecker.instance.registeredAs(
      p,
      type: TransactionType.values.firstWhere((t) => t.databaseValue == p.type),
      accountIds: accountIds,
      amount: p.amount,
    );
    return {
      for (final t in found)
        if (t.status != TransactionStatus.voided) t.id,
    };
  }

  /// The orders that can be the other side of the bank movement [proposal].
  Future<List<P2pCandidate>> _orderSide(PendingImportInDB proposal) async {
    // A wider window here too, see [_isNear]
    final orders =
        await (_db.select(_db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.sender.equals(kP2pSender),
                p.status
                    .equals(TransactionProposalStatus.rejected.dbValue)
                    .not(),
                p.date.isBetweenValues(
                  proposal.date.subtract(const Duration(days: 2)),
                  proposal.date.add(const Duration(days: 1)),
                ),
              ]),
            ))
            .get();
    if (orders.isEmpty) return const [];

    final accounts = await _openAccounts();
    final ofBank = await _linked(toOrders: false);
    final ofOrders = await _linked(toOrders: true);
    // Read once, and only if there is an order for this message
    Set<String>? registered;
    final candidates = <P2pCandidate>[];

    for (final order in orders) {
      // The texts of what was decided long ago are not kept
      final details = P2pOrder.tryParse(order.rawText);
      if (details == null) continue;
      final type = details.isSale
          ? TransactionType.income
          : TransactionType.expense;
      if (proposal.type != type.databaseValue ||
          capturedCurrency(proposal.currencyId) != details.fiat ||
          !_isSameAmount(proposal.amount, details.total) ||
          !_isNear(
            proposal.date,
            order.date,
            isFromAi: _isAiMessage(proposal),
          )) {
        continue;
      }

      registered ??= await _registered(proposal, accounts);
      P2pCandidate candidate({
        TransactionInDB? saved,
        bool isOrderSaved = false,
      }) => P2pCandidate(
        order: order,
        details: details,
        bankProposal: proposal,
        saved: saved,
        isOrderSaved: isOrderSaved,
      );

      if (_isToReview(order.status)) {
        if (!details.isDollar) continue;
        if (registered.isEmpty) {
          candidates.add(candidate());
          continue;
        }
        // Its money is saved already: it is not added again
        for (final id in registered.difference(ofOrders)) {
          final t = await _transaction(id);
          if (t != null && _isOtherSide(t, order, details, accounts)) {
            candidates.add(candidate(saved: t));
          }
        }
        continue;
      }

      final saved = await _transaction(order.createdTransactionId);
      if (saved == null) continue;
      if (saved.type == TransactionType.transfer) {
        // It already has the bank money: the message is only added to it, so no
        // other can be in it. The account that was read for the message is just
        // a guess from the name of the bank, it can be another one.
        final bankId = details.isSale
            ? saved.receivingAccountID
            : saved.accountID;
        final bankLeg = details.isSale
            ? saved.valueInDestiny ?? saved.value
            : saved.value;
        if (accounts[bankId]?.currencyId != details.fiat ||
            !_isSameAmount(bankLeg.abs(), proposal.amount) ||
            ofBank.contains(saved.id)) {
          continue;
        }
      } else if (accounts[saved.accountID]?.currencyId != 'USD' ||
          // Turning it into a transfer would add the money a second time
          registered.any((id) => id != saved.id)) {
        continue;
      }
      candidates.add(candidate(saved: saved, isOrderSaved: true));
    }
    return candidates;
  }

  Future<TransactionInDB?> _transaction(String? id) async => id == null
      ? null
      : (_db.select(
          _db.transactions,
        )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<PendingImportInDB?> _proposal(String id) => (_db.select(
    _db.pendingImports,
  )..where((p) => p.id.equals(id))).getSingleOrNull();

  /// The accounts of the coins and of the bank money that a union would use.
  /// Null where only the user knows.
  Future<({String? crypto, String? bank})> accountsFor(P2pCandidate c) async {
    final accounts = await _openAccounts();
    final isSale = c.details.isSale;
    final saved = c.saved;
    final transfer = saved?.type == TransactionType.transfer ? saved : null;
    final order = c.order;
    final isShaped = order.type == TransactionType.transfer.databaseValue;

    final binance = accounts.values
        .where(
          (a) =>
              a.name.trim().toLowerCase() == 'binance' && a.currencyId == 'USD',
        )
        .sortedBy<num>((a) => a.displayOrder)
        .firstOrNull;

    String? first(List<String?> ids, String currency) =>
        ids.firstWhereOrNull((id) => accounts[id]?.currencyId == currency);

    // What the review of the message would show
    final learned = c.bankProposal == null
        ? null
        : (await LearnedChoices.instance.load()).forPending(c.bankProposal!);

    return (
      crypto: first([
        if (isSale) transfer?.accountID else transfer?.receivingAccountID,
        if (c.isOrderSaved && transfer == null) saved!.accountID,
        if (isShaped && !isSale) order.receivingAccountId else order.accountId,
        binance?.id,
      ], 'USD'),
      bank: first([
        // What was saved with the money of the bank is not moved
        if (isSale) transfer?.receivingAccountID else transfer?.accountID,
        if (!c.isOrderSaved) saved?.accountID,
        learned?.accountId,
        c.bankProposal?.accountId,
        if (isShaped)
          if (isSale) order.receivingAccountId else order.accountId,
      ], c.details.fiat),
    );
  }

  /// The account where uniting [c] would add money from before it was opened.
  Future<AccountInDB?> openedAfter(
    P2pCandidate c, {
    required String cryptoAccountId,
    required String bankAccountId,
  }) async {
    final accounts = await _openAccounts();
    // The money of [P2pCandidate.saved] is in its accounts already
    final added = {
      cryptoAccountId,
      bankAccountId,
    }.difference({c.saved?.accountID, c.saved?.receivingAccountID});
    return accountOpenedAfter(c.order, c.date, [
      for (final id in added) ?accounts[id],
    ]);
  }

  /// The date of the transfer of [c] and, if no date serves both accounts, what
  /// to add to their corrections of the balance so that uniting changes neither.
  ///
  /// It is the date of the bank money, unless the last correction of an account
  /// would then add, or stop adding, the money of its side.
  Future<({DateTime date, Map<String, double> shifts})> _dated(
    P2pCandidate c, {
    required String cryptoAccountId,
    required String bankAccountId,
  }) async {
    final isSale = c.details.isSale;
    final saved = c.saved;
    final isWhole = saved?.type == TransactionType.transfer;
    // What each account gets, and when it moved. The bank money moved with its
    // message, also when the order's transfer has it. What is saved has its
    // date, but only the order knows the hour of the coins that an AI wrote
    final sides = [
      (
        account: cryptoAccountId,
        date:
            saved != null &&
                (c.isOrderSaved || isWhole && !_isAiMovement(saved))
            ? saved.date
            : c.order.date,
        money: isSale ? -c.cryptoAmount : c.cryptoAmount,
      ),
      (
        account: bankAccountId,
        date: c.date,
        money: isSale ? c.fiatAmount : -c.fiatAmount,
      ),
    ];

    // From the oldest to the newest: the last one of each account is left
    final last = {
      for (final k in await BalanceCorrectionService.instance.watch([
        cryptoAccountId,
        bankAccountId,
      ]).first)
        k.accountID: k,
    };
    bool isIn(String account, DateTime date) =>
        last[account] != null && !date.isAfter(last[account]!.date);
    bool keeps(DateTime date) =>
        sides.every((s) => isIn(s.account, date) == isIn(s.account, s.date));

    final date =
        [
          c.date,
          sides.first.date,
          // The latest that keeps in a correction what is in it
          ?[
            for (final s in sides)
              if (isIn(s.account, s.date)) last[s.account]!.date,
          ].minOrNull,
        ].firstWhereOrNull(keeps) ??
        c.date;

    return (
      date: date,
      shifts: {
        for (final s in sides)
          if (isIn(s.account, date) != isIn(s.account, s.date))
            last[s.account]!.id: isIn(s.account, date) ? s.money : -s.money,
      },
    );
  }

  /// The transfer that uniting [c] leaves.
  TransactionInDB _transfer(
    P2pCandidate c, {
    required String cryptoAccountId,
    required String bankAccountId,
    required DateTime date,
  }) {
    final isSale = c.details.isSale;
    final saved = c.saved;
    final source = isSale ? cryptoAccountId : bankAccountId;
    final destination = isSale ? bankAccountId : cryptoAccountId;
    final amount = isSale ? c.cryptoAmount : c.fiatAmount;
    final arrives = isSale ? c.fiatAmount : c.cryptoAmount;

    final ref = c.order.bankRef?.split('@').first;
    var notes = saved?.notes ?? '';
    if (!notes.contains('ref=$ref')) {
      // First the one of Binance: it is recognized by how the notes start
      notes = [importNotes(c.order), if (notes.isNotEmpty) notes].join(' | ');
    }
    if (c.bankProposal case final bank?) {
      final bankNotes = importNotes(bank);
      if (!notes.contains(bankNotes)) notes = '$notes | $bankNotes';
    }
    final title =
        saved?.title ??
        c.order.counterpartyName ??
        c.bankProposal?.counterpartyName;

    if (saved == null) {
      return importedTransaction(
        type: TransactionType.transfer,
        accountId: source,
        amount: amount,
        date: date,
        title: title,
        notes: notes,
        receivingAccountId: destination,
        valueInDestiny: arrives,
      );
    }

    return saved.copyWith(
      type: TransactionType.transfer,
      date: date,
      accountID: source,
      receivingAccountID: Value(destination),
      value: amount,
      valueInDestiny: Value(arrives),
      categoryID: const Value(null),
      exchangeRateApplied: const Value(null),
      exchangeRateSource: const Value(null),
      title: Value(title),
      notes: Value(notes),
      modifiedAt: Value(DateTime.now()),
    );
  }

  /// Unites [c] into one transfer: the transaction already saved is turned into
  /// it, so nothing is counted twice.
  ///
  /// Returns null, without changes, if something changed since it was offered.
  Future<P2pJoin?> join(
    P2pCandidate c, {
    required String cryptoAccountId,
    required String bankAccountId,
  }) => _db.transaction(() async {
    final order = await _proposal(c.order.id);
    final bank = c.bankProposal == null
        ? null
        : await _proposal(c.bankProposal!.id);
    final saved = await _transaction(c.saved?.id);
    if (order == null ||
        order.status != c.order.status ||
        order.createdTransactionId != c.order.createdTransactionId ||
        c.bankProposal != null && !_isToReview(bank?.status) ||
        saved != c.saved) {
      return null;
    }

    final (:date, :shifts) = await _dated(
      c,
      cryptoAccountId: cryptoAccountId,
      bankAccountId: bankAccountId,
    );
    final transfer = _transfer(
      c,
      cryptoAccountId: cryptoAccountId,
      bankAccountId: bankAccountId,
      date: date,
    );
    await keepingBinanceBalance(
      order,
      {cryptoAccountId, bankAccountId},
      () async {
        final service = TransactionService.instance;
        saved == null
            ? await service.insertTransaction(transfer)
            : await service.updateTransaction(transfer);
        for (final MapEntry(:key, :value) in shifts.entries) {
          await BalanceCorrectionService.instance.shift(key, value);
        }
      },
    );

    for (final proposal in [order, ?bank]) {
      if (!_isToReview(proposal.status)) continue;
      await _service.review(proposal.id, TransactionProposalStatus.confirmed);
      await _service.updatePendingImportStatus(
        proposal.id,
        TransactionProposalStatus.confirmed,
        createdTransactionId: transfer.id,
      );
    }

    return P2pJoin._(
      (await _transaction(transfer.id))!,
      order,
      bank,
      saved,
      shifts,
    );
  });

  /// Leaves everything as before [join]. Returns false, without changes, if the
  /// transfer was changed or removed in the meantime.
  Future<bool> undo(P2pJoin join) => _db.transaction(() async {
    final transfer = join.transfer;
    if (await _transaction(transfer.id) != transfer) return false;

    // First: removing the transaction empties the links of the proposals
    for (final before in [join._order, ?join._bankProposal]) {
      if (!_isToReview(before.status)) continue;
      await _service.revertReview(
        before.id,
        from: TransactionProposalStatus.confirmed,
        to: TransactionProposalStatus.fromDbValue(before.status),
        createdTransactionId: transfer.id,
      );
    }

    await keepingBinanceBalance(
      join._order,
      {transfer.accountID, ?transfer.receivingAccountID},
      () async {
        final service = TransactionService.instance;
        final before = join._savedBefore;
        before == null
            ? await service.deleteTransaction(transfer.id)
            : await service.updateTransaction(before);
        for (final MapEntry(:key, :value) in join._shifted.entries) {
          await BalanceCorrectionService.instance.shift(key, -value);
        }
      },
    );
    return true;
  });
}
