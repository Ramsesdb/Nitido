import 'package:flutter/material.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Tells what a pasted block brought: how many movements, how many were there
/// already, and which ones could not be added and why.
class AiPasteIntro extends StatelessWidget {
  const AiPasteIntro({super.key, required this.result});

  final AiPasteResult result;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).ai_paste;

    String reason(AiRowError error) => switch (error) {
      AiRowError.type => texts.rejection.type,
      AiRowError.amount => texts.rejection.amount,
      AiRowError.currency => texts.rejection.currency,
      AiRowError.date => texts.rejection.date,
      AiRowError.futureDate => texts.rejection.future_date,
      AiRowError.closedAccount => texts.rejection.closed_account,
    };

    String line(AiRejectedRow row) {
      final amount = row.amount == null
          ? null
          : '${formatImportAmount(row.amount!)} ${row.currency ?? ''}'.trim();
      return '• ${[row.concept ?? texts.unnamed, ?amount].join(' · ')}: '
          '${reason(row.error)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.found(n: result.found)),
        if (result.alreadyThere > 0)
          Text(texts.already(n: result.alreadyThere)),
        if (result.rejected.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(texts.rejected(n: result.rejected.length)),
          for (final row in result.rejected) Text(line(row)),
        ],
      ],
    );
  }
}

/// Why nothing could be read from the clipboard.
Future<void> showAiPasteError(BuildContext context, AiBlockError error) {
  final t = Translations.of(context);
  final errors = t.ai_paste.errors;

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.ai_paste.error_title),
      content: Text(switch (error) {
        AiBlockError.empty => errors.empty,
        AiBlockError.tooBig => errors.too_big,
        AiBlockError.notFound => errors.not_found,
        AiBlockError.cutOff => errors.cut_off,
        AiBlockError.invalid => errors.invalid,
        AiBlockError.severalBlocks => errors.several_blocks,
        AiBlockError.unknownVersion => errors.unknown_version,
        AiBlockError.noRows => errors.no_rows,
        AiBlockError.tooManyRows => errors.too_many_rows,
      }),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.ui_actions.close),
        ),
      ],
    ),
  );
}
