import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// A row that could not be added, and why.
String aiRejectedLine(Translations t, AiRejectedRow row) {
  final texts = t.ai_paste;
  final amount = row.amount == null
      ? null
      : '${formatImportAmount(row.amount!)} ${row.currency ?? ''}'.trim();
  final reason = switch (row.error) {
    AiRowError.type => texts.rejection.type,
    AiRowError.amount => texts.rejection.amount,
    AiRowError.currency => texts.rejection.currency,
    AiRowError.date => texts.rejection.date,
    AiRowError.futureDate => texts.rejection.future_date,
    AiRowError.closedAccount => texts.rejection.closed_account,
  };

  return '• ${[row.concept ?? texts.unnamed, ?amount].join(' · ')}: $reason';
}

/// Tells what a pasted block brought: how many movements, how many were there
/// already, and which ones could not be added and why.
class AiPasteIntro extends StatefulWidget {
  const AiPasteIntro({super.key, required this.result});

  final AiPasteResult result;

  @override
  State<AiPasteIntro> createState() => _AiPasteIntroState();
}

class _AiPasteIntroState extends State<AiPasteIntro> {
  var _isAdding = false;
  var _isAddedAgain = false;
  var _hasFailed = false;

  Future<void> _addAgain() async {
    setState(() {
      _isAdding = true;
      _hasFailed = false;
    });
    try {
      await AiPasteImport.instance.addAgain(widget.result.repeated);
      if (mounted) setState(() => _isAddedAgain = true);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Auto-import: adding again');
      if (mounted) {
        setState(() {
          _isAdding = false;
          _hasFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final texts = t.ai_paste;
    final result = widget.result;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.found(n: result.found)),
        if (result.alreadyThere > 0)
          Text(texts.already(n: result.alreadyThere)),
        if (_isAddedAgain)
          Text(texts.added_again(n: result.repeated.length))
        else if (result.repeated.isNotEmpty)
          TextButton(
            onPressed: _isAdding ? null : _addAgain,
            child: Text(texts.add_again),
          ),
        if (_hasFailed) Text(t.pending_imports.failed),
        if (result.rejected.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(texts.rejected(n: result.rejected.length)),
          for (final row in result.rejected)
            BlurBasedOnPrivateMode(child: Text(aiRejectedLine(t, row))),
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
