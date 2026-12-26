import 'package:flutter/material.dart';
import 'package:nitido/app/goals/goal_form_page.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/presentation/widgets/targets/target_list_with_empty_indicator.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final _goals = watchVisibleTargets(GoalService.instance.getGoals());

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.goals.title,
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: Text(t.goals.form.new_title),
        onPressed: () => RouteUtils.pushRoute(const GoalFormPage()),
      ),
      body: StreamBuilder(
        stream: _goals,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final goals = snapshot.data!;

          return TargetListWithEmptyIndicator(
            targets: goals,
            emptyDescription: t.goals.empty_description,
            emptyTitle: t.goals.empty_title,
          );
        },
      ),
    );
  }
}
