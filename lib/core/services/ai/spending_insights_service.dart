import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_service.dart';
import 'package:nitido/core/services/ai/category_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SpendingInsightsResult {
  final String text;
  const SpendingInsightsResult(this.text);
}

class SpendingInsightsService {
  static final instance = SpendingInsightsService._();
  SpendingInsightsService._();

  static const _cacheKey = 'aiSpendingInsight';

  Future<SpendingInsightsResult?>? _inFlight;

  /// Compares the expenses of the period with the ones of the same days of the
  /// previous period.
  ///
  /// The answer is kept until the next day, as every one has a cost and the app
  /// asks for it in every start. [forceRefresh] asks for other one.
  Future<SpendingInsightsResult?> generateInsights({
    required DatePeriodState periodState,
    bool forceRefresh = false,
  }) => _inFlight ??= _generate(
    periodState,
    forceRefresh,
  ).whenComplete(() => _inFlight = null);

  Future<SpendingInsightsResult?> _generate(
    DatePeriodState periodState,
    bool forceRefresh,
  ) async {
    if (appStateSettings[SettingKey.nexusAiEnabled] != '1' ||
        appStateSettings[SettingKey.aiInsightsEnabled] != '1') {
      return null;
    }

    try {
      if (!await AiService.instance.isConfigured()) return null;

      final now = DateTime.now();
      final (periodStart, periodEnd) = periodState.getDates();
      final start = periodStart ?? now.subtract(const Duration(days: 30));
      final end = periodEnd != null && periodEnd.isBefore(now)
          ? periodEnd
          : now;

      final day = DateFormat('dd/MM/yyyy');
      final cacheId = [
        day.format(now),
        day.format(start),
        AiCredentialsStore.instance.activeProvider()?.name,
        appStateSettings[SettingKey.preferredCurrency],
        // The text may be about the hidden accounts
        HiddenModeService.instance.isLocked,
      ].join('|');
      final preferences = await SharedPreferences.getInstance();
      final cached = preferences.getStringList(_cacheKey);
      if (!forceRefresh && cached != null && cached.first == cacheId) {
        return SpendingInsightsResult(cached.last);
      }

      final previousStart =
          periodState
              .getDates(periodModifier: periodState.periodModifier - 1)
              .$1 ??
          start.subtract(end.difference(start));
      final sameDaysEnd = previousStart.add(end.difference(start));
      final previousEnd = sameDaysEnd.isBefore(start) ? sameDaysEnd : start;

      final current = await getStatsByCategory(
        from: start,
        to: end,
        type: TransactionType.expense,
      );
      final previous = await getStatsByCategory(
        from: previousStart,
        to: previousEnd,
        type: TransactionType.expense,
      );
      final previousAmounts = {
        for (final (:category, :amount) in previous.categories)
          category.id: amount,
      };

      final changes = [
        for (final (:category, :amount) in current.categories)
          if (amount > 0)
            (
              name: category.name,
              amount: amount,
              before: previousAmounts[category.id] ?? 0.0,
            ),
      ].sortedBy<num>((change) => -(change.amount - change.before).abs());

      if (changes.isEmpty) {
        return const SpendingInsightsResult(
          'No hay cambios significativos de gasto en el periodo.',
        );
      }

      final withoutRate = {
        ...current.currenciesWithoutRate,
        ...previous.currenciesWithoutRate,
      };
      final payload = [
        for (final (:name, :amount, :before) in changes.take(5))
          before <= 0
              ? '- Nuevo gasto: ${amount.toStringAsFixed(2)} en $name'
              : '- $name: ${amount.toStringAsFixed(2)} vs '
                    '${before.toStringAsFixed(2)} '
                    '(${((amount - before) / before * 100).toStringAsFixed(1)}%)',
        if (withoutRate.isNotEmpty)
          'No incluye los gastos en ${withoutRate.join(', ')}, que no tienen '
              'tasa.',
      ].join('\n');

      final response = await AiService.instance.complete(
        temperature: 0.5,
        messages: [
          {
            'role': 'system',
            'content':
                'Respondes en ESPANOL siempre. Sin markdown innecesario. '
                'Genera 2-3 frases claras y accionables sobre el comportamiento de gasto.',
          },
          {
            'role': 'user',
            'content':
                'Analiza estos cambios de gasto entre periodos:\n'
                'Moneda: ${appStateSettings[SettingKey.preferredCurrency]}\n'
                'Periodo actual: ${day.format(start)} - ${day.format(end)}\n'
                'Mismos dias del periodo anterior: ${day.format(previousStart)} - ${day.format(previousEnd)}\n'
                '$payload',
          },
        ],
      );

      if (response == null) {
        return const SpendingInsightsResult('IA no disponible');
      }

      await preferences.setStringList(_cacheKey, [cacheId, response]);
      return SpendingInsightsResult(response);
    } catch (e, st) {
      debugPrint('SpendingInsightsService: $e\n$st');
      return const SpendingInsightsResult('IA no disponible');
    }
  }
}
