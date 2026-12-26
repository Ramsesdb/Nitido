import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/currencies/exchange_rate_form.dart';
import 'package:nitido/app/currencies/widgets/currency_edit_fields.dart';
import 'package:nitido/app/currencies/widgets/exchange_rate_evolution_chart.dart';
import 'package:nitido/app/currencies/widgets/rate_source_badge.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoint_container.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/exit_without_save_warn_dialog.dart';
import 'package:nitido/core/presentation/widgets/nitido_popup_menu_button.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/list_tile_action_item.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ExchangeRateDetailsPage extends StatefulWidget {
  const ExchangeRateDetailsPage({super.key, required this.currency});

  final Currency currency;

  @override
  State<ExchangeRateDetailsPage> createState() =>
      _ExchangeRateDetailsPageState();
}

class _ExchangeRateDetailsPageState extends State<ExchangeRateDetailsPage>
    with SingleTickerProviderStateMixin {
  List<ExchangeRate>? _originalRates;
  List<ExchangeRate>? _currentRates;
  final List<String> _deletedRateIds = [];

  final GlobalKey<CurrencyEditFieldsState> _currencyFormKey = GlobalKey();

  ExchangeRate? _selectedRate;
  late TabController _tabController;

  String get _preferredCurrency =>
      appStateSettings[SettingKey.preferredCurrency] ?? 'USD';

  /// The rate that the app uses on each day, the newest first. The same day can
  /// have several: the one that the user typed, BCV, parallel...
  List<ExchangeRate> get _ratesInForce {
    final rates = ExchangeRateTable(_currentRates ?? const []);

    final ids = {
      for (final rate in _currentRates ?? const <ExchangeRate>[])
        rates
            .rateInForce(
              rate.currencyCode,
              date: rate.date,
              source: appStateSettings[SettingKey.preferredRateSource],
            )
            ?.id,
    };

    return [
      for (final rate in _currentRates ?? const <ExchangeRate>[])
        if (ids.contains(rate.id)) rate,
    ];
  }

  /// Whether the rates are displayed as units of the currency for each
  /// preferred one. See [formatRate].
  bool get _isInverted => (_currentRates?.firstOrNull?.exchangeRate ?? 1) < 1;

  String _formatRate(ExchangeRate rate) => formatRate(
    rate.exchangeRate,
    from: _currency.code,
    to: _preferredCurrency,
  );

  /// Adds the rate instead of the one with the same id, and also of the one that
  /// the user typed before for that day.
  void _putRate(ExchangeRate rate) => setState(() {
    bool isReplaced(ExchangeRate other) =>
        other.id != rate.id &&
        RateSource.fromDb(other.source) == RateSource.manual &&
        DateUtils.isSameDay(other.date, rate.date);

    _deletedRateIds.addAll([
      for (final other in _currentRates!)
        if (isReplaced(other) && _originalRates!.any((r) => r.id == other.id))
          other.id,
    ]);

    _currentRates = [
      for (final other in _currentRates!)
        if (other.id != rate.id && !isReplaced(other)) other,
      rate,
    ]..sort((a, b) => b.date.compareTo(a.date));
  });

  /// The currency passed to the page, but with the updated info if edited.
  late Currency _currency;

  final breakpointChangeIn = BreakpointID.lg;
  final ScrollController scrollController = ScrollController();

  bool get _hasChanges {
    if (_originalRates == null || _currentRates == null) return false;

    if (_deletedRateIds.isNotEmpty) return true;
    if (_originalRates!.length != _currentRates!.length) return true;

    // Check for content changes in rates
    // This assumes order might be different, but usually we keep them sorted.
    // A simple check is to see if every item in _currentRates exists in _originalRates
    // But since we can edit rates, we need to check by ID and values.
    for (final rate in _currentRates!) {
      final original = _originalRates!
          .where((r) => r.id == rate.id)
          .firstOrNull;
      if (original == null) return true; // New rate
      if (original.exchangeRate != rate.exchangeRate ||
          original.date != rate.date) {
        return true; // Modified rate
      }
    }

    // Check for currency changes
    if (_currencyFormKey.currentState?.hasChanged ?? false) return true;

    return false;
  }

  @override
  void initState() {
    super.initState();

    _currency = widget.currency;
    _tabController = TabController(length: 2, vsync: this);

    getExchangeRates();
  }

  void getExchangeRates() {
    ExchangeRateService.instance
        .getExchangeRatesOf(widget.currency.code)
        .first
        .then((value) {
          setState(() {
            _originalRates = value;
            _currentRates = List.from(value);
            _deletedRateIds.clear();
          });
        });
  }

  void deleteAllRates() {
    setState(() {
      if (_originalRates != null) {
        for (final rate in _originalRates!) {
          if (!_deletedRateIds.contains(rate.id)) {
            _deletedRateIds.add(rate.id);
          }
        }
      }
      _currentRates?.clear();
    });
  }

  Future<void> deleteCurrency() async {
    final usage = await CurrencyService.instance.getCurrencyUsage(
      _currency.code,
    );

    if (!mounted) return;
    if (usage.isInUse) return _showCurrencyInUse(usage);

    final confirmed = await confirmDialog(
      context,
      icon: Icons.delete_forever_rounded,
      dialogTitle: t.currencies.currency_form.delete,
      contentParagraphs: [Text(t.currencies.currency_form.delete_warning)],
      confirmationText: t.ui_actions.delete,
      showCancelButton: true,
    );

    if (confirmed == true) {
      unawaited(
        CurrencyService.instance
            .deleteCurrency(_currency.code)
            .then((value) {
              NitidoSnackbar.success(
                SnackbarParams(t.currencies.currency_form.delete_success),
              );

              RouteUtils.popRoute();
            })
            .catchError((err) {
              NitidoSnackbar.error(SnackbarParams.fromError(err));
            }),
      );
    }
  }

  Future<void> _showCurrencyInUse(CurrencyUsage usage) async {
    // Do not reveal the accounts that the Hidden Mode hides
    final accounts = [
      for (final account in usage.accounts)
        if (account.type != AccountType.saving ||
            !HiddenModeService.instance.isLocked)
          account.name,
    ];

    final texts = t.currencies.currency_form;

    await confirmDialog(
      context,
      icon: Icons.info_outline_rounded,
      dialogTitle: texts.in_use,
      contentParagraphs: [
        Text(texts.in_use_descr),
        if (accounts.isNotEmpty)
          Text(texts.in_use_accounts(names: accounts.join(', '))),
        if (usage.debts.isNotEmpty)
          Text(
            texts.in_use_debts(
              names: usage.debts.map((debt) => debt.name).join(', '),
            ),
          ),
        if (usage.isDisplayCurrency) Text(texts.in_use_display),
      ],
    );
  }

  Future<void> saveChanges() async {
    final t = Translations.of(context);

    // 1. Delete removed rates
    if (_deletedRateIds.isNotEmpty) {
      await Future.wait(
        _deletedRateIds.map(
          (id) => ExchangeRateService.instance.deleteExchangeRateById(id),
        ),
      );
    }

    // 2. Upsert modified or new rates
    if (_currentRates != null) {
      final ratesToUpsert = _currentRates!.where((rate) {
        final original = _originalRates?.firstWhereOrNull(
          (r) => r.id == rate.id,
        );

        // If original is null, it is a new rate
        if (original == null) return true;

        // If values are different, it is a modified rate
        return original.exchangeRate != rate.exchangeRate ||
            original.date != rate.date;
      });

      try {
        for (final rate in ratesToUpsert) {
          await ExchangeRateService.instance.saveManualRate(rate);
        }
      } on MissingBaseRateException catch (e) {
        NitidoSnackbar.error(
          SnackbarParams(
            t.currencies.exchange_rate_form.missing_base_rate(
              currency: e.currencyCode,
            ),
          ),
        );

        return;
      }
    }

    // 3. Save currency changes if any
    final formState = _currencyFormKey.currentState;

    if (formState?.hasChanged ?? false) {
      final updatedCurrency = _currency.copyWith(
        code: formState!.code,
        name: formState.displayName,
        symbol: formState.symbol,
        decimalPlaces: formState.decimalPlaces,
        type: formState.currencyType.dbValue,
      );

      await CurrencyService.instance.updateCurrency(
        _currency.code,
        updatedCurrency,
      );

      _currency =
          await CurrencyService.instance
              .getCurrencyByCode(updatedCurrency.code)
              .first ??
          _currency;

      setState(() {});
    }

    NitidoSnackbar.success(
      SnackbarParams(t.currencies.currency_form.edit_success),
    );
    getExchangeRates();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final emptyTextWidget = Text(
      _currentRates == null ? '1.0000 (Exa 14, 2025)' : '--',
    );

    final displayRate = _selectedRate ?? _ratesInForce.firstOrNull;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (_hasChanges) {
          showExitWithoutSaveWarnDialog(context);
        }
      },
      child: PageFramework(
        title: _currency.name,
        appBarActions: [
          NitidoPopupMenuButton(
            actionItems: [
              ListTileActionItem(
                label: t.currencies.exchange_rate_form.remove_all,
                icon: Icons.settings_backup_restore_rounded,
                onClick: () => deleteAllRates(),
              ),
              ListTileActionItem(
                label: t.ui_actions.delete,
                role: ListTileActionRole.delete,
                icon: Icons.delete_forever_rounded,
                onClick: _currency.isDefault ? null : () => deleteCurrency(),
              ),
            ],
          ),
        ],
        tabBar: BreakPoint.of(context).isLargerOrEqualTo(breakpointChangeIn)
            ? null
            : TabBar(
                controller: _tabController,
                tabs: [
                  for (final title in [
                    t.general.details,
                    t.currencies.historical,
                  ])
                    Tab(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(title),
                      ),
                    ),
                ],
              ),
        persistentFooterButtons: [
          PersistentFooterButton(
            child: FilledButton.icon(
              onPressed: !_hasChanges
                  ? null
                  : () async {
                      await saveChanges();
                    },
              icon: const Icon(Icons.save_rounded),
              label: Text(t.ui_actions.save_changes),
            ),
          ),
        ],
        body: BreakpointContainer(
          lgChild: buildDesktopLayout(context, displayRate, emptyTextWidget),
          child: buildMobileLayout(context, displayRate, emptyTextWidget),
        ),
      ),
    );
  }

  Widget buildDesktopLayout(
    BuildContext context,
    ExchangeRate? displayRate,
    Text emptyTextWidget,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildCurrentExchangeRateTile(context, displayRate),
              Expanded(child: secondTabContent(context)),
            ],
          ),
        ),
        Flexible(child: firstTabContent(emptyTextWidget)),
      ],
    );
  }

  Widget buildMobileLayout(
    BuildContext context,
    ExchangeRate? displayRate,
    Text emptyTextWidget,
  ) {
    return Column(
      children: [
        const SizedBox(height: 8),
        buildCurrentExchangeRateTile(context, displayRate),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              firstTabContent(emptyTextWidget),
              secondTabContent(context),
            ],
          ),
        ),
      ],
    );
  }

  Skeletonizer buildCurrentExchangeRateTile(
    BuildContext context,
    ExchangeRate? displayRate,
  ) {
    return Skeletonizer(
      enabled: _currentRates == null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: DecoratedBox(
          decoration: cardSurfaceDecoration(context),
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              title: Text(
                displayRate != null
                    ? DateFormat.yMMMd().format(displayRate.date)
                    : '--',
              ),
              titleTextStyle: Theme.of(context).textTheme.labelMedium,
              leading: Skeleton.keep(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: _currency.displayFlagIcon(size: 42),
                ),
              ),
              subtitle: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (displayRate == null)
                    Text(t.currencies.historical_empty)
                  else ...[
                    // Shrinks instead of splitting the figure in two lines
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _formatRate(displayRate),
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    RateSourceBadge(rawSource: displayRate.source),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget secondTabContent(BuildContext context) {
    final t = Translations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_currentRates != null && MediaQuery.of(context).size.height > 550)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 0, 8),
            child: ExchangeRateEvolutionChart(
              exchangeRates: _ratesInForce,
              isInverted: _isInverted,
              onHover: (rate) {
                setState(() {
                  _selectedRate = rate;
                });
              },
            ),
          ),

        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  t.currencies.historical,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final newRate = await showExchangeRateFormDialog(
                    context,
                    ExchangeRateFormDialog(currency: widget.currency),
                  );

                  if (newRate != null) _putRate(newRate);
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(t.ui_actions.add),
              ),
            ],
          ),
        ),
        if (_currentRates != null)
          Flexible(
            child: Builder(
              builder: (context) {
                if (_currentRates!.isEmpty) {
                  return NoResults(
                    showIllustration: false,
                    icon: Icons.history_rounded,
                    description: t.currencies.historical_empty,
                  );
                }

                if (BreakPoint.of(context).isSmallerThan(breakpointChangeIn)) {
                  return buildExchangeRateList();
                }

                return RawScrollbar(
                  thumbVisibility: true,
                  controller: scrollController,
                  thumbColor: Theme.of(context).colorScheme.onSecondaryContainer
                      .withValues(alpha: 0.3)
                      .darkenPastel(amount: 0.3),
                  radius: Radius.circular(20),
                  thickness: 10,
                  child: buildExchangeRateList(),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _editRate(ExchangeRate item) async {
    final updatedRate = await showExchangeRateFormDialog(
      context,
      ExchangeRateFormDialog(exchangeRateToEdit: item),
    );

    if (updatedRate != null) _putRate(updatedRate);
  }

  void _deleteRate(ExchangeRate item) {
    setState(() {
      _currentRates!.removeWhere((r) => r.id == item.id);
      if (_originalRates!.any((r) => r.id == item.id)) {
        _deletedRateIds.add(item.id);
      }
    });
  }

  ListView buildExchangeRateList() {
    final t = Translations.of(context);
    final isLargeScreen = BreakPoint.of(context).isLargerThan(BreakpointID.md);

    return ListView.separated(
      shrinkWrap: true,
      controller: scrollController,
      itemCount: _currentRates!.length,
      itemBuilder: (context, index) {
        final item = _currentRates![index];

        return ListTile(
          title: Text(DateFormat.yMMMMd().format(item.date)),
          subtitle: Row(
            spacing: 8,
            children: [
              Flexible(child: Text(_formatRate(item))),
              RateSourceBadge(rawSource: item.source),
            ],
          ),
          contentPadding: EdgeInsetsDirectional.only(
            start: 16,
            end: isLargeScreen ? 0 : 8,
          ),
          trailing: isLargeScreen
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      iconSize: 18,
                      icon: const Icon(Icons.edit_rounded),
                      onPressed: () => _editRate(item),
                      tooltip: t.ui_actions.edit,
                    ),
                    IconButton(
                      iconSize: 18,
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteRate(item),
                      tooltip: t.ui_actions.delete,
                    ),
                  ],
                )
              : NitidoPopupMenuButton(
                  actionItems: [
                    ListTileActionItem(
                      label: t.ui_actions.edit,
                      icon: Icons.edit_rounded,
                      onClick: () => _editRate(item),
                    ),
                    ListTileActionItem(
                      label: t.ui_actions.delete,
                      icon: Icons.delete,
                      role: ListTileActionRole.delete,
                      onClick: () => _deleteRate(item),
                    ),
                  ],
                ),
        );
      },
      separatorBuilder: (context, index) {
        return const Divider();
      },
    );
  }

  SingleChildScrollView firstTabContent(Text emptyTextWidget) {
    final ratesByValue = _ratesInForce.sortedBy((rate) => rate.exchangeRate);

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DecoratedBox(
              decoration: cardSurfaceDecoration(context),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    for (final (title, exchangeRate) in [
                      (
                        t.currencies.min_exchange_rate,
                        _isInverted
                            ? ratesByValue.lastOrNull
                            : ratesByValue.firstOrNull,
                      ),
                      (
                        t.currencies.max_exchange_rate,
                        _isInverted
                            ? ratesByValue.firstOrNull
                            : ratesByValue.lastOrNull,
                      ),
                    ])
                      Skeletonizer(
                        enabled: _currentRates == null,
                        child: ListTile(
                          title: Skeleton.keep(child: Text(title)),
                          subtitle: exchangeRate != null
                              ? Text(
                                  '${_formatRate(exchangeRate)} '
                                  '(${DateFormat.yMMMd().format(exchangeRate.date)})',
                                )
                              : emptyTextWidget,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          if (!BreakPoint.of(
            context,
          ).isLargerOrEqualTo(breakpointChangeIn)) ...[
            CurrencyEditFields(
              key: _currencyFormKey,
              currency: _currency,
              isInFormMode: false,
              onChanged: () => setState(() {}),
            ),
          ],

          if (BreakPoint.of(context).isLargerOrEqualTo(breakpointChangeIn)) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: CardWithHeader(
                title: t.currencies.currency_settings,
                body: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Divider(height: 4),
                    CurrencyEditFields(
                      key: _currencyFormKey,
                      currency: _currency,
                      onChanged: () => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
