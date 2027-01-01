import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/utils/logger.dart';

/// Renderer responsivo del cuerpo del dashboard.
///
/// Itera sobre `layout.widgets` y mapea cada `WidgetDescriptor` al builder
/// del [DashboardWidgetRegistry]. Layout regla:
///   - `WidgetSize.fullWidth` → ocupa todo el ancho disponible.
///   - `WidgetSize.medium` → 50% en breakpoints `>= md`, fullWidth en
///     viewports más estrechos. La heurística viene del spec
///     `dashboard-widgets` (no se introduce un grid librería externa, el
///     `Wrap` de Flutter es suficiente para 8 widgets).
///   - Cada hijo va envuelto en `KeyedSubtree(key: ValueKey(instanceId))`
///     para preservar el `State` interno entre reorders (spec
///     `dashboard-widgets` § Estabilidad por instanceId).
///
/// Cuando un descriptor referencia un `WidgetType` no registrado, el widget
/// se omite y se loguea un warning (spec `dashboard-widgets` § Build con
/// type ausente).
///
/// Vive en su propio archivo (en lugar de dentro de `dashboard.page.dart`)
/// para que el suite de tests pueda importarlo sin arrastrar las
/// dependencias pesadas del `DashboardPage` (FAB, AccountService, etc.).
class DashboardLayoutBody extends StatelessWidget {
  const DashboardLayoutBody({super.key, required this.layout, this.notice});

  final DashboardLayout layout;

  /// A notice of the app, with its own margins. It goes after the figures that
  /// start the layout.
  final Widget? notice;

  static const _figures = {
    WidgetType.totalBalanceSummary,
    WidgetType.periodSelector,
    WidgetType.incomeExpensePeriod,
  };

  @override
  Widget build(BuildContext context) =>
      DashboardVisibilityBuilder(layout: layout, builder: _buildBody);

  Widget _buildBody(BuildContext context) {
    if (layout.widgets.isEmpty) {
      // Empty layout: durante onboarding o tras un fallback aún no
      // resuelto. Renderizar nada — el header arriba ya da contexto.
      return notice ?? const SizedBox.shrink();
    }

    final registry = DashboardWidgetRegistry.instance;
    final breakpoint = BreakPoint.of(context);
    final isWide = breakpoint.isLargerOrEqualTo(BreakpointID.md);

    final slots = <DashboardLayoutSlot>[];
    for (final descriptor in layout.widgets) {
      final spec = registry.get(descriptor.type);
      if (spec == null) {
        Logger.printDebug(
          '[DashboardPage] Skipping descriptor ${descriptor.instanceId}: '
          'type ${descriptor.type.name} is not registered.',
        );
        continue;
      }
      // Spec auto-hide: si el predicado `shouldRender` existe y devuelve
      // `false`, no construimos el widget — evita tarjetas fantasma en
      // view mode. En edit mode este predicado se ignora (ver
      // `_DashboardEditBody` en `dashboard.page.dart`).
      final shouldRender = spec.shouldRender?.call(descriptor) ?? true;
      if (!shouldRender) continue;

      final built = spec.builder(context, descriptor, editing: false);
      final useHalfWidth = isWide && descriptor.size == WidgetSize.medium;
      slots.add(
        DashboardLayoutSlot(
          instanceId: descriptor.instanceId,
          halfWidth: useHalfWidth,
          type: descriptor.type,
          fullBleed: spec.isFullBleed?.call(descriptor) ?? false,
          child: built,
        ),
      );
    }

    // One or two widgets, when both are half as wide as the page
    final rows = <List<DashboardLayoutSlot>>[];
    for (final slot in slots) {
      final last = rows.lastOrNull;
      if (slot.halfWidth &&
          last != null &&
          last.length == 1 &&
          last.single.halfWidth) {
        last.add(slot);
      } else {
        rows.add([slot]);
      }
    }

    final noticeIndex = rows
        .takeWhile((row) => row.every((slot) => _figures.contains(slot.type)))
        .length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rows.isEmpty) ?notice,
          for (final (index, row) in rows.indexed) ...[
            if (index == noticeIndex) ?notice,
            SizedBox(height: _gapBefore(rows, index)),
            _buildRow(row),
          ],
          if (rows.isNotEmpty && noticeIndex == rows.length) ?notice,
        ],
      ),
    );
  }

  static double _gapBefore(List<List<DashboardLayoutSlot>> rows, int index) {
    if (index == 0) return rows.first.first.fullBleed ? 0 : 12;

    // The period is of the chart that is above it
    return rows[index].first.type == WidgetType.periodSelector &&
            rows[index - 1].first.fullBleed
        ? 4
        : 12;
  }

  Widget _buildRow(List<DashboardLayoutSlot> row) {
    if (row.first.fullBleed) return row.first;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: row.first.halfWidth
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: row.first),
                Expanded(child: row.elementAtOrNull(1) ?? const SizedBox()),
              ],
            )
          : row.first,
    );
  }
}

/// Builds again when any of the widgets of the [layout] could have to be shown
/// or hidden. See [DashboardWidgetSpec.shouldRender].
class DashboardVisibilityBuilder extends StatefulWidget {
  const DashboardVisibilityBuilder({
    super.key,
    required this.layout,
    required this.builder,
  });

  final DashboardLayout layout;
  final WidgetBuilder builder;

  @override
  State<DashboardVisibilityBuilder> createState() =>
      _DashboardVisibilityBuilderState();
}

class _DashboardVisibilityBuilderState
    extends State<DashboardVisibilityBuilder> {
  final Map<WidgetType, StreamSubscription<void>> _subscriptions = {};

  @override
  void initState() {
    super.initState();
    _updateSubscriptions();
  }

  @override
  void didUpdateWidget(DashboardVisibilityBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateSubscriptions();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions.values) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  void _updateSubscriptions() {
    final types = {for (final widget in widget.layout.widgets) widget.type};

    _subscriptions.removeWhere((type, subscription) {
      if (types.contains(type)) return false;

      unawaited(subscription.cancel());
      return true;
    });

    for (final type in types.difference(_subscriptions.keys.toSet())) {
      final changes = DashboardWidgetRegistry.instance
          .get(type)
          ?.visibilityChanges;
      if (changes == null) continue;

      _subscriptions[type] = changes().listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// Wraps a built widget in a stable [ValueKey] derived from the descriptor's
/// `instanceId` so reorders preserve subtree state.
class DashboardLayoutSlot extends StatelessWidget {
  const DashboardLayoutSlot({
    super.key,
    required this.instanceId,
    required this.type,
    required this.halfWidth,
    required this.fullBleed,
    required this.child,
  });

  final String instanceId;
  final WidgetType type;
  final bool halfWidth;
  final bool fullBleed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: ValueKey<String>('layout-slot-$instanceId'),
      child: child,
    );
  }
}
