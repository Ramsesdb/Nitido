import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/accounts_filter_field.dart';
import 'package:nitido/app/categories/selectors/category_multi_selector.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/goal/goal_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/goal/goal_type_selector.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/count_indicator.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_field.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_form_field.dart';
import 'package:nitido/core/presentation/widgets/form_fields/list_tile_field.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class GoalFormPage extends StatefulWidget {
  const GoalFormPage({super.key, this.goalToEdit});

  final Goal? goalToEdit;

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  final _formKey = GlobalKey<FormState>();

  bool get isEditMode => widget.goalToEdit != null;

  TextEditingController nameController = TextEditingController();

  /// The decimals of the preferred currency, the one of the goals.
  int _decimals = 2;

  double? _readAmount(TextEditingController field, double? saved) =>
      parseEditedAmount(
        field.text,
        saved,
        decimalPlaces: _decimals,
        allowNegative: true,
      );

  TextEditingController amountController = TextEditingController();
  double? get amountToNumber =>
      _readAmount(amountController, widget.goalToEdit?.amount);

  TextEditingController initialAmountController = TextEditingController();
  double? get initialAmountToNumber =>
      _readAmount(initialAmountController, widget.goalToEdit?.initialAmount);

  GoalType goalType = GoalType.income;

  DateTime startDate = DateTime.now();
  DateTime? endDate;

  List<Category>? categories;
  Iterable<String>? accountsIDs;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      fillForm(widget.goalToEdit!);
    } else {
      initialAmountController.text = '0';
    }
    _loadDecimals();
  }

  /// Also writes the saved amounts with them.
  Future<void> _loadDecimals() async {
    final currency = await CurrencyService.instance
        .ensureAndGetPreferredCurrency()
        .first;
    if (!mounted) return;
    _decimals = currency.decimalPlaces;

    if (widget.goalToEdit case final goal?) {
      amountController.text = formatDecimalsForField(goal.amount, _decimals);
      initialAmountController.text = formatDecimalsForField(
        goal.initialAmount,
        _decimals,
      );
    }
  }

  Future<void> fillForm(Goal goal) async {
    nameController.text = goal.name;
    goalType = goal.type;
    startDate = goal.startDate;
    endDate = goal.endDate;

    categories = goal.trFilters.categoriesIds == null
        ? null
        : await CategoryService.instance
              .getCategories(
                predicate: (p0, p1) =>
                    p0.id.isIn(goal.trFilters.categoriesIds!),
              )
              .first;

    accountsIDs = goal.trFilters.accountsIDs;

    setState(() {});
  }

  void submitForm() {
    final t = Translations.of(context);

    if (_formKey.currentState?.validate() != true) return;
    _formKey.currentState!.save();

    if ((amountToNumber ?? 0) < 0 || (initialAmountToNumber ?? 0) < 0) {
      NitidoSnackbar.warning(SnackbarParams(t.goals.form.negative_warn));
      return;
    }

    final Goal toPush = Goal(
      id: isEditMode ? widget.goalToEdit!.id : generateUUID(),
      name: nameController.text,
      amount: amountToNumber!,
      initialAmount: initialAmountToNumber ?? 0,
      startDate: startDate,
      endDate: endDate,
      type: goalType,
      trFilters: TransactionFilterSetInDB(
        id: isEditMode ? widget.goalToEdit!.filterID : generateUUID(),
        categoriesIds: categories?.map((e) => e.id).toList(),
        accountsIDs: accountsIDs?.toList(),
      ),
    );

    Future<void> saveOperation = isEditMode
        ? GoalService.instance.updateGoal(toPush)
        : GoalService.instance.insertGoal(toPush);

    saveOperation
        .then((value) {
          RouteUtils.popRoute();
          NitidoSnackbar.success(
            SnackbarParams(
              isEditMode
                  ? t.goals.form.edit_success
                  : t.goals.form.create_success,
            ),
          );
        })
        .catchError((error) {
          NitidoSnackbar.error(SnackbarParams.fromError(error));
        });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: isEditMode ? t.goals.form.edit_title : t.goals.form.new_title,
      persistentFooterButtons: [
        PersistentFooterButton(
          child: FilledButton.icon(
            onPressed: () => submitForm(),
            icon: const Icon(Icons.save),
            label: Text(isEditMode ? t.ui_actions.save : t.ui_actions.add),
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
            children: [
              TextFormField(
                controller: nameController,
                maxLength: 25,
                validator: (value) => fieldValidator(value, isRequired: true),
                decoration: InputDecoration(
                  labelText: '${t.goals.form.name} *',
                  hintText: t.goals.form.name_hint,
                ),
              ),
              const SizedBox(height: 8),

              _FieldPair(
                first: TextFormField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: '${t.goals.form.target_amount} *',
                    suffix: _buildCurrencySuffix(),
                  ),
                  validator: (value) => amountValidator(
                    value,
                    isRequired: true,
                    decimalPlaces: _decimals,
                    allowNegative: true,
                  ),
                ),
                second: TextFormField(
                  controller: initialAmountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: t.goals.form.initial_amount,
                    suffix: _buildCurrencySuffix(),
                  ),
                  validator: (value) => amountValidator(
                    value,
                    decimalPlaces: _decimals,
                    allowNegative: true,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: TextEditingController(
                  text: goalType.title(context),
                ),
                mouseCursor: SystemMouseCursors.click,
                decoration: InputDecoration(
                  labelText: '${t.goals.type.display} *',
                  suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                  prefix: Container(
                    padding: const EdgeInsets.all(4),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: goalType.color(context).lighten(),
                    ),
                    child: Icon(
                      Goal.icon,
                      size: 14,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                ),
                readOnly: true,

                onTap: () {
                  showGoalTypeModal(context, initialType: goalType).then((
                    modalRes,
                  ) {
                    if (modalRes == null || modalRes.result == null) return;

                    setState(() {
                      goalType = modalRes.result!;
                    });
                  });
                },
              ),

              const SizedBox(height: 16),

              _FieldPair(
                first: DateTimeFormField(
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
                second: DateTimeFormField(
                  decoration: InputDecoration(
                    suffixIcon: const Icon(Icons.event),
                    labelText: t.general.time.end_date,
                  ),
                  mode: DateTimeFieldPickerMode.date,
                  initialDate: endDate,
                  firstDate: startDate,
                  dateFormat: DateFormat.yMMMd(),
                  onDateSelected: (DateTime value) {
                    setState(() {
                      endDate = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),
              const Divider(height: 8, thickness: 2),
              const SizedBox(height: 16),

              Text(
                t.general.filters,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),

              AccountsFilterField(
                accountsIDs: accountsIDs,
                onChanged: (ids) => setState(() => accountsIDs = ids),
              ),
              const SizedBox(height: 16),
              _buildCategorySelector(t),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(Translations t) {
    return StreamBuilder(
      stream: CategoryService.instance.getCategories(),
      builder: (context, snapshot) {
        List<Category>? selectedCategories = categories == null
            ? snapshot.data
            : (snapshot.data ?? [])
                  .where(
                    (element) =>
                        categories!.map((e) => e.id).contains(element.id),
                  )
                  .toList();

        return ListTileField(
          title: t.general.categories,
          leading: const Icon(Icons.category_rounded),
          trailing: CountIndicatorWithExpandArrow(
            countToDisplay: categories?.length,
          ),
          subtitle: categories != null
              ? selectedCategories!.map((e) => e.name).printFormatted()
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
    );
  }

  Widget _buildCurrencySuffix() {
    return StreamBuilder(
      stream: CurrencyService.instance.ensureAndGetPreferredCurrency(),
      builder: (context, snapshot) {
        return Text(snapshot.data?.symbol ?? '');
      },
    );
  }
}

/// Two fields side by side, or one under the other if they would be cut.
class _FieldPair extends StatelessWidget {
  const _FieldPair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final sideBySideWidth = MediaQuery.textScalerOf(context).scale(380);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < sideBySideWidth) {
          return Column(spacing: 16, children: [first, second]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
