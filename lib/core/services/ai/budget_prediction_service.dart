import 'dart:math';

import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/ai/tools/ai_tool_data.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class BudgetPredictionResult {
  final String text;

  /// There are not enough previous periods, so it only knows the current one
  final bool isFallback;

  const BudgetPredictionResult({required this.text, this.isFallback = false});
}

/// Predicts how much of a budget will be used at the end of its period. It is
/// calculated on the device: it does not send anything to the AI provider.
class BudgetPredictionService {
  static final instance = BudgetPredictionService._();
  BudgetPredictionService._();

  Future<BudgetPredictionResult?> getPrediction(Budget budget) async {
    final aiEnabled = appStateSettings[SettingKey.nexusAiEnabled] == '1';
    final featureEnabled =
        appStateSettings[SettingKey.aiBudgetPredictionEnabled] == '1';
    if (!aiEnabled || !featureEnabled || budget.limitAmount <= 0) return null;

    final hiddenIds = (await readAccountsForAi()).hiddenIds;

    // The expenses are stored as negative
    Future<double> spentBetween(DateTime start, DateTime end) async =>
        -await TransactionService.instance
            .getTransactionsValueBalance(
              filters: budget.trFilters.copyWith(
                minDate: start,
                maxDate: end,
                excludeAccountsIDs: hiddenIds,
              ),
            )
            .first;

    final range = budget.currentDateRange;
    final now = DateTime.now();
    final totalDays = max(1, _daysBetween(range.start, range.end));
    final elapsedDays = (_daysBetween(range.start, now) + 1).clamp(
      1,
      totalDays,
    );
    final spent = await spentBetween(
      range.start,
      now.isBefore(range.end) ? now : range.end,
    );

    final history = <double>[];
    for (var i = 1; i <= 3; i++) {
      final (start, end) = budget.periodState.getDates(periodModifier: -i);
      if (start == null || end == null) continue;

      final amount = await spentBetween(start, end);
      if (amount > 0) history.add(amount);
    }

    final hasHistory = history.length >= 2;
    final projection = hasHistory
        ? spent + history.average * (totalDays - elapsedDays) / totalDays
        : spent / elapsedDays * totalDays;
    final percent = (max(0, projection) / budget.limitAmount * 100)
        .toStringAsFixed(0);

    return BudgetPredictionResult(
      text: hasHistory
          ? t.nitido_ai.budget_prediction_history(percent: percent)
          : t.nitido_ai.budget_prediction_pace(percent: percent),
      isFallback: !hasHistory,
    );
  }

  /// Whole days, also when the clocks change between both dates.
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
