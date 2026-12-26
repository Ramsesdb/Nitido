import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/transactions/form/dialogs/transaction_status_selector.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/presentation/widgets/outlined_button_stacked.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/date_time_picker.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class BulkEditTransactionModal extends StatelessWidget {
  const BulkEditTransactionModal({
    super.key,
    required this.transactionsToEdit,
    required this.onSuccess,
  });

  final List<MoneyTransaction> transactionsToEdit;

  final void Function() onSuccess;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    // A transfer can not have a category
    final withCategory = transactionsToEdit
        .where((transaction) => transaction.isIncomeOrExpense)
        .toList();

    return ModalContainer(
      title: t.transaction.edit_multiple,
      subtitle: t.transaction.list.selected_long(n: transactionsToEdit.length),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _buildSelectOption(
              text: t.transaction.list.bulk_edit.dates,
              iconData: Icons.calendar_month,
              onTap: () =>
                  openDateTimePicker(
                    context,
                    showTimePickerAfterDate: true,
                  ).then((date) {
                    if (date == null) {
                      return;
                    }
                    if (!context.mounted) return;

                    performUpdates(
                      context,
                      transactions: transactionsToEdit,
                      changes: TransactionsCompanion(date: Value(date)),
                    );
                  }),
            ),
            const SizedBox(height: 8),
            _buildSelectOption(
              text: t.transaction.list.bulk_edit.categories,
              iconData: Icons.category_rounded,
              onTap: withCategory.isEmpty
                  ? null
                  : () {
                      showCategoryPickerModal(
                        context,
                        modal: CategoryPicker(
                          selectedCategory: null,
                          categoryType: CategoryType.values,
                        ),
                      ).then((modalRes) {
                        if (modalRes == null) {
                          return;
                        }
                        if (!context.mounted) return;

                        performUpdates(
                          context,
                          transactions: withCategory,
                          changes: TransactionsCompanion(
                            categoryID: Value(modalRes.id),
                          ),
                        );
                      });
                    },
            ),
            const SizedBox(height: 8),
            _buildSelectOption(
              text: t.transaction.list.bulk_edit.status,
              iconData: Icons.fullscreen_rounded,
              onTap: () {
                showTransactioStatusModal(context, initialStatus: null).then((
                  modalRes,
                ) {
                  if (modalRes == null) {
                    return;
                  }
                  if (!context.mounted) return;

                  performUpdates(
                    context,
                    transactions: transactionsToEdit,
                    changes: TransactionsCompanion(
                      status: Value(modalRes.result),
                    ),
                  );
                });
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  OutlinedButtonStacked _buildSelectOption({
    required void Function()? onTap,
    required String text,
    required IconData iconData,
  }) {
    return OutlinedButtonStacked(
      text: text,
      onTap: onTap,
      alignLeft: true,
      alignBeside: true,
      fontSize: 18,
      padding: const EdgeInsets.all(16),
      iconData: iconData,
    );
  }

  Future<void> performUpdates(
    BuildContext context, {
    required List<MoneyTransaction> transactions,
    required TransactionsCompanion changes,
  }) async {
    final t = Translations.of(context);

    RouteUtils.popRoute();

    try {
      await TransactionService.instance.updateTransactions(
        transactions.map((transaction) => transaction.id),
        changes,
      );
    } catch (error) {
      NitidoSnackbar.error(SnackbarParams.fromError(error));
      return;
    }

    final skipped = transactionsToEdit.length - transactions.length;

    NitidoSnackbar.success(
      SnackbarParams(
        transactions.length <= 1
            ? t.transaction.edit_success
            : t.transaction.edit_multiple_success(x: transactions.length),
        message: skipped == 0
            ? null
            : t.transaction.list.bulk_edit.transfers_skipped(n: skipped),
      ),
    );

    onSuccess();
  }
}
