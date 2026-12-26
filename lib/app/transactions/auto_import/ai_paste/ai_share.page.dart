import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/auto_import/widgets/mailbox_notices.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_share.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/sensitive_clipboard.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

enum _Period { thisMonth, lastMonth, last30Days, custom }

/// What the user tells their AI: by the clipboard, the instructions to write the
/// blocks of "Paste from AI" or a summary to ask about their accounts, or the
/// names that the mailbox of Claude gives it. Only what is checked here is in it,
/// and it is shown before.
class AiSharePage extends StatefulWidget {
  const AiSharePage({super.key, this.isSummary = false}) : isMailbox = false;

  const AiSharePage.mailbox({super.key}) : isSummary = false, isMailbox = true;

  final bool isSummary;
  final bool isMailbox;

  @override
  State<AiSharePage> createState() => _AiSharePageState();
}

class _AiSharePageState extends State<AiSharePage> {
  /// Null until it is loaded.
  AiCatalog? _catalog;
  AiChoices _saved = const AiChoices();

  final _excludedAccounts = <String>{};
  final _excludedCategories = <String>{};
  final _nicknames = <String, TextEditingController>{};

  /// What each account is called when the user writes no name.
  final _defaultNames = <String, String>{};

  var _period = _Period.thisMonth;
  DateTimeRange? _customRange;

  String? _preview;
  var _previewRequest = 0;

  /// While the preview does not have the last change, it is not copied.
  var _isUpdating = true;
  var _isSharing = false;

  /// In the mailbox, saving accounts are not shared while the Hidden Mode is on.
  var _isHiding = false;

  late final StreamSubscription<bool> _lockChanges;

  @override
  void initState() {
    super.initState();
    _load();
    // What was loaded may be of accounts that have to be hidden now
    _lockChanges = HiddenModeService.instance.isLockedStream.skip(1).listen((
      _,
    ) {
      // Meanwhile, nothing of before can be copied
      _previewRequest++;
      setState(() => _isUpdating = true);
      _load();
    });
  }

  @override
  void dispose() {
    _lockChanges.cancel();
    for (final controller in _nicknames.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final catalog = await AiCatalog.load();
    final saved = await AiChoices.load();
    final isHiding =
        widget.isMailbox && await HiddenModeService.instance.isEnabled();
    if (!mounted) return;

    _saved = saved;
    _isHiding = isHiding;
    if (_catalog == null) {
      _excludedAccounts.addAll(saved.excludedAccounts);
      _excludedCategories.addAll(saved.excludedCategories);
    }
    final texts = Translations.of(context).ai_paste;
    // The closed ones go after the open ones, so these keep their numbers
    final all = [...catalog.accounts, ...catalog.closedAccounts];
    for (final (i, account) in all.indexed) {
      // The numbers of the accounts are only told if the user writes them
      final clean = shareableName(account.name);
      final name = clean.isEmpty ? '${texts.unnamed_account} ${i + 1}' : clean;
      _defaultNames[account.id] = name;
      _nicknames.putIfAbsent(
        account.id,
        () => TextEditingController(
          text:
              saved.nicknames[account.id] ??
              (name == account.name.trim() ? '' : name),
        ),
      );
    }
    setState(() => _catalog = catalog);
    await _updatePreview();
  }

  /// The accounts that can be checked. The summary also has the ones closed
  /// since its period started: what moved in them counts.
  List<Account> get _accounts => [
    for (final account in _catalog!.accounts)
      // While the app is locked, the server keeps what was sent
      if (!_isHiding || account.type != AccountType.saving) account,
    if (widget.isSummary)
      for (final account in _catalog!.closedAccounts)
        if (!account.closingDate!.isBefore(_range.$1)) account,
  ];

  String _nameOf(Account account) {
    final nickname = _nicknames[account.id]!.text.trim();
    return nickname.isEmpty ? _defaultNames[account.id]! : nickname;
  }

  /// Whether the name that the AI is told can not be read from the account
  /// later: the user wrote it, or it is the number given to one without a name.
  bool _isNameToKeep(Account account) {
    final name = _nameOf(account);
    return name != account.name &&
        (name != _defaultNames[account.id] ||
            shareableName(account.name).isEmpty &&
                !_excludedAccounts.contains(account.id));
  }

  /// Two accounts with the same name could not be told apart.
  bool _isNameTaken(Account account) {
    String key(String name) =>
        LearnedChoices.normalizedPayee(name) ?? name.trim().toLowerCase();

    if (_excludedAccounts.contains(account.id)) return false;
    final name = key(_nameOf(account));
    return _accounts.any(
      (other) =>
          other.id != account.id &&
          (key(other.name) == name ||
              !_excludedAccounts.contains(other.id) &&
                  key(_nameOf(other)) == name),
    );
  }

  String _categoryName(Category category) => shareableName(
    [?category.parentCategory?.name, category.name].join(' > '),
  );

  bool _isExcluded(Category category) =>
      AiChoices.isCategoryExcluded(_excludedCategories, category);

  (DateTime, DateTime) get _range {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return switch (_period) {
      _Period.thisMonth => (DateTime(now.year, now.month), today),
      _Period.lastMonth => (
        DateTime(now.year, now.month - 1),
        DateTime(now.year, now.month, 0),
      ),
      _Period.last30Days => (
        DateTime(now.year, now.month, now.day - 29),
        today,
      ),
      _Period.custom => (_customRange!.start, _customRange!.end),
    };
  }

  Future<void> _updatePreview() async {
    final request = ++_previewRequest;
    _isUpdating = true;
    final t = Translations.of(context);
    final catalog = _catalog!;
    final accounts = [
      for (final account in _accounts)
        if (!_excludedAccounts.contains(account.id))
          (account: account, name: _nameOf(account)),
    ];

    List<String> categoryNames(bool Function(CategoryType) isOfType) => [
      for (final category in catalog.categories)
        if (!_isExcluded(category) &&
            isOfType(category.type) &&
            _categoryName(category).isNotEmpty)
          _categoryName(category),
    ];

    final String preview;
    if (widget.isMailbox) {
      preview = _mailboxPreview(t, catalog);
    } else if (widget.isSummary) {
      final (from, to) = _range;
      preview = await aiSummary(
        t,
        accounts: accounts,
        from: from,
        to: to,
        categoryName: (MoneyTransaction transaction) {
          final category = transaction.category;
          final name = category == null || _isExcluded(category)
              ? ''
              : _categoryName(category);
          return name.isEmpty ? t.ai_paste.summary_text.other_categories : name;
        },
        now: DateTime.now(),
      );
    } else {
      preview = aiInstructions(
        t,
        accounts: accounts,
        expenseCategories: categoryNames((type) => type.isExpense),
        incomeCategories: categoryNames((type) => type.isIncome),
        now: DateTime.now(),
      );
    }

    if (mounted && request == _previewRequest) {
      setState(() {
        _preview = preview;
        _isUpdating = false;
      });
    }
  }

  /// What the server is going to be told.
  String _mailboxPreview(Translations t, AiCatalog catalog) {
    final shared = mailboxCatalog(
      accounts: [
        for (final account in _accounts)
          if (!_excludedAccounts.contains(account.id))
            (
              account: account,
              // The name that is saved, as the server gets it
              name: _isNameToKeep(account)
                  ? _nameOf(account)
                  : shareableName(account.name),
            ),
      ],
      categories: [
        for (final category in catalog.categories)
          if (!_isExcluded(category)) category,
      ],
    );
    final categories = shared['categorias'] as List<Map<String, Object>>;
    List<String> namesOfType(String type) => [
      for (final category in categories)
        if (category['tipo'] == type || category['tipo'] == 'ambos')
          [?category['padre'], category['nombre']].join(' > '),
    ];
    String list(List<String> names) => names.isEmpty ? '-' : names.join('; ');

    return [
      '${t.ai_paste.accounts}: ${list([for (final account in shared['cuentas'] as List<Map<String, Object>>) '${account['nombre']} (${account['moneda']})'])}',
      '${t.ai_paste.prompt.expense_categories} ${list(namesOfType('gasto'))}',
      '${t.ai_paste.prompt.income_categories} ${list(namesOfType('ingreso'))}',
    ].join('\n');
  }

  void _change(VoidCallback change) {
    setState(change);
    _updatePreview();
  }

  Future<void> _setPeriod(_Period period) async {
    if (period == _Period.custom) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
        initialDateRange: _customRange,
      );
      if (picked == null || !mounted) return;
      _customRange = picked;
    }
    _change(() => _period = period);
  }

  Future<void> _saveChoices() {
    final accounts = _accounts;
    final shown = {for (final account in accounts) account.id};

    return AiChoices(
      excludedAccounts: _excludedAccounts,
      excludedCategories: _excludedCategories,
      nicknames: {
        // Also the ones of the accounts that can not be shown now
        for (final MapEntry(:key, :value) in _saved.nicknames.entries)
          if (!shown.contains(key)) key: value,
        for (final account in accounts)
          if (_isNameToKeep(account)) account.id: _nameOf(account),
      },
    ).save();
  }

  Future<void> _copy() async {
    final texts = Translations.of(context).ai_paste;
    final messenger = ScaffoldMessenger.of(context);

    await _saveChoices();
    await copySensitive(_preview!);

    messenger.showSnackBar(SnackBar(content: Text(texts.copied)));
  }

  Future<void> _share() async {
    final t = Translations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final shown = {for (final account in _accounts) account.id};

    setState(() => _isSharing = true);
    var message = t.ai_mailbox.sharing.shared;
    try {
      await _saveChoices();
      await AiMailbox.instance.share(
        accounts: shown.difference(_excludedAccounts),
        shown: shown,
        categories: {
          for (final category in _catalog!.categories)
            if (!_isExcluded(category)) category.id,
        },
      );
    } on MailboxException catch (e) {
      // It is kept, and the next collect sends it
      message = e.problem == MailboxProblem.unreachable
          ? t.ai_mailbox.sharing.not_sent
          : mailboxProblemText(t, e.problem);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Mailbox: share failed');
      message = t.ai_mailbox.errors.failed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    // The user may have left meanwhile: the screen on top is another one
    if (route?.isCurrent ?? false) {
      navigator.pop();
    } else if (mounted) {
      setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).ai_paste;
    final sharing = Translations.of(context).ai_mailbox.sharing;
    final textTheme = Theme.of(context).textTheme;
    final catalog = _catalog;

    final canCopy =
        catalog != null &&
        !_isUpdating &&
        !_isSharing &&
        !_accounts.any(_isNameTaken);

    final preview = SelectableText(_preview ?? '', style: textTheme.bodySmall);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isMailbox
              ? sharing.title
              : widget.isSummary
              ? texts.summary
              : texts.instructions,
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: widget.isMailbox
              ? FilledButton.icon(
                  onPressed: canCopy ? _share : null,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(sharing.share),
                )
              : FilledButton.icon(
                  onPressed: canCopy ? _copy : null,
                  icon: const Icon(Icons.copy),
                  label: Text(texts.copy),
                ),
        ),
      ),
      body: catalog == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.isMailbox
                      ? sharing.help
                      : widget.isSummary
                      ? texts.summary_help
                      : texts.instructions_help,
                ),
                if (_isHiding) Text(sharing.savings_hidden),
                if (widget.isSummary) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final period in _Period.values)
                        ChoiceChip(
                          label: Text(switch (period) {
                            _Period.thisMonth => texts.period.this_month,
                            _Period.lastMonth => texts.period.last_month,
                            _Period.last30Days => texts.period.last_30_days,
                            _Period.custom => texts.period.custom,
                          }),
                          selected: _period == period,
                          onSelected: (_) => _setPeriod(period),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Text(texts.accounts, style: textTheme.titleSmall),
                Text(texts.accounts_help, style: textTheme.bodySmall),
                for (final account in _accounts) _accountRow(account),
                const SizedBox(height: 8),
                _categories(catalog.categories),
                const SizedBox(height: 8),
                Text(texts.preview, style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    // The summary has the balances
                    child: widget.isSummary
                        ? BlurBasedOnPrivateMode(
                            fontSize: textTheme.bodySmall!.fontSize,
                            child: preview,
                          )
                        : preview,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _accountRow(Account account) {
    final isIncluded = !_excludedAccounts.contains(account.id);

    return Row(
      children: [
        Checkbox(
          value: isIncluded,
          onChanged: (_) => _change(
            () => isIncluded
                ? _excludedAccounts.add(account.id)
                : _excludedAccounts.remove(account.id),
          ),
        ),
        Expanded(
          child: TextField(
            controller: _nicknames[account.id],
            enabled: isIncluded,
            decoration: InputDecoration(
              labelText: '${account.name} (${account.currency.code})',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              hintText: _defaultNames[account.id],
              helperText: account.isClosed
                  ? Translations.of(context).ai_paste.closed_account
                  : null,
              errorText: _isNameTaken(account)
                  ? Translations.of(context).ai_paste.name_taken
                  : null,
            ),
            onChanged: (_) => _change(() {}),
          ),
        ),
      ],
    );
  }

  Widget _categories(List<Category> categories) {
    final texts = Translations.of(context).ai_paste;
    final checked = categories.where((c) => !_isExcluded(c)).length;

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(texts.categories),
      subtitle: Text(
        texts.categories_selected(n: checked, total: categories.length),
      ),
      children: [
        for (final category in categories)
          CheckboxListTile(
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              [?category.parentCategory?.name, category.name].join(' > '),
            ),
            value: !_isExcluded(category),
            // Not alone, while its parent is left out
            onChanged: _excludedCategories.contains(category.parentCategory?.id)
                ? null
                : (isChecked) => _change(
                    () => isChecked!
                        ? _excludedCategories.remove(category.id)
                        : _excludedCategories.add(category.id),
                  ),
          ),
      ],
    );
  }
}
