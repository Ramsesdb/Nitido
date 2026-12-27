import 'package:collection/collection.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/profiles/bank_profiles_registry.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';
import 'package:nitido/core/services/auto_import/review/p2p_union.dart';

/// Why a proposal of a batch is left to be reviewed one by one.
enum SkipReason {
  alreadyReviewed,
  possibleDuplicate,
  p2p,
  noAmount,
  lowConfidence,
  noAccount,
  noCategory,
  noRate,
  noDestination,
  otherCurrency,
  beforeOpening,
}

/// A proposal that can be saved without looking at it.
class PlannedImport {
  PlannedImport({
    required this.pending,
    required this.type,
    required this.account,
    required this.amount,
    this.categoryId,
    this.categoryName,
    this.destination,
    this.valueInDestiny,
  });

  final PendingImportInDB pending;
  final TransactionType type;
  final AccountInDB account;

  /// In the currency of the account.
  final double amount;
  final String? categoryId;
  final String? categoryName;

  /// Where a transfer goes, and how much arrives there.
  final AccountInDB? destination;
  final double? valueInDestiny;

  /// Whether [amount] was converted to the currency of the account.
  bool get isConverted =>
      capturedCurrency(pending.currencyId) != account.currencyId;
}

class BatchPlan {
  BatchPlan(this.ready, this.skipped, {this.included = 0});

  final List<PlannedImport> ready;

  /// How many of [ready] do not change any balance: the accounts were
  /// corrected after them.
  final int included;

  /// How many are left out for each reason.
  final Map<SkipReason, int> skipped;
}

/// A transaction saved by [BatchReview.confirm], with the proposal it came from.
typedef SavedImport = ({
  PendingImportInDB pending,
  TransactionInDB transaction,
});

/// Confirms or discards many proposals at once.
///
/// Only what needs no decision is confirmed: the rest stays to be reviewed.
class BatchReview {
  BatchReview._();
  static final BatchReview instance = BatchReview._();

  /// Below this, part of the reading is a guess: the type, or even that it is a
  /// movement at all (see `MovementText`). It has to be looked at.
  static const _minConfidence = 0.75;

  AppDB get _db => AppDB.instance;
  PendingImportService get _pending => PendingImportService.instance;

  Future<List<PendingImportInDB>> _rows(Iterable<String> ids) async {
    final rows = await (_db.select(
      _db.pendingImports,
    )..where((p) => p.id.isIn(ids))).get();
    return rows.sortedBy((p) => p.date);
  }

  /// What [confirm] would save from the proposals [ids], and why the rest can
  /// not be saved.
  Future<BatchPlan> plan(Iterable<String> ids) async {
    final rows = await _rows(ids);
    final learned = await LearnedChoices.instance.load();
    final rates = await ExchangeRateService.instance.watchRates().first;
    final withUnion = await P2pUnion.instance.withCandidates(rows);
    final accounts = {
      for (final a in await (_db.select(
        _db.accounts,
      )..where((a) => a.closingDate.isNull())).get())
        // What can not be shown now is not saved without looking
        if (!HiddenModeService.instance.isHidden(a)) a.id: a,
    };
    final categoryNames = {
      for (final c in await _db.select(_db.categories).get()) c.id: c.name,
    };

    final ready = <PlannedImport>[];
    final skipped = <SkipReason, int>{};

    for (final p in rows) {
      final reason = await () async {
        if (p.status == TransactionProposalStatus.duplicate.dbValue) {
          return SkipReason.possibleDuplicate;
        }
        if (p.status != TransactionProposalStatus.pending.dbValue) {
          return SkipReason.alreadyReviewed;
        }

        final type = TransactionType.values.firstWhere(
          (t) => t.databaseValue == p.type,
        );
        // Also the orders proposed as an expense by older versions
        if (withUnion.contains(p.id) ||
            p.sender == kP2pSender && type != TransactionType.transfer) {
          return SkipReason.p2p;
        }
        if (!(p.amount > 0) || !p.amount.isFinite) return SkipReason.noAmount;
        if (p.confidence < _minConfidence || !await _isStillRead(p)) {
          return SkipReason.lowConfidence;
        }

        final choice = learned.forPending(p);
        final account = accounts[choice?.accountId ?? p.accountId];
        if (account == null) return SkipReason.noAccount;

        final isFromAi = p.channel == CaptureChannel.ai.dbValue;
        var amount = p.amount;
        final currency = capturedCurrency(p.currencyId);
        if (currency != account.currencyId) {
          // What an AI wrote is not converted without looking
          if (isFromAi) return SkipReason.otherCurrency;

          final converted = type == TransactionType.transfer
              ? null
              : rates.convert(
                  p.amount,
                  from: currency,
                  to: account.currencyId,
                  date: p.date,
                  source: appStateSettings[SettingKey.preferredRateSource],
                );
          if (converted == null) return SkipReason.noRate;
          amount = (converted * 100).roundToDouble() / 100;
          if (amount <= 0) return SkipReason.noRate;
        }

        String? categoryId;
        AccountInDB? destination;
        if (type == TransactionType.transfer) {
          destination = accounts[p.receivingAccountId];
          final order = p.sender == kP2pSender
              ? P2pOrder.tryParse(p.rawText)
              : null;
          final destinationCurrency = order == null
              ? null
              : order.isSale
              ? order.fiat
              : 'USD';
          if (destination == null ||
              destination.id == account.id ||
              !((p.valueInDestiny ?? 0) > 0) ||
              destinationCurrency != null &&
                  destination.currencyId != destinationCurrency) {
            return SkipReason.noDestination;
          }
        } else {
          categoryId = choice?.categoryId ?? _chosen(p.proposedCategoryId);
          final category = learned.categories[categoryId];
          if (!(category?.matchWithTransactionType(type) ?? false)) {
            return SkipReason.noCategory;
          }
        }
        // What moved before the account was opened is already in its balance
        if (await accountOpenedAfter(p, p.date, [account, ?destination]) !=
            null) {
          return SkipReason.beforeOpening;
        }

        final item = PlannedImport(
          pending: p,
          type: type,
          account: account,
          amount: amount,
          categoryId: categoryId,
          categoryName: categoryNames[categoryId],
          destination: destination,
          valueInDestiny: destination == null ? null : p.valueInDestiny,
        );

        final registered = await DedupeChecker.instance.registeredAs(
          p,
          type: type,
          // What was written by hand can be in either of them
          accountIds: {account.id, ?p.accountId},
          amount: amount,
          receivingAccountId: destination?.id,
          valueInDestiny: item.valueInDestiny,
        );
        if (registered.isNotEmpty || _isLikeAny(item, ready)) {
          return SkipReason.possibleDuplicate;
        }

        ready.add(item);
        return null;
      }();

      if (reason != null) skipped[reason] = (skipped[reason] ?? 0) + 1;
    }

    final corrections = await BalanceCorrectionService.instance.watch().first;
    final included = ready
        .where(
          (item) => [item.account, ?item.destination].every(
            (a) => isInCorrectedBalance(corrections, a.id, item.pending.date),
          ),
        )
        .length;

    return BatchPlan(ready, skipped, included: included);
  }

  /// Whether the parser of the bank reads the message of [p] as it was kept, and
  /// is sure of it. The older versions were as sure of what they guessed: an
  /// income as an expense, a rejected payment or the balance as the amount.
  static Future<bool> _isStillRead(PendingImportInDB p) async {
    final profile = bankProfilesRegistry.firstWhereOrNull(
      (profile) =>
          profile.channel != CaptureChannel.api &&
          profile.channel.dbValue == p.channel &&
          profile.knownSenders.contains(p.sender),
    );
    if (profile == null) return true;

    final read = (await profile.tryParseWithDetails(
      RawCaptureEvent(
        rawText: p.rawText,
        sender: p.sender!,
        receivedAt: p.date,
        channel: profile.channel,
      ),
      accountId: null,
    )).transaction;

    return read != null &&
        read.confidence >= _minConfidence &&
        read.type.databaseValue == p.type &&
        read.currencyId == p.currencyId &&
        (read.amount - p.amount).abs() < 0.01;
  }

  /// The neutral category means that nobody chose one.
  static String? _chosen(String? categoryId) =>
      categoryId == kFallbackExpenseCategoryId ||
          categoryId == kFallbackIncomeCategoryId
      ? null
      : categoryId;

  /// The same payment can arrive by SMS and by notification, and each message
  /// may go to its own account: what is learned is kept by sender.
  static bool _isLikeAny(PlannedImport item, List<PlannedImport> others) =>
      others.any(
        (other) =>
            DedupeChecker.areTwoMessages(other.pending, item.pending) ||
            other.account.id == item.account.id &&
                other.type == item.type &&
                (other.amount - item.amount).abs() < 0.01 &&
                other.pending.date.difference(item.pending.date).abs() <=
                    const Duration(hours: 4) &&
                (other.pending.channel != item.pending.channel ||
                    other.pending.bankRef == null ||
                    item.pending.bankRef == null),
      );

  /// Saves the [items] that are still waiting, all of them or, if something
  /// fails, none.
  Future<List<SavedImport>> confirm(List<PlannedImport> items) =>
      _db.transaction(() async {
        final saved = <SavedImport>[];
        for (final item in items) {
          final current = await (_db.select(
            _db.pendingImports,
          )..where((p) => p.id.equals(item.pending.id))).getSingleOrNull();
          // The user may have decided about it in the meantime
          if (current?.status != TransactionProposalStatus.pending.dbValue) {
            continue;
          }

          final transaction = importedTransaction(
            type: item.type,
            accountId: item.account.id,
            amount: item.amount,
            date: current!.date,
            title: current.counterpartyName,
            notes: importNotes(current),
            categoryId: item.categoryId,
            receivingAccountId: item.destination?.id,
            valueInDestiny: item.valueInDestiny,
          );
          if (await saveImported(current, transaction)) {
            saved.add((pending: current, transaction: transaction));
          }
        }
        return saved;
      });

  /// Removes what [confirm] saved, and leaves the proposals waiting again.
  /// Returns how many were undone.
  Future<int> undoConfirm(List<SavedImport> saved) => _db.transaction(() async {
    var undone = 0;
    for (final (:pending, :transaction) in saved.reversed) {
      // First: removing the transaction empties the link of the proposal
      final isReverted = await _pending.revertReview(
        pending.id,
        from: TransactionProposalStatus.confirmed,
        to: TransactionProposalStatus.pending,
        createdTransactionId: transaction.id,
      );
      if (!isReverted) continue;

      await keepingBinanceBalance(
        pending,
        {transaction.accountID, ?transaction.receivingAccountID},
        () => TransactionService.instance.deleteTransaction(transaction.id),
      );
      undone++;
    }
    return undone;
  });

  /// Rejects the proposals [ids] that are still waiting, possible duplicates
  /// included. Returns them as they were. They are not proposed again.
  Future<List<PendingImportInDB>> discard(Iterable<String> ids) =>
      _db.transaction(() async {
        final discarded = <PendingImportInDB>[];
        for (final p in await _rows(ids)) {
          if (await _pending.review(p.id, TransactionProposalStatus.rejected)) {
            discarded.add(p);
          }
        }
        return discarded;
      });

  Future<void> undoDiscard(List<PendingImportInDB> discarded) =>
      _db.transaction(() async {
        for (final p in discarded) {
          await _pending.revertReview(
            p.id,
            from: TransactionProposalStatus.rejected,
            to: TransactionProposalStatus.fromDbValue(p.status),
          );
        }
      });

  /// The ones waiting for the user with a movement before the day of [date].
  Future<List<String>> toReviewBefore(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final rows =
        await (_db.select(_db.pendingImports)..where(
              (p) => buildDriftExpr([
                p.status.isIn([
                  TransactionProposalStatus.pending.dbValue,
                  TransactionProposalStatus.duplicate.dbValue,
                ]),
              ]),
            ))
            .get();
    return [
      for (final p in rows)
        if (p.date.isBefore(start)) p.id,
    ];
  }
}
