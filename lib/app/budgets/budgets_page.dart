import 'package:flutter/material.dart';
import 'package:nitido/app/budgets/budget_form_page.dart';
import 'package:nitido/app/layout/page_context.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/presentation/animations/animated_floating_button.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/widgets/targets/target_list_with_empty_indicator.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _recurringBudgets = watchVisibleTargets(
    BudgetServive.instance.getBudgets(
      predicate: (p0, trF) => p0.intervalPeriod.isNotNull(),
    ),
  );

  final _oneTimeBudgets = watchVisibleTargets(
    BudgetServive.instance.getBudgets(
      predicate: (p0, trF) => p0.intervalPeriod.isNull(),
    ),
  );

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
    final tabBar = TabBar(
      controller: _tabController,
      tabAlignment: BreakPoint.of(context).isSmallerThan(BreakpointID.md)
          ? TabAlignment.fill
          : TabAlignment.start,
      isScrollable: !BreakPoint.of(context).isSmallerThan(BreakpointID.md),
      tabs: [
        Tab(text: t.budgets.repeated),
        Tab(text: t.budgets.one_time),
      ],
    );

    return PageFramework(
      title: t.budgets.title,
      tabBar: tabBar,
      floatingActionButton: ifIsInTabs(context)
          ? null
          : const BudgetFabButton(),
      body: TabBarView(
        controller: _tabController,
        children: [
          StreamBuilder(
            stream: _recurringBudgets,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Column(children: [LinearProgressIndicator()]);
              }

              final budgets = snapshot.data!;

              return TargetListWithEmptyIndicator(
                targets: budgets,
                emptyDescription: t.budgets.no_budgets,
              );
            },
          ),
          StreamBuilder(
            stream: _oneTimeBudgets,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Column(children: [LinearProgressIndicator()]);
              }

              final budgets = snapshot.data!;

              return TargetListWithEmptyIndicator(
                targets: budgets,
                emptyDescription: t.budgets.no_budgets,
              );
            },
          ),
        ],
      ),
    );
  }
}

class BudgetFabButton extends StatelessWidget {
  const BudgetFabButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return GlassFab(
      icon: const Icon(Icons.add_rounded),
      isExtended: true,
      label: Text(
        t.budgets.form.create,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      onPressed: () =>
          RouteUtils.pushRoute(const BudgetFormPage(prevPage: BudgetsPage())),
    );
  }
}
