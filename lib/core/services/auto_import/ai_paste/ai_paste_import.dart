import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';

/// A row that an AI wrote, with the reference that tells it apart.
typedef AiRefRow = ({String ref, Object? row});

/// What adding the rows that an AI wrote did.
class AiPasteResult {
  AiPasteResult({
    required this.found,
    required this.added,
    required this.alreadyThere,
    required this.repeated,
    required this.rejected,
  });

  /// Rows that there were.
  final int found;

  /// Ids of the new proposals.
  final List<String> added;

  /// Rows that were pasted before.
  final int alreadyThere;

  /// Those of them that [AiPasteImport.addAgain] can add.
  final List<TransactionProposal> repeated;

  final List<AiRejectedRow> rejected;
}

/// Puts in the inbox the movements that an AI wrote, pasted or brought by the
/// mailbox. Nothing is a transaction until the user confirms it.
class AiPasteImport {
  AiPasteImport._();
  static final AiPasteImport instance = AiPasteImport._();

  /// Throws [AiBlockException] if [text] has no block that can be read. All of
  /// its rows are added, or none.
  Future<AiPasteResult> import(String text, {DateTime? now}) async {
    final block = AiBlock.parse(text);

    return addRows([
      // The same block pasted again has the same references
      for (final (i, row) in block.rows.indexed)
        (ref: 'ai:${block.fingerprint}:$i', row: row),
    ], now: now);
  }

  /// Adds all the [rows], or none. The ones whose reference is already in the
  /// app are not added again.
  Future<AiPasteResult> addRows(
    List<AiRefRow> rows, {
    String sender = kAiPasteSender,
    DateTime? now,
  }) async {
    final catalog = await AiCatalog.load();
    final at = now ?? DateTime.now();

    return AppDB.instance.transaction(() async {
      final added = <String>[];
      final repeated = <TransactionProposal>[];
      final rejected = <AiRejectedRow>[];
      var alreadyThere = 0;

      for (final (:ref, :row) in rows) {
        final read = catalog.read(row, ref: ref, now: at, sender: sender);
        if (await DedupeChecker.instance.hasAiRow(ref)) {
          alreadyThere++;
          if (read case AiValidRow(:final proposal)) repeated.add(proposal);
          continue;
        }

        switch (read) {
          case AiRejectedRow rejection:
            rejected.add(rejection);
          case AiValidRow(:final proposal):
            final status =
                await DedupeChecker.instance.check(proposal) ==
                    DedupeResult.unique
                ? TransactionProposalStatus.pending
                : TransactionProposalStatus.duplicate;
            final rowId = await PendingImportService.instance
                .insertPendingImport(proposal.toCompanion(status: status));
            rowId == null ? alreadyThere++ : added.add(proposal.id);
        }
      }

      return AiPasteResult(
        found: rows.length,
        added: added,
        alreadyThere: alreadyThere,
        repeated: repeated,
        rejected: rejected,
      );
    });
  }

  /// Adds rows that were pasted before, because the user says that they are
  /// other movements: a second coffee of a day is written as the first one. They
  /// wait to be looked at, as possible duplicates.
  Future<void> addAgain(List<TransactionProposal> repeated) =>
      AppDB.instance.transaction(() async {
        for (final proposal in repeated) {
          // What follows the @ tells them apart, and the notes leave it out
          final ref = '${proposal.bankRef}@${proposal.id}';
          await PendingImportService.instance.insertPendingImport(
            proposal
                .copyWith(bankRef: ref)
                .toCompanion(status: TransactionProposalStatus.duplicate),
          );
        }
      });
}
