import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/visible_filters_builder.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

void showTransactionSelectorModal(
  BuildContext context, {
  required void Function(MoneyTransaction) onTransactionSelected,
  TransactionFilterSet initialFilters = const TransactionFilterSet(),
}) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => TransactionSelectorModal(
      onTransactionSelected: onTransactionSelected,
      initialFilters: initialFilters,
    ),
  );
}

class TransactionSelectorModal extends StatefulWidget {
  const TransactionSelectorModal({
    super.key,
    required this.onTransactionSelected,
    this.initialFilters = const TransactionFilterSet(),
  });

  final void Function(MoneyTransaction) onTransactionSelected;
  final TransactionFilterSet initialFilters;

  @override
  State<TransactionSelectorModal> createState() =>
      _TransactionSelectorModalState();
}

class _TransactionSelectorModalState extends State<TransactionSelectorModal> {
  late TransactionFilterSet _filters;

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.6,
      initialChildSize: 0.85,
      builder: (context, scrollController) {
        return ModalContainer(
          title: t.transaction.select,
          body: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  filled: false,
                  isDense: false,
                  labelText: t.general.tap_to_search,
                  floatingLabelStyle: TextStyle(height: -0.0005),
                  prefixIcon: Icon(Icons.search),
                  border: UnderlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _filters = _filters.copyWith(searchValue: value);
                  });
                },
              ),
              Expanded(
                child: VisibleFiltersBuilder(
                  filters: _filters,
                  builder: (context, filters) => TransactionListComponent(
                    filters: filters,
                    isScrollable: true,
                    separateUpcoming: false,
                    scrollController: scrollController,
                    showGroupDivider: false,
                    listPadding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).padding.bottom + 20,
                    ),
                    onEmptyList: NoResults(
                      showIllustration: false,
                      icon: Icons.search_off_rounded,
                      description: t.transaction.list.searcher_no_results,
                    ),
                    tileBuilder: (transaction) {
                      return TransactionListTile(
                        transaction: transaction,
                        heroTag: null,
                        onTap: () {
                          RouteUtils.popRoute();
                          widget.onTransactionSelected(transaction);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
