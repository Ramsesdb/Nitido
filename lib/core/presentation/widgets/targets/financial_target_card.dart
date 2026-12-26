import 'package:flutter/material.dart';
import 'package:nitido/app/budgets/widgets/budget_prediction_widget.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/budgets/budget_details_page.dart';
import 'package:nitido/app/goals/goal_details_page.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/mixins/financial_target_mixin.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class FinancialTargetCard extends StatelessWidget {
  const FinancialTargetCard({super.key, required this.target});

  final FinancialTarget target;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final decoration = cardSurfaceDecoration(context);

    final todayLabelEnabled = target.isActive && target.todayPercent != null;

    void onTap() {
      if (target is Budget) {
        RouteUtils.pushRoute(BudgetDetailsPage(budget: target as Budget));
      } else if (target is Goal) {
        RouteUtils.pushRoute(GoalDetailsPage(goal: target as Goal));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TargetHeader(target: target),
                  const SizedBox(height: 12),

                  // Progress Bar
                  StreamBuilder(
                    stream: target.percentageAlreadyUsed,
                    builder: (context, snapshot) {
                      final percent = snapshot.data;
                      final safePercent = percent != null && percent >= 1
                          ? 1.0
                          : (percent ?? 0.0);

                      return AnimatedProgressBarWithIndicatorLabel(
                        indicatorLabelOptions: IndicatorLabelOptions(
                          label: Text(t.general.today),
                          isLabelBeforeBar: false,
                          labelPercent: (target.todayPercent ?? 100) / 100,
                        ),
                        enableLabel: todayLabelEnabled,
                        animatedProgressBar: AnimatedProgressBar(
                          width: 16,
                          radius: 99,
                          showPercentageText: true,
                          animationDuration: 1500,
                          value: percent == null ? null : safePercent,
                          color: safePercent >= 1
                              ? (target.isTargetLimit
                                    ? AppColors.of(context).danger
                                    : AppColors.of(context).success)
                              : null,
                        ),
                      );
                    },
                  ),

                  SizedBox(height: todayLabelEnabled ? 20 : 8),

                  if (target is Budget)
                    BudgetPredictionWidget(budget: target as Budget),

                  // Footer (Status & Icons)
                  Divider(
                    height: 20,
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        // Timeline Status (Active/Past/Future)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          spacing: 4,
                          children: [
                            target.timelineStatus.icon(size: 14),
                            Text(
                              target.timelineStatus.displayName(context),
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),

                        // Progress Status (On Track/Overspending etc)
                        StreamBuilder(
                          stream: target.progressStatus,
                          builder: (context, snapshot) {
                            if (!snapshot.hasData || snapshot.data == null) {
                              return const SizedBox.shrink();
                            }

                            final progressStatus = snapshot.data!;

                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              spacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: progressStatus
                                        .color(target.isTargetLimit)
                                        .lighten(0.2)
                                        .withValues(alpha: 0.2),
                                  ),
                                  child: Icon(
                                    progressStatus.icon(target.isTargetLimit),
                                    size: 12,
                                    color: progressStatus.color(
                                      target.isTargetLimit,
                                    ),
                                  ),
                                ),
                                Text(
                                  progressStatus.displayName(
                                    context,
                                    isTargetLimit: target.isTargetLimit,
                                  ),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The [TargetHeader] in its own card, for the top of the details pages.
class TargetHeaderCard extends StatelessWidget {
  const TargetHeaderCard({super.key, required this.target});

  final FinancialTarget target;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: DecoratedBox(
        decoration: cardSurfaceDecoration(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TargetHeader(target: target),
        ),
      ),
    );
  }
}

class TargetHeader extends StatelessWidget {
  const TargetHeader({required this.target});

  final FinancialTarget target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final period = _periodText(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Hero(
          tag: 'target_card_${target.id}_header_info',
          child: Row(
            spacing: 8,
            children: [
              if (target case final Goal goal)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: goal.type.color(context).withValues(alpha: 0.16),
                  ),
                  child: Icon(
                    Goal.icon,
                    size: 18,
                    color: goal.type.color(context),
                  ),
                ),
              Flexible(
                child: Text(
                  target.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        // The period goes below the amounts when they do not fit in one line
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            runSpacing: 2,
            children: [
              _buildMoneyValueLine(context),
              if (period != null)
                Text(
                  period,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// How often the budget is renewed, or the dates of the target
  String? _periodText(BuildContext context) {
    final range = target.periodState.toDateTimeRange;
    if (range == null) return null;

    if (target case final Budget budget) {
      final periods = budget.intervalPeriod?.allThePeriodsText(context) ?? '';
      if (periods.isNotEmpty) return periods;
    }

    final currentYear = DateTime.now().year;
    String label(DateTime date) =>
        (date.year == currentYear ? DateFormat.MMMd() : DateFormat.yMMMd())
            .format(date);

    return '${label(range.start)} - ${label(range.end)}';
  }

  /// What has been spent or saved, over the target
  Widget _buildMoneyValueLine(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currentStyle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: colors.onSurface,
    );

    return StreamBuilder(
      stream: target.currentValue,
      builder: (context, snapshot) {
        return Skeletonizer(
          enabled: !snapshot.hasData,
          child: DefaultTextStyle(
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
            // Huge amounts get smaller instead of being cut
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  CurrencyDisplayer(
                    amountToConvert: snapshot.data ?? 0,
                    showDecimals: false,
                    integerStyle: currentStyle,
                    currencyStyle: currentStyle.copyWith(
                      fontSize: 15,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const Text(' / '),
                  CurrencyDisplayer(
                    amountToConvert: target.targetAmount,
                    showDecimals: false,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
