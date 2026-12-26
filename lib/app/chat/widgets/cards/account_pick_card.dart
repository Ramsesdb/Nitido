import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/app/chat/theme/nitido_ai_tokens.dart';
import 'package:nitido/app/chat/widgets/hex_tile.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

class AccountPickCard extends StatelessWidget {
  const AccountPickCard(this.payload, {super.key, required this.onTap});

  final AccountPickPayload payload;
  final void Function(String accountId) onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = NitidoAiTokens.of(context);
    final width = MediaQuery.of(context).size.width;
    // With big text there is no room for two accounts side by side
    final perRow = MediaQuery.textScalerOf(context).scale(10) > 11 ? 1 : 2;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width * 0.88),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: cardSurfaceDecoration(context),
        // As tall as their names need
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            for (final pair in payload.accounts.slices(perRow))
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    for (final item in pair)
                      Expanded(
                        child: _AccountTile(
                          item: item,
                          tokens: tokens,
                          onTap: () => onTap(item.id),
                        ),
                      ),
                    if (pair.length < perRow) const Spacer(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.item,
    required this.tokens,
    required this.onTap,
  });

  final AccountPickItem item;
  final NitidoAiTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surfaceAlt,
      borderRadius: BorderRadius.circular(NitidoAiTokens.innerCardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NitidoAiTokens.innerCardRadius),
        child: Padding(
          // Little space at the sides, for the names not to be cut
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              HexTile(
                size: 30,
                fill: item.tileColor,
                child: Text(
                  item.initial,
                  // It has to stay inside the hexagon
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: tokens.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Never cut, a part of an amount reads as another one
                    BlurBasedOnPrivateMode(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _formatBalance(item.balance, item.currencyCode),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: tokens.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatBalance(double balance, String code) {
    final abs = balance.abs();
    final sign = balance < 0 ? '-' : '';
    return '$sign${_symbolFor(code)}${abs.toStringAsFixed(2)}';
  }

  String _symbolFor(String code) {
    switch (code.toUpperCase()) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'VES':
      case 'VEF':
        return 'Bs ';
      default:
        return '$code ';
    }
  }
}
