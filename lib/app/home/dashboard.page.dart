import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/currencies/refresh_exchange_rates.dart';
import 'package:nitido/app/currencies/widgets/currency_mode_picker.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_layout_body.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/defaults.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/add_widget_sheet.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/editable_widget_frame.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/total_balance_summary_widget.dart';
import 'package:nitido/app/home/widgets/backup_reminder_card.dart';
import 'package:nitido/app/home/widgets/dashboard_period_selector.dart';
import 'package:nitido/app/home/widgets/income_or_expense_card.dart';
import 'package:nitido/app/home/widgets/new_transaction_fl_button.dart';

import 'package:nitido/app/layout/page_context.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/edit_profile_modal.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/services/rate_providers/rate_refresh_service.dart';
import 'package:nitido/core/presentation/debug_page.dart';
import 'package:nitido/core/presentation/widgets/tappable.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/user_profile_builder.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver {
  DatePeriodState dateRangeService = const DatePeriodState();
  final ScrollController _scrollController = ScrollController();

  /// Toggle local de edit mode. Cuando es `true`, el body se reemplaza por
  /// un `ReorderableListView` con los widgets envueltos en
  /// `EditableWidgetFrame`. Spec `dashboard-edit-mode` § Toggle.
  bool _editing = false;

  String _rateSource = 'bcv';

  /// Phase 6.8 of `currency-modes-rework`: subscribe to the persisted
  /// `preferredRateSource` setting so external mutations (Settings page,
  /// onboarding rerun, Firebase sync) propagate to the dashboard without
  /// a manual reload. The subscription is cancelled in [dispose].
  StreamSubscription<String?>? _rateSourceSubscription;

  /// Phase 6.5/6.8: subscribe to the policy stream so the dashboard
  /// rebuilds (and downstream descendant widgets re-derive their layout)
  /// the moment the user switches modes from Settings — without forcing
  /// a manual reload. The actual policy value is consumed by self-
  /// subscribed widgets like [TotalBalanceSummaryWidget] (chip gating)
  /// and [IncomeOrExpenseCard] (single vs dual layout).
  StreamSubscription<CurrencyDisplayPolicy>? _policySubscription;

  /// Locking Hidden Mode limits the periods that can be shown
  StreamSubscription<bool>? _lockSubscription;

  /// Counter incremented on pull-to-refresh so descendant widgets that cache
  /// streams in `initState` (`TotalBalanceSummaryWidget`, etc.) see a changed
  /// prop in `didUpdateWidget` and re-subscribe.
  int _refreshTick = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // The last period that the user chose
    final saved = DatePeriod.tryFromJson(
      appStateData[AppDataKey.lastDashboardDatePeriod],
    );
    if (saved != null) dateRangeService = DatePeriodState(datePeriod: saved);

    _lockSubscription = HiddenModeService.instance.isLockedStream.listen((_) {
      if (mounted) setState(() {});
    });

    // Initialize the rate source from the persisted setting so multiple
    // tabs / sessions agree on the same value.
    final persisted = appStateSettings[SettingKey.preferredRateSource];
    if (persisted == 'bcv' || persisted == 'paralelo') {
      _rateSource = persisted!;
    }

    // Phase 6.8 — listen for external mutations to `preferredRateSource`
    // (Settings page, onboarding rerun, Firebase sync) so the dashboard
    // stays consistent without a manual reload.
    _rateSourceSubscription = UserSettingService.instance
        .getSettingFromDB(SettingKey.preferredRateSource)
        .listen((value) {
          if (!mounted) return;
          if (value == 'bcv' || value == 'paralelo') {
            if (_rateSource != value) setState(() => _rateSource = value!);
          }
        });

    // Phase 6.5/6.8 — drive a rebuild whenever the policy changes so
    // descendant widgets (which subscribe to the same stream
    // independently) get a fresh frame in step with the chip's new
    // gating. We don't need to retain the value locally — the
    // descendants own the state.
    _policySubscription = CurrencyDisplayPolicyResolver.instance.watch().listen(
      (_) {
        if (!mounted) return;
        setState(() {});
      },
    );

    // Kick off the layout load + fallback gate. This is fire-and-forget —
    // the StreamBuilder downstream observes the BehaviorSubject directly,
    // so the first frame renders an empty list and the second one renders
    // the loaded layout (or the fallback when the gate triggers).
    unawaited(DashboardLayoutService.instance.loadOrFallback());

    // When the app started there could be no accounts yet: this is also where
    // the onboarding and the sign-in end
    unawaited(RateRefreshService.instance.refreshIfNeeded());

    unawaited(repairPreferredCurrencyMode());
  }

  @override
  void dispose() {
    // Persist any pending layout edits before tearing down — covers the
    // case where the user backgrounds the app mid-edit. The service is a
    // singleton so this `flush()` is safe to call at every page dispose.
    unawaited(DashboardLayoutService.instance.flush());
    unawaited(_rateSourceSubscription?.cancel());
    unawaited(_policySubscription?.cancel());
    unawaited(_lockSubscription?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Spec `dashboard-edit-mode` § Persistencia (Scenario "App backgrounded
    // durante edición pendiente"): forzar el flush al pausar la app
    // garantiza que ediciones dentro de la ventana de 300 ms del debouncer
    // queden persistidas antes de que el SO mate el proceso.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(DashboardLayoutService.instance.flush());
    }
    if (state == AppLifecycleState.resumed) {
      unawaited(RateRefreshService.instance.refreshIfNeeded());

      // "This month" can be another month since the app was left. Building
      // again is enough: each widget compares the dates that it is showing.
      setState(() {});
    }
  }

  /// Toggle del edit mode. Al salir, fuerza un `flush()` para escribir las
  /// últimas mutaciones del debouncer antes de cambiar de pantalla.
  Future<void> _toggleEditing() async {
    if (_editing) {
      // Saliendo: persiste cualquier cambio pendiente.
      await DashboardLayoutService.instance.flush();
    }
    if (!mounted) return;
    setState(() => _editing = !_editing);
  }

  /// Replaces the layout with the default one.
  Future<void> _confirmAndResetLayout(BuildContext context) async {
    final t = Translations.of(context).home.dashboard_widgets;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(t.reset_to_goals_confirm_title),
          content: Text(t.reset_to_goals_confirm_message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(Translations.of(ctx).ui_actions.cancel),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t.reset_to_goals_action),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    DashboardLayoutService.instance.resetToFallback(
      DashboardLayoutDefaults.fallback(),
    );
    await DashboardLayoutService.instance.flush();
  }

  Future<void> _confirmAndRemove(WidgetDescriptor descriptor) async {
    final spec = DashboardWidgetRegistry.instance.get(descriptor.type);
    final name = spec?.displayName(context) ?? descriptor.type.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final t = Translations.of(ctx).home.dashboard_widgets;
        final ui = Translations.of(ctx).ui_actions;
        return AlertDialog(
          title: Text(t.remove_widget_title),
          content: Text(t.remove_widget_message.replaceAll('{name}', name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(ui.cancel),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t.remove_tooltip),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      DashboardLayoutService.instance.removeByInstanceId(descriptor.instanceId);
    }
  }

  void _openConfigEditor(WidgetDescriptor descriptor) {
    final spec = DashboardWidgetRegistry.instance.get(descriptor.type);
    final editor = spec?.configEditor;
    if (editor == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (ctx) => editor(ctx, descriptor),
    );
  }

  /// Pulling the dashboard downloads the rates and reads the figures again.
  Future<void> _refreshData() async {
    // Without a connection the circle does not spin forever: the download goes
    // on, and tells its result later
    await refreshExchangeRates(
      context,
      announce: false,
    ).timeout(const Duration(seconds: 15), onTimeout: () {});

    if (mounted) setState(() => _refreshTick++);
  }

  /// Persiste el cambio de fuente de tasas y propaga el nuevo valor a los
  /// widgets dinámicos vía el [DashboardScope]. Equivale al `setState` que
  /// tenía el viejo `_buildRateChip`.
  void _onRateSourceChanged(String source) {
    if (_rateSource == source) return;
    unawaited(
      UserSettingService.instance.setItem(
        SettingKey.preferredRateSource,
        source,
      ),
    );
    setState(() => _rateSource = source);
  }

  /// The chosen period, or this month while Hidden Mode is locked and the chosen
  /// one is not allowed.
  DatePeriodState get _period {
    final allowed = allowedPeriodTypes(
      isLocked: HiddenModeService.instance.isLocked,
    );

    return allowed == null ||
            allowed.contains(dateRangeService.datePeriod.periodType)
        ? dateRangeService
        : const DatePeriodState();
  }

  void _onPeriodChanged(DatePeriod period) {
    unawaited(
      AppDataService.instance.setItem(
        AppDataKey.lastDashboardDatePeriod,
        period.toJson(),
      ),
    );
    setState(() => dateRangeService = DatePeriodState(datePeriod: period));
  }

  @override
  Widget build(BuildContext context) {
    return PageFramework(
      title: t.home.title,
      enableAppBar: false,
      appBarBackgroundColor: Colors.transparent,
      floatingActionButton: ifIsInTabs(context)
          ? null
          : NewTransactionButton(
              key: const Key('dashboard--new-transaction-button'),
              scrollController: _scrollController,
            ),
      floatingActionButtonLocation: ExpandableFab.location,
      body: RefreshIndicator(
        onRefresh: _refreshData,
        // Single top-level subscription to the (already shared) visible
        // account ids stream — descendants receive `visibleIds` via the
        // [DashboardScope] instead of subscribing independently.
        child: StreamBuilder<List<String>>(
          stream: HiddenModeService.instance.visibleAccountIdsStream,
          builder: (context, snapshot) {
            final visibleIds = snapshot.data;
            final period = _period;

            return DashboardScope(
              dateRangeService: period,
              rateSource: _rateSource,
              onRateSourceChanged: _onRateSourceChanged,
              refreshTick: _refreshTick,
              visibleAccountIds: visibleIds,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                // To scroll the last widget above the + button
                padding: const EdgeInsets.only(bottom: 88),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(context),
                    TotalBalanceSummaryWidget(
                      dateRangeService: period,
                      rateSource: _rateSource,
                      onRateSourceChanged: _onRateSourceChanged,
                      refreshTick: _refreshTick,
                      showChart: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DashboardPeriodSelector(
                        period: period.datePeriod,
                        isLocked: HiddenModeService.instance.isLocked,
                        onChanged: _onPeriodChanged,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      // Without the hidden accounts. Nothing is shown until
                      // they are known.
                      child: IncomeExpenseCards(
                        periodState: period,
                        filters: visibleIds == null
                            ? null
                            : TransactionFilterSet(accountsIDs: visibleIds),
                        isLoading: visibleIds == null,
                        refreshTick: _refreshTick,
                      ),
                    ),

                    // Notices about the app, between the figures and the
                    // widgets of the user
                    const BackupReminderCard(),

                    // ── Edit mode banner (instrucciones cortas) ──
                    // Spec Wave 4 task 4.4: smooth fade for the banner so it
                    // doesn't pop in/out abruptly when toggling edit mode.
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: _editing
                          ? KeyedSubtree(
                              key: const ValueKey<String>('edit-banner'),
                              child: _buildEditBanner(context),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('edit-banner-empty'),
                            ),
                    ),
                    const SizedBox(height: 8),

                    // ── Body dinámico desde DashboardLayoutService ──
                    StreamBuilder<DashboardLayout>(
                      stream: DashboardLayoutService.instance.stream,
                      initialData: DashboardLayoutService.instance.current,
                      builder: (context, layoutSnapshot) {
                        final layout =
                            layoutSnapshot.data ?? DashboardLayout.empty();
                        // Spec Wave 4 task 4.4: animate the view ↔ edit
                        // body transition so widgets fade between the two
                        // renderers (300 ms is the same duration used by
                        // Material's default page transitions).
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: _editing
                              ? KeyedSubtree(
                                  key: const ValueKey<String>(
                                    'dashboard-body-edit',
                                  ),
                                  child: _DashboardEditBody(
                                    layout: layout,
                                    onDelete: _confirmAndRemove,
                                    onConfigure: _openConfigEditor,
                                  ),
                                )
                              : KeyedSubtree(
                                  key: const ValueKey<String>(
                                    'dashboard-body-view',
                                  ),
                                  child: DashboardLayoutBody(layout: layout),
                                ),
                        );
                      },
                    ),

                    if (kDebugMode)
                      TextButton(
                        onPressed: () {
                          RouteUtils.pushRoute(const DebugPage());
                        },
                        child: const Text('DEBUG PAGE'),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    child: Row(
      children: [
        Expanded(child: _buildWelcome(context)),
        const SizedBox(width: 8),
        _buildOptionsButton(context),
      ],
    ),
  );

  /// Tap it to edit the profile. A long press on the avatar unlocks Hidden
  /// Mode.
  Widget _buildWelcome(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tappable(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          builder: (context) {
            return const EditProfileModal();
          },
        );
      },
      bgColor: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: UserProfileBuilder(
          builder: (context, userName, avatar) => Row(
            spacing: 12,
            children: [
              // Short taps go to the surrounding Tappable
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onLongPress: _handleSecretTap,
                child: UserAvatarDisplay(
                  avatar: avatar,
                  size: 44,
                  backgroundColor: colors.primary.withValues(alpha: 0.16),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _greeting(context),
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    // Never cut: it takes the lines that it needs
                    Text(
                      userName ?? 'User',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The only button of the header: the options of the dashboard, or to finish
  /// editing it.
  Widget _buildOptionsButton(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets;
    final style = IconButton.styleFrom(
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
    );

    if (_editing) {
      return IconButton(
        tooltip: t.exit_edit_mode,
        style: style,
        icon: const Icon(Icons.check_rounded),
        onPressed: () => unawaited(_toggleEditing()),
      );
    }

    return PopupMenuButton<VoidCallback>(
      style: style,
      icon: const Icon(Icons.more_horiz_rounded),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => unawaited(_toggleEditing()),
          child: Text(t.edit_dashboard),
        ),
        PopupMenuItem(
          value: () => unawaited(_confirmAndResetLayout(context)),
          child: Text(t.reset_to_goals_action),
        ),
      ],
    );
  }

  String _greeting(BuildContext context) {
    final t = Translations.of(context).home;
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) return t.hello_day;
    if (hour >= 12 && hour < 19) return t.hello_afternoon;
    return t.hello_night;
  }

  /// Long-press handler of the avatar. Silently no-ops when Hidden
  /// Mode is disabled or already unlocked so users who don't have the
  /// feature never see the PIN modal.
  Future<void> _handleSecretTap() async {
    final enabled = await HiddenModeService.instance.isEnabled();
    if (!enabled) return;
    if (!HiddenModeService.instance.isLocked) return;
    if (!mounted) return;
    final ok = await showUnlockPinModal(context);
    if (!mounted) return;
    if (ok) {
      final pinT = Translations.of(context).settings.hidden_mode.pin;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pinT.unlocked),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// Banner de instrucciones que aparece debajo del header solo en edit
  /// mode.
  Widget _buildEditBanner(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: cs.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.18),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.touch_app_rounded, size: 18, color: cs.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                Translations.of(context).home.dashboard_widgets.edit_banner,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renderer del body cuando `_editing == true`. Spec
/// `dashboard-edit-mode`. Forza todos los items a `fullWidth` (ADR-5),
/// envuelve cada uno en `EditableWidgetFrame` y los coloca dentro de un
/// `ReorderableListView.builder`. Al final agrega un botón "+ Agregar
/// widget" que abre el `AddWidgetSheet`.
class _DashboardEditBody extends StatelessWidget {
  const _DashboardEditBody({
    required this.layout,
    required this.onDelete,
    required this.onConfigure,
  });

  final DashboardLayout layout;
  final void Function(WidgetDescriptor descriptor) onDelete;
  final void Function(WidgetDescriptor descriptor) onConfigure;

  @override
  Widget build(BuildContext context) {
    final registry = DashboardWidgetRegistry.instance;
    return DashboardVisibilityBuilder(
      layout: layout,
      builder: (context) => _buildBody(context, registry),
    );
  }

  Widget _buildBody(BuildContext context, DashboardWidgetRegistry registry) {
    // Only include descriptors whose type is registered. Unregistered types
    // (e.g. stale data from a future schema or a removed widget) must be
    // filtered out in BOTH view mode (DashboardLayoutBody) and edit mode so
    // they never appear as empty ghost frames.
    final descriptors = layout.widgets
        .where((d) => registry.get(d.type) != null)
        .toList(growable: false);

    // Pre-compute the mapping from filtered-list index → full-list index so
    // that reorder operations are applied to the correct positions in the
    // underlying layout (which may contain unregistered descriptors that are
    // invisible in the edit list but still occupy slots in the service list).
    final fullWidgets = layout.widgets;
    final indexMap = <int, int>{};
    var filteredIdx = 0;
    for (var i = 0; i < fullWidgets.length; i++) {
      if (registry.get(fullWidgets[i].type) != null) {
        indexMap[filteredIdx] = i;
        filteredIdx++;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        children: [
          // ReorderableListView necesita `shrinkWrap: true` y
          // `physics: NeverScrollable` para vivir dentro de un
          // SingleChildScrollView (el dashboard ya scrollea por su cuenta).
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            proxyDecorator: (child, index, animation) =>
                Material(type: MaterialType.transparency, child: child),
            itemCount: descriptors.length,
            onReorder: (from, to) {
              // Translate the filtered-list indices to full-list indices before
              // delegating to the service, which operates on layout.widgets
              // (unfiltered). Without this translation, unregistered widgets
              // silently shift the target positions and corrupt the order.
              final fullFrom = indexMap[from];
              if (fullFrom == null) return;

              // `to` in ReorderableListView semantics is the desired position
              // AFTER the removal of `from`. Map both boundary indices: the
              // "before-first" boundary (to == 0) stays 0; the "after-last"
              // boundary maps to fullWidgets.length. Interior positions map to
              // the full-list index of the filtered item at that slot.
              final int fullTo;
              if (to == 0) {
                fullTo = 0;
              } else if (to >= descriptors.length) {
                fullTo = fullWidgets.length;
              } else {
                fullTo = indexMap[to] ?? fullWidgets.length;
              }

              DashboardLayoutService.instance.reorder(fullFrom, fullTo);
            },
            itemBuilder: (context, index) {
              final descriptor = descriptors[index];
              final spec = registry.get(descriptor.type)!;
              // Si el widget tiene `shouldRender == false` ahora mismo, en
              // edit mode mostramos el frame con un placeholder en lugar
              // del builder real — el spec se reserva el derecho de
              // devolver `SizedBox.shrink()` cuando no tiene datos, pero
              // en edit mode el usuario necesita ver el slot para poder
              // quitarlo.
              final shouldRenderBody =
                  spec.shouldRender?.call(descriptor) ?? true;
              final built = shouldRenderBody
                  ? spec.builder(context, descriptor, editing: true)
                  : const SizedBox.shrink();
              return ReorderableDelayedDragStartListener(
                key: ValueKey<String>('edit-${descriptor.instanceId}'),
                index: index,
                child: EditableWidgetFrame(
                  descriptor: descriptor,
                  spec: spec,
                  showEmptyPlaceholder: !shouldRenderBody,
                  onDelete: () => onDelete(descriptor),
                  onConfigure: spec.configEditor != null
                      ? () => onConfigure(descriptor)
                      : null,
                  child: built,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(showAddWidgetSheet(context)),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  Translations.of(context).home.dashboard_widgets.add_widget,
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
