import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Says which of [accounts] already have in their corrected balance what
/// happened at [date]: saving it does not change it.
class CorrectedBalanceNotice extends StatelessWidget {
  const CorrectedBalanceNotice({
    super.key,
    required this.accounts,
    required this.date,
  });

  final List<Account?> accounts;
  final DateTime date;

  @override
  Widget build(BuildContext context) => StreamBuilder(
    // All of them: the same query for any account and date
    stream: BalanceCorrectionService.instance.watch(),
    builder: (context, snapshot) {
      final names = [
        for (final account in accounts.nonNulls)
          if (!HiddenModeService.instance.isHidden(account) &&
              isInCorrectedBalance(snapshot.data ?? [], account.id, date))
            account.name,
      ];
      if (names.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: InlineInfoCard(
          mode: InlineInfoCardMode.info,
          text: Translations.of(
            context,
          ).account.balance_correction.included(accounts: names.join(', ')),
        ),
      );
    },
  );
}
