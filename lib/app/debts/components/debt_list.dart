import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/debts/debt_details_page.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class DebtList extends StatelessWidget {
  const DebtList({
    super.key,
    required this.debts,
    this.shrinkWrap = false,
    this.physics,
    this.showOverdueWarning = true,
  });

  final List<Debt> debts;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  /// Whether to show a warning subtitle when the debt's end date has passed.
  final bool showOverdueWarning;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: debts.length,
      itemBuilder: (context, index) {
        final t = Translations.of(context);
        final debt = debts[index];

        Widget? dateInfo;

        if (debt.endDate != null) {
          final now = DateTime.now();
          if (showOverdueWarning && debt.endDate!.isBefore(now)) {
            // By calendar days, as in its details
            final daysOverdue = now.dayDifference(debt.endDate!.toLocal());
            dateInfo = _DateInfo(
              icon: Icons.warning_amber_rounded,
              color: AppColors.of(context).dangerText,
              text: daysOverdue == 0
                  ? t.debts.details.due_today
                  : t.debts.details.overdue_by(n: daysOverdue),
            );
          } else {
            dateInfo = _DateInfo(
              icon: Icons.event_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              text: DateFormat.yMMMd().format(debt.endDate!),
            );
          }
        }

        return ListTile(
          // The amount of another debt is never kept when the list changes
          key: ValueKey(debt.id),
          onTap: () =>
              RouteUtils.pushRoute(DebtDetailsPage(debtInitialData: debt)),
          leading: IconDisplayer(
            supportedIcon: SupportedIconService.instance.getIconByID(
              debt.iconId,
            ),
            mainColor: debt.type.color(context),
            borderRadius: 10,
          ),
          title: Text(
            debt.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          // Below the name, so long names and amounts never crush each other
          subtitle: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                dateInfo ?? const SizedBox.shrink(),
                StreamBuilder(
                  stream: DebtService.instance.getDebtRemainingAmount(debt),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox.shrink();

                    // Formatted like the other amounts, and hidden in private
                    // mode
                    return CurrencyDisplayer(
                      amountToConvert: snapshot.data!,
                      currency: debt.currency,
                      integerStyle: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(fontWeight: FontWeight.w700),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The deadline of a debt, or how long it has been overdue
class _DateInfo extends StatelessWidget {
  const _DateInfo({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icon, size: 12, color: color),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: color),
        ),
      ],
    );
  }
}
