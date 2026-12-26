import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/calculator/calculator.page.dart';
import 'package:nitido/app/currencies/edit_currency_page.dart';
import 'package:nitido/app/currencies/exchange_rate_details.dart';
import 'package:nitido/app/currencies/exchange_rate_form.dart';
import 'package:nitido/app/currencies/refresh_exchange_rates.dart';
import 'package:nitido/app/currencies/widgets/currency_mode_picker.dart';
import 'package:nitido/app/currencies/widgets/rate_source_badge.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/models/currency/currency_mode.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/currency_selector_modal.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart' hide Skeleton;

import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';

class CurrencyManagerPage extends StatelessWidget {
  const CurrencyManagerPage({super.key});

  /// Open the 4-mode currency-mode picker and persist the result.
  ///
  /// Phase 5 task 5.1 + 5.2 + 5.3:
  ///   - Tile opens [showCurrencyModePicker] (4 options, Dual exposes
  ///     primary/secondary sub-pickers via [CurrencySelectorModal]).
  ///   - On confirm we call [computeModeWrites] + [persistCurrencyModeChange]
  ///     which writes ONLY [SettingKey.currencyMode],
  ///     [SettingKey.preferredCurrency], (conditionally)
  ///     [SettingKey.secondaryCurrency] and [SettingKey.preferredRateSource].
  ///   - The handler MUST NOT touch accounts or transactions tables — see
  ///     the spec invariant in `computeModeWrites` and the unit test in
  ///     `test/app/currencies/currency_mode_writes_test.dart`.
  ///   - Resolved decision #2: on Dual → Single switch we deliberately
  ///     omit [SettingKey.secondaryCurrency] from the write set so the
  ///     existing on-disk row is preserved.
  Future<void> changeCurrencyMode(BuildContext context) async {
    final currentMode = CurrencyMode.fromDb(
      appStateSettings[SettingKey.currencyMode],
    );
    final currentPrimary =
        appStateSettings[SettingKey.preferredCurrency] ?? 'USD';
    final currentSecondary = appStateSettings[SettingKey.secondaryCurrency];
    final currentRateSource =
        appStateSettings[SettingKey.preferredRateSource] ?? 'bcv';

    final choice = await showCurrencyModePicker(
      context: context,
      currentMode: currentMode,
      currentPrimary: currentPrimary,
      currentSecondary: currentSecondary,
    );
    if (choice == null) return;

    final writes = computeModeWrites(
      newMode: choice.mode,
      primary: choice.primary,
      secondary: choice.secondary,
      selectedRateSource: currentRateSource,
    );
    await persistCurrencyModeChange(writes);

    if (!context.mounted) return;
    NitidoSnackbar.success(
      SnackbarParams(_modeChangeMessage(context, choice.mode)),
    );
  }

  String _modeChangeMessage(BuildContext context, CurrencyMode mode) {
    final texts = Translations.of(context).currencies.mode;

    switch (mode) {
      case CurrencyMode.single_usd:
        return texts.updated_usd;
      case CurrencyMode.single_bs:
        return texts.updated_bs;
      case CurrencyMode.single_other:
        return texts.updated_other;
      case CurrencyMode.dual:
        return texts.updated_dual;
    }
  }

  String _modeName(
    BuildContext context,
    CurrencyMode mode,
    String primary,
    String? secondary,
  ) {
    final texts = Translations.of(context).currencies.mode;

    switch (mode) {
      case CurrencyMode.single_usd:
        return texts.single_usd;
      case CurrencyMode.single_bs:
        return texts.single_bs;
      case CurrencyMode.single_other:
        return texts.single_currency(currency: primary);
      case CurrencyMode.dual:
        return texts.dual_pair(primary: primary, secondary: secondary ?? 'VES');
    }
  }

  void changePreferredCurrency(BuildContext context, Currency newCurrency) {
    final t = Translations.of(context);

    confirmDialog(
      context,
      dialogTitle: t.currencies.change_preferred_currency_title,
      contentParagraphs: [Text(t.currencies.change_preferred_currency_msg)],
    ).then((isConfirmed) {
      if (isConfirmed != true) return;

      persistCurrencyModeChange(
        computePreferredCurrencyWrites(
          currentMode: CurrencyMode.fromDb(
            appStateSettings[SettingKey.currencyMode],
          ),
          currentPrimary:
              appStateSettings[SettingKey.preferredCurrency] ?? 'USD',
          currentSecondary: appStateSettings[SettingKey.secondaryCurrency],
          newPrimary: newCurrency.code,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: Translations.of(context).currencies.currency_manager,
      largeTitle: true,
      appBarActions: [
        // Entry point a la Calculadora FX (calculadora-fx Tanda 1, task 1.6).
        // Solo navegación; no modifica el resto de la página.
        IconButton(
          icon: const Icon(Icons.calculate_outlined),
          tooltip: t.home.quick_actions.go_to_calculator,
          onPressed: () => RouteUtils.pushRoute(const CalculatorPage()),
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded),
          tooltip: t.currencies.exchange_rate_refresh.title,
          onPressed: () => refreshExchangeRates(context),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          16,
        ).withSafeBottom(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            // At the top, as the rest of the page depends on it. The setting
            // is watched, so it updates when the bottom sheet closes
            CardWithHeader(
              title: t.currencies.mode.title,
              bodyPadding: const EdgeInsets.only(bottom: 4),
              body: StreamBuilder<String?>(
                stream: UserSettingService.instance.getSettingFromDB(
                  SettingKey.currencyMode,
                ),
                builder: (context, modeSnap) {
                  final mode = CurrencyMode.fromDb(modeSnap.data);
                  final primary =
                      appStateSettings[SettingKey.preferredCurrency] ?? 'USD';
                  final secondary =
                      appStateSettings[SettingKey.secondaryCurrency];

                  return ListTile(
                    leading: _CircleIcon(
                      icon: Icons.tune_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(
                      _modeName(context, mode, primary, secondary),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => changeCurrencyMode(context),
                  );
                },
              ),
            ),
            CardWithHeader(
              title: t.currencies.preferred_currency,
              bodyPadding: const EdgeInsets.only(bottom: 4),
              body: _buildPreferredCurrency(context),
            ),
            CardWithHeader(
              title: t.currencies.exchange_rates,
              bodyPadding: const EdgeInsets.only(bottom: 8),
              body: _buildExchangeRates(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferredCurrency(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: CurrencyService.instance.ensureAndGetPreferredCurrency(),
      builder: (context, snapshot) {
        final userCurrency = snapshot.data;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Skeletonizer(
              enabled: userCurrency == null,
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: userCurrency != null
                      ? userCurrency.displayFlagIcon(size: 42)
                      : Container(height: 42, width: 42, color: Colors.red),
                ),
                title: Text(
                  userCurrency == null
                      ? 'PLA - Placeholder'
                      : ('${userCurrency.name} - ${userCurrency.code}'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(t.currencies.tap_to_change_preferred_currency),
                onTap: () {
                  if (userCurrency == null) return;

                  showCurrencySelectorModal(
                    context,
                    CurrencySelectorModal(
                      preselectedCurrency: userCurrency,
                      onCurrencySelected: (newCurrency) async {
                        await Future.delayed(const Duration(milliseconds: 250));
                        if (!context.mounted) return;
                        changePreferredCurrency(context, newCurrency);
                      },
                    ),
                  );
                },
              ),
            ),
            ListTile(
              title: Text(t.currencies.currency_settings),
              trailing: const Icon(Icons.chevron_right_rounded),
              enabled: userCurrency != null,
              onTap: () {
                if (userCurrency != null) {
                  RouteUtils.pushRoute(
                    EditCurrencyPage(currency: userCurrency),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildExchangeRates(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: ExchangeRateService.instance.getExchangeRates(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final exchangeRates = snapshot.data!;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exchangeRates.isEmpty)
              // Data has loaded but is empty:
              NoResults(
                showIllustration: false,
                icon: Icons.currency_exchange,
                title: t.general.empty_warn,
                description: t.currencies.empty,
                bottom: FilledButton.tonalIcon(
                  onPressed: () => addExchangeRate(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t.currencies.exchange_rate_form.add),
                ),
              )
            else
              ListView.separated(
                itemCount: exchangeRates.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) =>
                    _buildRateTile(context, exchangeRates[index]),
                separatorBuilder: (context, index) {
                  return const Divider(indent: 68, endIndent: 16);
                },
              ),
            AnimatedExpanded(
              expand: exchangeRates.isNotEmpty,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Divider(indent: 68, endIndent: 16),
                  ListTile(
                    title: Text(t.currencies.exchange_rate_form.add),
                    minVerticalPadding: 16,
                    leading: _CircleIcon(
                      icon: Icons.add_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onTap: () => addExchangeRate(context),
                  ),
                  const Divider(indent: 68, endIndent: 16),
                  ListTile(
                    title: Text(t.currencies.exchange_rate_refresh.title),
                    subtitle: Text(t.currencies.exchange_rate_refresh.descr),
                    leading: _CircleIcon(
                      icon: Icons.currency_exchange,
                      color: AppColors.of(context).success,
                    ),
                    onTap: () => refreshExchangeRates(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRateTile(BuildContext context, ExchangeRate item) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: StreamBuilder(
          stream: CurrencyService.instance.getCurrencyByCode(item.currencyCode),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Bone.square(size: 42);
            }

            return snapshot.data!.displayFlagIcon(size: 42);
          },
        ),
      ),
      // They go to the next line when they do not fit
      title: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            item.currency.code,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          RateSourceBadge(rawSource: item.source),
        ],
      ),
      subtitle: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StreamBuilder(
            stream: CurrencyService.instance.getCurrencyByCode(
              item.currencyCode,
            ),
            builder: (context, snapshot) {
              return Skeletonizer(
                enabled: !snapshot.hasData,
                child: Text(snapshot.data?.name ?? BoneMock.name),
              );
            },
          ),
          Text(
            formatRate(
              item.exchangeRate,
              from: item.currencyCode,
              to: appStateSettings[SettingKey.preferredCurrency] ?? 'USD',
            ),
            style: Theme.of(
              context,
            ).textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      onTap: () async {
        final currency = await CurrencyService.instance
            .getCurrencyByCode(item.currencyCode)
            .first;

        if (currency == null) return;

        unawaited(
          RouteUtils.pushRoute(ExchangeRateDetailsPage(currency: currency)),
        );
      },
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color),
    );
  }
}
