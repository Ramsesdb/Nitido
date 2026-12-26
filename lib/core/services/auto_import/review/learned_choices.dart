import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';

/// What the user did the last times with the same payee. Each part is null when
/// there is nothing reliable.
typedef LearnedChoice = ({String? categoryId, String? accountId});

/// Remembers how the user has confirmed the movements of each payee, to propose
/// the same the next time.
///
/// Nothing is stored about it: it is read from the confirmed proposals and the
/// transactions that were saved from them, so the last decision wins, later
/// edits of the category included, and nothing leaves the phone. Only what the
/// user asked to forget is kept, in [AppDataKey.forgottenChoices].
///
/// A category that an AI wrote and was saved as it was is not a decision of the
/// same weight: it does not replace one that the user chose.
class LearnedChoices {
  LearnedChoices(this.db);

  static final LearnedChoices instance = LearnedChoices(AppDB.instance);

  final AppDB db;

  /// The same payee is written in many ways: "Farmatodo, C.A.", "FARMATODO CA".
  static String? normalizedPayee(String? name) {
    final normalized = (name ?? '')
        .toLowerCase()
        .replaceAllMapped(_accented, (m) => _plain[m[0]]!)
        .replaceAll('.', '')
        .replaceAll(RegExp(r'[^a-z0-9@]+'), ' ')
        .trim();
    return normalized.isEmpty ? null : normalized;
  }

  static final _accented = RegExp('[áàäâãéèëêíìïîóòöôõúùüûñç]');
  static const _plain = {
    'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'è': 'e',
    'ë': 'e', 'ê': 'e', 'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i', 'ó': 'o',
    'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ù': 'u', 'ü': 'u',
    'û': 'u', 'ñ': 'n', 'ç': 'c', //
  };

  static String? _key(TransactionType type, String? counterparty) {
    final payee = normalizedPayee(counterparty);
    return payee == null ? null : '${type.databaseValue}|$payee';
  }

  /// Everything learned until now. Load it once for many proposals.
  Future<LearnedIndex> load() async {
    final rows =
        await (db.select(db.pendingImports).join([
              innerJoin(
                db.transactions,
                db.transactions.id.equalsExp(
                  db.pendingImports.createdTransactionId,
                ),
              ),
            ])..where(
              buildDriftExpr([
                db.pendingImports.status.equals(
                  TransactionProposalStatus.confirmed.dbValue,
                ),
                db.pendingImports.counterpartyName.isNotNull(),
              ]),
            ))
            .get();

    final forgotten = await _forgotten();
    final history = <String, List<_Decision>>{};

    for (final row in rows) {
      final proposal = row.readTable(db.pendingImports);
      final transaction = row.readTable(db.transactions);
      // Not what was captured: e.g. it was turned into a transfer
      if (transaction.type.databaseValue != proposal.type) continue;
      if (transaction.type == TransactionType.transfer) continue;

      final key = _key(transaction.type, proposal.counterpartyName);
      if (key == null) continue;
      final forgottenAt = forgotten[key];
      if (forgottenAt != null &&
          transaction.createdAt.millisecondsSinceEpoch <= forgottenAt) {
        continue;
      }

      history
          .putIfAbsent(key, () => [])
          .add(
            _Decision(
              categoryId: transaction.categoryID,
              isFromAi:
                  proposal.channel == CaptureChannel.ai.dbValue &&
                  proposal.proposedCategoryId == transaction.categoryID,
              accountId: transaction.accountID,
              sender: proposal.sender,
              currencyId: capturedCurrency(proposal.currencyId),
              savedAt: transaction.createdAt,
            ),
          );
    }
    for (final decisions in history.values) {
      decisions.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    }

    final categories = {
      for (final c in await db.select(db.categories).get()) c.id: c,
    };

    return LearnedIndex._(
      history,
      categories: {
        // Subcategories have the type of their parent
        for (final c in categories.values)
          c.id: ?c.type ?? categories[c.parentCategoryID]?.type,
      },
      accounts: {
        for (final a in await (db.select(
          db.accounts,
        )..where((a) => a.closingDate.isNull())).get())
          // The ones that can not be shown now are not proposed
          if (!HiddenModeService.instance.isHidden(a)) a.id: a.currencyId,
      },
    );
  }

  /// The choices made until now for [counterparty] are not proposed anymore.
  Future<void> forget(TransactionType type, String counterparty) async {
    final key = _key(type, counterparty);
    if (key == null) return;

    await db.transaction(() async {
      final forgotten = await _forgotten();
      forgotten[key] = DateTime.now().millisecondsSinceEpoch;
      await db
          .into(db.appData)
          .insertOnConflictUpdate(
            AppDataData(
              appDataKey: AppDataKey.forgottenChoices,
              appDataValue: jsonEncode(forgotten),
            ),
          );
    });
  }

  Future<Map<String, int>> _forgotten() async {
    final row =
        await (db.select(db.appData)..where(
              (t) => t.appDataKey.equalsValue(AppDataKey.forgottenChoices),
            ))
            .getSingleOrNull();

    return Map<String, int>.from(
      jsonDecode(row?.appDataValue ?? '{}') as Map<String, dynamic>,
    );
  }
}

/// The decisions of the user for each payee, the latest first.
class LearnedIndex {
  LearnedIndex._(
    this._history, {
    required this.categories,
    required this.accounts,
  });

  final Map<String, List<_Decision>> _history;

  /// The type of every category.
  final Map<String, CategoryType> categories;

  /// The currency of every open account that can be shown.
  final Map<String, String> accounts;

  /// [find] for a movement of the inbox.
  ///
  /// What an AI wrote wins over what was learned, and its account is never
  /// guessed: it may have named one that the app does not have.
  LearnedChoice? forPending(PendingImportInDB pending) {
    final choice = find(
      type: TransactionType.values.firstWhere(
        (t) => t.databaseValue == pending.type,
      ),
      counterparty: pending.counterpartyName,
      currencyId: pending.currencyId,
      sender: pending.sender,
      rawText: pending.rawText,
    );
    if (pending.channel != CaptureChannel.ai.dbValue) return choice;

    return pending.proposedCategoryId != null || choice?.categoryId == null
        ? null
        : (categoryId: choice!.categoryId, accountId: null);
  }

  /// What to propose for a captured movement, or null if nothing is reliable.
  ///
  /// The payments to a person change more often: they are only proposed when
  /// the last two decisions agree. The account is only proposed for the same
  /// sender (bank or app) and currency.
  LearnedChoice? find({
    required TransactionType type,
    required String? counterparty,
    required String currencyId,
    String? sender,
    String rawText = '',
  }) {
    if (type == TransactionType.transfer) return null;
    final history = _history[LearnedChoices._key(type, counterparty)];
    if (history == null) return null;

    final isPerson = _isPerson(counterparty!, sender, rawText);
    String? latest(Iterable<String?> values) {
      final last = values.take(2).toList();
      if (last.isEmpty) return null;
      if (isPerson && (last.length < 2 || last[0] != last[1])) return null;
      return last.first;
    }

    // What the user chose the last time, if ever. An AI only adds to it when it
    // says the same
    final chosen = history
        .where((d) => !d.isFromAi && !_isNeutral(d.categoryId))
        .firstOrNull
        ?.categoryId;
    var categoryId = latest(
      history
          .where((d) => chosen == null || !d.isFromAi || d.categoryId == chosen)
          .map((d) => d.categoryId),
    );
    if (_isNeutral(categoryId) ||
        !(categories[categoryId]?.matchWithTransactionType(type) ?? false)) {
      categoryId = null;
    }

    final currency = capturedCurrency(currencyId);
    var accountId = latest(
      history
          .where((d) => d.sender == sender && d.currencyId == currency)
          .map((d) => d.accountId),
    );
    if (accounts[accountId] != currency) accountId = null;

    if (categoryId == null && accountId == null) return null;
    return (categoryId: categoryId, accountId: accountId);
  }

  /// The neutral category means that the user did not choose one.
  static bool _isNeutral(String? categoryId) =>
      categoryId == kFallbackExpenseCategoryId ||
      categoryId == kFallbackIncomeCategoryId;

  static final _phoneOrId = RegExp(
    r'^\+?(?:[vejgp][\s.\-]*)?\d[\d\s.\-]{5,}$',
    caseSensitive: false,
  );

  /// Also how the apps to send money between people tell it.
  static final _personalPayment = RegExp(
    r'pago\s*m[oó]vil|transfer|transfiri|zelle|enviaste|'
    r'te (?:ha )?envi|you sent|sent you',
    caseSensitive: false,
  );

  static bool _isPerson(String counterparty, String? sender, String rawText) =>
      sender == 'binance:c2c_p2p' ||
      sender == 'binance:pay' ||
      counterparty.contains('@') ||
      _phoneOrId.hasMatch(counterparty.trim()) ||
      _personalPayment.hasMatch(rawText);
}

class _Decision {
  _Decision({
    required this.categoryId,
    required this.isFromAi,
    required this.accountId,
    required this.sender,
    required this.currencyId,
    required this.savedAt,
  });

  final String? categoryId;

  /// An AI wrote [categoryId], and it was saved as it was.
  final bool isFromAi;
  final String accountId;
  final String? sender;
  final String currencyId;
  final DateTime savedAt;
}
