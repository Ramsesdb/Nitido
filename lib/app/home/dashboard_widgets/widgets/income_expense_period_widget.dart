import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/widgets/income_or_expense_card.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Modos del widget — coinciden con el contrato declarado en
/// `WidgetDescriptor.config['mode']`. Encapsulamos la (de)serialización en
/// el enum para que el render no tenga que tocar strings.
enum IncomeExpensePeriodMode {
  income,
  expense,
  both;

  static IncomeExpensePeriodMode fromConfig(Object? raw) {
    if (raw is String) {
      for (final value in IncomeExpensePeriodMode.values) {
        if (value.name == raw) return value;
      }
    }
    return IncomeExpensePeriodMode.both;
  }
}

/// Las tarjetas `IncomeOrExpenseCard` — ambas, solo gasto, o solo ingreso —
/// con el periodo y el filtro de cuentas activos.
class IncomeExpensePeriodWidget extends StatelessWidget {
  const IncomeExpensePeriodWidget({
    super.key,
    required this.dateRangeService,
    required this.mode,
    this.accountIds,
    this.categoryIds,
    this.isLoading = false,
    this.refreshTick = 0,
    this.look = const IncomeExpenseLook(),
  });

  final DatePeriodState dateRangeService;
  final IncomeExpensePeriodMode mode;

  /// Cuentas filtradas (resultado ya intersectado con Hidden Mode por el
  /// dashboard). `null` = sin filtro de cuentas.
  final List<String>? accountIds;

  /// Categorías filtradas. `null` = sin filtro.
  final List<String>? categoryIds;

  /// Whether the accounts that can be shown are still unknown.
  final bool isLoading;

  /// See [DashboardScope.refreshTick].
  final int refreshTick;

  final IncomeExpenseLook look;

  /// An empty [accountIds] means that no account can be shown, and not that
  /// there is no filter.
  TransactionFilterSet? _buildFilterSet() {
    final categoryIds = this.categoryIds;
    final hasCategories = categoryIds != null && categoryIds.isNotEmpty;

    if (accountIds == null && !hasCategories) return null;

    return TransactionFilterSet(
      accountsIDs: accountIds,
      categoriesIds: hasCategories ? categoryIds : null,
    );
  }

  Widget _buildCard(TransactionType type) {
    return IncomeOrExpenseCard(
      type: type,
      periodState: dateRangeService,
      filters: _buildFilterSet(),
      isLoading: isLoading,
      refreshTick: refreshTick,
      look: look,
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case IncomeExpensePeriodMode.income:
        return _buildCard(TransactionType.income);
      case IncomeExpensePeriodMode.expense:
        return _buildCard(TransactionType.expense);
      case IncomeExpensePeriodMode.both:
        return IncomeExpenseCards(
          periodState: dateRangeService,
          filters: _buildFilterSet(),
          isLoading: isLoading,
          refreshTick: refreshTick,
          look: look,
        );
    }
  }
}

/// Registra el spec del widget `incomeExpensePeriod`.
void registerIncomeExpensePeriodWidget() {
  DashboardWidgetRegistry.instance.register(
    DashboardWidgetSpec(
      type: WidgetType.incomeExpensePeriod,
      displayName: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.income_expense_period.name,
      description: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.income_expense_period.description,
      icon: Icons.swap_vert_rounded,
      defaultSize: WidgetSize.medium,
      allowedSizes: const <WidgetSize>{WidgetSize.medium, WidgetSize.fullWidth},
      defaultConfig: const <String, dynamic>{'mode': 'both'},
      recommendedFor: const <String>{'track_expenses', 'budget', 'analyze'},
      builder: (context, descriptor, {required editing}) {
        // Lee `dateRangeService` del [DashboardScope] y `mode` / `accountIds` /
        // `categoryIds` de `descriptor.config`.
        final scope = DashboardScope.of(context);
        final mode = IncomeExpensePeriodMode.fromConfig(
          descriptor.config['mode'],
        );
        final rawAccounts = descriptor.config['accountIds'];
        final cfgAccounts = rawAccounts is List
            ? rawAccounts.whereType<String>().toList(growable: false)
            : null;
        // Intersectar el subset declarado con la lista visible de Hidden
        // Mode. `null` significa "sin filtro adicional"; lista vacía
        // significa "el config-filter excluyó todo" — preservar el `[]`
        // para que el query Drift devuelva 0 resultados (cero ingresos /
        // gastos) sin fallar.
        final visible = scope.visibleAccountIds;
        List<String>? effectiveAccounts;
        if (cfgAccounts == null || cfgAccounts.isEmpty) {
          effectiveAccounts = visible;
        } else if (visible == null) {
          effectiveAccounts = cfgAccounts;
        } else {
          effectiveAccounts = cfgAccounts
              .where(visible.contains)
              .toList(growable: false);
        }
        final rawCategories = descriptor.config['categoryIds'];
        final cfgCategories = rawCategories is List
            ? rawCategories.whereType<String>().toList(growable: false)
            : null;
        return KeyedSubtree(
          key: ValueKey('${descriptor.type.name}-${descriptor.instanceId}'),
          child: IncomeExpensePeriodWidget(
            dateRangeService: scope.dateRangeService,
            mode: mode,
            accountIds: effectiveAccounts,
            categoryIds: cfgCategories,
            isLoading: visible == null,
            refreshTick: scope.refreshTick,
            look: IncomeExpenseLook(
              solidIcon: descriptor.config['iconStyle'] == 'solid',
              showEquivalent: descriptor.config['showEquivalent'] != false,
              showComparison: descriptor.config['showComparison'] != false,
            ),
          ),
        );
      },
      configEditor: (context, descriptor) {
        final t = Translations.of(context).home.dashboard_widgets;

        return DashboardOptionsSheet(
          descriptor: descriptor,
          name: t.income_expense_period.name,
          options: [
            ChoiceOption('mode', t.options.show, [
              (IncomeExpensePeriodMode.both.name, t.options.both_types),
              (IncomeExpensePeriodMode.expense.name, t.options.expense),
              (IncomeExpensePeriodMode.income.name, t.options.income),
            ]),
            ChoiceOption('iconStyle', t.options.icons, [
              ('soft', t.options.soft),
              ('solid', t.options.solid),
            ]),
            SwitchOption('showEquivalent', t.options.equivalent),
            SwitchOption('showComparison', t.options.comparison),
          ],
        );
      },
    ),
  );
}
