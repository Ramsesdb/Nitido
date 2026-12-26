import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';

enum DedupeResult {
  /// Never seen before.
  unique,

  /// It looks like something that is already in the app, but it could be
  /// another movement: the user has to decide.
  suspicious,

  /// The very same movement, so it can be dropped.
  duplicate,
}

/// Looks for a [TransactionProposal] among the transactions and the proposals
/// that are already in the app.
///
/// Only the same reference (or the same text) for the same movement is a sure
/// [DedupeResult.duplicate]. Anything else that matches is only
/// [DedupeResult.suspicious], since nothing that could be real can be dropped
/// without telling the user.
class DedupeChecker {
  final AppDB db;
  final PendingImportService pendingImportService;

  DedupeChecker._({required this.db, required this.pendingImportService});

  static final DedupeChecker instance = DedupeChecker._(
    db: AppDB.instance,
    pendingImportService: PendingImportService.instance,
  );

  /// For testing: create an instance with a custom [AppDB] and [PendingImportService].
  DedupeChecker.forTesting({
    required this.db,
    required this.pendingImportService,
  });

  Future<DedupeResult> check(TransactionProposal proposal) async {
    final ref = proposal.bankRef;

    if (ref != null && ref.isNotEmpty) {
      // One P2P order is one movement, however it was proposed or saved
      if (proposal.sender == kP2pSender && await _hasOrder(ref)) {
        return DedupeResult.duplicate;
      }

      final byRef = await _checkReference(proposal, ref);
      if (byRef != DedupeResult.unique) return byRef;
    } else if (await _hasSameText(proposal)) {
      return DedupeResult.duplicate;
    }

    if (await _isInOtherChannel(proposal) ||
        await _isLikePendingImport(proposal) ||
        await _isLikeTransaction(proposal) ||
        await _hasMoneyOfOrder(proposal)) {
      return DedupeResult.suspicious;
    }

    return DedupeResult.unique;
  }

  /// The banks use the same reference again after a while, sooner if it is short
  /// (the ones of the points of sale have four digits, and they may even be the
  /// number of the terminal). The orders of Binance are never repeated, whatever
  /// the account where they were saved.
  Future<DedupeResult> _checkReference(
    TransactionProposal proposal,
    String ref,
  ) async {
    final isBinance = proposal.channel == CaptureChannel.api;
    final isShort = !isBinance && ref.replaceAll('#', '').length <= 6;
    final window = Duration(days: isShort ? 1 : 30);

    final imports =
        await (db.select(db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.bankRef.equals(ref) | p.bankRef.like('$ref@%'),
                p.type.equals(proposal.type.databaseValue),
                p.date.isBetweenValues(
                  proposal.date.subtract(window),
                  proposal.date.add(window),
                ),
              ]),
            ))
            .get();

    final transactions = await _transactionsAround(
      proposal,
      window,
      withNotes: 'ref=$ref',
    );
    final notesRef = _notesRef(ref);

    final withRef = [
      for (final p in imports)
        (amount: p.amount, date: p.date, accountId: p.accountId),
      for (final t in transactions)
        if (notesRef.hasMatch(t.notes ?? ''))
          (amount: t.amount, date: t.date, accountId: t.accountId),
    ];

    var result = DedupeResult.unique;
    for (final other in withRef) {
      final isSameAccount =
          isBinance ||
          proposal.accountId == null ||
          other.accountId == null ||
          other.accountId == proposal.accountId;
      final isSameAmount = _sameAmount(other.amount, proposal.amount);
      final isSameTime =
          other.date.difference(proposal.date).abs() <
          const Duration(minutes: 1);

      if (isSameAccount && isSameAmount && (!isShort || isSameTime)) {
        return DedupeResult.duplicate;
      }

      // A long reference is hardly a coincidence: maybe the user corrected the
      // amount, or the account is another one now
      if (!isShort || (isSameAccount && isSameAmount)) {
        result = DedupeResult.suspicious;
      }
    }
    return result;
  }

  static RegExp _notesRef(String ref) =>
      RegExp('ref=${RegExp.escape(ref)}(?![0-9A-Za-z])');

  Future<bool> _hasOrder(String orderNumber) async {
    final imports =
        await (db.select(db.pendingImports)
              ..where(
                (p) => buildDriftExpr([
                  p.sender.equals(kP2pSender),
                  p.bankRef.equals(orderNumber) |
                      p.bankRef.like('$orderNumber@%'),
                ]),
              )
              ..limit(1))
            .get();
    if (imports.isNotEmpty) return true;

    final saved = await (db.select(
      db.transactions,
    )..where((t) => t.notes.contains('ref=$orderNumber'))).get();
    final notesRef = _notesRef(orderNumber);
    return saved.any((t) => notesRef.hasMatch(t.notes ?? ''));
  }

  /// The same event delivered again.
  Future<bool> _hasSameText(TransactionProposal proposal) async =>
      (await (db.select(db.pendingImports)
                ..where(
                  (p) => buildDriftExpr([
                    p.rawText.equals(proposal.rawText),
                    p.date.equals(proposal.date),
                    if (proposal.sender != null)
                      p.sender.equals(proposal.sender!),
                  ]),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  static CaptureChannel? _otherMessage(CaptureChannel channel) =>
      switch (channel) {
        CaptureChannel.sms => CaptureChannel.notification,
        CaptureChannel.notification => CaptureChannel.sms,
        _ => null,
      };

  /// Whether they can be the SMS and the notification of the same payment,
  /// whatever the account of each one.
  static bool areTwoMessages(PendingImportInDB a, PendingImportInDB b) =>
      _otherMessage(CaptureChannel.fromDbValue(a.channel))?.dbValue ==
          b.channel &&
      a.type == b.type &&
      a.currencyId == b.currencyId &&
      _sameAmount(a.amount, b.amount) &&
      bankTag(a.sender) == bankTag(b.sender) &&
      a.date.difference(b.date).abs() <= _messageWindow;

  /// The time between the dates of two records of the same message.
  static const _messageWindow = Duration(hours: 4);

  /// The SMS and the notification of one payment carry different references.
  Future<bool> _isInOtherChannel(TransactionProposal proposal) async {
    final other = _otherMessage(proposal.channel);

    return other != null &&
        await _hasPendingImport(
          proposal,
          const Duration(minutes: 10),
          (p) => p.channel.equals(other.dbValue),
        );
  }

  /// Without a reference, the same amount in a few hours is the only clue.
  Future<bool> _isLikePendingImport(TransactionProposal proposal) async =>
      (proposal.bankRef ?? '').isEmpty &&
      await _hasPendingImport(proposal, const Duration(hours: 4), (p) {
        final counterparty = proposal.counterpartyName;

        return buildDriftExpr([
          if (proposal.accountId == null && proposal.sender != null)
            p.sender.equals(proposal.sender!),
          if (counterparty != null)
            p.counterpartyName.isNull() |
                p.counterpartyName.lower().equals(counterparty.toLowerCase()),
        ]);
      });

  Future<bool> _hasPendingImport(
    TransactionProposal proposal,
    Duration window,
    Expression<bool> Function(PendingImports p) filter,
  ) async {
    final rows =
        await (db.select(db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.type.equals(proposal.type.databaseValue),
                p.currencyId.equals(proposal.currencyId),
                p.date.isBetweenValues(
                  proposal.date.subtract(window),
                  proposal.date.add(window),
                ),
                if (proposal.accountId != null)
                  p.accountId.equals(proposal.accountId!) |
                      p.accountId.isNull(),
                filter(p),
              ]),
            ))
            .get();

    return rows.any((p) => _sameAmount(p.amount, proposal.amount));
  }

  /// A transaction that the user wrote by hand has no reference.
  ///
  /// When the proposal has one, the amount alone is only enough for Binance, that
  /// reports movements of several days ago, and for the transfers that were
  /// saved from the other account or united with another message.
  Future<bool> _isLikeTransaction(TransactionProposal proposal) async {
    final isBinance = proposal.channel == CaptureChannel.api;
    final hasRef = (proposal.bankRef ?? '').isNotEmpty;
    final ref = proposal.bankRef?.split('@').first;

    final transactions = await _transactionsAround(
      proposal,
      Duration(hours: isBinance ? 24 : 4),
    );

    return transactions.any((t) {
      if (!isBinance &&
          hasRef &&
          (!t.isIncomingTransfer && !t.isBinanceTransfer ||
              _namesAnother(t.notes, proposal.channel, ref))) {
        return false;
      }

      // The one of another movement of Binance
      if (isBinance && (t.notes ?? '').startsWith('[auto:api:')) return false;

      // What arrives may have lost a small fee on the way
      final tolerance = isBinance && t.isIncomingTransfer ? 1.0 : 0.01;
      return (t.amount - proposal.amount).abs() < tolerance;
    });
  }

  /// The money of the bank of a P2P order may be saved already, by hand or from
  /// its message: what a sale brings, or what pays a purchase.
  Future<bool> _hasMoneyOfOrder(TransactionProposal proposal) async {
    if (proposal.sender != kP2pSender) return false;
    final order = P2pOrder.tryParse(proposal.rawText);
    if (order == null) return false;

    final known = order.isSale
        ? proposal.receivingAccountId
        : proposal.accountId;
    // Without the account of the bank, any of its currency
    final accountIds = known != null
        ? [known]
        : [
            for (final a in await db.select(db.accounts).get())
              if (a.currencyId == order.fiat) a.id,
          ];

    const window = Duration(hours: 24);
    final rows =
        await (db.select(db.transactions)..where(
              (t) => t.date.isBetweenValues(
                proposal.date.subtract(window),
                proposal.date.add(window),
              ),
            ))
            .get();

    // What has the notes of Binance is of another movement of it
    return rows.any(
      (t) =>
          !(t.notes ?? '').startsWith('[auto:api:') &&
          _moves(t, order.isSale, accountIds, order.total),
    );
  }

  /// The transactions that may already have the movement of [pending], for what
  /// is saved or united without comparing one by one. Stricter than [check]: any
  /// movement of [accountIds] with the same money around that time, unless it
  /// has another reference of the same channel, and the one saved from the other
  /// message of the payment, whatever its account.
  Future<List<TransactionInDB>> registeredAs(
    PendingImportInDB pending, {
    required TransactionType type,
    required Set<String> accountIds,
    required double amount,
    String? receivingAccountId,
    double? valueInDestiny,
  }) async {
    // What the user wrote by hand may have only the day right
    const manualWindow = Duration(hours: 24);
    final channel = CaptureChannel.fromDbValue(pending.channel);
    final window = channel == CaptureChannel.api
        ? manualWindow
        : _messageWindow;
    final date = pending.date;
    final ref = pending.bankRef?.split('@').first;
    final involved = [...accountIds, ?receivingAccountId];
    final ofOtherMessage = await _savedFromOtherMessage(pending);

    final rows =
        await (db.select(db.transactions)..where(
              (t) => buildDriftExpr([
                t.accountID.isIn(involved) |
                    t.receivingAccountID.isIn(involved) |
                    t.id.isIn(ofOtherMessage),
                t.date.isBetweenValues(
                  date.subtract(manualWindow),
                  date.add(manualWindow),
                ),
              ]),
            ))
            .get();

    bool isSameMoney(TransactionInDB t) => switch (type) {
      TransactionType.expense => _moves(t, false, accountIds, amount),
      TransactionType.income => _moves(t, true, accountIds, amount),
      TransactionType.transfer =>
        _moves(t, false, accountIds, amount) ||
            valueInDestiny != null &&
                _moves(t, true, [?receivingAccountId], valueInDestiny),
    };

    return rows.where((t) {
      if (ofOtherMessage.contains(t.id)) return true;
      if (!isSameMoney(t)) return false;

      final notes = t.notes ?? '';
      // Only the ones of the auto-import tell their movement apart
      if (!notes.startsWith('[auto:')) return true;

      if (_namesAnother(notes, channel, ref)) return false;
      return t.date.difference(date).abs() <= window;
    }).toList();
  }

  /// Whether [t] takes [amount] out of one of [accountIds] or, if [isIncome],
  /// brings it into one of them.
  static bool _moves(
    TransactionInDB t,
    bool isIncome,
    Iterable<String> accountIds,
    double amount,
  ) {
    final isTransfer = t.type == TransactionType.transfer;

    if (!isIncome) {
      return t.type != TransactionType.income &&
          accountIds.contains(t.accountID) &&
          _sameAmount(t.value.abs(), amount);
    }
    return isTransfer
        ? accountIds.contains(t.receivingAccountID) &&
              _sameAmount(t.valueInDestiny ?? t.value, amount)
        : t.type == TransactionType.income &&
              accountIds.contains(t.accountID) &&
              _sameAmount(t.value, amount);
  }

  /// The transactions saved from the SMS of the payment of a notification, or
  /// the other way around.
  Future<Set<String>> _savedFromOtherMessage(PendingImportInDB pending) async {
    final channel = CaptureChannel.fromDbValue(pending.channel);
    if (_otherMessage(channel) == null) return const {};

    final rows =
        await (db.select(db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.createdTransactionId.isNotNull(),
                p.date.isBetweenValues(
                  pending.date.subtract(_messageWindow),
                  pending.date.add(_messageWindow),
                ),
              ]),
            ))
            .get();

    return {
      for (final p in rows)
        if (areTwoMessages(pending, p)) p.createdTransactionId!,
    };
  }

  /// The channel and the reference of `importNotes`.
  static final _autoRef = RegExp(r'\[auto:([a-z_]+):[^\]]*\] ref=([^\s|]+)');

  /// Whether the [notes] name messages of [channel] and none is the one of
  /// [ref]: it is another movement. A transfer that unites two names both.
  static bool _namesAnother(
    String? notes,
    CaptureChannel channel,
    String? ref,
  ) {
    final refs = [
      for (final m in _autoRef.allMatches(notes ?? ''))
        if (m[1] == channel.dbValue && m[2] != '-') m[2],
    ];
    return ref != null && refs.isNotEmpty && !refs.contains(ref);
  }

  /// The transactions of the account of the [proposal] that move the money in
  /// the same direction, with the amount in the currency of that account.
  ///
  /// With [withNotes], the ones of any account whose notes have that text.
  Future<
    List<
      ({
        String? accountId,
        double amount,
        DateTime date,
        String? notes,
        bool isIncomingTransfer,
        bool isBinanceTransfer,
      })
    >
  >
  _transactionsAround(
    TransactionProposal proposal,
    Duration window, {
    String? withNotes,
  }) async {
    final accountId = withNotes == null ? proposal.accountId : null;
    if (accountId == null && withNotes == null) return const [];

    final isIncome = proposal.type == TransactionType.income;
    // It can also have been saved only as the expense of the account
    final isTransferProposal = proposal.type == TransactionType.transfer;

    final rows =
        await (db.select(db.transactions)..where((t) {
              final isTransfer = t.type.equalsValue(TransactionType.transfer);

              // The money leaves the account of a transfer, and it arrives to
              // the receiving one
              final transferAccount = isIncome
                  ? t.receivingAccountID
                  : t.accountID;

              return buildDriftExpr([
                if (isTransferProposal && accountId != null) ...[
                  isTransfer | t.type.equalsValue(TransactionType.expense),
                  t.accountID.equals(accountId),
                ] else ...[
                  t.type.equalsValue(proposal.type) |
                      (accountId == null
                          ? isTransfer
                          : isTransfer & transferAccount.equals(accountId)),
                  if (accountId != null)
                    isTransfer | t.accountID.equals(accountId),
                ],
                t.date.isBetweenValues(
                  proposal.date.subtract(window),
                  proposal.date.add(window),
                ),
                if (withNotes != null) t.notes.contains(withNotes),
              ]);
            }))
            .get();

    return [
      for (final t in rows)
        (
          accountId: isIncome && t.type == TransactionType.transfer
              ? t.receivingAccountID
              : t.accountID,
          date: t.date,
          amount: (isIncome ? t.valueInDestiny ?? t.value : t.value).abs(),
          notes: t.notes,
          isIncomingTransfer: isIncome && t.type == TransactionType.transfer,
          isBinanceTransfer:
              t.type == TransactionType.transfer &&
              (t.notes ?? '').startsWith('[auto:api:'),
        ),
    ];
  }

  static bool _sameAmount(double a, double b) => (a - b).abs() < 0.01;
}
