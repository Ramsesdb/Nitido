import 'package:flutter/material.dart';
import 'package:nitido/app/onboarding/theme/v3_tokens.dart';
import 'package:nitido/app/onboarding/widgets/v3_mini_phone_frame.dart';
import 'package:nitido/app/onboarding/widgets/v3_notification_card.dart';
import 'package:nitido/app/onboarding/widgets/v3_slide_template.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class Slide05AutoImportSell extends StatelessWidget {
  const Slide05AutoImportSell({super.key, required this.onNext, this.onSkip});

  final VoidCallback onNext;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).onboarding.auto_import;

    return V3SlideTemplate(
      primaryLabel: 'Siguiente',
      onPrimary: onNext,
      onSecondary: onSkip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texts.sell_title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: V3Tokens.spaceMd),
          Text(
            texts.sell_descr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: V3Tokens.space24),
          // V3MiniPhone (300x280) centered, framing two stacked notifs:
          //   1. Banco de Venezuela (source bank) — delay 200ms, no highlight
          //   2. Nitido (to review) — delay 1000ms, highlighted
          // The v3 spec stacks them with a 8px vertical gap inside the
          // AMOLED interior. The frame itself "floats" centered against
          // the slide background.
          Align(
            alignment: Alignment.topCenter,
            child: V3MiniPhoneFrame(
              height: 280,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  V3NotificationCard(
                    appName: 'Banco de Venezuela',
                    title: texts.sell_bank_title,
                    body: texts.sell_bank_body,
                    amount: '09:41',
                    brandColor: const Color(0xFF1A237E),
                    icon: Icons.account_balance,
                    delay: const Duration(milliseconds: 200),
                  ),
                  const SizedBox(height: V3Tokens.spaceXs),
                  V3NotificationCard(
                    appName: 'Nitido',
                    title: texts.sell_nitido_title,
                    body: texts.sell_nitido_body,
                    amount: '09:41',
                    brandColor: V3Tokens.accent,
                    icon: Icons.account_balance_wallet,
                    delay: const Duration(milliseconds: 1000),
                    highlighted: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
