import 'package:flutter/material.dart';
import 'package:nitido/app/goals/goal_form_page.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/pie_chart_by_categories.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/responsive/responsive_row_column.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/nitido_popup_menu_button.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/targets/financial_target_card.dart';
import 'package:nitido/core/presentation/widgets/targets/target_status_card.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/list_tile_action_item.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class GoalDetailsPage extends StatefulWidget {
  const GoalDetailsPage({super.key, required this.goal});

  final Goal goal;

  @override
  State<GoalDetailsPage> createState() => _GoalDetailsPageState();
}

class _GoalDetailsPageState extends State<GoalDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late final _goal = watchVisibleTargets(
    GoalService.instance.getGoalById(widget.goal.id).map((goal) => [?goal]),
  ).map((goals) => goals.firstOrNull);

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

    // Reuse page framework style
    return StreamBuilder(
      stream: _goal,
      builder: (context, snapshot) {
        // It is not known yet if it has to be hidden
        if (snapshot.connectionState == ConnectionState.waiting) {
          return PageFramework(
            title: t.goals.details.title,
            body: const LinearProgressIndicator(),
          );
        }

        // It was deleted, or the Hidden Mode was locked with it open
        if (!snapshot.hasData) {
          return PageFramework(
            title: t.goals.details.title,
            body: NoResults(
              title: t.general.empty_warn,
              description: t.goals.empty_title,
            ),
          );
        }

        final goal = snapshot.data!;

        return PageFramework(
          title: t.goals.details.title,
          tabBar: TabBar(
            controller: _tabController,
            tabAlignment: BreakPoint.of(context).isSmallerThan(BreakpointID.md)
                ? TabAlignment.fill
                : TabAlignment.start,
            isScrollable: !BreakPoint.of(
              context,
            ).isSmallerThan(BreakpointID.md),
            tabs: [
              Tab(text: t.goals.details.statistics),
              Tab(text: t.transaction.display(n: 10)),
            ],
          ),
          appBarActions: [
            NitidoPopupMenuButton(
              actionItems: [
                ListTileActionItem(
                  label: t.goals.form.edit_title,
                  icon: Icons.edit,
                  onClick: () {
                    RouteUtils.pushRoute(GoalFormPage(goalToEdit: goal));
                  },
                ),
                ListTileActionItem(
                  label: t.ui_actions.delete,
                  icon: Icons.delete,
                  role: ListTileActionRole.delete,
                  onClick: () {
                    confirmDialog(
                      context,
                      dialogTitle: t.goals.delete,
                      contentParagraphs: [Text(t.goals.delete_warning)],
                      confirmationText: t.ui_actions.confirm,
                      icon: Icons.delete,
                    ).then((confirmed) {
                      if (confirmed != true) return;

                      GoalService.instance
                          .deleteGoal(goal.id)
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
              // Use a header similar to budget card header
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(color: Theme.of(context).cardColor),
                child: TargetHeader(target: goal),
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
                                StreamBuilder<double>(
                                  stream: goal.currentValue,
                                  builder: (context, currentValueSnapshot) {
                                    return FinancialTargetStatusCard(
                                      target: goal,
                                      currentValue: currentValueSnapshot.data,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          ResponsiveRowColumnItem(
                            rowFit: FlexFit.tight,
                            child: CardWithHeader(
                              title: t.stats.by_categories,
                              body: PieChartByCategories(
                                key: ValueKey(goal.type),
                                filters: goal.trFilters,
                                datePeriodState: goal.periodState,
                                initialSelectedType:
                                    goal.type == GoalType.expense
                                    ? TransactionType.expense
                                    : TransactionType.income,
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
                        heroTag: 'goal-page__tr-icon-${transaction.id}',
                      ),
                      filters: goal.trFilters,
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
