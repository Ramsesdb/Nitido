import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/accounts_filter_field.dart';
import 'package:nitido/app/categories/selectors/category_multi_selector.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_field.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_form_field.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../core/presentation/widgets/count_indicator.dart';
import '../../core/presentation/widgets/form_fields/list_tile_field.dart';
import '../../core/presentation/widgets/persistent_footer_button.dart';

class BudgetFormPage extends StatefulWidget {
  const BudgetFormPage({super.key, this.budgetToEdit, required this.prevPage});

  final Budget? budgetToEdit;

  final Widget prevPage;

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  final _formKey = GlobalKey<FormState>();

  bool get isEditMode => widget.budgetToEdit != null;

  /// The decimals of the preferred currency, the one of the budgets.
  int _decimals = 2;

  TextEditingController valueController = TextEditingController();
  double? get valueToNumber => parseEditedAmount(
    valueController.text,
    widget.budgetToEdit?.limitAmount.abs(),
    decimalPlaces: _decimals,
    allowNegative: true,
  );

  TextEditingController nameController = TextEditingController();

  List<Category>? categories;
  Iterable<String>? accountsIDs;

  Periodicity? intervalPeriod = Periodicity.month;

  DateTime startDate = DateTime.now();
  DateTime? endDate;

  void submitForm() {
    final t = Translations.of(context);

    if (valueToNumber! < 0) {
      NitidoSnackbar.warning(SnackbarParams(t.budgets.form.negative_warn));
      return;
    }

    onSuccess() {
      RouteUtils.popRoute();

      NitidoSnackbar.success(
        SnackbarParams(
          isEditMode
              ? t.budgets.form.edit_success
              : t.budgets.form.create_success,
        ),
      );
    }

    final Budget toPush;

    toPush = Budget(
      id: isEditMode ? widget.budgetToEdit!.id : generateUUID(),
      name: nameController.text,
      limitAmount: valueToNumber!,
      intervalPeriod: intervalPeriod,
      startDate: intervalPeriod == null ? startDate : null,
      endDate: intervalPeriod == null ? endDate : null,
      trFilters: TransactionFilterSetInDB(
        id: generateUUID(),
        categoriesIds: categories?.map((e) => e.id).toList(),
        accountsIDs: accountsIDs?.toList(),
      ),
    );

    if (isEditMode) {
      BudgetServive.instance
          .updateBudget(toPush)
          .then((value) {
            onSuccess();
          })
          .catchError((error) {
            NitidoSnackbar.error(SnackbarParams.fromError(error));
          });
    } else {
      BudgetServive.instance
          .insertBudget(toPush)
          .then((value) {
            onSuccess();
          })
          .catchError((error) {
            NitidoSnackbar.error(SnackbarParams.fromError(error));
          });
    }
  }

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      fillForm(widget.budgetToEdit!);
    }
    _loadDecimals();
  }

  /// Also writes the saved amount with them.
  Future<void> _loadDecimals() async {
    final currency = await CurrencyService.instance
        .ensureAndGetPreferredCurrency()
        .first;
    if (!mounted) return;
    _decimals = currency.decimalPlaces;

    if (widget.budgetToEdit case final budget?) {
      valueController.text = formatDecimalsForField(
        budget.limitAmount.abs(),
        _decimals,
      );
    }
  }

  Future<void> fillForm(Budget budget) async {
    nameController.text = budget.name;

    if (budget.intervalPeriod == null) {
      startDate = budget.startDate!;
      endDate = budget.endDate;
    }

    categories = budget.trFilters.categoriesIds == null
        ? null
        : await CategoryService.instance
              .getCategories(
                predicate: (p0, p1) =>
                    p0.id.isIn(budget.trFilters.categoriesIds!),
              )
              .first;

    accountsIDs = budget.trFilters.accountsIDs;

    intervalPeriod = budget.intervalPeriod;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: isEditMode ? t.budgets.form.edit : t.budgets.form.title,
      persistentFooterButtons: [
        PersistentFooterButton(
          child: FilledButton.icon(
            onPressed: categories != null && categories!.isEmpty
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      submitForm();
                    }
                  },
            icon: const Icon(Icons.save),
            label: Text(
              isEditMode ? t.budgets.form.edit : t.budgets.form.create,
            ),
          ),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              TextFormField(
                controller: nameController,
                maxLength: 15,
                validator: (value) => fieldValidator(value, isRequired: true),
                decoration: InputDecoration(
                  labelText: '${t.budgets.form.name} *',
                ),
              ),
              TextFormField(
                controller: valueController,
                decoration: InputDecoration(
                  labelText: '${t.budgets.form.value} *',
                  hintText: 'Ex.: 200',
                  suffix: StreamBuilder(
                    stream: CurrencyService.instance
                        .ensureAndGetPreferredCurrency(),
                    builder: (context, snapshot) {
                      return Text(snapshot.data?.symbol ?? '');
                    },
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    amountValidator(
                      value,
                      isRequired: true,
                      decimalPlaces: _decimals,
                      allowNegative: true,
                    ) ??
                    (valueToNumber == 0
                        ? t.transaction.form.validators.zero
                        : null),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              DropdownButtonFormField(
                initialValue: intervalPeriod,
                // With big texts the chosen one does not fit
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: '${t.general.time.periodicity.display} *',
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      t.general.time.periodicity.no_repeat,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...List.generate(
                    Periodicity.values.length,
                    (index) => DropdownMenuItem(
                      value: Periodicity.values[index],
                      child: Text(
                        Periodicity.values[index].allThePeriodsText(context),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    intervalPeriod = value;
                  });
                },
              ),
              if (intervalPeriod == null)
                Row(
                  children: [
                    Expanded(
                      child: DateTimeFormField(
                        decoration: InputDecoration(
                          suffixIcon: const Icon(Icons.event),
                          labelText: '${t.general.time.start_date} *',
                        ),
                        mode: DateTimeFieldPickerMode.date,
                        initialDate: startDate,
                        lastDate: endDate,
                        dateFormat: DateFormat.yMMMd(),
                        validator: (e) =>
                            e == null ? t.general.validations.required : null,
                        onDateSelected: (DateTime value) {
                          setState(() {
                            startDate = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DateTimeFormField(
                        decoration: InputDecoration(
                          suffixIcon: const Icon(Icons.event),
                          labelText: '${t.general.time.end_date} *',
                        ),
                        mode: DateTimeFieldPickerMode.date,
                        initialDate: endDate,
                        firstDate: startDate,
                        dateFormat: DateFormat.yMMMd(),
                        validator: (e) =>
                            e == null ? t.general.validations.required : null,
                        onDateSelected: (DateTime value) {
                          setState(() {
                            endDate = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),

              const Divider(thickness: 2, height: 16),

              Text(
                t.general.filters,
                style: Theme.of(context).textTheme.titleMedium,
              ),

              AccountsFilterField(
                accountsIDs: accountsIDs,
                onChanged: (ids) => setState(() => accountsIDs = ids),
              ),
              StreamBuilder(
                stream: CategoryService.instance.getCategories(),
                builder: (context, snapshot) {
                  List<Category>? selectedCategories = categories == null
                      ? snapshot.data
                      : (snapshot.data ?? [])
                            .where(
                              (element) => categories!
                                  .map((e) => e.id)
                                  .contains(element.id),
                            )
                            .toList();

                  return ListTileField(
                    title: t.general.categories,
                    leading: const Icon(Icons.category_rounded),
                    trailing: CountIndicatorWithExpandArrow(
                      countToDisplay: categories?.length,
                    ),
                    subtitle: categories != null
                        ? selectedCategories!
                              .map((e) => e.name)
                              .printFormatted()
                        : t.categories.select.all,
                    onTap: () {
                      showMultiCategoryListModal(
                        context,
                        CategoryMultiSelectorModal(
                          selectedCategories: selectedCategories ?? [],
                        ),
                      ).then((selection) {
                        if (selection == null) return;

                        categories = selection.length == snapshot.data!.length
                            ? null
                            : selection;

                        setState(() {});
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
