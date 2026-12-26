import 'package:flutter/material.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/budgets/budgets_page.dart';
import 'package:nitido/app/budgets/components/budget_evolution_chart.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/pie_chart_by_categories.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/responsive/responsive_row_column.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/nitido_popup_menu_button.dart';
import 'package:nitido/core/presentation/widgets/targets/financial_target_card.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/list_tile_action_item.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../core/presentation/widgets/no_results.dart';

class BudgetDetailsPage extends StatefulWidget {
  const BudgetDetailsPage({super.key, required this.budget});

  final Budget budget;

  @override
  State<BudgetDetailsPage> createState() => _BudgetDetailsPageState();
}

class _BudgetDetailsPageState extends State<BudgetDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late final _budget = watchVisibleTargets(
    BudgetServive.instance
        .getBudgetById(widget.budget.id)
        .map((budget) => [?budget]),
  ).map((budgets) => budgets.firstOrNull);

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: _budget,
      builder: (context, snapshot) {
        // It is not known yet if it has to be hidden
        if (snapshot.connectionState == ConnectionState.waiting) {
          return PageFramework(
            title: t.budgets.details.title,
            body: const LinearProgressIndicator(),
          );
        }

        // It was deleted, or the Hidden Mode was locked with it open
        if (!snapshot.hasData) {
          return PageFramework(
            title: t.budgets.details.title,
            body: NoResults(
              title: t.general.empty_warn,
              description: t.budgets.no_budgets,
            ),
          );
        }

        final budget = snapshot.data!;

        return PageFramework(
          title: Translations.of(context).budgets.details.title,
          tabBar: TabBar(
            controller: _tabController,
            tabAlignment: BreakPoint.of(context).isSmallerThan(BreakpointID.md)
                ? TabAlignment.fill
                : TabAlignment.start,
            isScrollable: !BreakPoint.of(
              context,
            ).isSmallerThan(BreakpointID.md),
            tabs: [
              Tab(text: t.budgets.details.statistics),
              Tab(text: t.transaction.display(n: 10)),
            ],
          ),
          appBarActions: [
            NitidoPopupMenuButton(
              actionItems: [
                ListTileActionItem(
                  label: t.budgets.form.edit,
                  icon: Icons.edit,
                  onClick: () {
                    RouteUtils.pushRoute(
                      BudgetFormPage(
                        prevPage: const BudgetsPage(),
                        budgetToEdit: budget,
                      ),
                    );
                  },
                ),
                ListTileActionItem(
                  label: t.ui_actions.delete,
                  icon: Icons.delete,
                  role: ListTileActionRole.delete,
                  onClick: () {
                    confirmDialog(
                      context,
                      dialogTitle: t.budgets.delete,
                      contentParagraphs: [Text(t.budgets.delete_warning)],
                      confirmationText: t.ui_actions.confirm,
                      icon: Icons.delete,
                    ).then((confirmed) {
                      if (confirmed != true) return;

                      BudgetServive.instance
                          .deleteBudget(budget.id)
                          .then((value) {
                            RouteUtils.popRoute();

                            NitidoSnackbar.success(
                              SnackbarParams(t.general.delete_success),
                            );
                          })
                          .catchError((err) {
                            NitidoSnackbar.error(SnackbarParams.fromError(err));
                          });
                    });
                  },
                ),
              ],
            ),
          ],

          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(color: Theme.of(context).cardColor),
                child: TargetHeader(target: budget),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: ResponsiveRowColumn.withSymetricSpacing(
                        direction:
                            BreakPoint.of(context).isLargerThan(BreakpointID.md)
                            ? Axis.horizontal
                            : Axis.vertical,
                        spacing: 16,
                        columnMainAxisSize: MainAxisSize.min,
                        rowCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ResponsiveRowColumnItem(
                            rowFit: FlexFit.tight,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 16,
                              children: [
                                if (!budget.isActive)
                                  FinancialTargetTimelineCard(target: budget),

                                StreamBuilder(
                                  stream: budget.currentValue,
                                  builder: (context, snapshot) =>
                                      FinancialTargetStatusCard(
                                        target: budget,
                                        currentValue: snapshot.data,
                                      ),
                                ),
                                CardWithHeader(
                                  title: t.budgets.details.expend_evolution,
                                  body: BudgetEvolutionChart(budget: budget),
                                ),
                              ],
                            ),
                          ),
                          ResponsiveRowColumnItem(
                            rowFit: FlexFit.tight,
                            child: CardWithHeader(
                              title: t.stats.by_categories,
                              body: PieChartByCategories(
                                filters: budget.trFilters,
                                datePeriodState: budget.periodState,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TransactionListComponent(
                      isScrollable: true,
                      tileBuilder: (transaction) => TransactionListTile(
                        transaction: transaction,
                        heroTag: 'budgets-page__tr-icon-${transaction.id}',
                      ),
                      filters: budget.trFilters,
                      onEmptyList: NoResults(
                        title: t.general.empty_warn,
                        description: t.budgets.details.no_transactions,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
