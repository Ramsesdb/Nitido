import 'package:flutter/material.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/app/chat/theme/nitido_ai_tokens.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard(this.payload, {super.key});

  final BalancePayload payload;

  @override
  Widget build(BuildContext context) {
    final tokens = NitidoAiTokens.of(context);
    final width = MediaQuery.of(context).size.width;
    final breakdown = payload.breakdown;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width * 0.88),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tokens.surfaceAlt, tokens.bubbleAi],
          ),
          borderRadius: BorderRadius.circular(NitidoAiTokens.cardRadius),
          border: Border.all(
            color: tokens.accent.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(payload.kickerLabel.toUpperCase(), style: tokens.cardKicker),
            const SizedBox(height: 6),
            CurrencyDisplayer(
              amountToConvert: payload.total,
              currency: payload.currency,
              currencyStyle: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: tokens.accent,
              ),
              integerStyle: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w300,
                color: tokens.text,
                letterSpacing: -1.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decimalsStyle: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w300,
                color: tokens.text.withValues(alpha: 0.5),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (breakdown != null && breakdown.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(height: 1, color: tokens.border),
              const SizedBox(height: 14),
              Wrap(
                spacing: 20,
                runSpacing: 12,
                children: [
                  for (final row in breakdown)
                    _BreakdownCol(row: row, tokens: tokens),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BreakdownCol extends StatelessWidget {
  const _BreakdownCol({required this.row, required this.tokens});

  final BalanceBreakdownRow row;
  final NitidoAiTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          row.currency.code,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: tokens.muted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        CurrencyDisplayer(
          amountToConvert: row.amount,
          currency: row.currency,
          integerStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: tokens.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          switch (row.percent) {
            final percent? => '${(percent * 100).round()}%',
            null => Translations.of(context).nitido_ai.chat_card_no_rate,
          },
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: tokens.fainter,
          ),
        ),
      ],
    );
  }
}
