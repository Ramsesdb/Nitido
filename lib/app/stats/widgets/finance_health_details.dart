import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/finance_health/finance_health_main_info.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/html_text.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/finance_health_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class FinanceHealthDetails extends StatefulWidget {
  const FinanceHealthDetails({super.key, required this.filters});

  final TransactionFilterSet filters;

  @override
  State<FinanceHealthDetails> createState() => _FinanceHealthDetailsState();
}

class _FinanceHealthDetailsState extends State<FinanceHealthDetails> {
  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: FinanceHealthService().getHealthyValue(filters: widget.filters),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final financeHealthData = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardWithHeader(
              title: t.stats.finance_health_resume,
              bodyPadding: const EdgeInsets.all(16),
              body: FinanceHealthMainInfo(financeHealthData: financeHealthData),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final savings = financeHealthData.savingsPercentage;
                final savingsText = savings == null
                    ? t.financial_health.review.insufficient_data(
                        context: GenderContext.male,
                      )
                    : savings > 20
                    ? t.financial_health.savings_percentage.text.good(
                        value: savings.toStringAsFixed(2),
                      )
                    : savings > 10
                    ? t.financial_health.savings_percentage.text.normal(
                        value: savings.toStringAsFixed(2),
                      )
                    : savings > 0
                    ? t.financial_health.savings_percentage.text.bad(
                        value: savings.toStringAsFixed(2),
                      )
                    : t.financial_health.savings_percentage.text.very_bad;

                return CardWithHeader(
                  title: t.stats.finance_health_breakdown,
                  body: Column(
                    children: [
                      _FinanceHealthDetailTile(
                        icon: Icons.hourglass_bottom_rounded,
                        attrScore: financeHealthData.monthsWithoutIncomeScore,
                        title: t.financial_health.months_without_income.title,
                        subtitle:
                            t.financial_health.months_without_income.subtitle,
                        text:
                            '${financeHealthData.getMonthsWithoutIncomeResume(context)}\n\n${t.financial_health.months_without_income.suggestion}',
                      ),
                      _FinanceHealthDetailTile(
                        icon: Icons.savings_rounded,
                        attrScore: financeHealthData.savingPercentageScore,
                        title: t.financial_health.savings_percentage.title,
                        subtitle:
                            t.financial_health.savings_percentage.subtitle,
                        text:
                            '$savingsText\n\n${t.financial_health.savings_percentage.suggestion}',
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _FinanceHealthDetailTile extends StatelessWidget {
  const _FinanceHealthDetailTile({
    required this.icon,
    required this.attrScore,
    required this.title,
    required this.subtitle,
    required this.text,
  });

  final IconData icon;
  final FinanceHealthAttrScore attrScore;
  final String title;
  final String subtitle;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = FinanceHealthData.getHealthyValueColor(
      attrScore.score,
      isDark: isAppInDarkBrightness(context),
    );

    return ExpansionTile(
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      expandedAlignment: Alignment.topLeft,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(top: 8, bottom: 12),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            subtitle,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AnimatedProgressBar(
                  value: (attrScore.score ?? 0) / 100,
                  radius: 99,
                  width: 6,
                  color: color,
                ),
              ),
              Text(
                '${attrScore.weightedValue?.toStringAsFixed(0) ?? '--'} pts',
                style: TextStyle(fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ],
      ),
      children: [
        HTMLText(
          tags: const {'b': TextStyle(fontWeight: FontWeight.bold)},
          htmlString: text,
        ),
      ],
    );
  }
}
