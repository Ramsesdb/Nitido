import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

/// Builds with the [filters] once they also leave out what the Hidden Mode
/// hides, and again when the app is locked or unlocked.
class VisibleFiltersBuilder extends StatefulWidget {
  const VisibleFiltersBuilder({
    super.key,
    required this.filters,
    required this.builder,
  });

  final TransactionFilterSet filters;
  final Widget Function(BuildContext context, TransactionFilterSet filters)
  builder;

  @override
  State<VisibleFiltersBuilder> createState() => _VisibleFiltersBuilderState();
}

class _VisibleFiltersBuilderState extends State<VisibleFiltersBuilder> {
  late Stream<TransactionFilterSet> _visible = _watch();

  Stream<TransactionFilterSet> _watch() =>
      HiddenModeService.instance.applyTo(widget.filters);

  @override
  void didUpdateWidget(VisibleFiltersBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters != widget.filters) _visible = _watch();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _visible,
    builder: (context, snapshot) => switch (snapshot.data) {
      // Nothing is shown until it is known what is hidden
      null => const SizedBox.shrink(),
      final filters => widget.builder(context, filters),
    },
  );
}
