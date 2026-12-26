import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/csv_import_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/supported-icon/supported_icon.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/loading_overlay.dart';
import 'package:nitido/core/routes/destinations.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class ImportCSVPage extends StatefulWidget {
  const ImportCSVPage({super.key});

  @override
  State<ImportCSVPage> createState() => _ImportCSVPageState();
}

const _rowsToPreview = 5;

class _ImportCSVPageState extends State<ImportCSVPage> {
  int currentStep = 0;

  List<List<String>>? csvData;
  List<String>? get csvHeaders => csvData?.first;

  /// If the app exported this file
  bool isNitidoFile = false;

  int? amountColumn;
  String? decimalSeparator;
  int? accountColumn;
  int? currencyColumn;
  int? dateColumn;

  final TextEditingController _dateFormatController = TextEditingController(
    text: 'yyyy-MM-dd HH:mm:ss',
  );

  int? categoryColumn;
  Category? defaultCategory;
  Account? defaultAccount;

  int? notesColumn;
  int? titleColumn;

  Future<void> readFile() async {
    try {
      final csvFile = await BackupDatabaseService().readFile();
      if (csvFile == null) return;

      final service = BackupDatabaseService();
      final rows = await service.processCsv(
        await service.readTextFile(csvFile),
      );

      if (rows.length < 2) {
        throw FormatException(t.backup.import.manual_import.errors.empty);
      }

      final columns = CsvColumns.fromHeaders(rows.first);

      if (!mounted) return;
      setState(() {
        csvData = rows;
        isNitidoFile = columns.isNitidoFile;
        amountColumn = columns.amount;
        accountColumn = columns.account;
        currencyColumn = columns.currency;
        dateColumn = columns.date;
        categoryColumn = columns.category;
        notesColumn = columns.notes;
        titleColumn = columns.title;

        _detectDecimalSeparator();
        _detectDateFormat();
      });
    } catch (err) {
      _showError(err);
    }
  }

  void _showError(Object error) => NitidoSnackbar.error(
    SnackbarParams.fromError(error is FormatException ? error.message : error),
  );

  /// The cells of a column with some text, without its header.
  Iterable<String> _valuesOf(int? column) => column == null
      ? const []
      : csvData!
            .skip(1)
            .map((row) => row[column])
            .where((cell) => cell.trim().isNotEmpty);

  void _detectDecimalSeparator() {
    decimalSeparator = isNitidoFile
        ? '.'
        : CsvImportService.detectDecimalSeparator(_valuesOf(amountColumn));
  }

  void _detectDateFormat() {
    final format = isNitidoFile
        ? BackupDatabaseService.csvDateFormat
        : CsvImportService.detectDateFormat(_valuesOf(dateColumn));

    if (format != null) _dateFormatController.text = format;
  }

  Widget selector({
    required String title,
    required String? inputValue,
    required SupportedIcon? icon,
    required Color? iconColor,
    required Function onClick,
    bool isRequired = false,
  }) {
    final t = Translations.of(context);

    icon ??= SupportedIconService.instance.defaultSupportedIcon;
    iconColor ??= Theme.of(context).colorScheme.primary;

    return TextFormField(
      controller: TextEditingController(
        text: inputValue ?? t.general.unspecified,
      ),
      readOnly: true,
      validator: (_) => fieldValidator(inputValue, isRequired: isRequired),
      onTap: () => onClick(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: title,
        suffixIcon: const Icon(Icons.arrow_drop_down),
        prefixIcon: Container(
          margin: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: IconDisplayer(mainColor: iconColor, supportedIcon: icon),
        ),
      ),
    );
  }

  /// Selector of any of the columns, except the [excluded] ones.
  DropdownButtonFormField<int> buildColumnSelector({
    required int? value,
    Set<int?> excluded = const {},
    String? labelText,
    String? helperText,
    bool isNullable = true,
    required void Function(int? value) onChanged,
  }) {
    labelText ??= t.backup.import.manual_import.select_a_column;

    return DropdownButtonFormField(
      // Another column can be set from outside
      key: ValueKey((labelText, value, csvData)),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: labelText,
        helperText: helperText,
        helperMaxLines: 3,
      ),
      items: [
        if (isNullable)
          DropdownMenuItem(value: null, child: Text(t.general.unspecified)),
        for (final (index, header) in csvHeaders!.indexed)
          if (index == value || !excluded.contains(index))
            DropdownMenuItem(
              value: index,
              child: Text(header, overflow: TextOverflow.ellipsis),
            ),
      ],
      onChanged: (value) => setState(() {
        if (dateColumn == value) dateColumn = null;
        if (notesColumn == value) notesColumn = null;
        if (titleColumn == value) titleColumn = null;
        if (amountColumn == value) amountColumn = null;
        if (accountColumn == value) accountColumn = null;
        if (currencyColumn == value) currencyColumn = null;
        if (categoryColumn == value) categoryColumn = null;

        onChanged(value);
      }),
    );
  }

  /// Asks if the movements that look repeated have to be skipped. Returns null if
  /// the user cancels.
  Future<bool?> _askForPossibleDuplicates(int count) {
    final texts = t.backup.import.manual_import;

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: Text(texts.possible_duplicates.title),
        content: Text(texts.possible_duplicates.descr(x: count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.ui_actions.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(texts.possible_duplicates.import_all),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.possible_duplicates.skip),
          ),
        ],
      ),
    );
  }

  Future<void> addTransactions({bool? skipPossibleDuplicates}) async {
    final texts = t.backup.import.manual_import;

    if (amountColumn == null || decimalSeparator == null) {
      NitidoSnackbar.warning(SnackbarParams(texts.steps_descr[1]));
      return;
    }

    final loadingOverlay = LoadingOverlay.of(context);
    loadingOverlay.show();

    final CsvImportResult result;

    try {
      result = await CsvImportService().importRows(
        csvData!,
        columns: CsvColumns(
          amount: amountColumn,
          account: accountColumn,
          currency: currencyColumn,
          date: dateColumn,
          category: categoryColumn,
          notes: notesColumn,
          title: titleColumn,
          isNitidoFile: isNitidoFile,
        ),
        decimalSeparator: decimalSeparator!,
        dateFormat: _dateFormatController.text,
        defaultCategory: defaultCategory!,
        defaultAccount: defaultAccount,
        skipPossibleDuplicates: skipPossibleDuplicates,
      );
    } catch (e) {
      Logger.printDebug(e);
      loadingOverlay.hide();

      NitidoSnackbar.error(
        SnackbarParams(
          texts.errors.nothing_saved,
          message: e is FormatException ? e.message : '$e',
          duration: const Duration(seconds: 10),
        ),
      );
      return;
    }

    loadingOverlay.hide();

    if (result.possibleDuplicates > 0) {
      if (!mounted) return;
      final skip = await _askForPossibleDuplicates(result.possibleDuplicates);
      if (skip == null || !mounted) return;

      return addTransactions(skipPossibleDuplicates: skip);
    }

    RouteUtils.popAllRoutesExceptFirst();
    tabsPageKey.currentState?.changePage(AppMenuDestinationsID.dashboard);

    final skipped = [
      if (result.duplicates > 0) texts.skipped_duplicates(x: result.duplicates),
      if (result.skippedTransferRows > 0)
        texts.skipped_transfers(x: result.skippedTransferRows),
    ];

    NitidoSnackbar.success(
      SnackbarParams(
        texts.success(x: result.imported),
        message: skipped.isEmpty ? null : skipped.join(' '),
        duration: Duration(seconds: skipped.isEmpty ? 4 : 10),
      ),
    );
  }

  Step buildStep({required int index, required List<Widget> content}) {
    return Step(
      title: Text(t.backup.import.manual_import.steps[index]),
      isActive: currentStep >= index,
      state: currentStep > index
          ? StepState.complete
          : currentStep == index
          ? StepState.editing
          : StepState.disabled,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.backup.import.manual_import.steps_descr[index]),
          const SizedBox(height: 24),
          ...content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.backup.import.manual_import.title,
      body: Stepper(
        type: StepperType.vertical,
        currentStep: currentStep,
        onStepTapped: (value) {
          setState(() {
            currentStep = value;
          });
        },
        controlsBuilder: (context, details) {
          bool nextButtonDisabled =
              currentStep == 0 && csvData == null ||
              currentStep == 3 && defaultCategory == null ||
              currentStep == 1 &&
                  (amountColumn == null || decimalSeparator == null) ||
              currentStep == 4 && _dateFormatController.text.isEmpty;

          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: currentStep == 5
                ? SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: nextButtonDisabled
                          ? null
                          : () => addTransactions(),
                      label: Text(t.backup.import.title),
                      icon: const Icon(Icons.check_rounded),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: nextButtonDisabled
                            ? null
                            : details.onStepContinue,
                        child: Text(t.ui_actions.continue_text),
                      ),
                      if (currentStep == 0 && csvData != null)
                        OutlinedButton.icon(
                          onPressed: () => readFile(),
                          icon: const Icon(Icons.upload_file_rounded),
                          label: Text(t.backup.import.select_other_file),
                        ),
                      if (currentStep == 2)
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              defaultAccount = null;
                            });
                          },
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(
                            t
                                .backup
                                .import
                                .manual_import
                                .remove_default_account,
                          ),
                        ),
                    ],
                  ),
          );
        },
        onStepContinue: () {
          setState(() => currentStep++);
        },
        steps: [
          buildStep(
            index: 0,
            content: [
              if (csvData == null) selectCsvButton(t, context),
              if (csvData != null) ...[
                csvPreviewTable(context),
                if (csvData!.length - _rowsToPreview >= 1)
                  Text(
                    t.backup.import.manual_import.more_rows(
                      n: csvData!.length - _rowsToPreview,
                    ),
                    textAlign: TextAlign.left,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                const SizedBox(height: 12),
              ],
            ],
          ),
          buildStep(
            index: 1,
            content: [
              if (csvHeaders != null) ...[
                buildColumnSelector(
                  value: amountColumn,
                  onChanged: (value) {
                    amountColumn = value;
                    _detectDecimalSeparator();
                  },
                ),
                if (amountColumn != null) ...[
                  const SizedBox(height: 16),
                  _decimalSeparatorSelector(),
                ],
              ],
            ],
          ),
          buildStep(
            index: 2,
            content: [
              if (csvHeaders != null) ...[
                buildColumnSelector(
                  value: accountColumn,
                  excluded: {amountColumn, currencyColumn},
                  onChanged: (value) => accountColumn = value,
                ),
                const SizedBox(height: 12),
                buildColumnSelector(
                  value: currencyColumn,
                  labelText: t.backup.import.manual_import.currency_column,
                  helperText:
                      t.backup.import.manual_import.currency_column_none,
                  excluded: {amountColumn, accountColumn},
                  onChanged: (value) => currencyColumn = value,
                ),
              ],
              const SizedBox(height: 12),
              selector(
                title: t.backup.import.manual_import.default_account,
                inputValue: defaultAccount?.name,
                icon: defaultAccount?.icon,
                iconColor: null,
                onClick: () async {
                  final modalRes = await showAccountSelectorBottomSheet(
                    context,
                    AccountSelectorModal(
                      allowMultiSelection: false,
                      filterSavingAccounts: true,
                      selectedAccounts: [?defaultAccount],
                    ),
                  );

                  if (modalRes != null && modalRes.isNotEmpty) {
                    setState(() {
                      defaultAccount = modalRes.first;
                    });
                  }
                },
              ),
            ],
          ),
          buildStep(
            index: 3,
            content: [
              if (csvHeaders != null)
                buildColumnSelector(
                  value: categoryColumn,
                  excluded: {amountColumn, accountColumn, currencyColumn},
                  onChanged: (value) => categoryColumn = value,
                ),
              const SizedBox(height: 12),
              selector(
                title: '${t.backup.import.manual_import.default_category} *',
                inputValue: defaultCategory?.name,
                icon: defaultCategory?.icon,
                isRequired: true,
                iconColor: defaultCategory != null
                    ? ColorHex.get(defaultCategory!.color)
                    : null,
                onClick: () async {
                  final modalRes = await showCategoryPickerModal(
                    context,
                    modal: CategoryPicker(
                      selectedCategory: null,
                      categoryType: const [CategoryType.B],
                    ),
                  );

                  if (modalRes != null) {
                    setState(() {
                      defaultCategory = modalRes;
                    });
                  }
                },
              ),
            ],
          ),
          buildStep(
            index: 4,
            content: [
              if (csvHeaders != null)
                buildColumnSelector(
                  value: dateColumn,
                  excluded: {
                    amountColumn,
                    accountColumn,
                    currencyColumn,
                    categoryColumn,
                  },
                  onChanged: (value) {
                    dateColumn = value;
                    _detectDateFormat();
                  },
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateFormatController,
                enabled: dateColumn != null,
                decoration: InputDecoration(
                  labelText: t.backup.import.manual_import.date_format,
                ),
                validator: (value) => fieldValidator(value),
                autovalidateMode: AutovalidateMode.always,
              ),
            ],
          ),
          buildStep(
            index: 5,
            content: [
              if (csvHeaders != null) ...[
                buildColumnSelector(
                  value: notesColumn,
                  labelText: t.backup.import.manual_import.note_column,
                  excluded: _usedColumns,
                  onChanged: (value) => notesColumn = value,
                ),
                const SizedBox(height: 16),
                buildColumnSelector(
                  value: titleColumn,
                  labelText: t.backup.import.manual_import.title_column,
                  excluded: _usedColumns,
                  onChanged: (value) => titleColumn = value,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Set<int?> get _usedColumns => {
    amountColumn,
    accountColumn,
    currencyColumn,
    dateColumn,
    categoryColumn,
  };

  Widget _decimalSeparatorSelector() {
    final texts = t.backup.import.manual_import;

    return DropdownButtonFormField<String>(
      key: ValueKey((amountColumn, csvData)),
      initialValue: decimalSeparator,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: texts.decimal_separator,
        helperText: decimalSeparator == null
            ? texts.decimal_separator_ask(
                x: _valuesOf(
                  amountColumn,
                ).firstWhere((cell) => cell.contains(RegExp('[.,]'))),
              )
            : null,
        helperMaxLines: 3,
      ),
      items: [
        DropdownMenuItem(
          value: '.',
          child: Text(texts.decimal_separator_point),
        ),
        DropdownMenuItem(
          value: ',',
          child: Text(texts.decimal_separator_comma),
        ),
      ],
      onChanged: (value) => setState(() => decimalSeparator = value),
    );
  }

  SingleChildScrollView csvPreviewTable(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.resolveWith<Color?>(
          (states) =>
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
        ),
        clipBehavior: Clip.hardEdge,
        headingTextStyle: Theme.of(context).textTheme.labelLarge,
        dataTextStyle: Theme.of(context).textTheme.bodySmall,
        columns: csvHeaders!
            .map((item) => DataColumn(label: Text(item)))
            .toList(),
        rows: [
          ...csvData!
              .sublist(
                1,
                _rowsToPreview > csvData!.length ? null : _rowsToPreview,
              )
              .map(
                (csvrow) => DataRow(
                  cells: csvrow
                      .map((csvItem) => DataCell(Text(csvItem)))
                      .toList(),
                ),
              ),
        ],
      ),
    );
  }

  InkWell selectCsvButton(Translations t, BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => readFile(),
      borderRadius: BorderRadius.circular(16),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: colors.outlineVariant,
          strokeWidth: 2,
          strokeCap: StrokeCap.round,
          dashPattern: const [6, 8],
          radius: const Radius.circular(16),
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 150),
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.add, size: 28, color: colors.primary),
              ),
              Text(
                t.backup.import.tap_to_select_file,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
