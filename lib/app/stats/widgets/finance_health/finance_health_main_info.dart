import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/services/finance_health_service.dart';

class FinanceHealthMainInfo extends StatelessWidget {
  const FinanceHealthMainInfo({super.key, required this.financeHealthData});

  final FinanceHealthData financeHealthData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scoreColor = FinanceHealthData.getHealthyValueColor(
      financeHealthData.healthyScore,
      isDark: isAppInDarkBrightness(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: scoreColor,
            ),
            children: [
              TextSpan(text: financeHealthData.healthyScoreString()),
              TextSpan(
                text: ' / 100',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AnimatedProgressBar(
          value: (financeHealthData.healthyScore ?? 0) / 100,
          radius: 99,
          color: scoreColor,
        ),
        const SizedBox(height: 8),
        Text(
          financeHealthData.getHealthyScoreReviewTitle(context),
          style: theme.textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.w700,
            color: scoreColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          financeHealthData.getHealthyScoreReviewDescr(context),
          style: theme.textTheme.bodySmall!.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
