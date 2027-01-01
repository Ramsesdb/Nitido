import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/button_size.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/dates/date_period_modal.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The types of period that can be shown. While Hidden Mode is locked only the
/// bounded ones, without the whole history nor custom ranges.
List<PeriodType>? allowedPeriodTypes({required bool isLocked}) =>
    isLocked ? const [PeriodType.cycle, PeriodType.lastDays] : null;

/// The periods of the dashboard that are one tap away, and the calendar for any
/// other one.
class DashboardPeriodSelector extends StatelessWidget {
  const DashboardPeriodSelector({
    super.key,
    required this.period,
    required this.isLocked,
    required this.onChanged,
    this.asMenu = false,
    this.size = ButtonSize.normal,
  });

  final DatePeriod period;

  /// Whether Hidden Mode is locked. See [allowedPeriodTypes].
  final bool isLocked;

  final ValueChanged<DatePeriod> onChanged;

  /// A single button with the chosen one, that opens the others.
  final bool asMenu;

  final ButtonSize size;

  static bool _isSame(DatePeriod a, DatePeriod b) =>
      a.periodType == b.periodType &&
      (a.periodType != PeriodType.cycle || a.periodicity == b.periodicity) &&
      (a.periodType != PeriodType.lastDays || a.lastDays == b.lastDays);

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.periods;
    final options = <(String, DatePeriod)>[
      (t.week, const DatePeriod.lastDays(7)),
      (t.month, const DatePeriod(periodType: PeriodType.cycle)),
      (t.half_year, const DatePeriod.lastDays(180)),
      (t.year, const DatePeriod.lastDays(365)),
      if (!isLocked) (t.max, const DatePeriod.allTime()),
    ];
    const calendar = -1;

    // The calendar when it is none of the others
    final selected = options.indexWhere((option) => _isSame(option.$2, period));

    Future<void> choose(int index) async {
      if (index != calendar) return onChanged(options[index].$2);

      final chosen = await openDatePeriodModal(
        context,
        DatePeriodModal(
          initialDatePeriod: period,
          allowedTypes: allowedPeriodTypes(isLocked: isLocked),
        ),
      );
      if (chosen != null) onChanged(chosen);
    }

    if (asMenu) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: MenuAnchor(
          menuChildren: [
            for (final (index, (label, _)) in options.indexed)
              MenuItemButton(
                onPressed: () => choose(index),
                child: Text(label),
              ),
            MenuItemButton(
              onPressed: () => choose(calendar),
              child: Text(t.other),
            ),
          ],
          builder: (context, controller, _) => ChoicePills<int>(
            framed: true,
            size: size,
            options: [
              ChoicePill(
                selected,
                selected == calendar ? t.other : options[selected].$1,
                trailingIcon: Icons.expand_more_rounded,
              ),
            ],
            selected: selected,
            onSelected: (_) =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        ),
      );
    }

    return ChoicePills<int>(
      size: size,
      options: [
        for (final (index, (label, _)) in options.indexed)
          ChoicePill(index, label),
        ChoicePill(calendar, t.other, icon: Icons.calendar_month_rounded),
      ],
      selected: selected,
      onSelected: choose,
    );
  }
}
