import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';

/// What pasting a block did.
class AiPasteResult {
  AiPasteResult({
    required this.found,
    required this.added,
    required this.alreadyThere,
    required this.rejected,
  });

  /// Rows of the block.
  final int found;

  /// Ids of the new proposals.
  final List<String> added;

  /// Rows that were pasted before.
  final int alreadyThere;

  final List<AiRejectedRow> rejected;
}

/// Puts in the inbox the movements that an AI wrote. Nothing is a transaction
/// until the user confirms it.
class AiPasteImport {
  AiPasteImport._();
  static final AiPasteImport instance = AiPasteImport._();

  /// Throws [AiBlockException] if [text] has no block that can be read. All of
  /// its rows are added, or none.
  Future<AiPasteResult> import(String text, {DateTime? now}) async {
    final block = AiBlock.parse(text);
    final catalog = await AiCatalog.load();
    final at = now ?? DateTime.now();

    return AppDB.instance.transaction(() async {
      final added = <String>[];
      final rejected = <AiRejectedRow>[];
      var alreadyThere = 0;

      for (final (i, row) in block.rows.indexed) {
        // The same block pasted again has the same references
        final ref = 'ai:${block.fingerprint}:$i';
        if (await DedupeChecker.instance.hasAiRow(ref)) {
          alreadyThere++;
          continue;
        }

        switch (catalog.read(row, ref: ref, now: at)) {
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
        found: block.rows.length,
        added: added,
        alreadyThere: alreadyThere,
        rejected: rejected,
      );
    });
  }
}
