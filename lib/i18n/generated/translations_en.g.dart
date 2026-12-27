///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'translations.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	dynamic operator[](String key) => $meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final TranslationsUiActionsEn ui_actions = TranslationsUiActionsEn.internal(_root);
	late final TranslationsGeneralEn general = TranslationsGeneralEn.internal(_root);
	late final TranslationsSharedEn shared = TranslationsSharedEn.internal(_root);
	late final TranslationsHomeEn home = TranslationsHomeEn.internal(_root);
	late final TranslationsCalculatorEn calculator = TranslationsCalculatorEn.internal(_root);
	late final TranslationsFinancialHealthEn financial_health = TranslationsFinancialHealthEn.internal(_root);
	late final TranslationsStatsEn stats = TranslationsStatsEn.internal(_root);
	late final TranslationsIconSelectorEn icon_selector = TranslationsIconSelectorEn.internal(_root);
	late final TranslationsTransactionEn transaction = TranslationsTransactionEn.internal(_root);
	late final TranslationsAttachmentsEn attachments = TranslationsAttachmentsEn.internal(_root);
	late final TranslationsNitidoAiEn nitido_ai = TranslationsNitidoAiEn.internal(_root);
	late final TranslationsTransferEn transfer = TranslationsTransferEn.internal(_root);
	late final TranslationsRecurrentTransactionsEn recurrent_transactions = TranslationsRecurrentTransactionsEn.internal(_root);
	late final TranslationsAccountEn account = TranslationsAccountEn.internal(_root);
	late final TranslationsCurrenciesEn currencies = TranslationsCurrenciesEn.internal(_root);
	late final TranslationsTagsEn tags = TranslationsTagsEn.internal(_root);
	late final TranslationsCategoriesEn categories = TranslationsCategoriesEn.internal(_root);
	late final TranslationsBudgetsEn budgets = TranslationsBudgetsEn.internal(_root);
	late final TranslationsGoalsEn goals = TranslationsGoalsEn.internal(_root);
	late final TranslationsDebtsEn debts = TranslationsDebtsEn.internal(_root);
	late final TranslationsTargetTimelineStatusesEn target_timeline_statuses = TranslationsTargetTimelineStatusesEn.internal(_root);
	late final TranslationsBackupEn backup = TranslationsBackupEn.internal(_root);
	late final TranslationsProfileEn profile = TranslationsProfileEn.internal(_root);
	late final TranslationsSettingsEn settings = TranslationsSettingsEn.internal(_root);
	late final TranslationsStatementImportEn statement_import = TranslationsStatementImportEn.internal(_root);
	late final TranslationsMoreEn more = TranslationsMoreEn.internal(_root);
	late final TranslationsOnboardingEn onboarding = TranslationsOnboardingEn.internal(_root);
	late final TranslationsStartupErrorEn startup_error = TranslationsStartupErrorEn.internal(_root);
	late final TranslationsPendingImportsEn pending_imports = TranslationsPendingImportsEn.internal(_root);
	late final TranslationsAiPasteEn ai_paste = TranslationsAiPasteEn.internal(_root);
	late final TranslationsAiMailboxEn ai_mailbox = TranslationsAiMailboxEn.internal(_root);
}

// Path: ui_actions
class TranslationsUiActionsEn {
	TranslationsUiActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Confirm'
	String get confirm => 'Confirm';

	/// en: 'Continue'
	String get continue_text => 'Continue';

	/// en: 'Save'
	String get save => 'Save';

	/// en: 'Save changes'
	String get save_changes => 'Save changes';

	/// en: 'Save and close'
	String get close_and_save => 'Save and close';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'See more'
	String get see_more => 'See more';

	/// en: 'Select all'
	String get select_all => 'Select all';

	/// en: 'Deselect all'
	String get deselect_all => 'Deselect all';

	/// en: 'Select'
	String get select => 'Select';

	/// en: 'Search'
	String get search => 'Search';

	/// en: 'Filter'
	String get filter => 'Filter';

	/// en: 'Reset'
	String get reset => 'Reset';

	/// en: 'Submit'
	String get submit => 'Submit';

	/// en: 'Next'
	String get next => 'Next';

	/// en: 'Previous'
	String get previous => 'Previous';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Reload'
	String get reload => 'Reload';

	/// en: 'View'
	String get view => 'View';

	/// en: 'Download'
	String get download => 'Download';

	/// en: 'Upload'
	String get upload => 'Upload';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Paste'
	String get paste => 'Paste';

	/// en: 'Undo'
	String get undo => 'Undo';

	/// en: 'Redo'
	String get redo => 'Redo';

	/// en: 'Open'
	String get open => 'Open';

	/// en: 'Close'
	String get close => 'Close';

	/// en: 'Apply'
	String get apply => 'Apply';

	/// en: 'Discard'
	String get discard => 'Discard';

	/// en: 'Refresh'
	String get refresh => 'Refresh';

	/// en: 'Share'
	String get share => 'Share';

	/// en: 'Done'
	String get done => 'Done';
}

// Path: general
class TranslationsGeneralEn {
	TranslationsGeneralEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'or'
	String get or => 'or';

	/// en: 'Understood'
	String get understood => 'Understood';

	/// en: 'Unspecified'
	String get unspecified => 'Unspecified';

	/// en: 'Quick actions'
	String get quick_actions => 'Quick actions';

	/// en: 'Details'
	String get details => 'Details';

	/// en: 'Balance'
	String get balance => 'Balance';

	/// en: 'Account'
	String get account => 'Account';

	/// en: 'Accounts'
	String get accounts => 'Accounts';

	/// en: 'Categories'
	String get categories => 'Categories';

	/// en: 'Category'
	String get category => 'Category';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'Yesterday'
	String get yesterday => 'Yesterday';

	/// en: 'Filters'
	String get filters => 'Filters';

	/// en: 'Ops! This is very empty'
	String get empty_warn => 'Ops! This is very empty';

	/// en: 'No items match your search criteria'
	String get search_no_results => 'No items match your search criteria';

	/// en: 'Insufficient data'
	String get insufficient_data => 'Insufficient data';

	/// en: 'Show more fields'
	String get show_more_fields => 'Show more fields';

	/// en: 'Show less fields'
	String get show_less_fields => 'Show less fields';

	/// en: 'Tap to search'
	String get tap_to_search => 'Tap to search';

	/// en: 'Item deleted successfully'
	String get delete_success => 'Item deleted successfully';

	late final TranslationsGeneralLeaveWithoutSavingEn leave_without_saving = TranslationsGeneralLeaveWithoutSavingEn.internal(_root);
	late final TranslationsGeneralClipboardEn clipboard = TranslationsGeneralClipboardEn.internal(_root);
	late final TranslationsGeneralTimeEn time = TranslationsGeneralTimeEn.internal(_root);
	late final TranslationsGeneralTransactionOrderEn transaction_order = TranslationsGeneralTransactionOrderEn.internal(_root);
	late final TranslationsGeneralValidationsEn validations = TranslationsGeneralValidationsEn.internal(_root);

	/// en: 'Up'
	String get trend_up => 'Up';

	/// en: 'Down'
	String get trend_down => 'Down';

	/// en: 'No change'
	String get trend_flat => 'No change';

	/// en: 'Saving...'
	String get saving => 'Saving...';
}

// Path: shared
class TranslationsSharedEn {
	TranslationsSharedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '100% open, 100% free'
	String get app_tagline => '100% open, 100% free';
}

// Path: home
class TranslationsHomeEn {
	TranslationsHomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dashboard'
	String get title => 'Dashboard';

	/// en: 'Filter transactions'
	String get filter_transactions => 'Filter transactions';

	/// en: 'Good morning,'
	String get hello_day => 'Good morning,';

	/// en: 'Good evening,'
	String get hello_night => 'Good evening,';

	/// en: 'Total balance'
	String get total_balance => 'Total balance';

	/// en: 'My accounts'
	String get my_accounts => 'My accounts';

	/// en: 'Active accounts'
	String get active_accounts => 'Active accounts';

	/// en: 'No accounts created yet'
	String get no_accounts => 'No accounts created yet';

	/// en: 'Start using all the magic of NITIDO. Create at least one account to start adding transactions'
	String get no_accounts_descr => 'Start using all the magic of NITIDO. Create at least one account to start adding transactions';

	/// en: 'Last transactions'
	String get last_transactions => 'Last transactions';

	/// en: 'Oops!'
	String get should_create_account_header => 'Oops!';

	/// en: 'You must have at least one no-archived account before you can start creating transactions'
	String get should_create_account_message => 'You must have at least one no-archived account before you can start creating transactions';

	late final TranslationsHomeDashboardWidgetsEn dashboard_widgets = TranslationsHomeDashboardWidgetsEn.internal(_root);
	late final TranslationsHomeQuickActionsEn quick_actions = TranslationsHomeQuickActionsEn.internal(_root);

	/// en: 'Thanks for trusting us ❤️'
	String get thanks_for_trusting => 'Thanks for trusting us ❤️';

	late final TranslationsHomePeriodsEn periods = TranslationsHomePeriodsEn.internal(_root);

	/// en: 'vs prev.'
	String get vs_previous => 'vs prev.';

	/// en: 'Balance history'
	String get balance_history => 'Balance history';

	/// en: 'Good afternoon,'
	String get hello_afternoon => 'Good afternoon,';
}

// Path: calculator
class TranslationsCalculatorEn {
	TranslationsCalculatorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Calculator'
	String get title => 'Calculator';

	/// en: 'Quick converter USD/EUR/USDT to VES'
	String get settings_subtitle => 'Quick converter USD/EUR/USDT to VES';

	late final TranslationsCalculatorSwapEn swap = TranslationsCalculatorSwapEn.internal(_root);
	late final TranslationsCalculatorKeypadEn keypad = TranslationsCalculatorKeypadEn.internal(_root);
	late final TranslationsCalculatorSourceEn source = TranslationsCalculatorSourceEn.internal(_root);
	late final TranslationsCalculatorManualEn manual = TranslationsCalculatorManualEn.internal(_root);
	late final TranslationsCalculatorWarnEn warn = TranslationsCalculatorWarnEn.internal(_root);
	late final TranslationsCalculatorRefreshEn refresh = TranslationsCalculatorRefreshEn.internal(_root);
	late final TranslationsCalculatorShareEn share = TranslationsCalculatorShareEn.internal(_root);
	late final TranslationsCalculatorRateExplicitEn rate_explicit = TranslationsCalculatorRateExplicitEn.internal(_root);
	late final TranslationsCalculatorCopyEn copy = TranslationsCalculatorCopyEn.internal(_root);
}

// Path: financial_health
class TranslationsFinancialHealthEn {
	TranslationsFinancialHealthEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Financial health'
	String get display => 'Financial health';

	late final TranslationsFinancialHealthReviewEn review = TranslationsFinancialHealthReviewEn.internal(_root);
	late final TranslationsFinancialHealthMonthsWithoutIncomeEn months_without_income = TranslationsFinancialHealthMonthsWithoutIncomeEn.internal(_root);
	late final TranslationsFinancialHealthSavingsPercentageEn savings_percentage = TranslationsFinancialHealthSavingsPercentageEn.internal(_root);
}

// Path: stats
class TranslationsStatsEn {
	TranslationsStatsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Statistics'
	String get title => 'Statistics';

	/// en: 'Balance'
	String get balance => 'Balance';

	/// en: 'Final balance'
	String get final_balance => 'Final balance';

	/// en: 'Balance by accounts'
	String get balance_by_account => 'Balance by accounts';

	/// en: 'Where do I have most of my money?'
	String get balance_by_account_subtitle => 'Where do I have most of my money?';

	/// en: 'Balance by currency'
	String get balance_by_currency => 'Balance by currency';

	/// en: 'How much money do I have in foreign currency?'
	String get balance_by_currency_subtitle => 'How much money do I have in foreign currency?';

	/// en: 'Balance trend'
	String get balance_evolution => 'Balance trend';

	/// en: 'Do I have more money than before?'
	String get balance_evolution_subtitle => 'Do I have more money than before?';

	/// en: 'Compared to the previous period'
	String get compared_to_previous_period => 'Compared to the previous period';

	/// en: 'Cash flow'
	String get cash_flow => 'Cash flow';

	/// en: 'Am I spending less than I earn?'
	String get cash_flow_subtitle => 'Am I spending less than I earn?';

	/// en: 'By periods'
	String get by_periods => 'By periods';

	/// en: 'By categories'
	String get by_categories => 'By categories';

	/// en: 'By tags'
	String get by_tags => 'By tags';

	/// en: 'Distribution'
	String get distribution => 'Distribution';

	/// en: 'Resume'
	String get finance_health_resume => 'Resume';

	/// en: 'Breakdown'
	String get finance_health_breakdown => 'Breakdown';

	/// en: 'Income'
	String get income => 'Income';

	/// en: 'Total income of the period'
	String get income_total => 'Total income of the period';

	/// en: 'Trend by period'
	String get income_evolution => 'Trend by period';

	/// en: 'Detailed breakdown'
	String get income_breakdown => 'Detailed breakdown';
}

// Path: icon_selector
class TranslationsIconSelectorEn {
	TranslationsIconSelectorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Name:'
	String get name => 'Name:';

	/// en: 'Icon'
	String get icon => 'Icon';

	/// en: 'Color'
	String get color => 'Color';

	/// en: 'Select an icon'
	String get select_icon => 'Select an icon';

	/// en: 'Select a color'
	String get select_color => 'Select a color';

	/// en: 'Custom color'
	String get custom_color => 'Custom color';

	/// en: 'Current selection'
	String get current_color_selection => 'Current selection';

	/// en: 'Identify your account'
	String get select_account_icon => 'Identify your account';

	/// en: 'Identify your category'
	String get select_category_icon => 'Identify your category';

	late final TranslationsIconSelectorScopesEn scopes = TranslationsIconSelectorScopesEn.internal(_root);
}

// Path: transaction
class TranslationsTransactionEn {
	TranslationsTransactionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Transaction} (other) {Transactions}'
	String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Transaction',
		other: 'Transactions',
	);

	/// en: 'Select a transaction'
	String get select => 'Select a transaction';

	/// en: 'New transaction'
	String get create => 'New transaction';

	/// en: 'New income'
	String get new_income => 'New income';

	/// en: 'New expense'
	String get new_expense => 'New expense';

	/// en: 'Transaction created successfully'
	String get new_success => 'Transaction created successfully';

	/// en: 'Edit transaction'
	String get edit => 'Edit transaction';

	/// en: 'Transaction edited successfully'
	String get edit_success => 'Transaction edited successfully';

	/// en: 'Edit transactions'
	String get edit_multiple => 'Edit transactions';

	/// en: '{{ x }} transactions edited successfully'
	String edit_multiple_success({required Object x}) => '${x} transactions edited successfully';

	/// en: 'Clone transaction'
	String get duplicate => 'Clone transaction';

	/// en: 'Clone'
	String get duplicate_short => 'Clone';

	/// en: 'A transaction identical to this will be created with the same date, do you want to continue?'
	String get duplicate_warning_message => 'A transaction identical to this will be created with the same date, do you want to continue?';

	/// en: 'Transaction cloned successfully'
	String get duplicate_success => 'Transaction cloned successfully';

	/// en: 'Delete transaction'
	String get delete => 'Delete transaction';

	/// en: 'This action is irreversible. The current balance of your accounts and all your statistics will be recalculated'
	String get delete_warning_message => 'This action is irreversible. The current balance of your accounts and all your statistics will be recalculated';

	/// en: 'Transaction deleted correctly'
	String get delete_success => 'Transaction deleted correctly';

	/// en: 'Delete transactions'
	String get delete_multiple => 'Delete transactions';

	/// en: 'This action is irreversible and will remove {{ x }} transactions. The current balance of your accounts and all your statistics will be recalculated'
	String delete_multiple_warning_message({required Object x}) => 'This action is irreversible and will remove ${x} transactions. The current balance of your accounts and all your statistics will be recalculated';

	/// en: '{{x}} transactions deleted correctly'
	String delete_multiple_success({required Object x}) => '${x} transactions deleted correctly';

	/// en: 'Movement details'
	String get details => 'Movement details';

	/// en: 'Receipt attached'
	String get receipt_attached => 'Receipt attached';

	/// en: 'View receipt'
	String get view_receipt => 'View receipt';

	late final TranslationsTransactionNextPaymentsEn next_payments = TranslationsTransactionNextPaymentsEn.internal(_root);
	late final TranslationsTransactionListEn list = TranslationsTransactionListEn.internal(_root);
	late final TranslationsTransactionFiltersEn filters = TranslationsTransactionFiltersEn.internal(_root);
	late final TranslationsTransactionFormEn form = TranslationsTransactionFormEn.internal(_root);
	late final TranslationsTransactionReceiptImportEn receipt_import = TranslationsTransactionReceiptImportEn.internal(_root);
	late final TranslationsTransactionReversedEn reversed = TranslationsTransactionReversedEn.internal(_root);
	late final TranslationsTransactionStatusEn status = TranslationsTransactionStatusEn.internal(_root);
	late final TranslationsTransactionTypesEn types = TranslationsTransactionTypesEn.internal(_root);
}

// Path: attachments
class TranslationsAttachmentsEn {
	TranslationsAttachmentsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'View attachment'
	String get view => 'View attachment';

	/// en: 'Remove attachment'
	String get remove => 'Remove attachment';

	/// en: 'Replace'
	String get replace => 'Replace';

	/// en: 'Upload from gallery'
	String get upload_from_gallery => 'Upload from gallery';

	/// en: 'Take photo'
	String get upload_from_camera => 'Take photo';

	/// en: 'No attachments'
	String get empty_state => 'No attachments';
}

// Path: nitido_ai
class TranslationsNitidoAiEn {
	TranslationsNitidoAiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Voice input'
	String get voice_settings_title => 'Voice input';

	/// en: 'Dictate expenses and ask the assistant'
	String get voice_settings_subtitle => 'Dictate expenses and ask the assistant';

	/// en: 'Microphone access'
	String get voice_permission_title => 'Microphone access';

	/// en: 'NITIDO needs the microphone to transcribe what you dictate and turn it into transactions or questions. Audio is never stored.'
	String get voice_permission_body => 'NITIDO needs the microphone to transcribe what you dictate and turn it into transactions or questions. Audio is never stored.';

	/// en: 'Got it, continue'
	String get voice_permission_cta => 'Got it, continue';

	/// en: 'Microphone permission denied'
	String get voice_permission_denied_title => 'Microphone permission denied';

	/// en: 'To dictate or voice-chat, enable the permission in your system settings.'
	String get voice_permission_denied_body => 'To dictate or voice-chat, enable the permission in your system settings.';

	/// en: 'Microphone permission denied'
	String get voice_permission_denied_snackbar => 'Microphone permission denied';

	/// en: 'Open settings'
	String get voice_permission_open_settings => 'Open settings';

	/// en: 'Check your internet connection to use voice dictation.'
	String get voice_offline_hint => 'Check your internet connection to use voice dictation.';

	/// en: 'Speech recognition isn't available on this device.'
	String get voice_stt_unavailable => 'Speech recognition isn\'t available on this device.';

	/// en: 'I didn't hear anything, try again.'
	String get voice_empty_transcript => 'I didn\'t hear anything, try again.';

	/// en: 'Dictate expense'
	String get voice_fab_tooltip => 'Dictate expense';

	/// en: 'Listening...'
	String get voice_listening_title => 'Listening...';

	/// en: 'Tell me the expense in one phrase.'
	String get voice_listening_subtitle => 'Tell me the expense in one phrase.';

	/// en: 'E.g. "I spent 20 dollars on lunch"'
	String get voice_listening_hint => 'E.g. "I spent 20 dollars on lunch"';

	/// en: 'Something went wrong'
	String get voice_error_title => 'Something went wrong';

	/// en: 'Recognition error'
	String get voice_error_fallback => 'Recognition error';

	/// en: 'Cancel'
	String get voice_cancel => 'Cancel';

	/// en: 'Done'
	String get voice_done => 'Done';

	/// en: 'Retry'
	String get voice_retry => 'Retry';

	/// en: 'Processing...'
	String get voice_processing => 'Processing...';

	/// en: 'New voice transaction'
	String get voice_review_title => 'New voice transaction';

	/// en: 'Tap to edit'
	String get voice_review_tap_to_edit => 'Tap to edit';

	/// en: 'Account'
	String get voice_review_account_label => 'Account';

	/// en: 'Auto {{seconds}}s'
	String voice_review_auto_countdown({required Object seconds}) => 'Auto ${seconds}s';

	/// en: 'Save'
	String get voice_review_save => 'Save';

	/// en: 'Edit more'
	String get voice_review_edit_more => 'Edit more';

	/// en: 'Description'
	String get voice_review_description_placeholder => 'Description';

	/// en: 'Amount'
	String get voice_review_amount_placeholder => 'Amount';

	/// en: 'Category'
	String get voice_review_category_placeholder => 'Category';

	/// en: 'No category'
	String get voice_review_category_none => 'No category';

	/// en: 'Date'
	String get voice_review_date_placeholder => 'Date';

	/// en: 'Today'
	String get voice_review_date_today => 'Today';

	/// en: 'Select account'
	String get voice_review_account_placeholder => 'Select account';

	/// en: 'What was it for...?'
	String get voice_review_description_hint => 'What was it for...?';

	/// en: 'Expense saved'
	String get voice_save_success_auto => 'Expense saved';

	/// en: 'Done, saved.'
	String get voice_save_success_manual => 'Done, saved.';

	/// en: 'Undo'
	String get voice_save_undo_label => 'Undo';

	/// en: 'Deleted'
	String get voice_save_undo_success => 'Deleted';

	/// en: 'Add an amount greater than 0 to continue.'
	String get voice_validation_amount_zero => 'Add an amount greater than 0 to continue.';

	/// en: 'Select an account.'
	String get voice_validation_account_missing => 'Select an account.';

	/// en: 'Select a category.'
	String get voice_validation_category_missing => 'Select a category.';

	/// en: 'I couldn't extract an expense from what you said.'
	String get voice_flow_no_proposal => 'I couldn\'t extract an expense from what you said.';

	/// en: 'I couldn't interpret that'
	String get voice_flow_error_title => 'I couldn\'t interpret that';

	/// en: 'AI service unavailable'
	String get voice_flow_gateway_unavailable_title => 'AI service unavailable';

	/// en: 'The AI service is not available. Please try again in a moment.'
	String get voice_flow_gateway_unavailable => 'The AI service is not available. Please try again in a moment.';

	/// en: 'Ask about your finances...'
	String get chat_input_hint_default => 'Ask about your finances...';

	/// en: 'Looking up your data...'
	String get chat_input_hint_using_tools => 'Looking up your data...';

	/// en: 'I couldn't process your question, try again.'
	String get chat_error_generic => 'I couldn\'t process your question, try again.';

	/// en: 'I couldn't complete the query.'
	String get chat_error_loop_cap => 'I couldn\'t complete the query.';

	/// en: 'Create expense'
	String get chat_tool_create_transaction_expense => 'Create expense';

	/// en: 'Register income'
	String get chat_tool_create_transaction_income => 'Register income';

	/// en: 'Create transfer'
	String get chat_tool_create_transfer => 'Create transfer';

	/// en: 'Check the details before confirming.'
	String get chat_tool_review_subtitle => 'Check the details before confirming.';

	/// en: 'Approve and run'
	String get chat_tool_cta_approve => 'Approve and run';

	/// en: 'Cancel'
	String get chat_tool_cta_cancel => 'Cancel';

	/// en: 'Amount'
	String get chat_tool_field_amount => 'Amount';

	/// en: 'Description'
	String get chat_tool_field_description => 'Description';

	/// en: 'Category'
	String get chat_tool_field_category => 'Category';

	/// en: 'Account'
	String get chat_tool_field_account => 'Account';

	/// en: 'Date'
	String get chat_tool_field_date => 'Date';

	/// en: 'From'
	String get chat_tool_field_from_account => 'From';

	/// en: 'To'
	String get chat_tool_field_to_account => 'To';

	/// en: 'Destination amount'
	String get chat_tool_field_value_in_destiny => 'Destination amount';

	/// en: 'Niti'
	String get chat_header => 'Niti';

	/// en: 'AI chat is disabled in settings.'
	String get chat_disabled => 'AI chat is disabled in settings.';

	/// en: 'Hi! I'm Niti 🎯, total clarity for your finances. How can I help today?'
	String get chat_welcome_message => 'Hi! I\'m Niti 🎯, total clarity for your finances. How can I help today?';

	/// en: 'There is no API key for the active AI provider. Add it in Settings > AI.'
	String get ai_error_missing_key => 'There is no API key for the active AI provider. Add it in Settings > AI.';

	/// en: 'The AI provider rejected the API key: it is invalid or does not have permission. Check it in Settings > AI.'
	String get ai_error_wrong_key => 'The AI provider rejected the API key: it is invalid or does not have permission. Check it in Settings > AI.';

	/// en: 'The quota of your AI provider is used up, or there were too many requests. Try again later.'
	String get ai_error_quota => 'The quota of your AI provider is used up, or there were too many requests. Try again later.';

	/// en: 'The AI provider took too long to answer. Try again.'
	String get ai_error_timeout => 'The AI provider took too long to answer. Try again.';

	/// en: 'No connection. Check your internet and try again.'
	String get ai_error_network => 'No connection. Check your internet and try again.';

	/// en: 'The AI provider returned an error (HTTP {{status}}).'
	String ai_error_http({required Object status}) => 'The AI provider returned an error (HTTP ${status}).';

	/// en: 'What you approved is saved.'
	String get chat_saved => 'What you approved is saved.';

	/// en: 'Something could not be saved. Check your latest transactions before trying again.'
	String get chat_save_failed => 'Something could not be saved. Check your latest transactions before trying again.';

	/// en: 'No rate: not in the total'
	String get chat_card_no_rate => 'No rate: not in the total';

	/// en: 'You said'
	String get chat_tool_field_said_amount => 'You said';

	/// en: 'Notes'
	String get chat_tool_field_notes => 'Notes';

	/// en: 'You said {{said}}, and the account is in {{currency}}: {{amount}} will be saved.'
	String voice_review_converted({required Object said, required Object currency, required Object amount}) => 'You said ${said}, and the account is in ${currency}: ${amount} will be saved.';

	/// en: 'You said {{said}}, and there is no rate to convert it to {{currency}}. Add the rate, or choose an account in the currency you said.'
	String voice_review_no_rate({required Object said, required Object currency}) => 'You said ${said}, and there is no rate to convert it to ${currency}. Add the rate, or choose an account in the currency you said.';

	/// en: 'At your current pace, you will use {{percent}}% of the budget.'
	String budget_prediction_pace({required Object percent}) => 'At your current pace, you will use ${percent}% of the budget.';

	/// en: 'If you keep spending as in the previous periods, you will use {{percent}}% of the budget.'
	String budget_prediction_history({required Object percent}) => 'If you keep spending as in the previous periods, you will use ${percent}% of the budget.';

	/// en: 'Your API key is stored encrypted on your device, and it is only sent to the provider you choose.'
	String get wizard_key_privacy => 'Your API key is stored encrypted on your device, and it is only sent to the provider you choose.';

	/// en: 'Choose what to turn on. You can change it later in Settings.'
	String get wizard_choose_features => 'Choose what to turn on. You can change it later in Settings.';

	/// en: 'Use the AI'
	String get wizard_feature_ai => 'Use the AI';

	/// en: 'The features that you turn on send to {{provider}} the data they need. It includes the voice and the receipts, which can be turned off in Settings.'
	String wizard_feature_ai_hint({required Object provider}) => 'The features that you turn on send to ${provider} the data they need. It includes the voice and the receipts, which can be turned off in Settings.';

	/// en: 'Automatic categorization'
	String get wizard_feature_categorization => 'Automatic categorization';

	/// en: 'Suggests the category of what you import'
	String get wizard_feature_categorization_hint => 'Suggests the category of what you import';

	/// en: 'Finance chat'
	String get wizard_feature_chat => 'Finance chat';

	/// en: 'Answers questions about your accounts and expenses'
	String get wizard_feature_chat_hint => 'Answers questions about your accounts and expenses';

	/// en: 'Status'
	String get chat_tool_field_status => 'Status';

	/// en: 'Pending: it will not change your balance until you confirm it.'
	String get chat_tool_pending => 'Pending: it will not change your balance until you confirm it.';

	/// en: 'The address of the server has to start with https://.'
	String get ai_error_insecure_address => 'The address of the server has to start with https://.';
}

// Path: transfer
class TranslationsTransferEn {
	TranslationsTransferEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transfer'
	String get display => 'Transfer';

	/// en: 'Transfers'
	String get transfers => 'Transfers';

	/// en: 'Transfer to {{ account }}'
	String transfer_to({required Object account}) => 'Transfer to ${account}';

	/// en: 'New Transfer'
	String get create => 'New Transfer';

	/// en: 'Ops!'
	String get need_two_accounts_warning_header => 'Ops!';

	/// en: 'At least two accounts are needed to perform this action. If you need to adjust or edit the current balance of this account, click the edit button'
	String get need_two_accounts_warning_message => 'At least two accounts are needed to perform this action. If you need to adjust or edit the current balance of this account, click the edit button';

	late final TranslationsTransferFormEn form = TranslationsTransferFormEn.internal(_root);
}

// Path: recurrent_transactions
class TranslationsRecurrentTransactionsEn {
	TranslationsRecurrentTransactionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recurrent transactions'
	String get title => 'Recurrent transactions';

	/// en: 'Rec. transactions'
	String get title_short => 'Rec. transactions';

	/// en: 'It looks like you don't have any recurring transactions. Create a monthly, yearly, or weekly recurring transaction and it will appear here'
	String get empty => 'It looks like you don\'t have any recurring transactions. Create a monthly, yearly, or weekly recurring transaction and it will appear here';

	/// en: 'Total expense per period'
	String get total_expense_title => 'Total expense per period';

	/// en: '* Without the transfers between accounts, and without considering the start and end date of each recurrence'
	String get total_expense_descr => '* Without the transfers between accounts, and without considering the start and end date of each recurrence';

	late final TranslationsRecurrentTransactionsDetailsEn details = TranslationsRecurrentTransactionsDetailsEn.internal(_root);
	late final TranslationsRecurrentTransactionsStatusEn status = TranslationsRecurrentTransactionsStatusEn.internal(_root);

	/// en: 'All'
	String get all => 'All';

	/// en: 'Total income per period'
	String get total_income_title => 'Total income per period';

	/// en: 'Balance per period'
	String get total_balance_title => 'Balance per period';
}

// Path: account
class TranslationsAccountEn {
	TranslationsAccountEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Account details'
	String get details => 'Account details';

	/// en: 'Opening date'
	String get date => 'Opening date';

	/// en: 'Closing date'
	String get close_date => 'Closing date';

	/// en: 'Re-open account'
	String get reopen => 'Re-open account';

	/// en: 'Re-open'
	String get reopen_short => 'Re-open';

	/// en: 'Are you sure you want to reopen this account?'
	String get reopen_descr => 'Are you sure you want to reopen this account?';

	/// en: 'Account balance'
	String get balance => 'Account balance';

	/// en: 'Number of transactions'
	String get n_transactions => 'Number of transactions';

	/// en: 'Add money'
	String get add_money => 'Add money';

	/// en: 'Withdraw money'
	String get withdraw_money => 'Withdraw money';

	/// en: 'No accounts found to display here. Add an account by clicking the '+' button at the bottom'
	String get no_accounts => 'No accounts found to display here. Add an account by clicking the \'+\' button at the bottom';

	late final TranslationsAccountTypesEn types = TranslationsAccountTypesEn.internal(_root);
	late final TranslationsAccountFormEn form = TranslationsAccountFormEn.internal(_root);
	late final TranslationsAccountBadgeEn badge = TranslationsAccountBadgeEn.internal(_root);
	late final TranslationsAccountRetroactiveEn retroactive = TranslationsAccountRetroactiveEn.internal(_root);
	late final TranslationsAccountDeleteEn delete = TranslationsAccountDeleteEn.internal(_root);
	late final TranslationsAccountCloseEn close = TranslationsAccountCloseEn.internal(_root);
	late final TranslationsAccountSelectEn select = TranslationsAccountSelectEn.internal(_root);
	late final TranslationsAccountBalanceCorrectionEn balance_correction = TranslationsAccountBalanceCorrectionEn.internal(_root);
}

// Path: currencies
class TranslationsCurrenciesEn {
	TranslationsCurrenciesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Currency converter'
	String get currency_converter => 'Currency converter';

	/// en: 'Currency'
	String get currency => 'Currency';

	/// en: 'Currency settings'
	String get currency_settings => 'Currency settings';

	/// en: 'Currency manager'
	String get currency_manager => 'Currency manager';

	/// en: 'Configure your currency and its exchange rates with others'
	String get currency_manager_descr => 'Configure your currency and its exchange rates with others';

	/// en: 'Preferred/base currency'
	String get preferred_currency => 'Preferred/base currency';

	/// en: 'Tap to change'
	String get tap_to_change_preferred_currency => 'Tap to change';

	/// en: 'Change preferred currency'
	String get change_preferred_currency_title => 'Change preferred currency';

	/// en: 'All stats and budgets will be displayed in this currency from now on. Accounts and transactions will keep the currency they had. Do you wish to continue?'
	String get change_preferred_currency_msg => 'All stats and budgets will be displayed in this currency from now on. Accounts and transactions will keep the currency they had. Do you wish to continue?';

	late final TranslationsCurrenciesExchangeRateFormEn exchange_rate_form = TranslationsCurrenciesExchangeRateFormEn.internal(_root);
	late final TranslationsCurrenciesExchangeRateRefreshEn exchange_rate_refresh = TranslationsCurrenciesExchangeRateRefreshEn.internal(_root);
	late final TranslationsCurrenciesTypesEn types = TranslationsCurrenciesTypesEn.internal(_root);
	late final TranslationsCurrenciesCurrencyFormEn currency_form = TranslationsCurrenciesCurrencyFormEn.internal(_root);

	/// en: 'Deleted exchange rates successfully'
	String get delete_all_success => 'Deleted exchange rates successfully';

	/// en: 'Historical rates'
	String get historical => 'Historical rates';

	/// en: 'No historical exchange rates found for this currency'
	String get historical_empty => 'No historical exchange rates found for this currency';

	/// en: 'Exchange rate'
	String get exchange_rate => 'Exchange rate';

	/// en: 'Exchange rates'
	String get exchange_rates => 'Exchange rates';

	/// en: 'Rate not available'
	String get exchange_rate_not_available => 'Rate not available';

	/// en: 'Minimum exchange rate'
	String get min_exchange_rate => 'Minimum exchange rate';

	/// en: 'Maximum exchange rate'
	String get max_exchange_rate => 'Maximum exchange rate';

	/// en: 'Add exchange rates here so that if you have accounts in currencies other than your base currency our charts are more accurate'
	String get empty => 'Add exchange rates here so that if you have accounts in currencies other than your base currency our charts are more accurate';

	/// en: 'Select a currency'
	String get select_a_currency => 'Select a currency';

	/// en: 'Search by name or by currency code'
	String get search => 'Search by name or by currency code';

	/// en: 'No exchange rate for {{currencies}}: that money is not in the total. Tap to add it'
	String missing_rates_hint({required Object currencies}) => 'No exchange rate for ${currencies}: that money is not in the total. Tap to add it';

	/// en: 'There is no exchange rate for: {{currencies}}'
	String missing_rate({required Object currencies}) => 'There is no exchange rate for: ${currencies}';

	/// en: 'Avg.'
	String get average_short => 'Avg.';

	late final TranslationsCurrenciesModeEn mode = TranslationsCurrenciesModeEn.internal(_root);
}

// Path: tags
class TranslationsTagsEn {
	TranslationsTagsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Label} (other) {Tags}'
	String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Label',
		other: 'Tags',
	);

	late final TranslationsTagsFormEn form = TranslationsTagsFormEn.internal(_root);
	late final TranslationsTagsSelectEn select = TranslationsTagsSelectEn.internal(_root);

	/// en: 'You haven't created any tags yet. Tags and categories are a great way to categorize your movements'
	String get empty_list => 'You haven\'t created any tags yet. Tags and categories are a great way to categorize your movements';

	/// en: 'Without tags'
	String get without_tags => 'Without tags';

	/// en: 'Add tag'
	String get add => 'Add tag';

	/// en: 'Create label'
	String get create => 'Create label';

	/// en: 'Label created successfully'
	String get create_success => 'Label created successfully';

	/// en: 'This tag name already exists. You may want to edit it'
	String get already_exists => 'This tag name already exists. You may want to edit it';

	/// en: 'Edit tag'
	String get edit => 'Edit tag';

	/// en: 'Tag edited successfully'
	String get edit_success => 'Tag edited successfully';

	/// en: 'Category deleted successfully'
	String get delete_success => 'Category deleted successfully';

	/// en: 'Delete tag?'
	String get delete_warning_header => 'Delete tag?';

	/// en: 'This action will not delete transactions that have this tag.'
	String get delete_warning_message => 'This action will not delete transactions that have this tag.';
}

// Path: categories
class TranslationsCategoriesEn {
	TranslationsCategoriesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unknown category'
	String get unknown => 'Unknown category';

	/// en: 'Create category'
	String get create => 'Create category';

	/// en: 'Category created correctly'
	String get create_success => 'Category created correctly';

	/// en: 'New category'
	String get new_category => 'New category';

	/// en: 'The name of this category already exists. Maybe you want to edit it'
	String get already_exists => 'The name of this category already exists. Maybe you want to edit it';

	/// en: 'Edit category'
	String get edit => 'Edit category';

	/// en: 'Category edited correctly'
	String get edit_success => 'Category edited correctly';

	/// en: 'Category name'
	String get name => 'Category name';

	/// en: 'Category type'
	String get type => 'Category type';

	/// en: 'Both types'
	String get both_types => 'Both types';

	/// en: 'Subcategories'
	String get subcategories => 'Subcategories';

	/// en: 'Add subcategory'
	String get subcategories_add => 'Add subcategory';

	/// en: 'Make to category'
	String get make_parent => 'Make to category';

	/// en: 'Make a subcategory'
	String get make_child => 'Make a subcategory';

	/// en: 'This category and its subcategories will become subcategories of <b>{{destiny}}</b>.'
	String make_child_warning1({required Object destiny}) => 'This category and its subcategories will become subcategories of <b>${destiny}</b>.';

	/// en: 'Their transactions <b>({{x}})</b> will be moved to the new subcategories created within the <b>{{destiny}}</b> category.'
	String make_child_warning2({required Object x, required Object destiny}) => 'Their transactions <b>(${x})</b> will be moved to the new subcategories created within the <b>${destiny}</b> category.';

	/// en: 'Subcategories created successfully'
	String get make_child_success => 'Subcategories created successfully';

	/// en: 'Merge with another category'
	String get merge => 'Merge with another category';

	/// en: 'All transactions ({{x}}) associated with the category <b>{{from}}</b> will be moved to the category <b>{{destiny}}</b>'
	String merge_warning1({required Object x, required Object from, required Object destiny}) => 'All transactions (${x}) associated with the category <b>${from}</b> will be moved to the category <b>${destiny}</b>';

	/// en: 'The category <b>{{from}}</b> will be irreversibly deleted.'
	String merge_warning2({required Object from}) => 'The category <b>${from}</b> will be irreversibly deleted.';

	/// en: 'Category merged successfully'
	String get merge_success => 'Category merged successfully';

	/// en: 'Category deleted correctly'
	String get delete_success => 'Category deleted correctly';

	/// en: 'Delete category?'
	String get delete_warning_header => 'Delete category?';

	/// en: 'This action will irreversibly delete all transactions <b>({{x}})</b> related to this category.'
	String delete_warning_message({required Object x}) => 'This action will irreversibly delete all transactions <b>(${x})</b> related to this category.';

	late final TranslationsCategoriesSelectEn select = TranslationsCategoriesSelectEn.internal(_root);

	/// en: 'Its subcategories will be kept, inside <b>{{destiny}}</b>.'
	String merge_subcategories({required Object destiny}) => 'Its subcategories will be kept, inside <b>${destiny}</b>.';
}

// Path: budgets
class TranslationsBudgetsEn {
	TranslationsBudgetsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Budgets'
	String get title => 'Budgets';

	/// en: 'Budget status'
	String get status => 'Budget status';

	/// en: 'Recurring'
	String get repeated => 'Recurring';

	/// en: 'Once'
	String get one_time => 'Once';

	/// en: 'Actives'
	String get actives => 'Actives';

	/// en: 'left of '
	String get from_budgeted => 'left of ';

	/// en: 'days left'
	String get days_left => 'days left';

	/// en: 'days to start'
	String get days_to_start => 'days to start';

	/// en: 'days since expiration'
	String get since_expiration => 'days since expiration';

	/// en: 'There seem to be no budgets to display in this section. Start by creating a budget by clicking the button below'
	String get no_budgets => 'There seem to be no budgets to display in this section. Start by creating a budget by clicking the button below';

	/// en: 'Delete budget'
	String get delete => 'Delete budget';

	/// en: 'This action is irreversible. Categories and transactions referring to this quote will not be deleted'
	String get delete_warning => 'This action is irreversible. Categories and transactions referring to this quote will not be deleted';

	late final TranslationsBudgetsFormEn form = TranslationsBudgetsFormEn.internal(_root);
	late final TranslationsBudgetsDetailsEn details = TranslationsBudgetsDetailsEn.internal(_root);
	late final TranslationsBudgetsTargetTimelineStatusesEn target_timeline_statuses = TranslationsBudgetsTargetTimelineStatusesEn.internal(_root);
	late final TranslationsBudgetsProgressEn progress = TranslationsBudgetsProgressEn.internal(_root);

	/// en: '(one) {{{n}} day to start} (other) {{{n}} days to start}'
	String starts_in_days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day to start',
		other: '${n} days to start',
	);

	/// en: '(one) {{{n}} day since expiration} (other) {{{n}} days since expiration}'
	String expired_days_ago({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day since expiration',
		other: '${n} days since expiration',
	);
}

// Path: goals
class TranslationsGoalsEn {
	TranslationsGoalsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Goals'
	String get title => 'Goals';

	/// en: 'Goal status'
	String get status => 'Goal status';

	late final TranslationsGoalsTypeEn type = TranslationsGoalsTypeEn.internal(_root);

	/// en: 'No goals found'
	String get empty_title => 'No goals found';

	/// en: 'Create a new goal to start tracking your savings!'
	String get empty_description => 'Create a new goal to start tracking your savings!';

	/// en: 'Delete goal'
	String get delete => 'Delete goal';

	/// en: 'This action is irreversible. Categories and transactions referring to this goal will not be deleted'
	String get delete_warning => 'This action is irreversible. Categories and transactions referring to this goal will not be deleted';

	late final TranslationsGoalsFormEn form = TranslationsGoalsFormEn.internal(_root);
	late final TranslationsGoalsDetailsEn details = TranslationsGoalsDetailsEn.internal(_root);
	late final TranslationsGoalsTargetTimelineStatusesEn target_timeline_statuses = TranslationsGoalsTargetTimelineStatusesEn.internal(_root);
	late final TranslationsGoalsProgressEn progress = TranslationsGoalsProgressEn.internal(_root);
}

// Path: debts
class TranslationsDebtsEn {
	TranslationsDebtsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Debt} (other) {Debts}'
	String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Debt',
		other: 'Debts',
	);

	late final TranslationsDebtsFormEn form = TranslationsDebtsFormEn.internal(_root);
	late final TranslationsDebtsDirectionEn direction = TranslationsDebtsDirectionEn.internal(_root);
	late final TranslationsDebtsStatusEn status = TranslationsDebtsStatusEn.internal(_root);
	late final TranslationsDebtsDetailsEn details = TranslationsDebtsDetailsEn.internal(_root);
	late final TranslationsDebtsEmptyEn empty = TranslationsDebtsEmptyEn.internal(_root);
	late final TranslationsDebtsActionsEn actions = TranslationsDebtsActionsEn.internal(_root);
}

// Path: target_timeline_statuses
class TranslationsTargetTimelineStatusesEn {
	TranslationsTargetTimelineStatusesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Finished'
	String get past => 'Finished';

	/// en: 'Future'
	String get future => 'Future';
}

// Path: backup
class TranslationsBackupEn {
	TranslationsBackupEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No file selected'
	String get no_file_selected => 'No file selected';

	/// en: 'No directory selected'
	String get no_directory_selected => 'No directory selected';

	late final TranslationsBackupExportEn export = TranslationsBackupExportEn.internal(_root);
	late final TranslationsBackupImportEn import = TranslationsBackupImportEn.internal(_root);
	late final TranslationsBackupAboutEn about = TranslationsBackupAboutEn.internal(_root);
	late final TranslationsBackupRepairEn repair = TranslationsBackupRepairEn.internal(_root);
	late final TranslationsBackupSyncEn sync = TranslationsBackupSyncEn.internal(_root);
	late final TranslationsBackupAutoEn auto = TranslationsBackupAutoEn.internal(_root);
	late final TranslationsBackupReminderEn reminder = TranslationsBackupReminderEn.internal(_root);
}

// Path: profile
class TranslationsProfileEn {
	TranslationsProfileEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your avatar'
	String get your_avatar => 'Your avatar';

	/// en: 'Upload photo'
	String get upload_photo => 'Upload photo';

	/// en: 'Replace'
	String get replace_photo => 'Replace';

	/// en: 'Your photo'
	String get your_photo_badge => 'Your photo';

	/// en: 'Your visible name'
	String get name_label => 'Your visible name';

	/// en: '{{count}} options'
	String options_count({required Object count}) => '${count} options';
}

// Path: settings
class TranslationsSettingsEn {
	TranslationsSettingsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings & Customization'
	String get title_long => 'Settings & Customization';

	/// en: 'Settings'
	String get title_short => 'Settings';

	/// en: 'Theme, Language, Data and more'
	String get description => 'Theme, Language, Data and more';

	/// en: 'Edit profile'
	String get edit_profile => 'Edit profile';

	late final TranslationsSettingsGeneralEn general = TranslationsSettingsGeneralEn.internal(_root);
	late final TranslationsSettingsSecurityEn security = TranslationsSettingsSecurityEn.internal(_root);
	late final TranslationsSettingsHiddenModeEn hidden_mode = TranslationsSettingsHiddenModeEn.internal(_root);
	late final TranslationsSettingsTransactionsEn transactions = TranslationsSettingsTransactionsEn.internal(_root);
	late final TranslationsSettingsAutoImportEn auto_import = TranslationsSettingsAutoImportEn.internal(_root);
	late final TranslationsSettingsAppearanceEn appearance = TranslationsSettingsAppearanceEn.internal(_root);
	late final TranslationsSettingsRemindersEn reminders = TranslationsSettingsRemindersEn.internal(_root);
}

// Path: statement_import
class TranslationsStatementImportEn {
	TranslationsStatementImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Import account statement'
	String get title => 'Import account statement';

	/// en: 'We will process the movements with AI'
	String get subtitle => 'We will process the movements with AI';

	/// en: 'The image is sent to the AI provider that you chose to read it'
	String get ai_badge => 'The image is sent to the AI provider that you chose to read it';

	late final TranslationsStatementImportCaptureEn capture = TranslationsStatementImportCaptureEn.internal(_root);
	late final TranslationsStatementImportProcessingEn processing = TranslationsStatementImportProcessingEn.internal(_root);
	late final TranslationsStatementImportReviewEn review = TranslationsStatementImportReviewEn.internal(_root);
	late final TranslationsStatementImportModesEn modes = TranslationsStatementImportModesEn.internal(_root);
	late final TranslationsStatementImportConfirmEn confirm = TranslationsStatementImportConfirmEn.internal(_root);
	late final TranslationsStatementImportSuccessEn success = TranslationsStatementImportSuccessEn.internal(_root);
	late final TranslationsStatementImportUndoEn undo = TranslationsStatementImportUndoEn.internal(_root);
	late final TranslationsStatementImportPreFreshEn pre_fresh = TranslationsStatementImportPreFreshEn.internal(_root);

	/// en: 'Import account statement'
	String get entry_point => 'Import account statement';

	/// en: 'To read statements you need to turn on the AI and set up the key of your provider. Nothing has been sent.'
	String get ai_unavailable => 'To read statements you need to turn on the AI and set up the key of your provider. Nothing has been sent.';

	/// en: 'Open AI settings'
	String get ai_settings_cta => 'Open AI settings';
}

// Path: more
class TranslationsMoreEn {
	TranslationsMoreEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'More'
	String get title => 'More';

	/// en: 'More actions'
	String get title_long => 'More actions';

	late final TranslationsMoreSearchEn search = TranslationsMoreSearchEn.internal(_root);
	late final TranslationsMoreSectionsEn sections = TranslationsMoreSectionsEn.internal(_root);
	late final TranslationsMoreAccountEn account = TranslationsMoreAccountEn.internal(_root);
	late final TranslationsMoreThemeEn theme = TranslationsMoreThemeEn.internal(_root);
	late final TranslationsMoreAiEn ai = TranslationsMoreAiEn.internal(_root);
	late final TranslationsMoreDataEn data = TranslationsMoreDataEn.internal(_root);
	late final TranslationsMoreAboutUsEn about_us = TranslationsMoreAboutUsEn.internal(_root);
	late final TranslationsMoreHelpUsEn help_us = TranslationsMoreHelpUsEn.internal(_root);
}

// Path: onboarding
class TranslationsOnboardingEn {
	TranslationsOnboardingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsOnboardingRestrictedSettingsEn restricted_settings = TranslationsOnboardingRestrictedSettingsEn.internal(_root);
	late final TranslationsOnboardingSeedingErrorEn seeding_error = TranslationsOnboardingSeedingErrorEn.internal(_root);
	late final TranslationsOnboardingAutoImportEn auto_import = TranslationsOnboardingAutoImportEn.internal(_root);
}

// Path: startup_error
class TranslationsStartupErrorEn {
	TranslationsStartupErrorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Nitido could not open your data'
	String get title => 'Nitido could not open your data';

	/// en: 'Your data is still on this device. Do not uninstall the app: first export a copy of the database and keep it in a safe place.'
	String get description => 'Your data is still on this device. Do not uninstall the app: first export a copy of the database and keep it in a safe place.';

	/// en: 'Export database'
	String get export => 'Export database';

	/// en: 'The database could not be exported'
	String get export_failed => 'The database could not be exported';
}

// Path: pending_imports
class TranslationsPendingImportsEn {
	TranslationsPendingImportsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select several'
	String get select_many => 'Select several';

	/// en: '(one) {{{n}} selected} (other) {{{n}} selected}'
	String selected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} selected',
		other: '${n} selected',
	);

	/// en: 'Discard older than a date'
	String get discard_before => 'Discard older than a date';

	/// en: '(one) {Discard {{n}} proposal?} (other) {Discard {{n}} proposals?}'
	String discard_title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Discard ${n} proposal?',
		other: 'Discard ${n} proposals?',
	);

	/// en: 'Nothing is recorded, and they will not come back in future captures.'
	String get discard_body => 'Nothing is recorded, and they will not come back in future captures.';

	/// en: 'They are the ones dated before {{date}}.'
	String discard_before_body({required Object date}) => 'They are the ones dated before ${date}.';

	/// en: 'There are no proposals before that date'
	String get nothing_before => 'There are no proposals before that date';

	/// en: '(one) {{{n}} proposal discarded} (other) {{{n}} proposals discarded}'
	String discarded({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} proposal discarded',
		other: '${n} proposals discarded',
	);

	/// en: 'Confirm several'
	String get batch_title => 'Confirm several';

	/// en: '(one) {{{n}} movement will be saved:} (other) {{{n}} movements will be saved:}'
	String batch_ready({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} movement will be saved:',
		other: '${n} movements will be saved:',
	);

	/// en: 'None of these can be confirmed without reviewing it.'
	String get batch_nothing => 'None of these can be confirmed without reviewing it.';

	/// en: '{{original}} is saved as {{converted}}'
	String converted({required Object original, required Object converted}) => '${original} is saved as ${converted}';

	/// en: '(one) {{{n}} is left to review:} (other) {{{n}} are left to review:}'
	String batch_left({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} is left to review:',
		other: '${n} are left to review:',
	);

	/// en: 'Save {{n}}'
	String save_n({required Object n}) => 'Save ${n}';

	/// en: '(one) {{{n}} movement saved} (other) {{{n}} movements saved}'
	String saved({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} movement saved',
		other: '${n} movements saved',
	);

	/// en: 'Undone'
	String get undone => 'Undone';

	/// en: 'It could not be done. Nothing changed.'
	String get failed => 'It could not be done. Nothing changed.';

	late final TranslationsPendingImportsReasonsEn reasons = TranslationsPendingImportsReasonsEn.internal(_root);

	/// en: 'As the last time with this payee'
	String get learned => 'As the last time with this payee';

	/// en: 'Forget'
	String get forget => 'Forget';

	/// en: 'It will not be proposed for this payee anymore'
	String get forgotten => 'It will not be proposed for this payee anymore';

	late final TranslationsPendingImportsUnionEn union = TranslationsPendingImportsUnionEn.internal(_root);

	/// en: 'Transfer {{sent}} → {{received}}'
	String transfer_tile({required Object sent, required Object received}) => 'Transfer ${sent} → ${received}';

	/// en: 'Transfer {{sent}}'
	String transfer_tile_unknown({required Object sent}) => 'Transfer ${sent}';

	/// en: 'Categories: {{list}}'
	String batch_categories({required Object list}) => 'Categories: ${list}';

	/// en: '{{account}} was opened on {{date}}. If its balance already has this movement, reject it. If not, move the opening date of the account before the movement.'
	String before_opening({required Object account, required Object date}) => '${account} was opened on ${date}. If its balance already has this movement, reject it. If not, move the opening date of the account before the movement.';
}

// Path: ai_paste
class TranslationsAiPasteEn {
	TranslationsAiPasteEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Added by AI'
	String get added_by_ai => 'Added by AI';

	/// en: 'Other source'
	String get unknown_origin => 'Other source';

	/// en: 'The AI named {{account}}, which is in {{currency}}, but the amount is in {{amountCurrency}}. Check the currency and the amount.'
	String currency_mismatch({required Object account, required Object currency, required Object amountCurrency}) => 'The AI named ${account}, which is in ${currency}, but the amount is in ${amountCurrency}. Check the currency and the amount.';

	/// en: 'Paste from AI'
	String get paste => 'Paste from AI';

	/// en: 'Instructions for my AI'
	String get instructions => 'Instructions for my AI';

	/// en: 'Copy a summary for my AI'
	String get summary => 'Copy a summary for my AI';

	/// en: 'Copy them once into a Claude project or a Gemini Gem. When the AI gives you the block, use "Copy" (never "Share", which creates a public link) and tap "Paste from AI".'
	String get instructions_help => 'Copy them once into a Claude project or a Gemini Gem. When the AI gives you the block, use "Copy" (never "Share", which creates a public link) and tap "Paste from AI".';

	/// en: 'Paste it in the chat to ask about your accounts. It has totals and balances, without merchants, notes or references.'
	String get summary_help => 'Paste it in the chat to ask about your accounts. It has totals and balances, without merchants, notes or references.';

	/// en: 'Accounts'
	String get accounts => 'Accounts';

	/// en: 'Only the checked ones are included, with the name you write here.'
	String get accounts_help => 'Only the checked ones are included, with the name you write here.';

	/// en: 'Categories'
	String get categories => 'Categories';

	/// en: '{{n}} of {{total}} checked'
	String categories_selected({required Object n, required Object total}) => '${n} of ${total} checked';

	/// en: 'Another account already has this name'
	String get name_taken => 'Another account already has this name';

	/// en: 'Preview'
	String get preview => 'Preview';

	/// en: 'Copy'
	String get copy => 'Copy';

	/// en: 'Copied. Paste it in your AI.'
	String get copied => 'Copied. Paste it in your AI.';

	late final TranslationsAiPastePeriodEn period = TranslationsAiPastePeriodEn.internal(_root);

	/// en: 'Pasted from AI'
	String get result_title => 'Pasted from AI';

	/// en: '(one) {{{n}} movement found.} (other) {{{n}} movements found.}'
	String found({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} movement found.',
		other: '${n} movements found.',
	);

	/// en: '(one) {{{n}} had already been pasted.} (other) {{{n}} had already been pasted.}'
	String already({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} had already been pasted.',
		other: '${n} had already been pasted.',
	);

	/// en: '(one) {{{n}} can not be added:} (other) {{{n}} can not be added:}'
	String rejected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} can not be added:',
		other: '${n} can not be added:',
	);

	/// en: 'Review later'
	String get review_later => 'Review later';

	/// en: 'No description'
	String get unnamed => 'No description';

	/// en: 'Nothing was pasted'
	String get error_title => 'Nothing was pasted';

	late final TranslationsAiPasteErrorsEn errors = TranslationsAiPasteErrorsEn.internal(_root);
	late final TranslationsAiPasteRejectionEn rejection = TranslationsAiPasteRejectionEn.internal(_root);
	late final TranslationsAiPastePromptEn prompt = TranslationsAiPastePromptEn.internal(_root);
	late final TranslationsAiPasteSummaryTextEn summary_text = TranslationsAiPasteSummaryTextEn.internal(_root);

	/// en: 'Account'
	String get unnamed_account => 'Account';

	/// en: 'Closed account'
	String get closed_account => 'Closed account';

	/// en: 'They are other movements: add them'
	String get add_again => 'They are other movements: add them';

	/// en: '(one) {{{n}} is in To review, as a possible duplicate.} (other) {{{n}} are in To review, as possible duplicates.}'
	String added_again({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} is in To review, as a possible duplicate.',
		other: '${n} are in To review, as possible duplicates.',
	);
}

// Path: ai_mailbox
class TranslationsAiMailboxEn {
	TranslationsAiMailboxEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connect with Claude'
	String get title => 'Connect with Claude';

	/// en: 'Claude can propose movements from its app, its website or Claude Code. They wait in “To review”, tagged “Added by AI”, until you confirm them. Claude cannot delete, edit or confirm anything.'
	String get intro => 'Claude can propose movements from its app, its website or Claude Code. They wait in “To review”, tagged “Added by AI”, until you confirm them. Claude cannot delete, edit or confirm anything.';

	/// en: 'It needs a mailbox in your Cloudflare account (the free plan is enough). Only the names that you choose to share and what Claude proposes go there, until the app collects it.'
	String get intro_server => 'It needs a mailbox in your Cloudflare account (the free plan is enough). Only the names that you choose to share and what Claude proposes go there, until the app collects it.';

	/// en: 'Start'
	String get start => 'Start';

	late final TranslationsAiMailboxStepsEn steps = TranslationsAiMailboxStepsEn.internal(_root);

	/// en: 'Address of the mailbox'
	String get address => 'Address of the mailbox';

	/// en: 'Test and connect'
	String get test => 'Test and connect';

	/// en: 'Connected'
	String get connected => 'Connected';

	/// en: 'Claude last used it: {{date}}'
	String last_ai_use({required Object date}) => 'Claude last used it: ${date}';

	/// en: 'Claude has not used it yet'
	String get no_ai_use => 'Claude has not used it yet';

	/// en: 'Last collected: {{date}}'
	String last_collect({required Object date}) => 'Last collected: ${date}';

	/// en: 'Collect now'
	String get collect_now => 'Collect now';

	/// en: '(one) {{{n}} new proposal in To review} (other) {{{n}} new proposals in To review}'
	String collected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} new proposal in To review',
		other: '${n} new proposals in To review',
	);

	/// en: 'There are no new proposals'
	String get nothing_new => 'There are no new proposals';

	/// en: '(one) {{{n}} proposal expired in the mailbox before the app collected it.} (other) {{{n}} proposals expired in the mailbox before the app collected them.}'
	String expired({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} proposal expired in the mailbox before the app collected it.',
		other: '${n} proposals expired in the mailbox before the app collected them.',
	);

	/// en: 'Got it'
	String get understood => 'Got it';

	/// en: '(one) {{{n}} proposal from Claude cannot be added:} (other) {{{n}} proposals from Claude cannot be added:}'
	String rejected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} proposal from Claude cannot be added:',
		other: '${n} proposals from Claude cannot be added:',
	);

	/// en: 'Discard them'
	String get discard_rejected => 'Discard them';

	late final TranslationsAiMailboxSharingEn sharing = TranslationsAiMailboxSharingEn.internal(_root);
	late final TranslationsAiMailboxClaudeEn claude = TranslationsAiMailboxClaudeEn.internal(_root);

	/// en: 'Keys of the mailbox'
	String get keys_title => 'Keys of the mailbox';

	/// en: 'Show'
	String get show => 'Show';

	/// en: 'Hide'
	String get hide => 'Hide';

	/// en: 'Copied'
	String get copied => 'Copied';

	/// en: 'Disconnect'
	String get disconnect => 'Disconnect';

	/// en: 'What the mailbox has and the keys of this phone are deleted; new keys are made when you connect again. Also remove the connector in claude.ai. To remove the mailbox for good, delete the Worker in Cloudflare.'
	String get disconnect_message => 'What the mailbox has and the keys of this phone are deleted; new keys are made when you connect again. Also remove the connector in claude.ai. To remove the mailbox for good, delete the Worker in Cloudflare.';

	/// en: 'The mailbox could not be emptied. If you disconnect anyway, what it has expires in 30 days; you can also delete the Worker in Cloudflare.'
	String get disconnect_offline => 'The mailbox could not be emptied. If you disconnect anyway, what it has expires in 30 days; you can also delete the Worker in Cloudflare.';

	/// en: 'Disconnect anyway'
	String get disconnect_anyway => 'Disconnect anyway';

	/// en: 'Delete the keys'
	String get delete_keys => 'Delete the keys';

	/// en: 'The keys of this phone are deleted, and they will be others when you start again. If you already put them in Cloudflare or Claude, you will have to change them there.'
	String get delete_keys_message => 'The keys of this phone are deleted, and they will be others when you start again. If you already put them in Cloudflare or Claude, you will have to change them there.';

	/// en: 'Check'
	String get review => 'Check';

	late final TranslationsAiMailboxErrorsEn errors = TranslationsAiMailboxErrorsEn.internal(_root);

	/// en: 'What Claude proposed could not be collected. {{reason}}'
	String collect_failed({required Object reason}) => 'What Claude proposed could not be collected. ${reason}';

	/// en: 'Proposed by Claude'
	String get result_title => 'Proposed by Claude';

	/// en: '(one) {Claude proposed {{n}} movement.} (other) {Claude proposed {{n}} movements.}'
	String proposed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Claude proposed ${n} movement.',
		other: 'Claude proposed ${n} movements.',
	);
}

// Path: general.leave_without_saving
class TranslationsGeneralLeaveWithoutSavingEn {
	TranslationsGeneralLeaveWithoutSavingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Leave without saving?'
	String get title => 'Leave without saving?';

	/// en: 'You have unsaved changes, are you sure you want to leave without saving them?'
	String get message => 'You have unsaved changes, are you sure you want to leave without saving them?';
}

// Path: general.clipboard
class TranslationsGeneralClipboardEn {
	TranslationsGeneralClipboardEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{{x}} copied to the clipboard'
	String success({required Object x}) => '${x} copied to the clipboard';

	/// en: 'Error copying'
	String get error => 'Error copying';
}

// Path: general.time
class TranslationsGeneralTimeEn {
	TranslationsGeneralTimeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Start date'
	String get start_date => 'Start date';

	/// en: 'End date'
	String get end_date => 'End date';

	/// en: 'From date'
	String get from_date => 'From date';

	/// en: 'Until date'
	String get until_date => 'Until date';

	/// en: 'Date'
	String get date => 'Date';

	/// en: 'Datetime'
	String get datetime => 'Datetime';

	/// en: 'Time'
	String get time => 'Time';

	/// en: 'Each'
	String get each => 'Each';

	/// en: 'After'
	String get after => 'After';

	late final TranslationsGeneralTimeRangesEn ranges = TranslationsGeneralTimeRangesEn.internal(_root);
	late final TranslationsGeneralTimePeriodicityEn periodicity = TranslationsGeneralTimePeriodicityEn.internal(_root);
	late final TranslationsGeneralTimeCurrentEn current = TranslationsGeneralTimeCurrentEn.internal(_root);
	late final TranslationsGeneralTimeAllEn all = TranslationsGeneralTimeAllEn.internal(_root);
}

// Path: general.transaction_order
class TranslationsGeneralTransactionOrderEn {
	TranslationsGeneralTransactionOrderEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Order transactions'
	String get display => 'Order transactions';

	/// en: 'By category'
	String get category => 'By category';

	/// en: 'By quantity'
	String get quantity => 'By quantity';

	/// en: 'By date'
	String get date => 'By date';
}

// Path: general.validations
class TranslationsGeneralValidationsEn {
	TranslationsGeneralValidationsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Fix the indicated fields to continue'
	String get form_error => 'Fix the indicated fields to continue';

	/// en: 'Required field'
	String get required => 'Required field';

	/// en: 'Should be positive'
	String get positive => 'Should be positive';

	/// en: 'Should be greater than {{x}}'
	String min_number({required Object x}) => 'Should be greater than ${x}';

	/// en: 'Should be less than {{x}}'
	String max_number({required Object x}) => 'Should be less than ${x}';

	/// en: 'Enter a valid number'
	String get invalid_number => 'Enter a valid number';

	/// en: 'At most {{x}} decimals'
	String max_decimals({required Object x}) => 'At most ${x} decimals';
}

// Path: home.dashboard_widgets
class TranslationsHomeDashboardWidgetsEn {
	TranslationsHomeDashboardWidgetsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Long-press to reorder · X to remove · + to add'
	String get edit_banner => 'Long-press to reorder · X to remove · + to add';

	/// en: 'Exit edit mode'
	String get exit_edit_mode => 'Exit edit mode';

	/// en: 'Edit dashboard'
	String get edit_dashboard => 'Edit dashboard';

	/// en: 'Remove widget'
	String get remove_widget_title => 'Remove widget';

	/// en: 'Remove "{name}" from your dashboard?'
	String get remove_widget_message => 'Remove "{name}" from your dashboard?';

	/// en: 'Add widget'
	String get add_widget => 'Add widget';

	/// en: 'Recommended'
	String get recommended_badge => 'Recommended';

	/// en: 'Reset layout'
	String get reset_to_goals_action => 'Reset layout';

	/// en: 'Reset dashboard?'
	String get reset_to_goals_confirm_title => 'Reset dashboard?';

	/// en: 'This will replace the current dashboard with the default one.'
	String get reset_to_goals_confirm_message => 'This will replace the current dashboard with the default one.';

	/// en: 'Long-press to reorder'
	String get drag_handle_tooltip => 'Long-press to reorder';

	/// en: 'Configure'
	String get configure_tooltip => 'Configure';

	/// en: 'Remove'
	String get remove_tooltip => 'Remove';

	late final TranslationsHomeDashboardWidgetsTotalBalanceSummaryEn total_balance_summary = TranslationsHomeDashboardWidgetsTotalBalanceSummaryEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsAccountCarouselEn account_carousel = TranslationsHomeDashboardWidgetsAccountCarouselEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsIncomeExpensePeriodEn income_expense_period = TranslationsHomeDashboardWidgetsIncomeExpensePeriodEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsRecentTransactionsEn recent_transactions = TranslationsHomeDashboardWidgetsRecentTransactionsEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsExchangeRateCardEn exchange_rate_card = TranslationsHomeDashboardWidgetsExchangeRateCardEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsQuickUseEn quick_use = TranslationsHomeDashboardWidgetsQuickUseEn.internal(_root);
	late final TranslationsHomeDashboardWidgetsPendingImportsAlertEn pending_imports_alert = TranslationsHomeDashboardWidgetsPendingImportsAlertEn.internal(_root);

	/// en: 'This widget will appear when it has data'
	String get empty_placeholder => 'This widget will appear when it has data';
}

// Path: home.quick_actions
class TranslationsHomeQuickActionsEn {
	TranslationsHomeQuickActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Private mode'
	String get toggle_private_mode => 'Private mode';

	/// en: 'Hidden mode'
	String get toggle_hidden_mode => 'Hidden mode';

	/// en: 'Currency'
	String get toggle_preferred_currency => 'Currency';

	/// en: 'Settings'
	String get go_to_settings => 'Settings';

	/// en: 'New expense'
	String get new_expense_transaction => 'New expense';

	/// en: 'New income'
	String get new_income_transaction => 'New income';

	/// en: 'Transfer'
	String get new_transfer_transaction => 'Transfer';

	/// en: 'Budgets'
	String get go_to_budgets => 'Budgets';

	/// en: 'Reports'
	String get go_to_reports => 'Reports';

	/// en: 'Transactions'
	String get open_transactions => 'Transactions';

	/// en: 'Exchange rates'
	String get open_exchange_rates => 'Exchange rates';

	/// en: 'Calculator'
	String get go_to_calculator => 'Calculator';
}

// Path: home.periods
class TranslationsHomePeriodsEn {
	TranslationsHomePeriodsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '1W'
	String get week => '1W';

	/// en: '1M'
	String get month => '1M';

	/// en: '6M'
	String get half_year => '6M';

	/// en: '1Y'
	String get year => '1Y';

	/// en: 'MAX'
	String get max => 'MAX';

	/// en: 'Other period'
	String get other => 'Other period';
}

// Path: calculator.swap
class TranslationsCalculatorSwapEn {
	TranslationsCalculatorSwapEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Invert conversion'
	String get a11y => 'Invert conversion';
}

// Path: calculator.keypad
class TranslationsCalculatorKeypadEn {
	TranslationsCalculatorKeypadEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsCalculatorKeypadA11yEn a11y = TranslationsCalculatorKeypadA11yEn.internal(_root);
}

// Path: calculator.source
class TranslationsCalculatorSourceEn {
	TranslationsCalculatorSourceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'BCV'
	String get bcv => 'BCV';

	/// en: 'Parallel'
	String get paralelo => 'Parallel';

	/// en: 'Average'
	String get promedio => 'Average';

	/// en: 'Manual'
	String get manual => 'Manual';

	/// en: 'Parallel (USDT)'
	String get usdt_label => 'Parallel (USDT)';

	/// en: '{{minutes}} min ago'
	String updated_ago({required Object minutes}) => '${minutes} min ago';

	/// en: 'just now'
	String get updated_just_now => 'just now';

	/// en: '—'
	String get updated_unknown => '—';

	/// en: 'Rate source: {{source}}, updated {{age}}'
	String a11y_label({required Object source, required Object age}) => 'Rate source: ${source}, updated ${age}';
}

// Path: calculator.manual
class TranslationsCalculatorManualEn {
	TranslationsCalculatorManualEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Rate per 1 {{currency}}'
	String field_hint({required Object currency}) => 'Rate per 1 ${currency}';

	/// en: 'Manual rate'
	String get field_label => 'Manual rate';

	/// en: 'Enter a value greater than 0'
	String get field_invalid => 'Enter a value greater than 0';

	/// en: 'Save as manual rate'
	String get save_link => 'Save as manual rate';
}

// Path: calculator.warn
class TranslationsCalculatorWarnEn {
	TranslationsCalculatorWarnEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No cached rate. Use manual mode or connect to the internet.'
	String get no_rate => 'No cached rate. Use manual mode or connect to the internet.';

	/// en: 'There is no rate between {{from}} and {{to}}. Manual mode only converts bolivars.'
	String no_pair_rate({required Object from, required Object to}) => 'There is no rate between ${from} and ${to}. Manual mode only converts bolivars.';
}

// Path: calculator.refresh
class TranslationsCalculatorRefreshEn {
	TranslationsCalculatorRefreshEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Refresh rates'
	String get a11y => 'Refresh rates';

	/// en: 'Could not update rates. Showing cached values.'
	String get error => 'Could not update rates. Showing cached values.';
}

// Path: calculator.share
class TranslationsCalculatorShareEn {
	TranslationsCalculatorShareEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Share conversion'
	String get action_a11y => 'Share conversion';

	/// en: 'Generated with NITIDO'
	String get footer => 'Generated with NITIDO';

	/// en: 'FX conversion'
	String get subject => 'FX conversion';

	/// en: '='
	String get equals_separator => '=';
}

// Path: calculator.rate_explicit
class TranslationsCalculatorRateExplicitEn {
	TranslationsCalculatorRateExplicitEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{{from}} 1 = {{to}} {{amount}}'
	String format({required Object from, required Object to, required Object amount}) => '${from} 1 = ${to} ${amount}';

	/// en: 'Updated {{date}}'
	String timestamp_long({required Object date}) => 'Updated ${date}';

	/// en: 'No rate available'
	String get timestamp_unknown => 'No rate available';

	/// en: 'Manual rate'
	String get timestamp_manual => 'Manual rate';
}

// Path: calculator.copy
class TranslationsCalculatorCopyEn {
	TranslationsCalculatorCopyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Copy'
	String get tooltip => 'Copy';

	/// en: 'Copy amount'
	String get a11y => 'Copy amount';

	/// en: '{{value}} copied'
	String snackbar({required Object value}) => '${value} copied';
}

// Path: financial_health.review
class TranslationsFinancialHealthReviewEn {
	TranslationsFinancialHealthReviewEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(male) {Very good!} (female) {Very good!}'
	String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Very good!';
			case GenderContext.female:
				return 'Very good!';
		}
	}

	/// en: '(male) {Good} (female) {Good}'
	String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Good';
			case GenderContext.female:
				return 'Good';
		}
	}

	/// en: '(male) {Average} (female) {Average}'
	String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Average';
			case GenderContext.female:
				return 'Average';
		}
	}

	/// en: '(male) {Fair} (female) {Fair}'
	String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Fair';
			case GenderContext.female:
				return 'Fair';
		}
	}

	/// en: '(male) {Very Bad} (female) {Very Bad}'
	String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Very Bad';
			case GenderContext.female:
				return 'Very Bad';
		}
	}

	/// en: '(male) {Insufficient data} (female) {Insufficient data}'
	String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Insufficient data';
			case GenderContext.female:
				return 'Insufficient data';
		}
	}

	late final TranslationsFinancialHealthReviewDescrEn descr = TranslationsFinancialHealthReviewDescrEn.internal(_root);
}

// Path: financial_health.months_without_income
class TranslationsFinancialHealthMonthsWithoutIncomeEn {
	TranslationsFinancialHealthMonthsWithoutIncomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Survival rate'
	String get title => 'Survival rate';

	/// en: 'Given your balance, amount of time you could go without income'
	String get subtitle => 'Given your balance, amount of time you could go without income';

	/// en: 'You couldn't survive a month without income at this rate of expenses!'
	String get text_zero => 'You couldn\'t survive a month without income at this rate of expenses!';

	/// en: 'You could barely survive approximately a month without income at this rate of expenses!'
	String get text_one => 'You could barely survive approximately a month without income at this rate of expenses!';

	/// en: 'You could survive approximately <b>{{ n }} months</b> without income at this rate of spending.'
	String text_other({required Object n}) => 'You could survive approximately <b>${n} months</b> without income at this rate of spending.';

	/// en: 'You could survive approximately <b>all your life</b> without income at this rate of spending.'
	String get text_infinite => 'You could survive approximately <b>all your life</b> without income at this rate of spending.';

	/// en: 'Remember that it is advisable to always keep this ratio above 5 months at least. If you see that you do not have a sufficient savings cushion, reduce unnecessary expenses.'
	String get suggestion => 'Remember that it is advisable to always keep this ratio above 5 months at least. If you see that you do not have a sufficient savings cushion, reduce unnecessary expenses.';

	/// en: 'It looks like we don't have enough expenses to calculate how many months you could survive without income. Enter a few transactions and come back here to check your financial health'
	String get insufficient_data => 'It looks like we don\'t have enough expenses to calculate how many months you could survive without income. Enter a few transactions and come back here to check your financial health';
}

// Path: financial_health.savings_percentage
class TranslationsFinancialHealthSavingsPercentageEn {
	TranslationsFinancialHealthSavingsPercentageEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Savings percentage'
	String get title => 'Savings percentage';

	/// en: 'What part of your income is not spent in this period'
	String get subtitle => 'What part of your income is not spent in this period';

	late final TranslationsFinancialHealthSavingsPercentageTextEn text = TranslationsFinancialHealthSavingsPercentageTextEn.internal(_root);

	/// en: 'Remember that it is advisable to save at least 15-20% of what you earn.'
	String get suggestion => 'Remember that it is advisable to save at least 15-20% of what you earn.';
}

// Path: icon_selector.scopes
class TranslationsIconSelectorScopesEn {
	TranslationsIconSelectorScopesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transport'
	String get transport => 'Transport';

	/// en: 'Money'
	String get money => 'Money';

	/// en: 'Food'
	String get food => 'Food';

	/// en: 'Health'
	String get medical => 'Health';

	/// en: 'Leisure'
	String get entertainment => 'Leisure';

	/// en: 'Technology'
	String get technology => 'Technology';

	/// en: 'Others'
	String get other => 'Others';

	/// en: 'Financial institutions'
	String get logos_financial_institutions => 'Financial institutions';
}

// Path: transaction.next_payments
class TranslationsTransactionNextPaymentsEn {
	TranslationsTransactionNextPaymentsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Accept'
	String get accept => 'Accept';

	/// en: 'Skip'
	String get skip => 'Skip';

	/// en: 'Successfully skipped transaction'
	String get skip_success => 'Successfully skipped transaction';

	/// en: 'Skip transaction'
	String get skip_dialog_title => 'Skip transaction';

	/// en: 'This action is irreversible. We will move the date of the next move to {{date}}'
	String skip_dialog_msg({required Object date}) => 'This action is irreversible. We will move the date of the next move to ${date}';

	/// en: 'Accept today'
	String get accept_today => 'Accept today';

	/// en: 'Accept in required date ({{date}})'
	String accept_in_required_date({required Object date}) => 'Accept in required date (${date})';

	/// en: 'Accept transaction'
	String get accept_dialog_title => 'Accept transaction';

	/// en: 'The new status of the transaction will be null. You can re-edit the status of this transaction whenever you want'
	String get accept_dialog_msg_single => 'The new status of the transaction will be null. You can re-edit the status of this transaction whenever you want';

	/// en: 'This action will create a new transaction with date {{date}}. You will be able to check the details of this transaction on the transaction page'
	String accept_dialog_msg({required Object date}) => 'This action will create a new transaction with date ${date}. You will be able to check the details of this transaction on the transaction page';

	/// en: 'The recurring rule has been completed, there are no more payments to make!'
	String get recurrent_rule_finished => 'The recurring rule has been completed, there are no more payments to make!';
}

// Path: transaction.list
class TranslationsTransactionListEn {
	TranslationsTransactionListEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All transactions'
	String get all => 'All transactions';

	/// en: 'No transactions found to display here. Add a few transactions in the app and maybe you'll have better luck next time.'
	String get empty => 'No transactions found to display here. Add a few transactions in the app and maybe you\'ll have better luck next time.';

	/// en: 'Search by category, description...'
	String get searcher_placeholder => 'Search by category, description...';

	/// en: 'No transactions found matching the search criteria'
	String get searcher_no_results => 'No transactions found matching the search criteria';

	/// en: 'Loading more transactions...'
	String get loading => 'Loading more transactions...';

	/// en: '(one) {{{n}} selected} (other) {{{n}} selected}'
	String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} selected',
		other: '${n} selected',
	);

	/// en: '(one) {{{n}} transaction selected} (other) {{{n}} transactions selected}'
	String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} transaction selected',
		other: '${n} transactions selected',
	);

	late final TranslationsTransactionListBulkEditEn bulk_edit = TranslationsTransactionListBulkEditEn.internal(_root);

	/// en: '(one) {{{n}} upcoming transaction} (other) {{{n}} upcoming transactions}'
	String upcoming({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} upcoming transaction',
		other: '${n} upcoming transactions',
	);
}

// Path: transaction.filters
class TranslationsTransactionFiltersEn {
	TranslationsTransactionFiltersEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transaction filters'
	String get title => 'Transaction filters';

	/// en: 'From amount'
	String get from_value => 'From amount';

	/// en: 'Up to amount'
	String get to_value => 'Up to amount';

	/// en: 'From {{ x }}'
	String from_value_def({required Object x}) => 'From ${x}';

	/// en: 'Up to {{ x }}'
	String to_value_def({required Object x}) => 'Up to ${x}';

	/// en: 'From the {{ date }}'
	String from_date_def({required Object date}) => 'From the ${date}';

	/// en: 'Up to the {{ date }}'
	String to_date_def({required Object date}) => 'Up to the ${date}';

	/// en: 'Reset filters'
	String get reset => 'Reset filters';

	late final TranslationsTransactionFiltersSavedEn saved = TranslationsTransactionFiltersSavedEn.internal(_root);
}

// Path: transaction.form
class TranslationsTransactionFormEn {
	TranslationsTransactionFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsTransactionFormValidatorsEn validators = TranslationsTransactionFormValidatorsEn.internal(_root);

	/// en: 'Transaction title'
	String get title => 'Transaction title';

	/// en: 'Title'
	String get title_short => 'Title';

	/// en: 'Value of the transaction'
	String get value => 'Value of the transaction';

	/// en: 'Tap to see more details'
	String get tap_to_see_more => 'Tap to see more details';

	/// en: '-- No tags --'
	String get no_tags => '-- No tags --';

	/// en: 'Description'
	String get description => 'Description';

	/// en: 'Tap here to enter a more detailed description about this transaction'
	String get description_info => 'Tap here to enter a more detailed description about this transaction';

	/// en: 'Exchnage rate to {{ currency }}'
	String exchange_to_preferred_title({required Object currency}) => 'Exchnage rate to ${currency}';

	/// en: 'On transaction date'
	String get exchange_to_preferred_in_date => 'On transaction date';

	/// en: 'Applied rate'
	String get rate_applied => 'Applied rate';
}

// Path: transaction.receipt_import
class TranslationsTransactionReceiptImportEn {
	TranslationsTransactionReceiptImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'From receipt (gallery)'
	String get entry_gallery => 'From receipt (gallery)';

	/// en: 'From receipt (camera)'
	String get entry_camera => 'From receipt (camera)';

	/// en: 'Processing OCR...'
	String get processing_ocr => 'Processing OCR...';

	/// en: 'Processing AI...'
	String get processing_ai => 'Processing AI...';

	/// en: 'Done'
	String get processing_done => 'Done';

	/// en: 'Review receipt'
	String get review_title => 'Review receipt';

	/// en: 'Validate and edit fields before creating the transaction'
	String get review_subtitle => 'Validate and edit fields before creating the transaction';

	/// en: 'Continue'
	String get review_cta_continue => 'Continue';

	/// en: 'Retry'
	String get review_cta_retry => 'Retry';

	late final TranslationsTransactionReceiptImportErrorEn error = TranslationsTransactionReceiptImportErrorEn.internal(_root);
	late final TranslationsTransactionReceiptImportFieldEn field = TranslationsTransactionReceiptImportFieldEn.internal(_root);

	/// en: 'Original amount: {{amount}}'
	String original_amount({required Object amount}) => 'Original amount: ${amount}';
}

// Path: transaction.reversed
class TranslationsTransactionReversedEn {
	TranslationsTransactionReversedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Inverse transaction'
	String get title => 'Inverse transaction';

	/// en: 'Inverse tr.'
	String get title_short => 'Inverse tr.';

	/// en: 'Despite being an expense transaction, it has a positive amount. These types of transactions can be used to represent the return of a previously recorded expense, such as a refund or having the payment of a debt.'
	String get description_for_expenses => 'Despite being an expense transaction, it has a positive amount. These types of transactions can be used to represent the return of a previously recorded expense, such as a refund or having the payment of a debt.';

	/// en: 'Despite being an income transaction, it has a negative amount. These types of transactions can be used to void or correct an income that was incorrectly recorded, to reflect a return or refund of money or to record payment of debts.'
	String get description_for_incomes => 'Despite being an income transaction, it has a negative amount. These types of transactions can be used to void or correct an income that was incorrectly recorded, to reflect a return or refund of money or to record payment of debts.';
}

// Path: transaction.status
class TranslationsTransactionStatusEn {
	TranslationsTransactionStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Status} (other) {Statuses}'
	String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Status',
		other: 'Statuses',
	);

	/// en: 'Transaction status'
	String get display_long => 'Transaction status';

	/// en: '{{ status }} transaction'
	String tr_status({required Object status}) => '${status} transaction';

	/// en: 'Stateless'
	String get none => 'Stateless';

	/// en: 'Transaction without a specific state'
	String get none_descr => 'Transaction without a specific state';

	/// en: 'Reconciled'
	String get reconciled => 'Reconciled';

	/// en: 'This transaction has already been validated and corresponds to a real transaction from your bank'
	String get reconciled_descr => 'This transaction has already been validated and corresponds to a real transaction from your bank';

	/// en: 'Unreconciled'
	String get unreconciled => 'Unreconciled';

	/// en: 'This transaction has not yet been validated and therefore does not yet appear in your real bank accounts. However, it counts for the calculation of balances and statistics in NITIDO'
	String get unreconciled_descr => 'This transaction has not yet been validated and therefore does not yet appear in your real bank accounts. However, it counts for the calculation of balances and statistics in NITIDO';

	/// en: 'Pending'
	String get pending => 'Pending';

	/// en: 'This transaction is pending and therefore it will not be taken into account when calculating balances and statistics'
	String get pending_descr => 'This transaction is pending and therefore it will not be taken into account when calculating balances and statistics';

	/// en: 'Voided'
	String get voided => 'Voided';

	/// en: 'Void/cancelled transaction due to payment error or any other reason. It will not be taken into account when calculating balances and statistics'
	String get voided_descr => 'Void/cancelled transaction due to payment error or any other reason. It will not be taken into account when calculating balances and statistics';
}

// Path: transaction.types
class TranslationsTransactionTypesEn {
	TranslationsTransactionTypesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '(one) {Transaction type} (other) {Transaction types}'
	String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Transaction type',
		other: 'Transaction types',
	);

	/// en: '(one) {Income} (other) {Incomes}'
	String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Income',
		other: 'Incomes',
	);

	/// en: '(one) {Expense} (other) {Expenses}'
	String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Expense',
		other: 'Expenses',
	);

	/// en: '(one) {Transfer} (other) {Transfers}'
	String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Transfer',
		other: 'Transfers',
	);
}

// Path: transfer.form
class TranslationsTransferFormEn {
	TranslationsTransferFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Origin account'
	String get from => 'Origin account';

	/// en: 'Destination account'
	String get to => 'Destination account';

	/// en: 'Received'
	String get received_amount => 'Received';

	late final TranslationsTransferFormValueInDestinyEn value_in_destiny = TranslationsTransferFormValueInDestinyEn.internal(_root);
}

// Path: recurrent_transactions.details
class TranslationsRecurrentTransactionsDetailsEn {
	TranslationsRecurrentTransactionsDetailsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recurrent transaction'
	String get title => 'Recurrent transaction';

	/// en: 'The next moves for this transaction are shown below. You can accept the first move or skip this move'
	String get descr => 'The next moves for this transaction are shown below. You can accept the first move or skip this move';

	/// en: 'This movement is the last of the recurring rule, so this rule will be automatically deleted when confirming this action'
	String get last_payment_info => 'This movement is the last of the recurring rule, so this rule will be automatically deleted when confirming this action';

	/// en: 'Delete recurring transaction'
	String get delete_header => 'Delete recurring transaction';

	/// en: 'This action is irreversible and will not affect transactions you have already confirmed/paid for'
	String get delete_message => 'This action is irreversible and will not affect transactions you have already confirmed/paid for';
}

// Path: recurrent_transactions.status
class TranslationsRecurrentTransactionsStatusEn {
	TranslationsRecurrentTransactionsStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delayed by {{x}}d'
	String delayed_by({required Object x}) => 'Delayed by ${x}d';

	/// en: '(one) {In {{n}} day} (other) {In {{n}} days}'
	String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'In ${n} day',
		other: 'In ${n} days',
	);
}

// Path: account.types
class TranslationsAccountTypesEn {
	TranslationsAccountTypesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Account type'
	String get title => 'Account type';

	/// en: 'Once the type of account has been chosen, it cannot be changed in the future'
	String get warning => 'Once the type of account has been chosen, it cannot be changed in the future';

	/// en: 'Normal account'
	String get normal => 'Normal account';

	/// en: 'Useful to record your day-to-day finances. It is the most common account, it allows you to add expenses, income...'
	String get normal_descr => 'Useful to record your day-to-day finances. It is the most common account, it allows you to add expenses, income...';

	/// en: 'Savings account'
	String get saving => 'Savings account';

	/// en: 'You will only be able to add and withdraw money from it from other accounts. Perfect to start saving money'
	String get saving_descr => 'You will only be able to add and withdraw money from it from other accounts. Perfect to start saving money';

	/// en: 'Change it to a savings account?'
	String get to_saving => 'Change it to a savings account?';

	/// en: 'The transactions that it already has will be kept. You will not be able to choose it anymore when adding an income or an expense by hand, and the Hidden Mode will hide it.'
	String get to_saving_descr => 'The transactions that it already has will be kept. You will not be able to choose it anymore when adding an income or an expense by hand, and the Hidden Mode will hide it.';
}

// Path: account.form
class TranslationsAccountFormEn {
	TranslationsAccountFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Account name'
	String get name => 'Account name';

	/// en: 'Ex: Savings account'
	String get name_placeholder => 'Ex: Savings account';

	/// en: 'Notes'
	String get notes => 'Notes';

	/// en: 'Type some notes/description about this account'
	String get notes_placeholder => 'Type some notes/description about this account';

	/// en: 'Initial balance'
	String get initial_balance => 'Initial balance';

	/// en: 'Current balance'
	String get current_balance => 'Current balance';

	/// en: 'Create account'
	String get create => 'Create account';

	/// en: 'Edit account'
	String get edit => 'Edit account';

	/// en: 'You do not have information on exchange rates for this currency. 1.0 will be used as the default exchange rate. You can modify this in the settings'
	String get currency_not_found_warn => 'You do not have information on exchange rates for this currency. 1.0 will be used as the default exchange rate. You can modify this in the settings';

	/// en: 'There is already another one with the same name, please write another'
	String get already_exists => 'There is already another one with the same name, please write another';

	/// en: 'There are transactions in this account with a date before the opening date'
	String get tr_before_opening_date => 'There are transactions in this account with a date before the opening date';

	/// en: 'IBAN'
	String get iban => 'IBAN';

	/// en: 'SWIFT'
	String get swift => 'SWIFT';

	/// en: 'Track since'
	String get tracked_since => 'Track since';

	/// en: 'Optional'
	String get tracked_since_hint => 'Optional';

	/// en: 'Transactions before this date will appear in history but will not affect balance.'
	String get tracked_since_info => 'Transactions before this date will appear in history but will not affect balance.';

	/// en: 'Track-since date cannot be later than the account closing date.'
	String get tracked_since_validation_after_closing => 'Track-since date cannot be later than the account closing date.';

	/// en: 'This account no longer exists'
	String get gone => 'This account no longer exists';
}

// Path: account.badge
class TranslationsAccountBadgeEn {
	TranslationsAccountBadgeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Historical'
	String get pre_tracking => 'Historical';

	/// en: 'Does not affect current balance'
	String get pre_tracking_tooltip => 'Does not affect current balance';
}

// Path: account.retroactive
class TranslationsAccountRetroactiveEn {
	TranslationsAccountRetroactiveEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Balance impact'
	String get preview_title => 'Balance impact';

	/// en: 'Current balance: {{current}} → New balance: {{simulated}}'
	String preview_message({required Object current, required Object simulated}) => 'Current balance: ${current} → New balance: ${simulated}';

	/// en: 'Type CONFIRM to proceed'
	String get strong_confirm_hint => 'Type CONFIRM to proceed';

	/// en: 'Text does not match. Change canceled.'
	String get strong_confirm_mismatch => 'Text does not match. Change canceled.';

	/// en: 'Accept'
	String get accept => 'Accept';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: '{{n}} transactions will start to count for the balance.'
	String new_visible_rows({required Object n}) => '${n} transactions will start to count for the balance.';
}

// Path: account.delete
class TranslationsAccountDeleteEn {
	TranslationsAccountDeleteEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete account?'
	String get warning_header => 'Delete account?';

	/// en: 'This action will delete this account and all its transactions'
	String get warning_text => 'This action will delete this account and all its transactions';

	/// en: 'Account deleted successfully'
	String get success => 'Account deleted successfully';
}

// Path: account.close
class TranslationsAccountCloseEn {
	TranslationsAccountCloseEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Close account'
	String get title => 'Close account';

	/// en: 'Close'
	String get title_short => 'Close';

	/// en: 'This account will no longer appear in certain listings and you will not be able to create transactions in it with a date later than the one specified below. This action does not affect any transactions or balance, and you can also reopen this account at any time. '
	String get warn => 'This account will no longer appear in certain listings and you will not be able to create transactions in it with a date later than the one specified below. This action does not affect any transactions or balance, and you can also reopen this account at any time. ';

	/// en: 'You must have a current balance of 0 in this account to close it. Please edit the account before continuing'
	String get should_have_zero_balance => 'You must have a current balance of 0 in this account to close it. Please edit the account before continuing';

	/// en: 'This account has transactions after the specified close date. Delete them or edit the account close date before continuing'
	String get should_have_no_transactions => 'This account has transactions after the specified close date. Delete them or edit the account close date before continuing';

	/// en: 'Account closed successfully'
	String get success => 'Account closed successfully';

	/// en: 'Account successfully re-opened'
	String get unarchive_succes => 'Account successfully re-opened';
}

// Path: account.select
class TranslationsAccountSelectEn {
	TranslationsAccountSelectEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select an account'
	String get one => 'Select an account';

	/// en: 'All accounts'
	String get all => 'All accounts';

	/// en: 'Select accounts'
	String get multiple => 'Select accounts';
}

// Path: account.balance_correction
class TranslationsAccountBalanceCorrectionEn {
	TranslationsAccountBalanceCorrectionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Adjust to the Binance balance'
	String get binance_title => 'Adjust to the Binance balance';

	/// en: 'Today's balance of your Binance account will be the one that Binance says, saved as a balance correction. The balances of before and your transactions do not change.'
	String get binance_body => 'Today\'s balance of your Binance account will be the one that Binance says, saved as a balance correction. The balances of before and your transactions do not change.';

	/// en: 'Adjust'
	String get binance_confirm => 'Adjust';

	/// en: 'Binance balance adjusted'
	String get binance_done => 'Binance balance adjusted';

	/// en: 'It could not be adjusted. Check the connection and that you have an account called Binance in USD.'
	String get binance_failed => 'It could not be adjusted. Check the connection and that you have an account called Binance in USD.';

	/// en: 'Correct balance'
	String get title => 'Correct balance';

	/// en: 'Balance in the app'
	String get app_balance => 'Balance in the app';

	/// en: 'Real balance now'
	String get real_balance => 'Real balance now';

	/// en: 'Difference'
	String get difference => 'Difference';

	/// en: 'Everything before this moment is included in it: confirming it later will not change the balance.'
	String get info => 'Everything before this moment is included in it: confirming it later will not change the balance.';

	/// en: '(one) {This account has {{n}} movement to confirm.} (other) {This account has {{n}} movements to confirm.}'
	String pending({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'This account has ${n} movement to confirm.',
		other: 'This account has ${n} movements to confirm.',
	);

	/// en: 'Balance corrected'
	String get saved => 'Balance corrected';

	/// en: 'Binance keeps the balance of this account.'
	String get followed => 'Binance keeps the balance of this account.';

	/// en: 'Update from Binance'
	String get update_from_binance => 'Update from Binance';

	/// en: 'Last balance correction'
	String get last => 'Last balance correction';

	/// en: 'Remove the correction'
	String get remove => 'Remove the correction';

	/// en: 'The balance will be worked out again without it, with what is written in the app.'
	String get remove_descr => 'The balance will be worked out again without it, with what is written in the app.';

	/// en: 'An account with corrected balances cannot change its currency. Remove the corrections first.'
	String get currency_locked => 'An account with corrected balances cannot change its currency. Remove the corrections first.';

	/// en: 'The opening date cannot be after a balance correction.'
	String get opening_after => 'The opening date cannot be after a balance correction.';

	/// en: 'The closing date cannot be before the last balance correction.'
	String get closing_before => 'The closing date cannot be before the last balance correction.';

	/// en: 'Already in the corrected balance of {{accounts}}: it will not change it.'
	String included({required Object accounts}) => 'Already in the corrected balance of ${accounts}: it will not change it.';

	/// en: '(one) {{{n}} of them does not change the balance: it is already in the corrected one.} (other) {{{n}} of them do not change the balance: they are already in the corrected one.}'
	String batch_included({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} of them does not change the balance: it is already in the corrected one.',
		other: '${n} of them do not change the balance: they are already in the corrected one.',
	);

	/// en: 'This payment was due before you corrected the balance. If you had already paid it, it is included: accept it with its due date, as with today's it would count twice.'
	String get accept_today => 'This payment was due before you corrected the balance. If you had already paid it, it is included: accept it with its due date, as with today\'s it would count twice.';
}

// Path: currencies.exchange_rate_form
class TranslationsCurrenciesExchangeRateFormEn {
	TranslationsCurrenciesExchangeRateFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The currency cannot be equal to the user currency'
	String get equal_to_preferred_warn => 'The currency cannot be equal to the user currency';

	/// en: 'An exchange rate for this currency in this date already exists. If you continue, the previous one will be overwritten'
	String get override_existing_warn => 'An exchange rate for this currency in this date already exists. If you continue, the previous one will be overwritten';

	/// en: 'Please specify a currency'
	String get specify_a_currency => 'Please specify a currency';

	/// en: 'Last rate: {{rate}}'
	String last_known({required Object rate}) => 'Last rate: ${rate}';

	/// en: 'It is very different from the last rate ({{rate}}). Check that it is not the other way around'
	String unusual_rate_warn({required Object rate}) => 'It is very different from the last rate (${rate}). Check that it is not the other way around';

	/// en: 'Type it the other way around'
	String get swap_currencies => 'Type it the other way around';

	/// en: 'Add first how much 1 USD is worth in {{currency}}'
	String missing_base_rate({required Object currency}) => 'Add first how much 1 USD is worth in ${currency}';

	/// en: 'Add exchange rate'
	String get add => 'Add exchange rate';

	/// en: 'Exchange rate added successfully'
	String get add_success => 'Exchange rate added successfully';

	/// en: 'Edit exchange rate'
	String get edit => 'Edit exchange rate';

	/// en: 'Exchange rate edited successfully'
	String get edit_success => 'Exchange rate edited successfully';

	/// en: 'Delete all exchange rates'
	String get remove_all => 'Delete all exchange rates';

	/// en: 'This action is irreversible and will delete all exchange rates for this currency'
	String get remove_all_warning => 'This action is irreversible and will delete all exchange rates for this currency';
}

// Path: currencies.exchange_rate_refresh
class TranslationsCurrenciesExchangeRateRefreshEn {
	TranslationsCurrenciesExchangeRateRefreshEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Update rates'
	String get title => 'Update rates';

	/// en: 'Official and parallel ones of the bolivar, and the ones of your other currencies'
	String get descr => 'Official and parallel ones of the bolivar, and the ones of your other currencies';

	/// en: 'Updating rates…'
	String get updating => 'Updating rates…';

	/// en: 'Rates updated'
	String get success => 'Rates updated';

	/// en: 'Not all the rates of {{currencies}} could be updated'
	String partial({required Object currencies}) => 'Not all the rates of ${currencies} could be updated';

	/// en: 'The rates could not be updated. Check your connection'
	String get error => 'The rates could not be updated. Check your connection';

	/// en: 'There is no automatic rate for {{currencies}}. Add it by hand'
	String unavailable({required Object currencies}) => 'There is no automatic rate for ${currencies}. Add it by hand';
}

// Path: currencies.types
class TranslationsCurrenciesTypesEn {
	TranslationsCurrenciesTypesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Currency type'
	String get display => 'Currency type';

	/// en: 'FIAT'
	String get fiat => 'FIAT';

	/// en: 'Cryptocurrency'
	String get crypto => 'Cryptocurrency';

	/// en: 'Other'
	String get other => 'Other';
}

// Path: currencies.currency_form
class TranslationsCurrenciesCurrencyFormEn {
	TranslationsCurrenciesCurrencyFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Display Name'
	String get name => 'Display Name';

	/// en: 'Currency Code'
	String get code => 'Currency Code';

	/// en: 'Symbol'
	String get symbol => 'Symbol';

	/// en: 'Decimal Digits'
	String get decimal_digits => 'Decimal Digits';

	/// en: 'Create currency'
	String get create => 'Create currency';

	/// en: 'Currency created successfully'
	String get create_success => 'Currency created successfully';

	/// en: 'Edit currency'
	String get edit => 'Edit currency';

	/// en: 'Currency edited successfully'
	String get edit_success => 'Currency edited successfully';

	/// en: 'Delete currency'
	String get delete => 'Delete currency';

	/// en: 'Currency deleted successfully'
	String get delete_success => 'Currency deleted successfully';

	/// en: 'A currency with this code already exists. You may want to edit it'
	String get already_exists => 'A currency with this code already exists. You may want to edit it';

	/// en: 'Its exchange rates will be deleted too. This action is irreversible.'
	String get delete_warning => 'Its exchange rates will be deleted too. This action is irreversible.';

	/// en: 'This currency is in use'
	String get in_use => 'This currency is in use';

	/// en: 'If it were deleted, everything that uses it would be lost too. First change the currency of your accounts and debts, or delete them.'
	String get in_use_descr => 'If it were deleted, everything that uses it would be lost too. First change the currency of your accounts and debts, or delete them.';

	/// en: 'Accounts: {{names}}'
	String in_use_accounts({required Object names}) => 'Accounts: ${names}';

	/// en: 'Debts: {{names}}'
	String in_use_debts({required Object names}) => 'Debts: ${names}';

	/// en: 'It is also one of the currencies in which the app displays your totals.'
	String get in_use_display => 'It is also one of the currencies in which the app displays your totals.';
}

// Path: currencies.mode
class TranslationsCurrenciesModeEn {
	TranslationsCurrenciesModeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Currency mode'
	String get title => 'Currency mode';

	/// en: 'Changes how the totals are shown on the dashboard. Your accounts and transactions are not modified.'
	String get descr => 'Changes how the totals are shown on the dashboard. Your accounts and transactions are not modified.';

	/// en: 'USD only'
	String get single_usd => 'USD only';

	/// en: 'Totals in USD.'
	String get single_usd_descr => 'Totals in USD.';

	/// en: 'Bs only'
	String get single_bs => 'Bs only';

	/// en: 'Totals in Bs.'
	String get single_bs_descr => 'Totals in Bs.';

	/// en: '{{currency}} only'
	String single_currency({required Object currency}) => '${currency} only';

	/// en: 'Another currency only'
	String get single_other => 'Another currency only';

	/// en: 'Current currency: {{currency}}. Tap to change.'
	String single_other_current({required Object currency}) => 'Current currency: ${currency}. Tap to change.';

	/// en: 'Choose any currency of the catalog.'
	String get single_other_descr => 'Choose any currency of the catalog.';

	/// en: 'Dual'
	String get dual => 'Dual';

	/// en: 'Two currencies at once. USD/Bs by default.'
	String get dual_descr => 'Two currencies at once. USD/Bs by default.';

	/// en: 'Dual ({{primary}} / {{secondary}})'
	String dual_pair({required Object primary, required Object secondary}) => 'Dual (${primary} / ${secondary})';

	/// en: 'Currencies of the pair'
	String get pair => 'Currencies of the pair';

	/// en: 'Main'
	String get primary => 'Main';

	/// en: 'Secondary'
	String get secondary => 'Secondary';

	/// en: 'Mode updated: USD only.'
	String get updated_usd => 'Mode updated: USD only.';

	/// en: 'Mode updated: Bs only.'
	String get updated_bs => 'Mode updated: Bs only.';

	/// en: 'Mode updated: a single currency.'
	String get updated_other => 'Mode updated: a single currency.';

	/// en: 'Mode updated: Dual.'
	String get updated_dual => 'Mode updated: Dual.';
}

// Path: tags.form
class TranslationsTagsFormEn {
	TranslationsTagsFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Tag name'
	String get name => 'Tag name';

	/// en: 'Description'
	String get description => 'Description';
}

// Path: tags.select
class TranslationsTagsSelectEn {
	TranslationsTagsSelectEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select tags'
	String get title => 'Select tags';

	/// en: 'All the tags'
	String get all => 'All the tags';
}

// Path: categories.select
class TranslationsCategoriesSelectEn {
	TranslationsCategoriesSelectEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Select categories'
	String get title => 'Select categories';

	/// en: 'Select a category'
	String get select_one => 'Select a category';

	/// en: 'Choose a subcategory'
	String get select_subcategory => 'Choose a subcategory';

	/// en: 'Without subcategory'
	String get without_subcategory => 'Without subcategory';

	/// en: 'All categories'
	String get all => 'All categories';

	/// en: 'All'
	String get all_short => 'All';
}

// Path: budgets.form
class TranslationsBudgetsFormEn {
	TranslationsBudgetsFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add a budget'
	String get title => 'Add a budget';

	/// en: 'Budget name'
	String get name => 'Budget name';

	/// en: 'Limit quantity'
	String get value => 'Limit quantity';

	/// en: 'Add budget'
	String get create => 'Add budget';

	/// en: 'Budget created successfully'
	String get create_success => 'Budget created successfully';

	/// en: 'Edit budget'
	String get edit => 'Edit budget';

	/// en: 'Budget edited successfully'
	String get edit_success => 'Budget edited successfully';

	/// en: 'The budgets can not have a negative amount'
	String get negative_warn => 'The budgets can not have a negative amount';
}

// Path: budgets.details
class TranslationsBudgetsDetailsEn {
	TranslationsBudgetsDetailsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Budget Details'
	String get title => 'Budget Details';

	/// en: 'Statistics'
	String get statistics => 'Statistics';

	/// en: 'Budgeted'
	String get budget_value => 'Budgeted';

	/// en: 'Expenditure evolution'
	String get expend_evolution => 'Expenditure evolution';

	/// en: 'It seems that you have not made any expenses related to this budget'
	String get no_transactions => 'It seems that you have not made any expenses related to this budget';
}

// Path: budgets.target_timeline_statuses
class TranslationsBudgetsTargetTimelineStatusesEn {
	TranslationsBudgetsTargetTimelineStatusesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Active budget'
	String get active => 'Active budget';

	/// en: 'Finished budget'
	String get past => 'Finished budget';

	/// en: 'Future budget'
	String get future => 'Future budget';
}

// Path: budgets.progress
class TranslationsBudgetsProgressEn {
	TranslationsBudgetsProgressEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsBudgetsProgressLabelsEn labels = TranslationsBudgetsProgressLabelsEn.internal(_root);
	late final TranslationsBudgetsProgressDescriptionEn description = TranslationsBudgetsProgressDescriptionEn.internal(_root);
}

// Path: goals.type
class TranslationsGoalsTypeEn {
	TranslationsGoalsTypeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Goal Type'
	String get display => 'Goal Type';

	late final TranslationsGoalsTypeIncomeEn income = TranslationsGoalsTypeIncomeEn.internal(_root);
	late final TranslationsGoalsTypeExpenseEn expense = TranslationsGoalsTypeExpenseEn.internal(_root);
}

// Path: goals.form
class TranslationsGoalsFormEn {
	TranslationsGoalsFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'New Goal'
	String get new_title => 'New Goal';

	/// en: 'Edit Goal'
	String get edit_title => 'Edit Goal';

	/// en: 'Target Amount'
	String get target_amount => 'Target Amount';

	/// en: 'Initial Amount'
	String get initial_amount => 'Initial Amount';

	/// en: 'Name'
	String get name => 'Name';

	/// en: 'My Saving Goal'
	String get name_hint => 'My Saving Goal';

	/// en: 'Goal created successfully'
	String get create_success => 'Goal created successfully';

	/// en: 'Goal edited successfully'
	String get edit_success => 'Goal edited successfully';

	/// en: 'The goal amount cannot be negative'
	String get negative_warn => 'The goal amount cannot be negative';
}

// Path: goals.details
class TranslationsGoalsDetailsEn {
	TranslationsGoalsDetailsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Goal Details'
	String get title => 'Goal Details';

	/// en: 'Statistics'
	String get statistics => 'Statistics';

	/// en: 'Goal Target'
	String get goal_value => 'Goal Target';

	/// en: 'Evolution'
	String get evolution => 'Evolution';

	/// en: 'It seems that you have not made any transactions related to this goal'
	String get no_transactions => 'It seems that you have not made any transactions related to this goal';
}

// Path: goals.target_timeline_statuses
class TranslationsGoalsTargetTimelineStatusesEn {
	TranslationsGoalsTargetTimelineStatusesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Active goal'
	String get active => 'Active goal';

	/// en: 'Finished goal'
	String get past => 'Finished goal';

	/// en: 'Future goal'
	String get future => 'Future goal';
}

// Path: goals.progress
class TranslationsGoalsProgressEn {
	TranslationsGoalsProgressEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsGoalsProgressLabelsEn labels = TranslationsGoalsProgressLabelsEn.internal(_root);
	late final TranslationsGoalsProgressDescriptionEn description = TranslationsGoalsProgressDescriptionEn.internal(_root);
}

// Path: debts.form
class TranslationsDebtsFormEn {
	TranslationsDebtsFormEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Debt name'
	String get name => 'Debt name';

	/// en: 'Initial amount'
	String get initial_amount => 'Initial amount';

	/// en: 'Total amount'
	String get total_amount => 'Total amount';

	/// en: 'Initial value'
	String get step_initial_value => 'Initial value';

	/// en: 'Details'
	String get step_details => 'Details';

	late final TranslationsDebtsFormFromTransactionEn from_transaction = TranslationsDebtsFormFromTransactionEn.internal(_root);
	late final TranslationsDebtsFormFromAmountEn from_amount = TranslationsDebtsFormFromAmountEn.internal(_root);
}

// Path: debts.direction
class TranslationsDebtsDirectionEn {
	TranslationsDebtsDirectionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Lent'
	String get lent => 'Lent';

	/// en: 'Borrowed'
	String get borrowed => 'Borrowed';
}

// Path: debts.status
class TranslationsDebtsStatusEn {
	TranslationsDebtsStatusEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Active'
	String get active => 'Active';

	/// en: 'Closed'
	String get close => 'Closed';
}

// Path: debts.details
class TranslationsDebtsDetailsEn {
	TranslationsDebtsDetailsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Collected amount'
	String get collected_amount => 'Collected amount';

	/// en: 'Remaining'
	String get remaining => 'Remaining';

	/// en: 'No deadline'
	String get no_deadline => 'No deadline';

	/// en: '(one) {In {{n}} day} (other) {In {{n}} days}'
	String in_days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'In ${n} day',
		other: 'In ${n} days',
	);

	/// en: 'Due today'
	String get due_today => 'Due today';

	/// en: '(one) {{{n}} day ago} (other) {{{n}} days ago}'
	String days_ago({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day ago',
		other: '${n} days ago',
	);

	/// en: '(one) {Overdue by {{n}} day} (other) {Overdue by {{n}} days}'
	String overdue_by({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Overdue by ${n} day',
		other: 'Overdue by ${n} days',
	);

	/// en: '/ day'
	String get per_day => '/ day';

	/// en: 'No transactions found for this debt'
	String get no_transactions => 'No transactions found for this debt';
}

// Path: debts.empty
class TranslationsDebtsEmptyEn {
	TranslationsDebtsEmptyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No active debts found. Start by creating a new debt by clicking the button below'
	String get no_debts_active => 'No active debts found. Start by creating a new debt by clicking the button below';

	/// en: 'No closed debts found. A debt is closed when you have collected all the money from it or you have paid all the money you owed.'
	String get no_debts_closed => 'No closed debts found. A debt is closed when you have collected all the money from it or you have paid all the money you owed.';
}

// Path: debts.actions
class TranslationsDebtsActionsEn {
	TranslationsDebtsActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsDebtsActionsEditEn edit = TranslationsDebtsActionsEditEn.internal(_root);
	late final TranslationsDebtsActionsDeleteEn delete = TranslationsDebtsActionsDeleteEn.internal(_root);
	late final TranslationsDebtsActionsAddRegisterEn add_register = TranslationsDebtsActionsAddRegisterEn.internal(_root);
	late final TranslationsDebtsActionsLinkTransactionEn link_transaction = TranslationsDebtsActionsLinkTransactionEn.internal(_root);
	late final TranslationsDebtsActionsUnlinkTransactionEn unlink_transaction = TranslationsDebtsActionsUnlinkTransactionEn.internal(_root);
	late final TranslationsDebtsActionsNewTransactionEn new_transaction = TranslationsDebtsActionsNewTransactionEn.internal(_root);
	late final TranslationsDebtsActionsCreateEn create = TranslationsDebtsActionsCreateEn.internal(_root);
}

// Path: backup.export
class TranslationsBackupExportEn {
	TranslationsBackupExportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Export your data'
	String get title => 'Export your data';

	/// en: 'Export'
	String get title_short => 'Export';

	/// en: 'Type of export'
	String get type_of_export => 'Type of export';

	/// en: 'Options'
	String get other_options => 'Options';

	/// en: 'Full backup'
	String get all => 'Full backup';

	/// en: 'Export all your data (accounts, transactions, budgets, settings, receipt photos...). Import them again at any time so you don't lose anything.'
	String get all_descr => 'Export all your data (accounts, transactions, budgets, settings, receipt photos...). Import them again at any time so you don\'t lose anything.';

	/// en: 'Transactions backup'
	String get transactions => 'Transactions backup';

	/// en: 'Export your transactions in CSV so you can more easily analyze them in other programs or applications.'
	String get transactions_descr => 'Export your transactions in CSV so you can more easily analyze them in other programs or applications.';

	/// en: '(one) {1 transaction to export} (other) {{{ n }} transactions to export}'
	String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '1 transaction to export',
		other: '${n} transactions to export',
	);

	/// en: 'Download your data in different formats'
	String get description => 'Download your data in different formats';

	/// en: 'Send file'
	String get send_file => 'Send file';

	/// en: 'See folder'
	String get see_folder => 'See folder';

	/// en: 'File saved successfully in {{x}}'
	String success({required Object x}) => 'File saved successfully in ${x}';

	/// en: 'It could not be saved in that folder. You can share it to save it somewhere else.'
	String get save_failed => 'It could not be saved in that folder. You can share it to save it somewhere else.';

	/// en: 'Error downloading the file. Please contact the developer via ramsesdb.dev@gmail.com'
	String get error => 'Error downloading the file. Please contact the developer via ramsesdb.dev@gmail.com';

	/// en: 'Save/Send file'
	String get dialog_title => 'Save/Send file';
}

// Path: backup.import
class TranslationsBackupImportEn {
	TranslationsBackupImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Import your data'
	String get title => 'Import your data';

	/// en: 'Import'
	String get title_short => 'Import';

	/// en: 'Restore Backup'
	String get restore_backup => 'Restore Backup';

	/// en: 'Import a previously saved database from NITIDO. This action will replace any current application data with the new data'
	String get restore_backup_descr => 'Import a previously saved database from NITIDO. This action will replace any current application data with the new data';

	/// en: 'When importing a new database, you will lose all data currently saved in the app. It is recommended to make a backup before continuing. Do not upload here any file whose origin you do not know, upload only files that you have previously downloaded from NITIDO'
	String get restore_backup_warn_description => 'When importing a new database, you will lose all data currently saved in the app. It is recommended to make a backup before continuing. Do not upload here any file whose origin you do not know, upload only files that you have previously downloaded from NITIDO';

	/// en: 'Overwrite all data'
	String get restore_backup_warn_title => 'Overwrite all data';

	/// en: 'Select other file'
	String get select_other_file => 'Select other file';

	/// en: 'Tap to select a file'
	String get tap_to_select_file => 'Tap to select a file';

	late final TranslationsBackupImportManualImportEn manual_import = TranslationsBackupImportManualImportEn.internal(_root);

	/// en: 'Import performed successfully'
	String get success => 'Import performed successfully';

	/// en: 'Error importing file. Please contact developer via ramsesdb.dev@gmail.com'
	String get error => 'Error importing file. Please contact developer via ramsesdb.dev@gmail.com';

	/// en: 'Import was cancelled by the user'
	String get cancelled => 'Import was cancelled by the user';

	/// en: 'This file is not a Nitido backup, or it is damaged. Your data has not changed.'
	String get invalid_file => 'This file is not a Nitido backup, or it is damaged. Your data has not changed.';

	/// en: 'This backup was made with a newer version of Nitido. Update the app and try again. Your data has not changed.'
	String get newer_version => 'This backup was made with a newer version of Nitido. Update the app and try again. Your data has not changed.';

	/// en: 'Undo the last restore'
	String get undo_restore => 'Undo the last restore';

	/// en: 'Go back to the data you had before restoring a backup'
	String get undo_restore_descr => 'Go back to the data you had before restoring a backup';

	/// en: 'The current data will be replaced by the data you had before the last restore. You can undo this too.'
	String get undo_restore_warn => 'The current data will be replaced by the data you had before the last restore. You can undo this too.';

	/// en: 'Recover the data from a failed restore'
	String get recover_failed_restore => 'Recover the data from a failed restore';

	/// en: 'Go back to what you had before a restore that failed'
	String get recover_failed_restore_descr => 'Go back to what you had before a restore that failed';

	/// en: 'The current data will be replaced by the data you had before the restore that failed. You can undo this too.'
	String get recover_failed_restore_warn => 'The current data will be replaced by the data you had before the restore that failed. You can undo this too.';

	/// en: 'The latest may be missing'
	String get incomplete_title => 'The latest may be missing';

	/// en: 'This file may come from a previous version of Nitido, which sometimes left out the last things that you had added. If you still have that data on another phone, update the app there and make a new backup. If you restore this one, check your transactions: you can go back with "Undo the last restore".'
	String get incomplete_message => 'This file may come from a previous version of Nitido, which sometimes left out the last things that you had added. If you still have that data on another phone, update the app there and make a new backup. If you restore this one, check your transactions: you can go back with "Undo the last restore".';

	/// en: 'We could not save a copy of your current data, so nothing was restored. Check the free space of your phone and try again.'
	String get copy_failed => 'We could not save a copy of your current data, so nothing was restored. Check the free space of your phone and try again.';

	/// en: 'The hidden mode was on in this backup, but its PIN is not saved in it. It is off now, so the hidden accounts can be seen.'
	String get hidden_mode_lost => 'The hidden mode was on in this backup, but its PIN is not saved in it. It is off now, so the hidden accounts can be seen.';

	/// en: 'The backup could not be restored, and your data could not be put back. A copy of it was saved: use "Undo the last restore" to get it back.'
	String get rollback_failed => 'The backup could not be restored, and your data could not be put back. A copy of it was saved: use "Undo the last restore" to get it back.';

	/// en: 'Nitido could not read or write on your phone, so nothing was restored. Check the free space and try again.'
	String get storage_failed => 'Nitido could not read or write on your phone, so nothing was restored. Check the free space and try again.';

	/// en: 'Cloud synchronization is on again, as it was before restoring.'
	String get sync_on_again => 'Cloud synchronization is on again, as it was before restoring.';
}

// Path: backup.about
class TranslationsBackupAboutEn {
	TranslationsBackupAboutEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Information about your database'
	String get title => 'Information about your database';

	/// en: 'Creation date'
	String get create_date => 'Creation date';

	/// en: 'Last modified'
	String get modify_date => 'Last modified';

	/// en: 'Last backup'
	String get last_backup => 'Last backup';

	/// en: 'Size'
	String get size => 'Size';
}

// Path: backup.repair
class TranslationsBackupRepairEn {
	TranslationsBackupRepairEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final TranslationsBackupRepairOrphansEn orphans = TranslationsBackupRepairOrphansEn.internal(_root);

	/// en: '{{x}} categories created again'
	String restored({required Object x}) => '${x} categories created again';

	/// en: 'No category was missing'
	String get nothing_missing => 'No category was missing';
}

// Path: backup.sync
class TranslationsBackupSyncEn {
	TranslationsBackupSyncEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Synchronized: {{uploaded}} uploaded, {{downloaded}} downloaded.'
	String done({required Object uploaded, required Object downloaded}) => 'Synchronized: ${uploaded} uploaded, ${downloaded} downloaded.';

	/// en: '{{n}} items of the cloud could not be saved in this device yet.'
	String skipped({required Object n}) => '${n} items of the cloud could not be saved in this device yet.';

	/// en: '{{n}} items could not be uploaded.'
	String rejected({required Object n}) => '${n} items could not be uploaded.';

	/// en: 'There is no connection. Your changes will be uploaded later.'
	String get offline => 'There is no connection. Your changes will be uploaded later.';

	/// en: 'Sign in to synchronize your data.'
	String get signed_out => 'Sign in to synchronize your data.';

	/// en: 'The synchronization is turned off.'
	String get disabled => 'The synchronization is turned off.';

	/// en: 'The data of this device belongs to another account, so it was not synchronized.'
	String get not_owner => 'The data of this device belongs to another account, so it was not synchronized.';

	/// en: 'You have restored a backup. Choose whether to upload it to the cloud or to download what the cloud has.'
	String get restored_backup => 'You have restored a backup. Choose whether to upload it to the cloud or to download what the cloud has.';

	/// en: 'The synchronization failed. Try again later.'
	String get failed => 'The synchronization failed. Try again later.';

	/// en: 'Copy in the cloud'
	String get title => 'Copy in the cloud';

	/// en: 'Upload to the cloud'
	String get upload => 'Upload to the cloud';

	/// en: 'Compares everything and uploads what is missing there'
	String get upload_descr => 'Compares everything and uploads what is missing there';

	/// en: 'What this device has and the cloud does not will be uploaded. If something changed in both, the most recent change stays.'
	String get upload_confirm => 'What this device has and the cloud does not will be uploaded. If something changed in both, the most recent change stays.';

	/// en: 'Download from the cloud'
	String get download => 'Download from the cloud';

	/// en: 'Brings here what the cloud has'
	String get download_descr => 'Brings here what the cloud has';

	/// en: 'What the cloud has will replace what is different in this device, and what was deleted there will be deleted here too. The changes that you have not uploaded yet are kept.'
	String get download_confirm => 'What the cloud has will replace what is different in this device, and what was deleted there will be deleted here too. The changes that you have not uploaded yet are kept.';

	/// en: 'Last synchronization: {{date}}'
	String last({required Object date}) => 'Last synchronization: ${date}';

	/// en: 'Not synchronized yet'
	String get never => 'Not synchronized yet';

	/// en: '{{n}} changes to upload'
	String pending({required Object n}) => '${n} changes to upload';

	/// en: 'Synchronizing...'
	String get running => 'Synchronizing...';

	/// en: 'Sign in'
	String get sign_in => 'Sign in';

	/// en: 'Without an account, your data is only in this device. Sign in to have a copy in the cloud.'
	String get sign_in_descr => 'Without an account, your data is only in this device. Sign in to have a copy in the cloud.';

	/// en: 'Turn on the synchronization'
	String get turn_on => 'Turn on the synchronization';

	/// en: 'It is off: your changes are not being uploaded'
	String get turn_on_descr => 'It is off: your changes are not being uploaded';

	/// en: 'What do we do with the cloud?'
	String get restored_title => 'What do we do with the cloud?';

	/// en: 'You have restored a backup, and the cloud has other data. If you keep the backup, whatever is not in it will also be deleted from the cloud and from your other devices. If you use the cloud, what was deleted there will be deleted from this device again, and what is different there will replace what the backup has. What you have changed since restoring is kept.'
	String get restored_message => 'You have restored a backup, and the cloud has other data. If you keep the backup, whatever is not in it will also be deleted from the cloud and from your other devices. If you use the cloud, what was deleted there will be deleted from this device again, and what is different there will replace what the backup has. What you have changed since restoring is kept.';

	/// en: 'The backup was not from this account. If you keep it, the cloud of {{email}} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.'
	String restored_other_owner({required Object email}) => 'The backup was not from this account. If you keep it, the cloud of ${email} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.';

	/// en: 'Keep the backup'
	String get keep_backup => 'Keep the backup';

	/// en: 'Delete from the cloud what the backup does not have?'
	String get keep_confirm_title => 'Delete from the cloud what the backup does not have?';

	/// en: 'The cloud will be the same as this device: what is not in the backup will be deleted from it and from your other devices. This can not be undone.'
	String get keep_confirm_message => 'The cloud will be the same as this device: what is not in the backup will be deleted from it and from your other devices. This can not be undone.';

	/// en: 'Delete from the cloud'
	String get keep_confirm => 'Delete from the cloud';

	/// en: 'Use the cloud'
	String get use_cloud => 'Use the cloud';

	/// en: 'Not now'
	String get not_now => 'Not now';

	/// en: 'We do not know which account this backup is from. If you keep it, the cloud of {{email}} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.'
	String restored_unknown_owner({required Object email}) => 'We do not know which account this backup is from. If you keep it, the cloud of ${email} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.';
}

// Path: backup.auto
class TranslationsBackupAutoEn {
	TranslationsBackupAutoEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Automatic backups'
	String get title => 'Automatic backups';

	/// en: 'On'
	String get enabled => 'On';

	/// en: 'Off'
	String get disabled => 'Off';

	/// en: 'Nitido saves copies on its own in a folder of your phone and keeps the latest ones. It checks when you open or leave the app.'
	String get descr => 'Nitido saves copies on its own in a folder of your phone and keeps the latest ones. It checks when you open or leave the app.';

	/// en: 'The copies are not encrypted and include the Hidden Mode accounts and the receipt photos. Whoever can open the folder, other apps too, can read them.'
	String get warning => 'The copies are not encrypted and include the Hidden Mode accounts and the receipt photos. Whoever can open the folder, other apps too, can read them.';

	/// en: 'Folder'
	String get folder => 'Folder';

	/// en: 'None'
	String get no_folder => 'None';

	/// en: 'How often'
	String get frequency => 'How often';

	/// en: 'Weekly'
	String get weekly => 'Weekly';

	/// en: 'Monthly'
	String get monthly => 'Monthly';

	/// en: 'Copies to keep'
	String get keep => 'Copies to keep';

	/// en: 'The oldest ones are deleted, never those of another phone or from before restoring or deleting the data.'
	String get keep_descr => 'The oldest ones are deleted, never those of another phone or from before restoring or deleting the data.';

	/// en: 'Last copy'
	String get last => 'Last copy';

	/// en: 'None yet'
	String get never => 'None yet';

	/// en: 'Back up now'
	String get back_up_now => 'Back up now';

	/// en: 'Copy saved'
	String get done => 'Copy saved';

	/// en: 'Backups'
	String get channel => 'Backups';

	/// en: 'The automatic backup failed'
	String get notification_title => 'The automatic backup failed';

	/// en: 'Open Nitido to check the folder'
	String get notification_body => 'Open Nitido to check the folder';

	/// en: 'Deleting the data of the phone turns the automatic backups off. The copies already in your folder are not deleted.'
	String get deletion_notice => 'Deleting the data of the phone turns the automatic backups off. The copies already in your folder are not deleted.';

	/// en: 'Automatic backups were turned off. You can turn them on again in Data > Automatic backups.'
	String get off_after_restore => 'Automatic backups were turned off. You can turn them on again in Data > Automatic backups.';

	late final TranslationsBackupAutoErrorsEn errors = TranslationsBackupAutoErrorsEn.internal(_root);
}

// Path: backup.reminder
class TranslationsBackupReminderEn {
	TranslationsBackupReminderEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Back up your data'
	String get title => 'Back up your data';

	/// en: 'You have {{x}} or more changes without a backup.'
	String descr({required Object x}) => 'You have ${x} or more changes without a backup.';

	/// en: 'Back up'
	String get action => 'Back up';

	/// en: 'Later'
	String get later => 'Later';

	/// en: 'Check your automatic backups'
	String get failing_title => 'Check your automatic backups';

	/// en: 'Check'
	String get review => 'Check';
}

// Path: settings.general
class TranslationsSettingsGeneralEn {
	TranslationsSettingsGeneralEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'General Settings'
	String get menu_title => 'General Settings';

	/// en: 'Language, privacy, and more'
	String get menu_descr => 'Language, privacy, and more';

	/// en: 'Show all decimal places'
	String get show_all_decimals => 'Show all decimal places';

	/// en: 'Whether to show all decimals places even if there are trailing zeros'
	String get show_all_decimals_descr => 'Whether to show all decimals places even if there are trailing zeros';

	late final TranslationsSettingsGeneralLanguageEn language = TranslationsSettingsGeneralLanguageEn.internal(_root);
	late final TranslationsSettingsGeneralLocaleEn locale = TranslationsSettingsGeneralLocaleEn.internal(_root);
}

// Path: settings.security
class TranslationsSettingsSecurityEn {
	TranslationsSettingsSecurityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Security'
	String get title => 'Security';

	/// en: 'Private mode at launch'
	String get private_mode_at_launch => 'Private mode at launch';

	/// en: 'Launch the app in private mode by default'
	String get private_mode_at_launch_descr => 'Launch the app in private mode by default';

	/// en: 'Private mode'
	String get private_mode => 'Private mode';

	/// en: 'Hide all monetary values'
	String get private_mode_descr => 'Hide all monetary values';

	/// en: 'Private mode activated'
	String get private_mode_activated => 'Private mode activated';

	/// en: 'Private mode disabled'
	String get private_mode_deactivated => 'Private mode disabled';

	late final TranslationsSettingsSecurityBiometricEn biometric = TranslationsSettingsSecurityBiometricEn.internal(_root);

	/// en: 'Send crash reports'
	String get crash_reports => 'Send crash reports';

	/// en: 'Sends the error and information about your phone to Google (Firebase Crashlytics). The app tries to remove your data from it first.'
	String get crash_reports_descr => 'Sends the error and information about your phone to Google (Firebase Crashlytics). The app tries to remove your data from it first.';
}

// Path: settings.hidden_mode
class TranslationsSettingsHiddenModeEn {
	TranslationsSettingsHiddenModeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Hidden Mode'
	String get title => 'Hidden Mode';

	/// en: 'Hide your savings accounts behind a PIN'
	String get menu_descr => 'Hide your savings accounts behind a PIN';

	/// en: 'Enable Hidden Mode'
	String get enable => 'Enable Hidden Mode';

	/// en: 'When active, your savings accounts and their transactions are hidden from balances, charts and lists. To see the real balance: long-press your profile picture on the home screen and enter your PIN.'
	String get description => 'When active, your savings accounts and their transactions are hidden from balances, charts and lists. To see the real balance: long-press your profile picture on the home screen and enter your PIN.';

	/// en: 'Change PIN'
	String get change_pin => 'Change PIN';

	/// en: 'Replace your current PIN with a new one'
	String get change_pin_descr => 'Replace your current PIN with a new one';

	/// en: 'Active'
	String get enabled_badge => 'Active';

	late final TranslationsSettingsHiddenModePinEn pin = TranslationsSettingsHiddenModePinEn.internal(_root);

	/// en: 'This account is hidden'
	String get hidden_account => 'This account is hidden';

	/// en: 'Hidden accounts: {{n}}'
	String hidden_accounts({required Object n}) => 'Hidden accounts: ${n}';
}

// Path: settings.transactions
class TranslationsSettingsTransactionsEn {
	TranslationsSettingsTransactionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transactions'
	String get menu_title => 'Transactions';

	/// en: 'Configure the behavior of your transactions'
	String get menu_descr => 'Configure the behavior of your transactions';

	/// en: 'Transactions Settings'
	String get title => 'Transactions Settings';

	late final TranslationsSettingsTransactionsStyleEn style = TranslationsSettingsTransactionsStyleEn.internal(_root);
	late final TranslationsSettingsTransactionsSwipeActionsEn swipe_actions = TranslationsSettingsTransactionsSwipeActionsEn.internal(_root);
	late final TranslationsSettingsTransactionsDefaultValuesEn default_values = TranslationsSettingsTransactionsDefaultValuesEn.internal(_root);
	late final TranslationsSettingsTransactionsDefaultTypeEn default_type = TranslationsSettingsTransactionsDefaultTypeEn.internal(_root);
}

// Path: settings.auto_import
class TranslationsSettingsAutoImportEn {
	TranslationsSettingsAutoImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Bank auto-import'
	String get menu_title => 'Bank auto-import';

	late final TranslationsSettingsAutoImportListenerEn listener = TranslationsSettingsAutoImportListenerEn.internal(_root);

	/// en: 'Bank SMS'
	String get sms => 'Bank SMS';

	/// en: 'Read from the notification of your messages app, without the SMS permission'
	String get sms_descr => 'Read from the notification of your messages app, without the SMS permission';

	/// en: 'Checked when you open the app, and every 15 minutes while you use it'
	String get binance_descr => 'Checked when you open the app, and every 15 minutes while you use it';

	late final TranslationsSettingsAutoImportAiEn ai = TranslationsSettingsAutoImportAiEn.internal(_root);
}

// Path: settings.appearance
class TranslationsSettingsAppearanceEn {
	TranslationsSettingsAppearanceEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Theme & Style'
	String get menu_title => 'Theme & Style';

	/// en: 'Theme selection, colors and other things related to the app appearance'
	String get menu_descr => 'Theme selection, colors and other things related to the app appearance';

	/// en: 'Theme and colors'
	String get theme_and_colors => 'Theme and colors';

	late final TranslationsSettingsAppearanceThemeEn theme = TranslationsSettingsAppearanceThemeEn.internal(_root);

	/// en: 'AMOLED mode'
	String get amoled_mode => 'AMOLED mode';

	/// en: 'Use a pure black wallpaper when possible. This will slightly help the battery of devices with AMOLED screens'
	String get amoled_mode_descr => 'Use a pure black wallpaper when possible. This will slightly help the battery of devices with AMOLED screens';

	/// en: 'Dynamic colors'
	String get dynamic_colors => 'Dynamic colors';

	/// en: 'Use your system accent color whenever possible'
	String get dynamic_colors_descr => 'Use your system accent color whenever possible';

	/// en: 'Accent color'
	String get accent_color => 'Accent color';

	/// en: 'Choose the color the app will use to emphasize certain parts of the interface'
	String get accent_color_descr => 'Choose the color the app will use to emphasize certain parts of the interface';

	/// en: 'Text'
	String get text => 'Text';

	/// en: 'Font'
	String get font => 'Font';

	/// en: 'Platform'
	String get font_platform => 'Platform';
}

// Path: settings.reminders
class TranslationsSettingsRemindersEn {
	TranslationsSettingsRemindersEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Reminders'
	String get channel => 'Reminders';

	/// en: 'Payments that are due and movements left to review'
	String get channel_descr => 'Payments that are due and movements left to review';

	/// en: '(one) {{{n}} movement to review} (other) {{{n}} movements to review}'
	String to_review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} movement to review',
		other: '${n} movements to review',
	);

	/// en: 'Reminders'
	String get title => 'Reminders';

	/// en: 'Payments due'
	String get payments => 'Payments due';

	/// en: 'On the day a recurring or scheduled payment is due'
	String get payments_descr => 'On the day a recurring or scheduled payment is due';

	/// en: 'Movements to review'
	String get review => 'Movements to review';

	/// en: 'The next day, if there are imported movements left to review'
	String get review_descr => 'The next day, if there are imported movements left to review';

	/// en: 'Reminder time'
	String get time => 'Reminder time';

	/// en: 'Reminders never show names or amounts. Your phone may delay them a few minutes.'
	String get privacy => 'Reminders never show names or amounts. Your phone may delay them a few minutes.';

	/// en: 'Notifications are turned off'
	String get blocked => 'Notifications are turned off';

	/// en: 'Tap to allow them in the system settings'
	String get blocked_descr => 'Tap to allow them in the system settings';

	/// en: '(one) {{{n}} payment is due on {{date}}} (other) {{{n}} payments are due on {{date}}}'
	String due_on({required num n, required Object date}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} payment is due on ${date}',
		other: '${n} payments are due on ${date}',
	);
}

// Path: statement_import.capture
class TranslationsStatementImportCaptureEn {
	TranslationsStatementImportCaptureEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Take a photo'
	String get cta_camera => 'Take a photo';

	/// en: 'Upload PDF or image'
	String get cta_file => 'Upload PDF or image';

	/// en: 'Multi-page PDF'
	String get pdf_warning_title => 'Multi-page PDF';

	/// en: 'This PDF has {{pages}} pages. We will only process page 1.'
	String pdf_warning_body({required Object pages}) => 'This PDF has ${pages} pages. We will only process page 1.';

	/// en: 'Continue'
	String get pdf_warning_continue => 'Continue';

	/// en: 'When did you take the capture?'
	String get date_picker_title => 'When did you take the capture?';

	/// en: 'Could not read the image'
	String get error_read => 'Could not read the image';

	/// en: '{{n}} images'
	String multi_count({required Object n}) => '${n} images';

	/// en: 'Maximum {{max}} images per session'
	String cap_reached({required Object max}) => 'Maximum ${max} images per session';

	/// en: 'Continue · {{n}} images'
	String continue_cta({required Object n}) => 'Continue · ${n} images';

	/// en: 'Pending dates'
	String get missing_pivot_title => 'Pending dates';

	/// en: 'Some images do not have a date in their metadata. Assign one for each.'
	String get missing_pivot_body => 'Some images do not have a date in their metadata. Assign one for each.';

	/// en: 'Use today for all'
	String get missing_pivot_all_today => 'Use today for all';

	/// en: 'Continue'
	String get missing_pivot_continue => 'Continue';

	/// en: 'Select a date'
	String get missing_pivot_select => 'Select a date';

	/// en: 'Image {{n}}'
	String missing_pivot_image_label({required Object n}) => 'Image ${n}';
}

// Path: statement_import.processing
class TranslationsStatementImportProcessingEn {
	TranslationsStatementImportProcessingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Reading account statement…'
	String get title => 'Reading account statement…';

	/// en: 'Analyzing…'
	String get analyzing => 'Analyzing…';

	/// en: '{{n}} found'
	String found({required Object n}) => '${n} found';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Could not read in time. Try again'
	String get error_timeout => 'Could not read in time. Try again';

	/// en: 'Could not read. Try again'
	String get error_generic => 'Could not read. Try again';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Processing {{current}} of {{total}}'
	String progress({required Object current, required Object total}) => 'Processing ${current} of ${total}';

	/// en: 'Could not extract anything from the images'
	String get all_failed => 'Could not extract anything from the images';
}

// Path: statement_import.review
class TranslationsStatementImportReviewEn {
	TranslationsStatementImportReviewEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Review movements'
	String get title => 'Review movements';

	/// en: 'No movements detected'
	String get empty => 'No movements detected';

	/// en: 'All'
	String get toggle_all => 'All';

	/// en: 'None'
	String get toggle_none => 'None';

	/// en: 'Continue · {{n}} movements'
	String continue_cta({required Object n}) => 'Continue · ${n} movements';

	/// en: 'AND · only rows meeting {{n}} criteria'
	String and_label({required Object n}) => 'AND · only rows meeting ${n} criteria';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Some rows have a date after Fresh Start. They will be included in the history but will not affect the balance.'
	String get informative_warning => 'Some rows have a date after Fresh Start. They will be included in the history but will not affect the balance.';

	/// en: 'Configure Fresh Start first'
	String get fresh_start_dialog_title => 'Configure Fresh Start first';

	/// en: 'To import informative movements (history) you need to configure the date from which you track this account.'
	String get fresh_start_dialog_body => 'To import informative movements (history) you need to configure the date from which you track this account.';

	/// en: 'Configure now'
	String get fresh_start_configure => 'Configure now';

	/// en: 'Already exists'
	String get tag_exists => 'Already exists';

	/// en: 'Fee'
	String get tag_fee => 'Fee';

	/// en: 'Pre-Fresh'
	String get tag_prefresh => 'Pre-Fresh';

	/// en: 'Image {{index}}: no movements extracted'
	String image_failed({required Object index}) => 'Image ${index}: no movements extracted';

	/// en: 'The whole document could not be read. Some movements may be missing.'
	String get incomplete => 'The whole document could not be read. Some movements may be missing.';

	/// en: '{{n}} movements seem to be in the app already and were left unchecked.'
	String existing_skipped({required Object n}) => '${n} movements seem to be in the app already and were left unchecked.';

	/// en: '{{n}} movements do not have a readable date and were left unchecked. Tap the date to correct it.'
	String unknown_dates({required Object n}) => '${n} movements do not have a readable date and were left unchecked. Tap the date to correct it.';

	/// en: '{{n}} movements seemed to be repeated and were hidden. Check that none is missing.'
	String repeated_hidden({required Object n}) => '${n} movements seemed to be repeated and were hidden. Check that none is missing.';

	/// en: 'Unclear date'
	String get tag_unknown_date => 'Unclear date';

	/// en: 'May already exist'
	String get tag_maybe_exists => 'May already exist';
}

// Path: statement_import.modes
class TranslationsStatementImportModesEn {
	TranslationsStatementImportModesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Missing'
	String get missing => 'Missing';

	/// en: 'Income'
	String get income => 'Income';

	/// en: 'Expenses'
	String get expense => 'Expenses';

	/// en: 'Fees'
	String get fees => 'Fees';

	/// en: 'Informative'
	String get informative => 'Informative';
}

// Path: statement_import.confirm
class TranslationsStatementImportConfirmEn {
	TranslationsStatementImportConfirmEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Confirm import'
	String get title => 'Confirm import';

	/// en: '{{n}} movements'
	String movements({required Object n}) => '${n} movements';

	/// en: 'History · does not affect balance'
	String get informative_chip => 'History · does not affect balance';

	/// en: 'Breakdown'
	String get breakdown_title => 'Breakdown';

	/// en: 'Income'
	String get breakdown_income => 'Income';

	/// en: 'Expenses'
	String get breakdown_expense => 'Expenses';

	/// en: 'Fees'
	String get breakdown_fees => 'Fees';

	/// en: 'Net total'
	String get breakdown_total => 'Net total';

	/// en: 'If something is imported incorrectly you can undo from the account history in the next 7 days.'
	String get undo_hint => 'If something is imported incorrectly you can undo from the account history in the next 7 days.';

	/// en: 'Back'
	String get back => 'Back';

	/// en: 'Import'
	String get import_cta => 'Import';

	/// en: 'Could not save. Try again.'
	String get error => 'Could not save. Try again.';

	/// en: '{{n}} of these movements seem to be in the app already. If you import them, they will be duplicated.'
	String existing_warning({required Object n}) => '${n} of these movements seem to be in the app already. If you import them, they will be duplicated.';

	/// en: 'Movements before the account'
	String get before_opening_title => 'Movements before the account';

	/// en: '{{n}} movements are from before the account was opened ({{date}}). Does the current balance ({{balance}}) already include them?'
	String before_opening_body({required Object n, required Object date, required Object balance}) => '${n} movements are from before the account was opened (${date}). Does the current balance (${balance}) already include them?';

	/// en: 'If it does not, the balance will become {{balance}}.'
	String before_opening_new_balance({required Object balance}) => 'If it does not, the balance will become ${balance}.';

	/// en: 'Yes, it includes them'
	String get before_opening_yes => 'Yes, it includes them';

	/// en: 'No, change the balance'
	String get before_opening_no => 'No, change the balance';
}

// Path: statement_import.success
class TranslationsStatementImportSuccessEn {
	TranslationsStatementImportSuccessEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '{{n}} movements imported'
	String title({required Object n}) => '${n} movements imported';

	/// en: 'View in history'
	String get view_history => 'View in history';

	/// en: 'Done'
	String get done => 'Done';
}

// Path: statement_import.undo
class TranslationsStatementImportUndoEn {
	TranslationsStatementImportUndoEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recent import'
	String get banner_title => 'Recent import';

	/// en: '{{n}} movements · {{date}}'
	String banner_body({required Object n, required Object date}) => '${n} movements · ${date}';

	/// en: 'Undo'
	String get undo_cta => 'Undo';

	/// en: 'Undo import?'
	String get dialog_title => 'Undo import?';

	/// en: '{{n}} imported movements will be deleted.'
	String dialog_body({required Object n}) => '${n} imported movements will be deleted.';

	/// en: 'Undo'
	String get dialog_confirm => 'Undo';

	/// en: 'Cancel'
	String get dialog_cancel => 'Cancel';

	/// en: 'Import undone'
	String get success => 'Import undone';
}

// Path: statement_import.pre_fresh
class TranslationsStatementImportPreFreshEn {
	TranslationsStatementImportPreFreshEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Adjust tracking date'
	String get auto_adjust_title => 'Adjust tracking date';

	/// en: 'These movements are older than your tracking date. Move the tracking start to {{date}}?'
	String auto_adjust_body({required Object date}) => 'These movements are older than your tracking date. Move the tracking start to ${date}?';
}

// Path: more.search
class TranslationsMoreSearchEn {
	TranslationsMoreSearchEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Search settings…'
	String get hint => 'Search settings…';
}

// Path: more.sections
class TranslationsMoreSectionsEn {
	TranslationsMoreSectionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quick access'
	String get quick_access => 'Quick access';

	/// en: 'Management'
	String get management => 'Management';

	/// en: 'Configuration'
	String get configuration => 'Configuration';

	/// en: 'Data'
	String get data => 'Data';

	/// en: 'Tools'
	String get tools => 'Tools';

	/// en: 'About'
	String get about => 'About';
}

// Path: more.account
class TranslationsMoreAccountEn {
	TranslationsMoreAccountEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Sign out'
	String get sign_out => 'Sign out';

	/// en: 'Synced'
	String get sync_active => 'Synced';

	/// en: 'Sync disabled'
	String get sync_inactive => 'Sync disabled';

	/// en: 'No account linked'
	String get no_account => 'No account linked';

	/// en: 'Your account'
	String get fallback_name => 'Your account';

	/// en: 'Firebase Sync'
	String get firebase_sync => 'Firebase Sync';

	/// en: 'Sign in'
	String get sign_in => 'Sign in';

	/// en: 'You could not sign in. Try again.'
	String get sign_in_failed => 'You could not sign in. Try again.';

	/// en: 'There is no connection, and we do not know if you already have data. Try again.'
	String get sign_in_offline => 'There is no connection, and we do not know if you already have data. Try again.';

	/// en: 'There is data of another account'
	String get other_owner_title => 'There is data of another account';

	/// en: 'To sign in with this account, what is in this device has to be deleted. What was not uploaded to the other account will be lost.'
	String get other_owner_message => 'To sign in with this account, what is in this device has to be deleted. What was not uploaded to the other account will be lost.';

	/// en: 'Delete and continue'
	String get other_owner_confirm => 'Delete and continue';

	/// en: 'You have data in two places'
	String get both_title => 'You have data in two places';

	/// en: 'This device has data without an account, and your account already has other data in the cloud. If you join them, something could be repeated. If you use the cloud, what is in this device will be deleted.'
	String get both_message => 'This device has data without an account, and your account already has other data in the cloud. If you join them, something could be repeated. If you use the cloud, what is in this device will be deleted.';

	/// en: 'Join them'
	String get both_merge => 'Join them';

	/// en: 'Use the cloud'
	String get both_cloud => 'Use the cloud';

	/// en: 'We could not continue. Try again.'
	String get continue_failed => 'We could not continue. Try again.';

	/// en: 'You can leave your data in this device, or delete it. If you leave it, whoever opens the app will be able to see it.'
	String get sign_out_message => 'You can leave your data in this device, or delete it. If you leave it, whoever opens the app will be able to see it.';

	/// en: 'Leave it here'
	String get sign_out_keep => 'Leave it here';

	/// en: 'Delete it'
	String get sign_out_delete => 'Delete it';

	/// en: 'Your data will be deleted from this device, but not from the cloud. Some things are only here and will be lost: the photos of the receipts, the Binance and AI keys, the connection with Claude, and the PIN.'
	String get sign_out_delete_message => 'Your data will be deleted from this device, but not from the cloud. Some things are only here and will be lost: the photos of the receipts, the Binance and AI keys, the connection with Claude, and the PIN.';

	/// en: 'Attention: there are changes that could not be uploaded to the cloud. If you continue, you will lose them forever.'
	String get sign_out_unsynced => 'Attention: there are changes that could not be uploaded to the cloud. If you continue, you will lose them forever.';

	/// en: 'The session could not be closed. Try again.'
	String get sign_out_failed => 'The session could not be closed. Try again.';

	/// en: 'Delete account'
	String get delete => 'Delete account';

	/// en: 'Your account {{email}} and everything it has in the cloud will be deleted forever. What is in this device stays here. First you will have to choose your account again, to confirm that it is you.'
	String delete_message({required Object email}) => 'Your account ${email} and everything it has in the cloud will be deleted forever. What is in this device stays here. First you will have to choose your account again, to confirm that it is you.';

	/// en: 'Your account and your data in the cloud were deleted'
	String get delete_done => 'Your account and your data in the cloud were deleted';

	/// en: 'We could not confirm that the account is yours. Nothing was deleted.'
	String get delete_not_verified => 'We could not confirm that the account is yours. Nothing was deleted.';

	/// en: 'Not everything could be deleted from the cloud, so your account is still there. Check your connection and try again.'
	String get delete_cloud_failed => 'Not everything could be deleted from the cloud, so your account is still there. Check your connection and try again.';

	/// en: 'Your data in the cloud was deleted, but not the account. The synchronization is off. Try again.'
	String get delete_account_failed => 'Your data in the cloud was deleted, but not the account. The synchronization is off. Try again.';

	/// en: 'This device already has data'
	String get unowned_title => 'This device already has data';

	/// en: 'It does not belong to any account. If it is yours, you can upload it to {{email}}. If you start clean, it will be deleted from this device forever.'
	String unowned_message({required Object email}) => 'It does not belong to any account. If it is yours, you can upload it to ${email}. If you start clean, it will be deleted from this device forever.';

	/// en: 'It is mine, upload it'
	String get unowned_keep => 'It is mine, upload it';

	/// en: 'Start clean'
	String get unowned_discard => 'Start clean';

	/// en: '(one) {Attention: you have {{n}} movement to review that is only here. If you continue, you will lose it.} (other) {Attention: you have {{n}} movements to review that are only here. If you continue, you will lose them.}'
	String sign_out_pending_imports({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Attention: you have ${n} movement to review that is only here. If you continue, you will lose it.',
		other: 'Attention: you have ${n} movements to review that are only here. If you continue, you will lose them.',
	);

	/// en: 'Delete what is on this phone?'
	String get discard_confirm_title => 'Delete what is on this phone?';

	/// en: 'The accounts, the transactions and everything else on this phone will be deleted. Without a backup you will not be able to get them back.'
	String get discard_confirm_message => 'The accounts, the transactions and everything else on this phone will be deleted. Without a backup you will not be able to get them back.';

	/// en: 'Delete everything'
	String get discard_confirm => 'Delete everything';
}

// Path: more.theme
class TranslationsMoreThemeEn {
	TranslationsMoreThemeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Theme'
	String get title => 'Theme';

	/// en: 'System'
	String get system => 'System';

	/// en: 'Light'
	String get light => 'Light';

	/// en: 'Dark'
	String get dark => 'Dark';

	/// en: 'AMOLED mode'
	String get amoled => 'AMOLED mode';

	/// en: 'More appearance options'
	String get more_options => 'More appearance options';
}

// Path: more.ai
class TranslationsMoreAiEn {
	TranslationsMoreAiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Niti'
	String get title => 'Niti';

	/// en: 'Set up your financial assistant'
	String get configure => 'Set up your financial assistant';

	/// en: 'Active · {provider}'
	String get active_with => 'Active · {provider}';
}

// Path: more.data
class TranslationsMoreDataEn {
	TranslationsMoreDataEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Data'
	String get display => 'Data';

	/// en: 'Export and import your data so you don't lose anything'
	String get display_descr => 'Export and import your data so you don\'t lose anything';

	/// en: 'Delete my data'
	String get delete_all => 'Delete my data';

	/// en: 'Stop right there padawan ⚠️⚠️'
	String get delete_all_header1 => 'Stop right there padawan ⚠️⚠️';

	/// en: 'All the data of this device will be deleted: accounts, transactions, budgets, receipts, settings and keys. It cannot be recovered.'
	String get delete_all_message1 => 'All the data of this device will be deleted: accounts, transactions, budgets, receipts, settings and keys. It cannot be recovered.';

	/// en: 'One last step ⚠️⚠️'
	String get delete_all_header2 => 'One last step ⚠️⚠️';

	/// en: 'This cannot be undone. If you want to keep something, export a backup first. Do you want to delete everything?'
	String get delete_all_message2 => 'This cannot be undone. If you want to keep something, export a backup first. Do you want to delete everything?';

	/// en: 'You have signed in with {{email}}. If you only delete this device, the copy in the cloud will come back when you sign in again.'
	String delete_all_where({required Object email}) => 'You have signed in with ${email}. If you only delete this device, the copy in the cloud will come back when you sign in again.';

	/// en: 'Only this device'
	String get delete_all_device => 'Only this device';

	/// en: 'Also the cloud'
	String get delete_all_cloud => 'Also the cloud';

	/// en: 'Not everything could be deleted from the cloud, so we have not deleted anything from this device. Check your connection and try again.'
	String get delete_all_cloud_failed => 'Not everything could be deleted from the cloud, so we have not deleted anything from this device. Check your connection and try again.';

	/// en: 'The data of this device could not be deleted. Close the app and try again.'
	String get delete_all_device_failed => 'The data of this device could not be deleted. Close the app and try again.';

	/// en: 'Something could not be deleted'
	String get delete_all_incomplete_title => 'Something could not be deleted';

	/// en: 'Your accounts and transactions are not here anymore, but some file or key could be left. To delete it, clear the data of NITIDO in the Android settings, or uninstall it.'
	String get delete_all_incomplete => 'Your accounts and transactions are not here anymore, but some file or key could be left. To delete it, clear the data of NITIDO in the Android settings, or uninstall it.';
}

// Path: more.about_us
class TranslationsMoreAboutUsEn {
	TranslationsMoreAboutUsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'App information'
	String get display => 'App information';

	/// en: 'Find NITIDO’s terms, important info, and connect by reporting bugs or sharing ideas'
	String get description => 'Find NITIDO’s terms, important info, and connect by reporting bugs or sharing ideas';

	late final TranslationsMoreAboutUsLegalEn legal = TranslationsMoreAboutUsLegalEn.internal(_root);
	late final TranslationsMoreAboutUsProjectEn project = TranslationsMoreAboutUsProjectEn.internal(_root);
}

// Path: more.help_us
class TranslationsMoreHelpUsEn {
	TranslationsMoreHelpUsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Help us'
	String get display => 'Help us';

	/// en: 'Find out how you can help NITIDO become better and better'
	String get description => 'Find out how you can help NITIDO become better and better';

	/// en: 'Rate us'
	String get rate_us => 'Rate us';

	/// en: 'Any rate is welcome!'
	String get rate_us_descr => 'Any rate is welcome!';

	/// en: 'Share NITIDO'
	String get share => 'Share NITIDO';

	/// en: 'Share our app to friends and family'
	String get share_descr => 'Share our app to friends and family';

	/// en: 'NITIDO! The best personal finance app. Download it here'
	String get share_text => 'NITIDO! The best personal finance app. Download it here';

	/// en: 'Thank you!'
	String get thanks => 'Thank you!';

	/// en: 'Your contributions to NITIDO and other open source projects, big and small, make great projects like this possible. Thank you for taking the time to contribute.'
	String get thanks_long => 'Your contributions to NITIDO and other open source projects, big and small, make great projects like this possible. Thank you for taking the time to contribute.';

	/// en: 'Report bugs, leave suggestions...'
	String get report => 'Report bugs, leave suggestions...';
}

// Path: onboarding.restricted_settings
class TranslationsOnboardingRestrictedSettingsEn {
	TranslationsOnboardingRestrictedSettingsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Allow restricted settings'
	String get title => 'Allow restricted settings';

	/// en: 'Android blocks some permissions for apps installed outside Play Store. We'll fix it in 3 taps.'
	String get subtitle => 'Android blocks some permissions for apps installed outside Play Store. We\'ll fix it in 3 taps.';

	/// en: 'Tap the ⋮ menu in the top-right.'
	String get step1 => 'Tap the ⋮ menu in the top-right.';

	/// en: 'Select "Allow restricted settings".'
	String get step2 => 'Select "Allow restricted settings".';

	/// en: 'Toggle it on and return to NITIDO.'
	String get step3 => 'Toggle it on and return to NITIDO.';

	/// en: 'Scroll to the bottom of the page.'
	String get step1_xiaomi => 'Scroll to the bottom of the page.';

	/// en: 'Toggle on "Allow restricted settings".'
	String get step2_xiaomi => 'Toggle on "Allow restricted settings".';

	/// en: 'Open app info'
	String get cta_primary => 'Open app info';

	/// en: 'Skip for now'
	String get cta_skip => 'Skip for now';

	/// en: 'Done, continue'
	String get cta_done => 'Done, continue';

	/// en: 'If you already enabled it, open app info again.'
	String get still_blocked_hint => 'If you already enabled it, open app info again.';

	/// en: 'Done, settings unlocked'
	String get success_toast => 'Done, settings unlocked';
}

// Path: onboarding.seeding_error
class TranslationsOnboardingSeedingErrorEn {
	TranslationsOnboardingSeedingErrorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'We could not prepare your accounts'
	String get title => 'We could not prepare your accounts';

	/// en: 'Nothing was saved. You can try again, or continue and create your accounts later.'
	String get message => 'Nothing was saved. You can try again, or continue and create your accounts later.';

	/// en: 'Try again'
	String get retry => 'Try again';
}

// Path: onboarding.auto_import
class TranslationsOnboardingAutoImportEn {
	TranslationsOnboardingAutoImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Your movements, almost by themselves.'
	String get sell_title => 'Your movements, almost by themselves.';

	/// en: 'Nitido reads the notifications of your bank and prepares each movement. You only confirm it.'
	String get sell_descr => 'Nitido reads the notifications of your bank and prepares each movement. You only confirm it.';

	/// en: 'Payment sent'
	String get sell_bank_title => 'Payment sent';

	/// en: 'You sent a Pago Móvil of Bs. 1.250,00'
	String get sell_bank_body => 'You sent a Pago Móvil of Bs. 1.250,00';

	/// en: '1 movement to review'
	String get sell_nitido_title => '1 movement to review';

	/// en: 'Tap it to confirm it'
	String get sell_nitido_body => 'Tap it to confirm it';

	/// en: 'With the notification access, Nitido only reads the notifications of the banks that you choose, and the SMS of your bank from your messages app. It ignores the rest.'
	String get listener_descr => 'With the notification access, Nitido only reads the notifications of the banks that you choose, and the SMS of your bank from your messages app. It ignores the rest.';

	/// en: 'Open these settings'
	String get open_extra_steps => 'Open these settings';

	/// en: 'The banks with "Needs AI" work once you turn on the AI in Settings. The text of their notifications, and of the Banco de Venezuela ones that the app does not understand, is sent to your AI provider.'
	String get ai_banks_note => 'The banks with "Needs AI" work once you turn on the AI in Settings. The text of their notifications, and of the Banco de Venezuela ones that the app does not understand, is sent to your AI provider.';

	/// en: 'With your API key'
	String get binance_badge => 'With your API key';

	/// en: 'The movements of your bank, ready to confirm'
	String get ready_on => 'The movements of your bank, ready to confirm';

	/// en: 'The reading of bank notifications is off. You can turn it on in Settings.'
	String get ready_off => 'The reading of bank notifications is off. You can turn it on in Settings.';
}

// Path: pending_imports.reasons
class TranslationsPendingImportsReasonsEn {
	TranslationsPendingImportsReasonsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Already reviewed'
	String get already_reviewed => 'Already reviewed';

	/// en: 'Possible duplicate'
	String get possible_duplicate => 'Possible duplicate';

	/// en: 'P2P order, or a movement that may be its other side'
	String get p2p => 'P2P order, or a movement that may be its other side';

	/// en: 'No valid amount'
	String get no_amount => 'No valid amount';

	/// en: 'No account'
	String get no_account => 'No account';

	/// en: 'No category'
	String get no_category => 'No category';

	/// en: 'Another currency, with no rate to convert it'
	String get no_rate => 'Another currency, with no rate to convert it';

	/// en: 'Transfer without destination account or amount received'
	String get no_destination => 'Transfer without destination account or amount received';

	/// en: 'Not read for sure'
	String get low_confidence => 'Not read for sure';

	/// en: 'In another currency than the account'
	String get other_currency => 'In another currency than the account';

	/// en: 'Dated before the account was opened'
	String get before_opening => 'Dated before the account was opened';
}

// Path: pending_imports.union
class TranslationsPendingImportsUnionEn {
	TranslationsPendingImportsUnionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Is it the same money?'
	String get title => 'Is it the same money?';

	/// en: 'If it is, unite them into a single transfer so it is not counted twice.'
	String get help => 'If it is, unite them into a single transfer so it is not counted twice.';

	/// en: 'Bank movement'
	String get bank => 'Bank movement';

	/// en: 'P2P sale'
	String get sale => 'P2P sale';

	/// en: 'P2P purchase'
	String get purchase => 'P2P purchase';

	/// en: 'Transfer already recorded'
	String get written => 'Transfer already recorded';

	/// en: 'already saved'
	String get saved => 'already saved';

	/// en: 'to review'
	String get to_review => 'to review';

	/// en: 'Unite'
	String get unite => 'Unite';

	/// en: 'Unite into one transfer'
	String get confirm_title => 'Unite into one transfer';

	/// en: 'From {{from}} to {{to}}: {{sent}} → {{received}}'
	String confirm_result({required Object from, required Object to, required Object sent, required Object received}) => 'From ${from} to ${to}: ${sent} → ${received}';

	/// en: 'What was already saved becomes this transfer, without being added twice.'
	String get confirm_saved => 'What was already saved becomes this transfer, without being added twice.';

	/// en: 'Crypto account'
	String get coins_account => 'Crypto account';

	/// en: 'Bank account'
	String get bank_account => 'Bank account';

	/// en: 'United into a transfer'
	String get united => 'United into a transfer';

	/// en: 'Something changed in the meantime. Open it again.'
	String get changed => 'Something changed in the meantime. Open it again.';

	/// en: 'It could not be undone: the transfer changed.'
	String get undo_failed => 'It could not be undone: the transfer changed.';

	/// en: 'Save separately?'
	String get separate_title => 'Save separately?';

	/// en: 'It may be the same money as the movement above. Saved on its own, it would count twice.'
	String get separate_body => 'It may be the same money as the movement above. Saved on its own, it would count twice.';

	/// en: 'Save separately'
	String get separate => 'Save separately';

	/// en: 'possible duplicate'
	String get duplicate => 'possible duplicate';
}

// Path: ai_paste.period
class TranslationsAiPastePeriodEn {
	TranslationsAiPastePeriodEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This month'
	String get this_month => 'This month';

	/// en: 'Last month'
	String get last_month => 'Last month';

	/// en: 'Last 30 days'
	String get last_30_days => 'Last 30 days';

	/// en: 'Other dates'
	String get custom => 'Other dates';
}

// Path: ai_paste.errors
class TranslationsAiPasteErrorsEn {
	TranslationsAiPasteErrorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The clipboard is empty. First copy the block in the chat of the AI.'
	String get empty => 'The clipboard is empty. First copy the block in the chat of the AI.';

	/// en: 'The text is too long. Copy only the block of the AI.'
	String get too_big => 'The text is too long. Copy only the block of the AI.';

	/// en: 'There is no block of movements in what you copied. With "Instructions for my AI", the AI will know how to write it.'
	String get not_found => 'There is no block of movements in what you copied. With "Instructions for my AI", the AI will know how to write it.';

	/// en: 'The block is cut: a part is missing. Copy all of it, or ask the AI for shorter blocks.'
	String get cut_off => 'The block is cut: a part is missing. Copy all of it, or ask the AI for shorter blocks.';

	/// en: 'The block has a format error. Ask the AI to write it again.'
	String get invalid => 'The block has a format error. Ask the AI to write it again.';

	/// en: 'There are several blocks. Copy and paste one at a time.'
	String get several_blocks => 'There are several blocks. Copy and paste one at a time.';

	/// en: 'The block has a format that this version does not know. Copy the instructions for your AI again.'
	String get unknown_version => 'The block has a format that this version does not know. Copy the instructions for your AI again.';

	/// en: 'The block has no movements.'
	String get no_rows => 'The block has no movements.';

	/// en: 'The block has more than 100 movements. Ask the AI to split them.'
	String get too_many_rows => 'The block has more than 100 movements. Ask the AI to split them.';
}

// Path: ai_paste.rejection
class TranslationsAiPasteRejectionEn {
	TranslationsAiPasteRejectionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'it does not say whether it is an expense, an income or a transfer'
	String get type => 'it does not say whether it is an expense, an income or a transfer';

	/// en: 'invalid amount'
	String get amount => 'invalid amount';

	/// en: 'unknown currency'
	String get currency => 'unknown currency';

	/// en: 'invalid date'
	String get date => 'invalid date';

	/// en: 'date in the future'
	String get future_date => 'date in the future';

	/// en: 'the account is closed'
	String get closed_account => 'the account is closed';
}

// Path: ai_paste.prompt
class TranslationsAiPastePromptEn {
	TranslationsAiPastePromptEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'You are going to write down my money movements for the Nitido app. When I tell you what I spent, earned or moved from one account to another, or send you a photo of a receipt, answer with a block like this one, inside a code block so that I can copy it. Keep the field names and the values of "tipo" as they are, in Spanish, and change only the rest:'
	String get intro => 'You are going to write down my money movements for the Nitido app. When I tell you what I spent, earned or moved from one account to another, or send you a photo of a receipt, answer with a block like this one, inside a code block so that I can copy it. Keep the field names and the values of "tipo" as they are, in Spanish, and change only the rest:';

	/// en: 'Rules: - tipo: "gasto" (expense), "ingreso" (income) or "transferencia" (between two accounts of mine). - importe: greater than zero, with a decimal point and no thousands separator. - moneda: the code of the currency it was paid in (USD, VES, USDT...). Do not convert. - fecha: the day of the movement, as YYYY-MM-DD. If I do not say it, it is today; if you do not know what day is today, ask me. Never a date in the future. - concepto: short, what for or to whom. - cuenta and categoria: an exact name of the lists below, or null. Do not make them up. - In a transfer, cuenta is where the money leaves and cuenta_destino where it arrives. If their currencies differ, importe_destino is what arrived. - Up to 100 movements in a block, and only the new ones: do not repeat those of earlier blocks. - You do not save or delete anything: I review and confirm in the app.'
	String get rules => 'Rules:\n- tipo: "gasto" (expense), "ingreso" (income) or "transferencia" (between two accounts of mine).\n- importe: greater than zero, with a decimal point and no thousands separator.\n- moneda: the code of the currency it was paid in (USD, VES, USDT...). Do not convert.\n- fecha: the day of the movement, as YYYY-MM-DD. If I do not say it, it is today; if you do not know what day is today, ask me. Never a date in the future.\n- concepto: short, what for or to whom.\n- cuenta and categoria: an exact name of the lists below, or null. Do not make them up.\n- In a transfer, cuenta is where the money leaves and cuenta_destino where it arrives. If their currencies differ, importe_destino is what arrived.\n- Up to 100 movements in a block, and only the new ones: do not repeat those of earlier blocks.\n- You do not save or delete anything: I review and confirm in the app.';

	/// en: 'My accounts:'
	String get accounts => 'My accounts:';

	/// en: 'Expense categories:'
	String get expense_categories => 'Expense categories:';

	/// en: 'Income categories:'
	String get income_categories => 'Income categories:';

	/// en: '(Copied on {{date}}. If my accounts change, I will copy it to you again.)'
	String copied_on({required Object date}) => '(Copied on ${date}. If my accounts change, I will copy it to you again.)';
}

// Path: ai_paste.summary_text
class TranslationsAiPasteSummaryTextEn {
	TranslationsAiPasteSummaryTextEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Summary of my accounts in Nitido, from {{from}} to {{to}}.'
	String title({required Object from, required Object to}) => 'Summary of my accounts in Nitido, from ${from} to ${to}.';

	/// en: 'Accounts:'
	String get accounts => 'Accounts:';

	/// en: '{{name}} ({{currency}}): income {{income}}, expenses {{expense}}, sent to other accounts {{sent}}, received from other accounts {{received}}. Balance on {{date}}: {{balance}}.'
	String account({required Object name, required Object currency, required Object income, required Object expense, required Object sent, required Object received, required Object date, required Object balance}) => '${name} (${currency}): income ${income}, expenses ${expense}, sent to other accounts ${sent}, received from other accounts ${received}. Balance on ${date}: ${balance}.';

	/// en: 'Expenses by category:'
	String get expenses => 'Expenses by category:';

	/// en: 'Income by category:'
	String get incomes => 'Income by category:';

	/// en: 'Others'
	String get other_categories => 'Others';

	/// en: 'Totals only: no merchants, notes or references.'
	String get only_totals => 'Totals only: no merchants, notes or references.';
}

// Path: ai_mailbox.steps
class TranslationsAiMailboxStepsEn {
	TranslationsAiMailboxStepsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: '1. Create the mailbox in Cloudflare'
	String get server => '1. Create the mailbox in Cloudflare';

	/// en: 'In dash.cloudflare.com, in Workers & Pages > Create application, import your copy of the repository of the app from GitHub. Project name: nitido-buzon. Build command: npm ci. Deploy command: npx wrangler deploy. Root directory: connector. The full guide is in connector/README.md.'
	String get server_help => 'In dash.cloudflare.com, in Workers & Pages > Create application, import your copy of the repository of the app from GitHub. Project name: nitido-buzon. Build command: npm ci. Deploy command: npx wrangler deploy. Root directory: connector. The full guide is in connector/README.md.';

	/// en: '2. Save these keys in the mailbox'
	String get keys => '2. Save these keys in the mailbox';

	/// en: 'In the Worker, in Settings > Variables and Secrets, add two secrets of type Secret with these names and values, and tap Deploy.'
	String get keys_help => 'In the Worker, in Settings > Variables and Secrets, add two secrets of type Secret with these names and values, and tap Deploy.';

	/// en: '3. Write the address of the mailbox'
	String get address => '3. Write the address of the mailbox';

	/// en: 'It is in Settings > Domains & Routes and ends in .workers.dev.'
	String get address_help => 'It is in Settings > Domains & Routes and ends in .workers.dev.';
}

// Path: ai_mailbox.sharing
class TranslationsAiMailboxSharingEn {
	TranslationsAiMailboxSharingEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'What Claude sees'
	String get title => 'What Claude sees';

	/// en: 'Claude does not see your accounts or categories yet.'
	String get none => 'Claude does not see your accounts or categories yet.';

	/// en: 'Shared accounts: {{accounts}}. Categories: {{categories}}.'
	String summary({required Object accounts, required Object categories}) => 'Shared accounts: ${accounts}. Categories: ${categories}.';

	/// en: 'Choose what to share'
	String get choose => 'Choose what to share';

	/// en: 'Claude only sees the checked names and the currency of each account: never balances or transactions. New accounts and categories are not shared until you come back here.'
	String get help => 'Claude only sees the checked names and the currency of each account: never balances or transactions. New accounts and categories are not shared until you come back here.';

	/// en: 'While Hidden Mode is on, saving accounts are not shared.'
	String get savings_hidden => 'While Hidden Mode is on, saving accounts are not shared.';

	/// en: 'Share with Claude'
	String get share => 'Share with Claude';

	/// en: 'Done. Claude can see this now.'
	String get shared => 'Done. Claude can see this now.';

	/// en: 'Saved. It will be sent when the mailbox can be reached.'
	String get not_sent => 'Saved. It will be sent when the mailbox can be reached.';
}

// Path: ai_mailbox.claude
class TranslationsAiMailboxClaudeEn {
	TranslationsAiMailboxClaudeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connect Claude (only once)'
	String get title => 'Connect Claude (only once)';

	/// en: 'In claude.ai/customize/connectors, tap “Add custom connector”, name it Nitido and use this:'
	String get help => 'In claude.ai/customize/connectors, tap “Add custom connector”, name it Nitido and use this:';

	/// en: 'Send it as Authorization: Bearer.'
	String get api_key_help => 'Send it as Authorization: Bearer.';

	/// en: 'If “API key” is not there: choose “No sign-in” and add the request header authorization with this value.'
	String get no_sign_in => 'If “API key” is not there: choose “No sign-in” and add the request header authorization with this value.';

	/// en: 'The phone, the web and Claude Code use the same connector and key: one cannot be disconnected alone. The key cannot be edited: to change it, remove the connector and add it again. In Research mode turn the connector off: there Claude uses the tools without asking.'
	String get notes => 'The phone, the web and Claude Code use the same connector and key: one cannot be disconnected alone. The key cannot be edited: to change it, remove the connector and add it again. In Research mode turn the connector off: there Claude uses the tools without asking.';
}

// Path: ai_mailbox.errors
class TranslationsAiMailboxErrorsEn {
	TranslationsAiMailboxErrorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Write the address of the mailbox. It has to start with https://.'
	String get bad_address => 'Write the address of the mailbox. It has to start with https://.';

	/// en: 'The mailbox could not be reached. Check the address and your connection.'
	String get unreachable => 'The mailbox could not be reached. Check the address and your connection.';

	/// en: 'The mailbox had an error. Try again.'
	String get server => 'The mailbox had an error. Try again.';

	/// en: 'The mailbox does not take the key of the app. Check CLAVE_APP in Cloudflare and tap Deploy.'
	String get wrong_app_key => 'The mailbox does not take the key of the app. Check CLAVE_APP in Cloudflare and tap Deploy.';

	/// en: 'The mailbox does not take the key of Claude. Check CLAVE_IA in Cloudflare and tap Deploy.'
	String get wrong_ai_key => 'The mailbox does not take the key of Claude. Check CLAVE_IA in Cloudflare and tap Deploy.';

	/// en: 'CLAVE_IA and CLAVE_APP have to be different.'
	String get same_keys => 'CLAVE_IA and CLAVE_APP have to be different.';

	/// en: 'The mailbox reached its limit of today. Try tomorrow.'
	String get daily_limit => 'The mailbox reached its limit of today. Try tomorrow.';

	/// en: 'That address does not answer like the Nitido mailbox.'
	String get unexpected => 'That address does not answer like the Nitido mailbox.';

	/// en: 'Something went wrong. Try again.'
	String get failed => 'Something went wrong. Try again.';
}

// Path: general.time.ranges
class TranslationsGeneralTimeRangesEn {
	TranslationsGeneralTimeRangesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Time range'
	String get display => 'Time range';

	/// en: 'Repeats'
	String get it_repeat => 'Repeats';

	/// en: 'Ends'
	String get it_ends => 'Ends';

	/// en: 'Forever'
	String get forever => 'Forever';

	late final TranslationsGeneralTimeRangesTypesEn types = TranslationsGeneralTimeRangesTypesEn.internal(_root);

	/// en: '(one) {Every {{range}}} (other) {Every {{n}} {{range}}}'
	String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Every ${range}',
		other: 'Every ${n} ${range}',
	);

	/// en: '(one) {Every {{range}} until {{day}}} (other) {Every {{n}} {{range}} until {{day}}}'
	String each_range_until_date({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Every ${range} until ${day}',
		other: 'Every ${n} ${range} until ${day}',
	);

	/// en: '(one) {Every {{range}} {{limit}} times} (other) {Every {{n}} {{range}} {{limit}} times}'
	String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Every ${range} ${limit} times',
		other: 'Every ${n} ${range} ${limit} times',
	);

	/// en: '(one) {Every {{range}} once} (other) {Every {{n}} {{range}} once}'
	String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Every ${range} once',
		other: 'Every ${n} ${range} once',
	);

	/// en: '(one) {Month} (other) {Months}'
	String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Month',
		other: 'Months',
	);

	/// en: '(one) {Year} (other) {Years}'
	String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Year',
		other: 'Years',
	);

	/// en: '(one) {Day} (other) {Days}'
	String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Day',
		other: 'Days',
	);

	/// en: '(one) {Week} (other) {Weeks}'
	String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Week',
		other: 'Weeks',
	);
}

// Path: general.time.periodicity
class TranslationsGeneralTimePeriodicityEn {
	TranslationsGeneralTimePeriodicityEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recurrence'
	String get display => 'Recurrence';

	/// en: 'No repeat'
	String get no_repeat => 'No repeat';

	/// en: '(one) {Repetition} (other) {Repetitions}'
	String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Repetition',
		other: 'Repetitions',
	);

	/// en: 'Daily'
	String get diary => 'Daily';

	/// en: 'Monthly'
	String get monthly => 'Monthly';

	/// en: 'Annually'
	String get annually => 'Annually';

	/// en: 'Quarterly'
	String get quaterly => 'Quarterly';

	/// en: 'Weekly'
	String get weekly => 'Weekly';

	/// en: 'Custom'
	String get custom => 'Custom';

	/// en: 'Always'
	String get infinite => 'Always';
}

// Path: general.time.current
class TranslationsGeneralTimeCurrentEn {
	TranslationsGeneralTimeCurrentEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'This month'
	String get monthly => 'This month';

	/// en: 'This year'
	String get annually => 'This year';

	/// en: 'This quarter'
	String get quaterly => 'This quarter';

	/// en: 'This week'
	String get weekly => 'This week';

	/// en: 'For ever'
	String get infinite => 'For ever';

	/// en: 'Custom Range'
	String get custom => 'Custom Range';

	/// en: 'Today'
	String get diary => 'Today';
}

// Path: general.time.all
class TranslationsGeneralTimeAllEn {
	TranslationsGeneralTimeAllEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Every day'
	String get diary => 'Every day';

	/// en: 'Every month'
	String get monthly => 'Every month';

	/// en: 'Every year'
	String get annually => 'Every year';

	/// en: 'Every quarterly'
	String get quaterly => 'Every quarterly';

	/// en: 'Every week'
	String get weekly => 'Every week';
}

// Path: home.dashboard_widgets.total_balance_summary
class TranslationsHomeDashboardWidgetsTotalBalanceSummaryEn {
	TranslationsHomeDashboardWidgetsTotalBalanceSummaryEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Total balance'
	String get name => 'Total balance';

	/// en: 'Your overall balance with currency conversion.'
	String get description => 'Your overall balance with currency conversion.';
}

// Path: home.dashboard_widgets.account_carousel
class TranslationsHomeDashboardWidgetsAccountCarouselEn {
	TranslationsHomeDashboardWidgetsAccountCarouselEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'My accounts'
	String get name => 'My accounts';

	/// en: 'Quick access to each of your accounts.'
	String get description => 'Quick access to each of your accounts.';

	/// en: 'List'
	String get list => 'List';

	/// en: 'Carousel'
	String get carousel => 'Carousel';
}

// Path: home.dashboard_widgets.income_expense_period
class TranslationsHomeDashboardWidgetsIncomeExpensePeriodEn {
	TranslationsHomeDashboardWidgetsIncomeExpensePeriodEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Income & expenses'
	String get name => 'Income & expenses';

	/// en: 'Net income and expenses for the active period.'
	String get description => 'Net income and expenses for the active period.';
}

// Path: home.dashboard_widgets.recent_transactions
class TranslationsHomeDashboardWidgetsRecentTransactionsEn {
	TranslationsHomeDashboardWidgetsRecentTransactionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Recent transactions'
	String get name => 'Recent transactions';

	/// en: 'The latest movements across your accounts.'
	String get description => 'The latest movements across your accounts.';
}

// Path: home.dashboard_widgets.exchange_rate_card
class TranslationsHomeDashboardWidgetsExchangeRateCardEn {
	TranslationsHomeDashboardWidgetsExchangeRateCardEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Exchange rates'
	String get name => 'Exchange rates';

	/// en: 'USD ↔ VES rates from BCV and Paralelo.'
	String get description => 'USD ↔ VES rates from BCV and Paralelo.';

	/// en: 'Show rates in'
	String get pivot_label => 'Show rates in';

	/// en: 'Automatic'
	String get pivot_auto => 'Automatic';

	/// en: '1 unit of each currency = N units of the chosen currency.'
	String get pivot_help => '1 unit of each currency = N units of the chosen currency.';

	/// en: 'Set up currencies'
	String get configure => 'Set up currencies';

	/// en: 'Shown'
	String get shown => 'Shown';

	/// en: 'No currencies selected.'
	String get none_shown => 'No currencies selected.';

	/// en: 'Add currency'
	String get add_currency => 'Add currency';

	/// en: 'All the currencies are already shown.'
	String get all_used => 'All the currencies are already shown.';
}

// Path: home.dashboard_widgets.quick_use
class TranslationsHomeDashboardWidgetsQuickUseEn {
	TranslationsHomeDashboardWidgetsQuickUseEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Quick actions'
	String get name => 'Quick actions';

	/// en: 'One-tap shortcuts you choose.'
	String get description => 'One-tap shortcuts you choose.';

	/// en: 'Set up shortcuts'
	String get configure => 'Set up shortcuts';

	/// en: 'Shown'
	String get shown => 'Shown';

	/// en: 'Hidden'
	String get hidden => 'Hidden';

	/// en: 'Add shortcuts from the "Hidden" tab.'
	String get none_shown => 'Add shortcuts from the "Hidden" tab.';

	/// en: 'All the shortcuts are already in use.'
	String get all_used => 'All the shortcuts are already in use.';

	/// en: 'Switches'
	String get toggles => 'Switches';

	/// en: 'Shortcuts'
	String get navigation => 'Shortcuts';

	/// en: 'Quick actions'
	String get quick_actions => 'Quick actions';
}

// Path: home.dashboard_widgets.pending_imports_alert
class TranslationsHomeDashboardWidgetsPendingImportsAlertEn {
	TranslationsHomeDashboardWidgetsPendingImportsAlertEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Pending imports'
	String get name => 'Pending imports';

	/// en: 'Movements waiting for your review.'
	String get description => 'Movements waiting for your review.';

	/// en: '(one) {{{n}} transaction to review} (other) {{{n}} transactions to review}'
	String to_review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} transaction to review',
		other: '${n} transactions to review',
	);

	/// en: 'Captured automatically · tap to confirm'
	String get tap_to_confirm => 'Captured automatically · tap to confirm';

	/// en: 'It will appear when you have transactions to review'
	String get hidden_placeholder => 'It will appear when you have transactions to review';
}

// Path: calculator.keypad.a11y
class TranslationsCalculatorKeypadA11yEn {
	TranslationsCalculatorKeypadA11yEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Digit {{n}}'
	String digit_n({required Object n}) => 'Digit ${n}';

	/// en: 'Decimal separator'
	String get decimal => 'Decimal separator';

	/// en: 'Delete'
	String get backspace => 'Delete';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Add'
	String get plus => 'Add';

	/// en: 'Subtract'
	String get minus => 'Subtract';

	/// en: 'Equals'
	String get equals => 'Equals';
}

// Path: financial_health.review.descr
class TranslationsFinancialHealthReviewDescrEn {
	TranslationsFinancialHealthReviewDescrEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'It looks like we don't have enough expenses to calculate your financial health. Add some expenses/incomes in this period to allow us to help you!'
	String get insufficient_data => 'It looks like we don\'t have enough expenses to calculate your financial health. Add some expenses/incomes in this period to allow us to help you!';

	/// en: 'Congratulations! Your financial health is tremendous. We hope you continue your good streak and continue learning with NITIDO'
	String get very_good => 'Congratulations! Your financial health is tremendous. We hope you continue your good streak and continue learning with NITIDO';

	/// en: 'Great! Your financial health is good. Visit the analysis tab to see how to save even more!'
	String get good => 'Great! Your financial health is good. Visit the analysis tab to see how to save even more!';

	/// en: 'Your financial health is more or less in the average of the rest of the population for this period'
	String get normal => 'Your financial health is more or less in the average of the rest of the population for this period';

	/// en: 'It seems that your financial situation is not the best yet. Explore the rest of the charts to learn more about your finances'
	String get bad => 'It seems that your financial situation is not the best yet. Explore the rest of the charts to learn more about your finances';

	/// en: 'Hmm, your financial health is far below what it should be. Explore the rest of the charts to learn more about your finances'
	String get very_bad => 'Hmm, your financial health is far below what it should be. Explore the rest of the charts to learn more about your finances';
}

// Path: financial_health.savings_percentage.text
class TranslationsFinancialHealthSavingsPercentageTextEn {
	TranslationsFinancialHealthSavingsPercentageTextEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Congratulations! You have managed to save <b>{{value}}%</b> of your income during this period. It seems that you are already an expert, keep up the good work!'
	String good({required Object value}) => 'Congratulations! You have managed to save <b>${value}%</b> of your income during this period. It seems that you are already an expert, keep up the good work!';

	/// en: 'Congratulations, you have managed to save <b>{{value}}%</b> of your income during this period.'
	String normal({required Object value}) => 'Congratulations, you have managed to save <b>${value}%</b> of your income during this period.';

	/// en: 'You have managed to save <b>{{value}}%</b> of your income during this period. However, we think you can still do much more!'
	String bad({required Object value}) => 'You have managed to save <b>${value}%</b> of your income during this period. However, we think you can still do much more!';

	/// en: 'Wow, you haven't managed to save anything during this period.'
	String get very_bad => 'Wow, you haven\'t managed to save anything during this period.';
}

// Path: transaction.list.bulk_edit
class TranslationsTransactionListBulkEditEn {
	TranslationsTransactionListBulkEditEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit dates'
	String get dates => 'Edit dates';

	/// en: 'Edit categories'
	String get categories => 'Edit categories';

	/// en: 'Edit statuses'
	String get status => 'Edit statuses';

	/// en: '(one) {{{n}} transfer has not changed, because the transfers do not have a category} (other) {{{n}} transfers have not changed, because the transfers do not have a category}'
	String transfers_skipped({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} transfer has not changed, because the transfers do not have a category',
		other: '${n} transfers have not changed, because the transfers do not have a category',
	);
}

// Path: transaction.filters.saved
class TranslationsTransactionFiltersSavedEn {
	TranslationsTransactionFiltersSavedEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Saved filters'
	String get title => 'Saved filters';

	/// en: 'New Filter'
	String get new_title => 'New Filter';

	/// en: 'Edit Filter'
	String get edit_title => 'Edit Filter';

	/// en: 'Filter Name'
	String get name_label => 'Filter Name';

	/// en: 'My custom filter'
	String get name_hint => 'My custom filter';

	/// en: 'Save Filter'
	String get save_dialog_title => 'Save Filter';

	/// en: 'Save current filter'
	String get save_tooltip => 'Save current filter';

	/// en: 'Load saved filter'
	String get load_tooltip => 'Load saved filter';

	/// en: 'No saved filters found'
	String get empty_title => 'No saved filters found';

	/// en: 'Save filters here to quickly access them later.'
	String get empty_description => 'Save filters here to quickly access them later.';

	/// en: 'Filter saved successfully'
	String get save_success => 'Filter saved successfully';

	/// en: 'Filter deleted successfully'
	String get delete_success => 'Filter deleted successfully';
}

// Path: transaction.form.validators
class TranslationsTransactionFormValidatorsEn {
	TranslationsTransactionFormValidatorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The value of a transaction cannot be equal to zero'
	String get zero => 'The value of a transaction cannot be equal to zero';

	/// en: 'The selected date is after the current one. The transaction will be added as pending'
	String get date_max => 'The selected date is after the current one. The transaction will be added as pending';

	/// en: 'You cannot create a transaction whose date is before the creation date of the account it belongs to'
	String get date_after_account_creation => 'You cannot create a transaction whose date is before the creation date of the account it belongs to';

	/// en: 'The monetary value of a transfer cannot be negative'
	String get negative_transfer => 'The monetary value of a transfer cannot be negative';

	/// en: 'The origin and the destination account cannot be the same'
	String get transfer_between_same_accounts => 'The origin and the destination account cannot be the same';

	/// en: 'Select a category before saving'
	String get category_required => 'Select a category before saving';
}

// Path: transaction.receipt_import.error
class TranslationsTransactionReceiptImportErrorEn {
	TranslationsTransactionReceiptImportErrorEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'No text was detected in the image'
	String get ocr_empty => 'No text was detected in the image';

	/// en: 'AI processing failed, local extraction was used'
	String get ai_failed => 'AI processing failed, local extraction was used';

	/// en: 'The image appears to be corrupted'
	String get image_corrupt => 'The image appears to be corrupted';

	/// en: 'Could not detect an amount'
	String get no_amount => 'Could not detect an amount';

	/// en: 'Ambiguous currency, please review it before continuing'
	String get ambiguous_currency => 'Ambiguous currency, please review it before continuing';

	/// en: 'The date could not be read. Please check it.'
	String get date_missing => 'The date could not be read. Please check it.';

	/// en: 'You do not have an account in {{currency}}. Choose another one and check the amount.'
	String no_account({required Object currency}) => 'You do not have an account in ${currency}. Choose another one and check the amount.';

	/// en: 'The amount was converted from {{from}} to {{to}} with the rate of the day. Please check it.'
	String amount_converted({required Object from, required Object to}) => 'The amount was converted from ${from} to ${to} with the rate of the day. Please check it.';

	/// en: 'The amount is in {{from}} and it could not be converted to {{to}}. Type it before saving.'
	String amount_without_rate({required Object from, required Object to}) => 'The amount is in ${from} and it could not be converted to ${to}. Type it before saving.';
}

// Path: transaction.receipt_import.field
class TranslationsTransactionReceiptImportFieldEn {
	TranslationsTransactionReceiptImportFieldEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Amount'
	String get amount => 'Amount';

	/// en: 'Currency'
	String get currency => 'Currency';

	/// en: 'Date'
	String get date => 'Date';

	/// en: 'Type'
	String get type => 'Type';

	/// en: 'Counterparty'
	String get counterparty => 'Counterparty';

	/// en: 'Reference'
	String get reference => 'Reference';
}

// Path: transfer.form.value_in_destiny
class TranslationsTransferFormValueInDestinyEn {
	TranslationsTransferFormValueInDestinyEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Amount transferred at destination'
	String get title => 'Amount transferred at destination';

	/// en: 'Enter how much money reaches the destination account'
	String get required => 'Enter how much money reaches the destination account';

	/// en: '{{amount}} to target account'
	String amount_short({required Object amount}) => '${amount} to target account';
}

// Path: budgets.progress.labels
class TranslationsBudgetsProgressLabelsEn {
	TranslationsBudgetsProgressLabelsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'On track'
	String get active_on_track => 'On track';

	/// en: 'Overspending'
	String get active_overspending => 'Overspending';

	/// en: 'Active'
	String get active_indeterminate => 'Active';

	/// en: 'Achieved'
	String get success => 'Achieved';

	/// en: 'Budget exceeded'
	String get fail => 'Budget exceeded';
}

// Path: budgets.progress.description
class TranslationsBudgetsProgressDescriptionEn {
	TranslationsBudgetsProgressDescriptionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'You can spend {{ dailyAmount }} per day. Days left: {{ remainingDays }}'
	String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'You can spend ${dailyAmount} per day. Days left: ${remainingDays}';

	/// en: 'To get back on track, you should limit your spending to {{ dailyAmount }} per day. Days left: {{ remainingDays }}'
	String active_overspending({required Object dailyAmount, required Object remainingDays}) => 'To get back on track, you should limit your spending to ${dailyAmount} per day. Days left: ${remainingDays}';

	/// en: 'You have {{ amount }} left to spend.'
	String active_indeterminate({required Object amount}) => 'You have ${amount} left to spend.';

	/// en: 'You have already exceeded your budget limit by {{ amount }}. If you don't find any incomes for this budget, you should stop spending for the rest of its period'
	String active_exceeded({required Object amount}) => 'You have already exceeded your budget limit by ${amount}. If you don\'t find any incomes for this budget, you should stop spending for the rest of its period';

	/// en: 'Great job! This budget has already finish successfully. Keep creating budgets to manage your expenses'
	String get success => 'Great job! This budget has already finish successfully. Keep creating budgets to manage your expenses';

	/// en: 'You exceeded the budget by {{ amount }}. Try to be more careful next time!'
	String fail({required Object amount}) => 'You exceeded the budget by ${amount}. Try to be more careful next time!';
}

// Path: goals.type.income
class TranslationsGoalsTypeIncomeEn {
	TranslationsGoalsTypeIncomeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Savings Goal'
	String get title => 'Savings Goal';

	/// en: 'Ideal for saving money. You succeed when the balance goes above your target. If you choose accounts, their transfers and expenses count too; if you filter by category, only the income does.'
	String get descr => 'Ideal for saving money. You succeed when the balance goes above your target. If you choose accounts, their transfers and expenses count too; if you filter by category, only the income does.';
}

// Path: goals.type.expense
class TranslationsGoalsTypeExpenseEn {
	TranslationsGoalsTypeExpenseEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Spending Goal'
	String get title => 'Spending Goal';

	/// en: 'Track how much you spend and aim to reach a target amount. Works good for donations, charity, leisure spending...'
	String get descr => 'Track how much you spend and aim to reach a target amount. Works good for donations, charity, leisure spending...';
}

// Path: goals.progress.labels
class TranslationsGoalsProgressLabelsEn {
	TranslationsGoalsProgressLabelsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'On track'
	String get active_on_track => 'On track';

	/// en: 'Behind schedule'
	String get active_behind_schedule => 'Behind schedule';

	/// en: 'Active'
	String get active_indeterminate => 'Active';

	/// en: 'Goal reached'
	String get success => 'Goal reached';

	/// en: 'Goal failed'
	String get fail => 'Goal failed';
}

// Path: goals.progress.description
class TranslationsGoalsProgressDescriptionEn {
	TranslationsGoalsProgressDescriptionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'You are on track to reach your goal! You have to save {{ dailyAmount }} per day. Days left: {{ remainingDays }}'
	String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'You are on track to reach your goal! You have to save ${dailyAmount} per day. Days left: ${remainingDays}';

	/// en: 'You are behind schedule. You have to save {{ dailyAmount }} per day to reach your goal. Days left: {{ remainingDays }}'
	String active_behind_schedule({required Object dailyAmount, required Object remainingDays}) => 'You are behind schedule. You have to save ${dailyAmount} per day to reach your goal. Days left: ${remainingDays}';

	/// en: 'You need {{ amount }} more to reach your goal.'
	String active_indeterminate({required Object amount}) => 'You need ${amount} more to reach your goal.';

	/// en: 'Congratulations! You reached your goal.'
	String get success => 'Congratulations! You reached your goal.';

	/// en: 'You missed your goal by {{ amount }}.'
	String fail({required Object amount}) => 'You missed your goal by ${amount}.';
}

// Path: debts.form.from_transaction
class TranslationsDebtsFormFromTransactionEn {
	TranslationsDebtsFormFromTransactionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'From a transaction'
	String get title => 'From a transaction';

	/// en: 'Tap to select a transaction'
	String get tap_to_select => 'Tap to select a transaction';
}

// Path: debts.form.from_amount
class TranslationsDebtsFormFromAmountEn {
	TranslationsDebtsFormFromAmountEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'From an initial amount'
	String get title => 'From an initial amount';

	/// en: 'This amount will not be taken into account for statistics as an expense/income. It will be used to calculate balances and net worth'
	String get description => 'This amount will not be taken into account for statistics as an expense/income. It will be used to calculate balances and net worth';
}

// Path: debts.actions.edit
class TranslationsDebtsActionsEditEn {
	TranslationsDebtsActionsEditEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Edit debt'
	String get title => 'Edit debt';

	/// en: 'Debt edited successfully'
	String get success => 'Debt edited successfully';
}

// Path: debts.actions.delete
class TranslationsDebtsActionsDeleteEn {
	TranslationsDebtsActionsDeleteEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete this debt?'
	String get warning_header => 'Delete this debt?';

	/// en: 'This action cannot be undone. Linked transactions will not be deleted but will no longer be associated with this debt.'
	String get warning_text => 'This action cannot be undone. Linked transactions will not be deleted but will no longer be associated with this debt.';
}

// Path: debts.actions.add_register
class TranslationsDebtsActionsAddRegisterEn {
	TranslationsDebtsActionsAddRegisterEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add movement'
	String get title => 'Add movement';

	/// en: 'Movement added successfully'
	String get success => 'Movement added successfully';

	/// en: 'Add register'
	String get fab_label => 'Add register';

	/// en: 'Add register to this debt'
	String get modal_title => 'Add register to this debt';

	/// en: 'Choose one of the following options to link a transaction to this debt'
	String get modal_subtitle => 'Choose one of the following options to link a transaction to this debt';
}

// Path: debts.actions.link_transaction
class TranslationsDebtsActionsLinkTransactionEn {
	TranslationsDebtsActionsLinkTransactionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Link existing transaction'
	String get title => 'Link existing transaction';

	/// en: 'Choose an existing record to link it to this debt'
	String get description => 'Choose an existing record to link it to this debt';

	/// en: 'Transaction linked to debt'
	String get success => 'Transaction linked to debt';

	/// en: 'You are creating a transaction linked to the debt {{ name }}'
	String creating({required Object name}) => 'You are creating a transaction linked to the debt ${name}';
}

// Path: debts.actions.unlink_transaction
class TranslationsDebtsActionsUnlinkTransactionEn {
	TranslationsDebtsActionsUnlinkTransactionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unlink from debt'
	String get title => 'Unlink from debt';

	/// en: 'This transaction will no longer be associated with this debt.'
	String get warning_text => 'This transaction will no longer be associated with this debt.';

	/// en: 'Transaction unlinked from debt'
	String get success => 'Transaction unlinked from debt';
}

// Path: debts.actions.new_transaction
class TranslationsDebtsActionsNewTransactionEn {
	TranslationsDebtsActionsNewTransactionEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add new transaction'
	String get title => 'Add new transaction';

	/// en: 'Manually add or reduce the debt by creating a new transaction linked to this debt'
	String get description => 'Manually add or reduce the debt by creating a new transaction linked to this debt';
}

// Path: debts.actions.create
class TranslationsDebtsActionsCreateEn {
	TranslationsDebtsActionsCreateEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create debt'
	String get title => 'Create debt';

	/// en: 'Debt created successfully'
	String get success => 'Debt created successfully';
}

// Path: backup.import.manual_import
class TranslationsBackupImportManualImportEn {
	TranslationsBackupImportManualImportEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Manual import'
	String get title => 'Manual import';

	/// en: 'Import transactions from a .csv file manually'
	String get descr => 'Import transactions from a .csv file manually';

	/// en: 'Default account'
	String get default_account => 'Default account';

	/// en: 'Remove default account'
	String get remove_default_account => 'Remove default account';

	/// en: 'Default Category'
	String get default_category => 'Default Category';

	/// en: 'Select a column from the .csv'
	String get select_a_column => 'Select a column from the .csv';

	List<String> get steps => [
		'Select your file',
		'Column for quantity',
		'Column for account',
		'Column for category',
		'Column for date',
		'other columns',
	];
	List<String> get steps_descr => [
		'Select a .csv file from your device. Make sure it has a first row that describes the name of each column',
		'Select the column where the value of each transaction is specified. Use negative values for expenses and positive values for income.',
		'Select the column where the account to which each transaction belongs is specified. You can also select a default account in case we cannot find the account you want. If a default account is not specified, we will create one with the same name ',
		'Specify the column where the transaction category name is located. You must specify a default category so that we assign this category to transactions, in case the category cannot be found',
		'Select the column where the date of each transaction is specified. If not specified, transactions will be created with the current date',
		'Specifies the columns for other optional transaction attributes',
	];

	/// en: 'Successfully imported {{x}} transactions'
	String success({required Object x}) => 'Successfully imported ${x} transactions';

	/// en: 'Column for currency'
	String get currency_column => 'Column for currency';

	/// en: 'If you do not choose one, the amounts are in the currency of each account'
	String get currency_column_none => 'If you do not choose one, the amounts are in the currency of each account';

	/// en: 'Decimal separator'
	String get decimal_separator => 'Decimal separator';

	/// en: 'Point (1,234.56)'
	String get decimal_separator_point => 'Point (1,234.56)';

	/// en: 'Comma (1.234,56)'
	String get decimal_separator_comma => 'Comma (1.234,56)';

	/// en: 'We cannot tell if amounts such as {{x}} have decimals. Choose it before continuing.'
	String decimal_separator_ask({required Object x}) => 'We cannot tell if amounts such as ${x} have decimals. Choose it before continuing.';

	/// en: 'Date format'
	String get date_format => 'Date format';

	/// en: 'Note column'
	String get note_column => 'Note column';

	/// en: 'Title column'
	String get title_column => 'Title column';

	/// en: '{{x}} were already in the app and were skipped.'
	String skipped_duplicates({required Object x}) => '${x} were already in the app and were skipped.';

	/// en: '{{x}} transfer rows were skipped because the other account is missing.'
	String skipped_transfers({required Object x}) => '${x} transfer rows were skipped because the other account is missing.';

	late final TranslationsBackupImportManualImportErrorsEn errors = TranslationsBackupImportManualImportErrorsEn.internal(_root);
	late final TranslationsBackupImportManualImportPossibleDuplicatesEn possible_duplicates = TranslationsBackupImportManualImportPossibleDuplicatesEn.internal(_root);

	/// en: '(one) {+{{n}} row} (other) {+{{n}} rows}'
	String more_rows({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '+${n} row',
		other: '+${n} rows',
	);
}

// Path: backup.repair.orphans
class TranslationsBackupRepairOrphansEn {
	TranslationsBackupRepairOrphansEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Delete unused files?'
	String get title => 'Delete unused files?';

	/// en: 'The photos and files that are not linked to any transaction will be deleted forever. If you restored an old backup, this includes the receipts that you added later.'
	String get descr => 'The photos and files that are not linked to any transaction will be deleted forever. If you restored an old backup, this includes the receipts that you added later.';
}

// Path: backup.auto.errors
class TranslationsBackupAutoErrorsEn {
	TranslationsBackupAutoErrorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The folder no longer exists or Nitido can not use it anymore. Choose it again.'
	String get folder_unavailable => 'The folder no longer exists or Nitido can not use it anymore. Choose it again.';

	/// en: 'The copy was not saved completely. Check the free space of your phone.'
	String get incomplete => 'The copy was not saved completely. Check the free space of your phone.';

	/// en: 'The copy could not be saved. Try with another folder.'
	String get failed => 'The copy could not be saved. Try with another folder.';

	/// en: 'Some receipt photos are missing on this phone, so the last copy does not have them. The last copy that had them all is kept.'
	String get missing_files => 'Some receipt photos are missing on this phone, so the last copy does not have them. The last copy that had them all is kept.';
}

// Path: settings.general.language
class TranslationsSettingsGeneralLanguageEn {
	TranslationsSettingsGeneralLanguageEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Language and texts'
	String get section => 'Language and texts';

	/// en: 'App language'
	String get title => 'App language';

	/// en: 'Language in which the texts will be displayed in the app'
	String get descr => 'Language in which the texts will be displayed in the app';

	/// en: 'If you want to collaborate with the translations of this app, you can consult <a href='https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n'>our guide</a>'
	String get help => 'If you want to collaborate with the translations of this app, you can consult <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>our guide</a>';
}

// Path: settings.general.locale
class TranslationsSettingsGeneralLocaleEn {
	TranslationsSettingsGeneralLocaleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Region'
	String get title => 'Region';

	/// en: 'System'
	String get auto => 'System';

	/// en: 'Set the format to use for dates, numbers...'
	String get descr => 'Set the format to use for dates, numbers...';

	/// en: 'When changing region the app will update'
	String get warn => 'When changing region the app will update';

	/// en: 'First day of week'
	String get first_day_of_week => 'First day of week';
}

// Path: settings.security.biometric
class TranslationsSettingsSecurityBiometricEn {
	TranslationsSettingsSecurityBiometricEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Use fingerprint/biometrics'
	String get title => 'Use fingerprint/biometrics';

	/// en: 'Require authentication when opening the app and when returning to it after 30 seconds'
	String get descr => 'Require authentication when opening the app and when returning to it after 30 seconds';

	/// en: 'Biometric lock'
	String get section_title => 'Biometric lock';

	/// en: 'Unlock Nitido to access your finances'
	String get reason => 'Unlock Nitido to access your finances';

	/// en: 'Tap to unlock'
	String get tap_to_unlock => 'Tap to unlock';

	/// en: 'Your identity could not be verified'
	String get failed => 'Your identity could not be verified';

	/// en: 'First set a PIN, a pattern or a fingerprint in the settings of your phone'
	String get no_credentials => 'First set a PIN, a pattern or a fingerprint in the settings of your phone';
}

// Path: settings.hidden_mode.pin
class TranslationsSettingsHiddenModePinEn {
	TranslationsSettingsHiddenModePinEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Create your PIN'
	String get setup_title => 'Create your PIN';

	/// en: 'This PIN will unlock your hidden accounts'
	String get setup_subtitle => 'This PIN will unlock your hidden accounts';

	/// en: 'Confirm your PIN'
	String get confirm_title => 'Confirm your PIN';

	/// en: 'Enter your PIN'
	String get unlock_title => 'Enter your PIN';

	/// en: 'Enter your current PIN'
	String get change_old_title => 'Enter your current PIN';

	/// en: 'Create a new PIN'
	String get change_new_title => 'Create a new PIN';

	/// en: 'Confirm the new PIN'
	String get change_confirm_title => 'Confirm the new PIN';

	/// en: 'Confirm your PIN to disable Hidden Mode'
	String get disable_title => 'Confirm your PIN to disable Hidden Mode';

	/// en: 'PINs do not match'
	String get mismatch => 'PINs do not match';

	/// en: 'Incorrect PIN'
	String get incorrect => 'Incorrect PIN';

	/// en: 'Too many attempts. Try again in {{seconds}}s'
	String too_many_attempts({required Object seconds}) => 'Too many attempts. Try again in ${seconds}s';

	/// en: 'Use fingerprint'
	String get use_biometric => 'Use fingerprint';

	/// en: 'Unlock NITIDO'
	String get biometric_reason => 'Unlock NITIDO';

	/// en: 'PIN updated'
	String get pin_changed => 'PIN updated';

	/// en: 'Full view unlocked'
	String get unlocked => 'Full view unlocked';

	/// en: 'I forgot my PIN'
	String get forgot => 'I forgot my PIN';

	/// en: 'The saved PIN could not be read'
	String get unreadable => 'The saved PIN could not be read';
}

// Path: settings.transactions.style
class TranslationsSettingsTransactionsStyleEn {
	TranslationsSettingsTransactionsStyleEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Transaction style'
	String get title => 'Transaction style';

	/// en: 'Configure how transactions look in the different lists of the app'
	String get subtitle => 'Configure how transactions look in the different lists of the app';

	/// en: 'Show Tags'
	String get show_tags => 'Show Tags';

	/// en: 'Show Time'
	String get show_time => 'Show Time';
}

// Path: settings.transactions.swipe_actions
class TranslationsSettingsTransactionsSwipeActionsEn {
	TranslationsSettingsTransactionsSwipeActionsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Swipe actions'
	String get title => 'Swipe actions';

	/// en: 'Choose what action will be triggered when you swipe a transaction item in the list using this swipe direction'
	String get choose_description => 'Choose what action will be triggered when you swipe a transaction item in the list using this swipe direction';

	/// en: 'Swipe left'
	String get swipe_left => 'Swipe left';

	/// en: 'Swipe right'
	String get swipe_right => 'Swipe right';

	/// en: 'No action'
	String get none => 'No action';

	/// en: 'Toggle reconciled'
	String get toggle_reconciled => 'Toggle reconciled';

	/// en: 'Toggle pending'
	String get toggle_pending => 'Toggle pending';

	/// en: 'Toggle voided'
	String get toggle_voided => 'Toggle voided';

	/// en: 'Toggle unreconciled'
	String get toggle_unreconciled => 'Toggle unreconciled';

	/// en: 'Remove status'
	String get remove_status => 'Remove status';
}

// Path: settings.transactions.default_values
class TranslationsSettingsTransactionsDefaultValuesEn {
	TranslationsSettingsTransactionsDefaultValuesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Default Form Values'
	String get title => 'Default Form Values';

	/// en: 'New Transaction: Default Form Values'
	String get page_title => 'New Transaction: Default Form Values';

	/// en: 'Reuse Last Transaction Values'
	String get reuse_last_transaction => 'Reuse Last Transaction Values';

	/// en: 'Automatically fill the form with some values from the last created transaction'
	String get reuse_last_transaction_descr => 'Automatically fill the form with some values from the last created transaction';

	/// en: 'Fields to reuse'
	String get fields_to_reuse => 'Fields to reuse';

	/// en: 'Select the fields that should be pre-filled with the values from the last created transaction.'
	String get reuse_last_values_modal_descr => 'Select the fields that should be pre-filled with the values from the last created transaction.';

	/// en: 'Default Values'
	String get default_values_separator => 'Default Values';

	/// en: 'Default Category'
	String get default_category => 'Default Category';

	/// en: 'Default Status'
	String get default_status => 'Default Status';

	/// en: 'Default Tags'
	String get default_tags => 'Default Tags';

	/// en: 'No tags selected'
	String get no_tags_selected => 'No tags selected';
}

// Path: settings.transactions.default_type
class TranslationsSettingsTransactionsDefaultTypeEn {
	TranslationsSettingsTransactionsDefaultTypeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Default Type'
	String get title => 'Default Type';

	/// en: 'Select Default Type'
	String get modal_title => 'Select Default Type';
}

// Path: settings.auto_import.listener
class TranslationsSettingsAutoImportListenerEn {
	TranslationsSettingsAutoImportListenerEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Nitido receives the notifications of your bank'
	String get connected => 'Nitido receives the notifications of your bank';

	/// en: 'Last one: {{date}}'
	String last_event({required Object date}) => 'Last one: ${date}';

	/// en: 'None has arrived yet'
	String get no_events => 'None has arrived yet';

	/// en: 'Android has not connected Nitido to your notifications'
	String get disconnected => 'Android has not connected Nitido to your notifications';

	/// en: 'Tap to try again. If it stays the same, check the permissions.'
	String get disconnected_descr => 'Tap to try again. If it stays the same, check the permissions.';

	/// en: 'Nitido cannot read the notifications of your bank'
	String get no_permission => 'Nitido cannot read the notifications of your bank';

	/// en: 'Tap to give the notification access. If you had given it, this version needs it again.'
	String get no_permission_descr => 'Tap to give the notification access. If you had given it, this version needs it again.';

	/// en: 'Turn on'
	String get enable => 'Turn on';
}

// Path: settings.auto_import.ai
class TranslationsSettingsAutoImportAiEn {
	TranslationsSettingsAutoImportAiEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Read other banks with AI'
	String get title => 'Read other banks with AI';

	/// en: 'The text of the notification is sent to your AI provider, also that of the Banco de Venezuela notifications that the app does not understand. The ones that seem to have codes are not sent.'
	String get descr => 'The text of the notification is sent to your AI provider, also that of the Banco de Venezuela notifications that the app does not understand. The ones that seem to have codes are not sent.';

	/// en: 'The AI is off'
	String get needs_ai => 'The AI is off';

	/// en: 'Without it, these banks are not read'
	String get needs_ai_descr => 'Without it, these banks are not read';

	/// en: 'Needs AI'
	String get badge => 'Needs AI';

	/// en: 'There are no other banks installed'
	String get no_banks => 'There are no other banks installed';
}

// Path: settings.appearance.theme
class TranslationsSettingsAppearanceThemeEn {
	TranslationsSettingsAppearanceThemeEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Theme'
	String get title => 'Theme';

	/// en: 'System'
	String get auto => 'System';

	/// en: 'Light'
	String get light => 'Light';

	/// en: 'Dark'
	String get dark => 'Dark';
}

// Path: more.about_us.legal
class TranslationsMoreAboutUsLegalEn {
	TranslationsMoreAboutUsLegalEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Legal information'
	String get display => 'Legal information';

	/// en: 'Privacy policy'
	String get privacy => 'Privacy policy';

	/// en: 'Terms of use'
	String get terms => 'Terms of use';

	/// en: 'Licenses'
	String get licenses => 'Licenses';

	/// en: 'App license'
	String get app_license => 'App license';

	/// en: 'Based on Monekin'
	String get upstream => 'Based on Monekin';

	/// en: '© Enrique Lozano'
	String get upstream_author => '© Enrique Lozano';
}

// Path: more.about_us.project
class TranslationsMoreAboutUsProjectEn {
	TranslationsMoreAboutUsProjectEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Project'
	String get display => 'Project';

	/// en: 'Collaborators'
	String get contributors => 'Collaborators';

	/// en: 'All the developers who have made NITIDO grow'
	String get contributors_descr => 'All the developers who have made NITIDO grow';

	/// en: 'Contact us'
	String get contact => 'Contact us';
}

// Path: general.time.ranges.types
class TranslationsGeneralTimeRangesTypesEn {
	TranslationsGeneralTimeRangesTypesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cycles'
	String get cycle => 'Cycles';

	/// en: 'Last days'
	String get last_days => 'Last days';

	/// en: '{{x}} previous days'
	String last_days_form({required Object x}) => '${x} previous days';

	/// en: 'Always'
	String get all => 'Always';

	/// en: 'Custom range'
	String get date_range => 'Custom range';
}

// Path: backup.import.manual_import.errors
class TranslationsBackupImportManualImportErrorsEn {
	TranslationsBackupImportManualImportErrorsEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'The file has no rows to import'
	String get empty => 'The file has no rows to import';

	/// en: 'Row {{row}}: "{{x}}" is not a valid amount'
	String amount({required Object row, required Object x}) => 'Row ${row}: "${x}" is not a valid amount';

	/// en: 'Row {{row}}: "{{x}}" is not a date with the format {{format}}'
	String date({required Object row, required Object x, required Object format}) => 'Row ${row}: "${x}" is not a date with the format ${format}';

	/// en: 'Row {{row}}: the currency "{{x}}" does not exist'
	String currency({required Object row, required Object x}) => 'Row ${row}: the currency "${x}" does not exist';

	/// en: 'Row {{row}}: the amount is in {{x}}, but the account "{{account}}" is in {{y}}'
	String currency_mismatch({required Object row, required Object x, required Object account, required Object y}) => 'Row ${row}: the amount is in ${x}, but the account "${account}" is in ${y}';

	/// en: 'Nothing was imported'
	String get nothing_saved => 'Nothing was imported';

	/// en: 'Row {{row}} has more columns than the first row. If the amounts have commas (1,234.56), they must be in quotes, or the file must use another separator.'
	String columns({required Object row}) => 'Row ${row} has more columns than the first row. If the amounts have commas (1,234.56), they must be in quotes, or the file must use another separator.';
}

// Path: backup.import.manual_import.possible_duplicates
class TranslationsBackupImportManualImportPossibleDuplicatesEn {
	TranslationsBackupImportManualImportPossibleDuplicatesEn.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Possible repeated movements'
	String get title => 'Possible repeated movements';

	/// en: '{{x}} movements of the file have the same day, account and amount as others that you already have, and the file has no description to tell them apart. What do you want to do with them?'
	String descr({required Object x}) => '${x} movements of the file have the same day, account and amount as others that you already have, and the file has no description to tell them apart. What do you want to do with them?';

	/// en: 'Skip them'
	String get skip => 'Skip them';

	/// en: 'Import them'
	String get import_all => 'Import them';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'Cancel',
			'ui_actions.confirm' => 'Confirm',
			'ui_actions.continue_text' => 'Continue',
			'ui_actions.save' => 'Save',
			'ui_actions.save_changes' => 'Save changes',
			'ui_actions.close_and_save' => 'Save and close',
			'ui_actions.add' => 'Add',
			'ui_actions.edit' => 'Edit',
			'ui_actions.delete' => 'Delete',
			'ui_actions.see_more' => 'See more',
			'ui_actions.select_all' => 'Select all',
			'ui_actions.deselect_all' => 'Deselect all',
			'ui_actions.select' => 'Select',
			'ui_actions.search' => 'Search',
			'ui_actions.filter' => 'Filter',
			'ui_actions.reset' => 'Reset',
			'ui_actions.submit' => 'Submit',
			'ui_actions.next' => 'Next',
			'ui_actions.previous' => 'Previous',
			'ui_actions.back' => 'Back',
			'ui_actions.reload' => 'Reload',
			'ui_actions.view' => 'View',
			'ui_actions.download' => 'Download',
			'ui_actions.upload' => 'Upload',
			'ui_actions.retry' => 'Retry',
			'ui_actions.copy' => 'Copy',
			'ui_actions.paste' => 'Paste',
			'ui_actions.undo' => 'Undo',
			'ui_actions.redo' => 'Redo',
			'ui_actions.open' => 'Open',
			'ui_actions.close' => 'Close',
			'ui_actions.apply' => 'Apply',
			'ui_actions.discard' => 'Discard',
			'ui_actions.refresh' => 'Refresh',
			'ui_actions.share' => 'Share',
			'ui_actions.done' => 'Done',
			'general.or' => 'or',
			'general.understood' => 'Understood',
			'general.unspecified' => 'Unspecified',
			'general.quick_actions' => 'Quick actions',
			'general.details' => 'Details',
			'general.balance' => 'Balance',
			'general.account' => 'Account',
			'general.accounts' => 'Accounts',
			'general.categories' => 'Categories',
			'general.category' => 'Category',
			'general.today' => 'Today',
			'general.yesterday' => 'Yesterday',
			'general.filters' => 'Filters',
			'general.empty_warn' => 'Ops! This is very empty',
			'general.search_no_results' => 'No items match your search criteria',
			'general.insufficient_data' => 'Insufficient data',
			'general.show_more_fields' => 'Show more fields',
			'general.show_less_fields' => 'Show less fields',
			'general.tap_to_search' => 'Tap to search',
			'general.delete_success' => 'Item deleted successfully',
			'general.leave_without_saving.title' => 'Leave without saving?',
			'general.leave_without_saving.message' => 'You have unsaved changes, are you sure you want to leave without saving them?',
			'general.clipboard.success' => ({required Object x}) => '${x} copied to the clipboard',
			'general.clipboard.error' => 'Error copying',
			'general.time.start_date' => 'Start date',
			'general.time.end_date' => 'End date',
			'general.time.from_date' => 'From date',
			'general.time.until_date' => 'Until date',
			'general.time.date' => 'Date',
			'general.time.datetime' => 'Datetime',
			'general.time.time' => 'Time',
			'general.time.each' => 'Each',
			'general.time.after' => 'After',
			'general.time.ranges.display' => 'Time range',
			'general.time.ranges.it_repeat' => 'Repeats',
			'general.time.ranges.it_ends' => 'Ends',
			'general.time.ranges.forever' => 'Forever',
			'general.time.ranges.types.cycle' => 'Cycles',
			'general.time.ranges.types.last_days' => 'Last days',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => '${x} previous days',
			'general.time.ranges.types.all' => 'Always',
			'general.time.ranges.types.date_range' => 'Custom range',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Every ${range}', other: 'Every ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Every ${range} until ${day}', other: 'Every ${n} ${range} until ${day}', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Every ${range} ${limit} times', other: 'Every ${n} ${range} ${limit} times', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Every ${range} once', other: 'Every ${n} ${range} once', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Month', other: 'Months', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Year', other: 'Years', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Day', other: 'Days', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Week', other: 'Weeks', ), 
			'general.time.periodicity.display' => 'Recurrence',
			'general.time.periodicity.no_repeat' => 'No repeat',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Repetition', other: 'Repetitions', ), 
			'general.time.periodicity.diary' => 'Daily',
			'general.time.periodicity.monthly' => 'Monthly',
			'general.time.periodicity.annually' => 'Annually',
			'general.time.periodicity.quaterly' => 'Quarterly',
			'general.time.periodicity.weekly' => 'Weekly',
			'general.time.periodicity.custom' => 'Custom',
			'general.time.periodicity.infinite' => 'Always',
			'general.time.current.monthly' => 'This month',
			'general.time.current.annually' => 'This year',
			'general.time.current.quaterly' => 'This quarter',
			'general.time.current.weekly' => 'This week',
			'general.time.current.infinite' => 'For ever',
			'general.time.current.custom' => 'Custom Range',
			'general.time.current.diary' => 'Today',
			'general.time.all.diary' => 'Every day',
			'general.time.all.monthly' => 'Every month',
			'general.time.all.annually' => 'Every year',
			'general.time.all.quaterly' => 'Every quarterly',
			'general.time.all.weekly' => 'Every week',
			'general.transaction_order.display' => 'Order transactions',
			'general.transaction_order.category' => 'By category',
			'general.transaction_order.quantity' => 'By quantity',
			'general.transaction_order.date' => 'By date',
			'general.validations.form_error' => 'Fix the indicated fields to continue',
			'general.validations.required' => 'Required field',
			'general.validations.positive' => 'Should be positive',
			'general.validations.min_number' => ({required Object x}) => 'Should be greater than ${x}',
			'general.validations.max_number' => ({required Object x}) => 'Should be less than ${x}',
			'general.validations.invalid_number' => 'Enter a valid number',
			'general.validations.max_decimals' => ({required Object x}) => 'At most ${x} decimals',
			'general.trend_up' => 'Up',
			'general.trend_down' => 'Down',
			'general.trend_flat' => 'No change',
			'general.saving' => 'Saving...',
			'shared.app_tagline' => '100% open, 100% free',
			'home.title' => 'Dashboard',
			'home.filter_transactions' => 'Filter transactions',
			'home.hello_day' => 'Good morning,',
			'home.hello_night' => 'Good evening,',
			'home.total_balance' => 'Total balance',
			'home.my_accounts' => 'My accounts',
			'home.active_accounts' => 'Active accounts',
			'home.no_accounts' => 'No accounts created yet',
			'home.no_accounts_descr' => 'Start using all the magic of NITIDO. Create at least one account to start adding transactions',
			'home.last_transactions' => 'Last transactions',
			'home.should_create_account_header' => 'Oops!',
			'home.should_create_account_message' => 'You must have at least one no-archived account before you can start creating transactions',
			'home.dashboard_widgets.edit_banner' => 'Long-press to reorder · X to remove · + to add',
			'home.dashboard_widgets.exit_edit_mode' => 'Exit edit mode',
			'home.dashboard_widgets.edit_dashboard' => 'Edit dashboard',
			'home.dashboard_widgets.remove_widget_title' => 'Remove widget',
			'home.dashboard_widgets.remove_widget_message' => 'Remove "{name}" from your dashboard?',
			'home.dashboard_widgets.add_widget' => 'Add widget',
			'home.dashboard_widgets.recommended_badge' => 'Recommended',
			'home.dashboard_widgets.reset_to_goals_action' => 'Reset layout',
			'home.dashboard_widgets.reset_to_goals_confirm_title' => 'Reset dashboard?',
			'home.dashboard_widgets.reset_to_goals_confirm_message' => 'This will replace the current dashboard with the default one.',
			'home.dashboard_widgets.drag_handle_tooltip' => 'Long-press to reorder',
			'home.dashboard_widgets.configure_tooltip' => 'Configure',
			'home.dashboard_widgets.remove_tooltip' => 'Remove',
			'home.dashboard_widgets.total_balance_summary.name' => 'Total balance',
			'home.dashboard_widgets.total_balance_summary.description' => 'Your overall balance with currency conversion.',
			'home.dashboard_widgets.account_carousel.name' => 'My accounts',
			'home.dashboard_widgets.account_carousel.description' => 'Quick access to each of your accounts.',
			'home.dashboard_widgets.account_carousel.list' => 'List',
			'home.dashboard_widgets.account_carousel.carousel' => 'Carousel',
			'home.dashboard_widgets.income_expense_period.name' => 'Income & expenses',
			'home.dashboard_widgets.income_expense_period.description' => 'Net income and expenses for the active period.',
			'home.dashboard_widgets.recent_transactions.name' => 'Recent transactions',
			'home.dashboard_widgets.recent_transactions.description' => 'The latest movements across your accounts.',
			'home.dashboard_widgets.exchange_rate_card.name' => 'Exchange rates',
			'home.dashboard_widgets.exchange_rate_card.description' => 'USD ↔ VES rates from BCV and Paralelo.',
			'home.dashboard_widgets.exchange_rate_card.pivot_label' => 'Show rates in',
			'home.dashboard_widgets.exchange_rate_card.pivot_auto' => 'Automatic',
			'home.dashboard_widgets.exchange_rate_card.pivot_help' => '1 unit of each currency = N units of the chosen currency.',
			'home.dashboard_widgets.exchange_rate_card.configure' => 'Set up currencies',
			'home.dashboard_widgets.exchange_rate_card.shown' => 'Shown',
			'home.dashboard_widgets.exchange_rate_card.none_shown' => 'No currencies selected.',
			'home.dashboard_widgets.exchange_rate_card.add_currency' => 'Add currency',
			'home.dashboard_widgets.exchange_rate_card.all_used' => 'All the currencies are already shown.',
			'home.dashboard_widgets.quick_use.name' => 'Quick actions',
			'home.dashboard_widgets.quick_use.description' => 'One-tap shortcuts you choose.',
			'home.dashboard_widgets.quick_use.configure' => 'Set up shortcuts',
			'home.dashboard_widgets.quick_use.shown' => 'Shown',
			'home.dashboard_widgets.quick_use.hidden' => 'Hidden',
			'home.dashboard_widgets.quick_use.none_shown' => 'Add shortcuts from the "Hidden" tab.',
			'home.dashboard_widgets.quick_use.all_used' => 'All the shortcuts are already in use.',
			'home.dashboard_widgets.quick_use.toggles' => 'Switches',
			'home.dashboard_widgets.quick_use.navigation' => 'Shortcuts',
			'home.dashboard_widgets.quick_use.quick_actions' => 'Quick actions',
			'home.dashboard_widgets.pending_imports_alert.name' => 'Pending imports',
			'home.dashboard_widgets.pending_imports_alert.description' => 'Movements waiting for your review.',
			'home.dashboard_widgets.pending_imports_alert.to_review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} transaction to review', other: '${n} transactions to review', ), 
			'home.dashboard_widgets.pending_imports_alert.tap_to_confirm' => 'Captured automatically · tap to confirm',
			'home.dashboard_widgets.pending_imports_alert.hidden_placeholder' => 'It will appear when you have transactions to review',
			'home.dashboard_widgets.empty_placeholder' => 'This widget will appear when it has data',
			'home.quick_actions.toggle_private_mode' => 'Private mode',
			'home.quick_actions.toggle_hidden_mode' => 'Hidden mode',
			'home.quick_actions.toggle_preferred_currency' => 'Currency',
			'home.quick_actions.go_to_settings' => 'Settings',
			'home.quick_actions.new_expense_transaction' => 'New expense',
			'home.quick_actions.new_income_transaction' => 'New income',
			'home.quick_actions.new_transfer_transaction' => 'Transfer',
			'home.quick_actions.go_to_budgets' => 'Budgets',
			'home.quick_actions.go_to_reports' => 'Reports',
			'home.quick_actions.open_transactions' => 'Transactions',
			'home.quick_actions.open_exchange_rates' => 'Exchange rates',
			'home.quick_actions.go_to_calculator' => 'Calculator',
			'home.thanks_for_trusting' => 'Thanks for trusting us ❤️',
			'home.periods.week' => '1W',
			'home.periods.month' => '1M',
			'home.periods.half_year' => '6M',
			'home.periods.year' => '1Y',
			'home.periods.max' => 'MAX',
			'home.periods.other' => 'Other period',
			'home.vs_previous' => 'vs prev.',
			'home.balance_history' => 'Balance history',
			'home.hello_afternoon' => 'Good afternoon,',
			'calculator.title' => 'Calculator',
			'calculator.settings_subtitle' => 'Quick converter USD/EUR/USDT to VES',
			'calculator.swap.a11y' => 'Invert conversion',
			'calculator.keypad.a11y.digit_n' => ({required Object n}) => 'Digit ${n}',
			'calculator.keypad.a11y.decimal' => 'Decimal separator',
			'calculator.keypad.a11y.backspace' => 'Delete',
			'calculator.keypad.a11y.clear' => 'Clear',
			'calculator.keypad.a11y.plus' => 'Add',
			'calculator.keypad.a11y.minus' => 'Subtract',
			'calculator.keypad.a11y.equals' => 'Equals',
			'calculator.source.bcv' => 'BCV',
			'calculator.source.paralelo' => 'Parallel',
			'calculator.source.promedio' => 'Average',
			'calculator.source.manual' => 'Manual',
			'calculator.source.usdt_label' => 'Parallel (USDT)',
			'calculator.source.updated_ago' => ({required Object minutes}) => '${minutes} min ago',
			'calculator.source.updated_just_now' => 'just now',
			'calculator.source.updated_unknown' => '—',
			'calculator.source.a11y_label' => ({required Object source, required Object age}) => 'Rate source: ${source}, updated ${age}',
			'calculator.manual.field_hint' => ({required Object currency}) => 'Rate per 1 ${currency}',
			'calculator.manual.field_label' => 'Manual rate',
			'calculator.manual.field_invalid' => 'Enter a value greater than 0',
			'calculator.manual.save_link' => 'Save as manual rate',
			'calculator.warn.no_rate' => 'No cached rate. Use manual mode or connect to the internet.',
			'calculator.warn.no_pair_rate' => ({required Object from, required Object to}) => 'There is no rate between ${from} and ${to}. Manual mode only converts bolivars.',
			'calculator.refresh.a11y' => 'Refresh rates',
			'calculator.refresh.error' => 'Could not update rates. Showing cached values.',
			'calculator.share.action_a11y' => 'Share conversion',
			'calculator.share.footer' => 'Generated with NITIDO',
			'calculator.share.subject' => 'FX conversion',
			'calculator.share.equals_separator' => '=',
			'calculator.rate_explicit.format' => ({required Object from, required Object to, required Object amount}) => '${from} 1 = ${to} ${amount}',
			'calculator.rate_explicit.timestamp_long' => ({required Object date}) => 'Updated ${date}',
			'calculator.rate_explicit.timestamp_unknown' => 'No rate available',
			'calculator.rate_explicit.timestamp_manual' => 'Manual rate',
			'calculator.copy.tooltip' => 'Copy',
			'calculator.copy.a11y' => 'Copy amount',
			'calculator.copy.snackbar' => ({required Object value}) => '${value} copied',
			'financial_health.display' => 'Financial health',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Very good!'; case GenderContext.female: return 'Very good!'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Good'; case GenderContext.female: return 'Good'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Average'; case GenderContext.female: return 'Average'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Fair'; case GenderContext.female: return 'Fair'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Very Bad'; case GenderContext.female: return 'Very Bad'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Insufficient data'; case GenderContext.female: return 'Insufficient data'; } }, 
			'financial_health.review.descr.insufficient_data' => 'It looks like we don\'t have enough expenses to calculate your financial health. Add some expenses/incomes in this period to allow us to help you!',
			'financial_health.review.descr.very_good' => 'Congratulations! Your financial health is tremendous. We hope you continue your good streak and continue learning with NITIDO',
			'financial_health.review.descr.good' => 'Great! Your financial health is good. Visit the analysis tab to see how to save even more!',
			'financial_health.review.descr.normal' => 'Your financial health is more or less in the average of the rest of the population for this period',
			'financial_health.review.descr.bad' => 'It seems that your financial situation is not the best yet. Explore the rest of the charts to learn more about your finances',
			'financial_health.review.descr.very_bad' => 'Hmm, your financial health is far below what it should be. Explore the rest of the charts to learn more about your finances',
			'financial_health.months_without_income.title' => 'Survival rate',
			'financial_health.months_without_income.subtitle' => 'Given your balance, amount of time you could go without income',
			'financial_health.months_without_income.text_zero' => 'You couldn\'t survive a month without income at this rate of expenses!',
			'financial_health.months_without_income.text_one' => 'You could barely survive approximately a month without income at this rate of expenses!',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'You could survive approximately <b>${n} months</b> without income at this rate of spending.',
			'financial_health.months_without_income.text_infinite' => 'You could survive approximately <b>all your life</b> without income at this rate of spending.',
			'financial_health.months_without_income.suggestion' => 'Remember that it is advisable to always keep this ratio above 5 months at least. If you see that you do not have a sufficient savings cushion, reduce unnecessary expenses.',
			'financial_health.months_without_income.insufficient_data' => 'It looks like we don\'t have enough expenses to calculate how many months you could survive without income. Enter a few transactions and come back here to check your financial health',
			'financial_health.savings_percentage.title' => 'Savings percentage',
			'financial_health.savings_percentage.subtitle' => 'What part of your income is not spent in this period',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Congratulations! You have managed to save <b>${value}%</b> of your income during this period. It seems that you are already an expert, keep up the good work!',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Congratulations, you have managed to save <b>${value}%</b> of your income during this period.',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'You have managed to save <b>${value}%</b> of your income during this period. However, we think you can still do much more!',
			'financial_health.savings_percentage.text.very_bad' => 'Wow, you haven\'t managed to save anything during this period.',
			'financial_health.savings_percentage.suggestion' => 'Remember that it is advisable to save at least 15-20% of what you earn.',
			'stats.title' => 'Statistics',
			'stats.balance' => 'Balance',
			'stats.final_balance' => 'Final balance',
			'stats.balance_by_account' => 'Balance by accounts',
			'stats.balance_by_account_subtitle' => 'Where do I have most of my money?',
			'stats.balance_by_currency' => 'Balance by currency',
			'stats.balance_by_currency_subtitle' => 'How much money do I have in foreign currency?',
			'stats.balance_evolution' => 'Balance trend',
			'stats.balance_evolution_subtitle' => 'Do I have more money than before?',
			'stats.compared_to_previous_period' => 'Compared to the previous period',
			'stats.cash_flow' => 'Cash flow',
			'stats.cash_flow_subtitle' => 'Am I spending less than I earn?',
			'stats.by_periods' => 'By periods',
			'stats.by_categories' => 'By categories',
			'stats.by_tags' => 'By tags',
			'stats.distribution' => 'Distribution',
			'stats.finance_health_resume' => 'Resume',
			'stats.finance_health_breakdown' => 'Breakdown',
			'stats.income' => 'Income',
			'stats.income_total' => 'Total income of the period',
			'stats.income_evolution' => 'Trend by period',
			'stats.income_breakdown' => 'Detailed breakdown',
			'icon_selector.name' => 'Name:',
			'icon_selector.icon' => 'Icon',
			'icon_selector.color' => 'Color',
			'icon_selector.select_icon' => 'Select an icon',
			'icon_selector.select_color' => 'Select a color',
			'icon_selector.custom_color' => 'Custom color',
			'icon_selector.current_color_selection' => 'Current selection',
			'icon_selector.select_account_icon' => 'Identify your account',
			'icon_selector.select_category_icon' => 'Identify your category',
			'icon_selector.scopes.transport' => 'Transport',
			'icon_selector.scopes.money' => 'Money',
			'icon_selector.scopes.food' => 'Food',
			'icon_selector.scopes.medical' => 'Health',
			'icon_selector.scopes.entertainment' => 'Leisure',
			'icon_selector.scopes.technology' => 'Technology',
			'icon_selector.scopes.other' => 'Others',
			'icon_selector.scopes.logos_financial_institutions' => 'Financial institutions',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Transaction', other: 'Transactions', ), 
			'transaction.select' => 'Select a transaction',
			'transaction.create' => 'New transaction',
			'transaction.new_income' => 'New income',
			'transaction.new_expense' => 'New expense',
			'transaction.new_success' => 'Transaction created successfully',
			'transaction.edit' => 'Edit transaction',
			'transaction.edit_success' => 'Transaction edited successfully',
			'transaction.edit_multiple' => 'Edit transactions',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} transactions edited successfully',
			'transaction.duplicate' => 'Clone transaction',
			'transaction.duplicate_short' => 'Clone',
			'transaction.duplicate_warning_message' => 'A transaction identical to this will be created with the same date, do you want to continue?',
			'transaction.duplicate_success' => 'Transaction cloned successfully',
			'transaction.delete' => 'Delete transaction',
			'transaction.delete_warning_message' => 'This action is irreversible. The current balance of your accounts and all your statistics will be recalculated',
			'transaction.delete_success' => 'Transaction deleted correctly',
			'transaction.delete_multiple' => 'Delete transactions',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'This action is irreversible and will remove ${x} transactions. The current balance of your accounts and all your statistics will be recalculated',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} transactions deleted correctly',
			'transaction.details' => 'Movement details',
			'transaction.receipt_attached' => 'Receipt attached',
			'transaction.view_receipt' => 'View receipt',
			'transaction.next_payments.accept' => 'Accept',
			'transaction.next_payments.skip' => 'Skip',
			'transaction.next_payments.skip_success' => 'Successfully skipped transaction',
			'transaction.next_payments.skip_dialog_title' => 'Skip transaction',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'This action is irreversible. We will move the date of the next move to ${date}',
			'transaction.next_payments.accept_today' => 'Accept today',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Accept in required date (${date})',
			'transaction.next_payments.accept_dialog_title' => 'Accept transaction',
			'transaction.next_payments.accept_dialog_msg_single' => 'The new status of the transaction will be null. You can re-edit the status of this transaction whenever you want',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'This action will create a new transaction with date ${date}. You will be able to check the details of this transaction on the transaction page',
			'transaction.next_payments.recurrent_rule_finished' => 'The recurring rule has been completed, there are no more payments to make!',
			'transaction.list.all' => 'All transactions',
			'transaction.list.empty' => 'No transactions found to display here. Add a few transactions in the app and maybe you\'ll have better luck next time.',
			'transaction.list.searcher_placeholder' => 'Search by category, description...',
			'transaction.list.searcher_no_results' => 'No transactions found matching the search criteria',
			'transaction.list.loading' => 'Loading more transactions...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} selected', other: '${n} selected', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} transaction selected', other: '${n} transactions selected', ), 
			'transaction.list.bulk_edit.dates' => 'Edit dates',
			'transaction.list.bulk_edit.categories' => 'Edit categories',
			'transaction.list.bulk_edit.status' => 'Edit statuses',
			'transaction.list.bulk_edit.transfers_skipped' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} transfer has not changed, because the transfers do not have a category', other: '${n} transfers have not changed, because the transfers do not have a category', ), 
			'transaction.list.upcoming' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} upcoming transaction', other: '${n} upcoming transactions', ), 
			'transaction.filters.title' => 'Transaction filters',
			'transaction.filters.from_value' => 'From amount',
			'transaction.filters.to_value' => 'Up to amount',
			'transaction.filters.from_value_def' => ({required Object x}) => 'From ${x}',
			'transaction.filters.to_value_def' => ({required Object x}) => 'Up to ${x}',
			'transaction.filters.from_date_def' => ({required Object date}) => 'From the ${date}',
			'transaction.filters.to_date_def' => ({required Object date}) => 'Up to the ${date}',
			'transaction.filters.reset' => 'Reset filters',
			'transaction.filters.saved.title' => 'Saved filters',
			'transaction.filters.saved.new_title' => 'New Filter',
			'transaction.filters.saved.edit_title' => 'Edit Filter',
			'transaction.filters.saved.name_label' => 'Filter Name',
			'transaction.filters.saved.name_hint' => 'My custom filter',
			'transaction.filters.saved.save_dialog_title' => 'Save Filter',
			'transaction.filters.saved.save_tooltip' => 'Save current filter',
			'transaction.filters.saved.load_tooltip' => 'Load saved filter',
			'transaction.filters.saved.empty_title' => 'No saved filters found',
			'transaction.filters.saved.empty_description' => 'Save filters here to quickly access them later.',
			'transaction.filters.saved.save_success' => 'Filter saved successfully',
			'transaction.filters.saved.delete_success' => 'Filter deleted successfully',
			'transaction.form.validators.zero' => 'The value of a transaction cannot be equal to zero',
			'transaction.form.validators.date_max' => 'The selected date is after the current one. The transaction will be added as pending',
			'transaction.form.validators.date_after_account_creation' => 'You cannot create a transaction whose date is before the creation date of the account it belongs to',
			'transaction.form.validators.negative_transfer' => 'The monetary value of a transfer cannot be negative',
			'transaction.form.validators.transfer_between_same_accounts' => 'The origin and the destination account cannot be the same',
			'transaction.form.validators.category_required' => 'Select a category before saving',
			'transaction.form.title' => 'Transaction title',
			'transaction.form.title_short' => 'Title',
			'transaction.form.value' => 'Value of the transaction',
			'transaction.form.tap_to_see_more' => 'Tap to see more details',
			'transaction.form.no_tags' => '-- No tags --',
			'transaction.form.description' => 'Description',
			'transaction.form.description_info' => 'Tap here to enter a more detailed description about this transaction',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => 'Exchnage rate to ${currency}',
			'transaction.form.exchange_to_preferred_in_date' => 'On transaction date',
			'transaction.form.rate_applied' => 'Applied rate',
			'transaction.receipt_import.entry_gallery' => 'From receipt (gallery)',
			'transaction.receipt_import.entry_camera' => 'From receipt (camera)',
			'transaction.receipt_import.processing_ocr' => 'Processing OCR...',
			'transaction.receipt_import.processing_ai' => 'Processing AI...',
			'transaction.receipt_import.processing_done' => 'Done',
			'transaction.receipt_import.review_title' => 'Review receipt',
			'transaction.receipt_import.review_subtitle' => 'Validate and edit fields before creating the transaction',
			'transaction.receipt_import.review_cta_continue' => 'Continue',
			'transaction.receipt_import.review_cta_retry' => 'Retry',
			'transaction.receipt_import.error.ocr_empty' => 'No text was detected in the image',
			'transaction.receipt_import.error.ai_failed' => 'AI processing failed, local extraction was used',
			'transaction.receipt_import.error.image_corrupt' => 'The image appears to be corrupted',
			'transaction.receipt_import.error.no_amount' => 'Could not detect an amount',
			'transaction.receipt_import.error.ambiguous_currency' => 'Ambiguous currency, please review it before continuing',
			'transaction.receipt_import.error.date_missing' => 'The date could not be read. Please check it.',
			'transaction.receipt_import.error.no_account' => ({required Object currency}) => 'You do not have an account in ${currency}. Choose another one and check the amount.',
			'transaction.receipt_import.error.amount_converted' => ({required Object from, required Object to}) => 'The amount was converted from ${from} to ${to} with the rate of the day. Please check it.',
			'transaction.receipt_import.error.amount_without_rate' => ({required Object from, required Object to}) => 'The amount is in ${from} and it could not be converted to ${to}. Type it before saving.',
			'transaction.receipt_import.field.amount' => 'Amount',
			'transaction.receipt_import.field.currency' => 'Currency',
			'transaction.receipt_import.field.date' => 'Date',
			'transaction.receipt_import.field.type' => 'Type',
			'transaction.receipt_import.field.counterparty' => 'Counterparty',
			'transaction.receipt_import.field.reference' => 'Reference',
			'transaction.receipt_import.original_amount' => ({required Object amount}) => 'Original amount: ${amount}',
			'transaction.reversed.title' => 'Inverse transaction',
			'transaction.reversed.title_short' => 'Inverse tr.',
			'transaction.reversed.description_for_expenses' => 'Despite being an expense transaction, it has a positive amount. These types of transactions can be used to represent the return of a previously recorded expense, such as a refund or having the payment of a debt.',
			'transaction.reversed.description_for_incomes' => 'Despite being an income transaction, it has a negative amount. These types of transactions can be used to void or correct an income that was incorrectly recorded, to reflect a return or refund of money or to record payment of debts.',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Status', other: 'Statuses', ), 
			'transaction.status.display_long' => 'Transaction status',
			'transaction.status.tr_status' => ({required Object status}) => '${status} transaction',
			'transaction.status.none' => 'Stateless',
			'transaction.status.none_descr' => 'Transaction without a specific state',
			'transaction.status.reconciled' => 'Reconciled',
			'transaction.status.reconciled_descr' => 'This transaction has already been validated and corresponds to a real transaction from your bank',
			'transaction.status.unreconciled' => 'Unreconciled',
			'transaction.status.unreconciled_descr' => 'This transaction has not yet been validated and therefore does not yet appear in your real bank accounts. However, it counts for the calculation of balances and statistics in NITIDO',
			'transaction.status.pending' => 'Pending',
			'transaction.status.pending_descr' => 'This transaction is pending and therefore it will not be taken into account when calculating balances and statistics',
			'transaction.status.voided' => 'Voided',
			'transaction.status.voided_descr' => 'Void/cancelled transaction due to payment error or any other reason. It will not be taken into account when calculating balances and statistics',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Transaction type', other: 'Transaction types', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Income', other: 'Incomes', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Expense', other: 'Expenses', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Transfer', other: 'Transfers', ), 
			'attachments.view' => 'View attachment',
			'attachments.remove' => 'Remove attachment',
			'attachments.replace' => 'Replace',
			'attachments.upload_from_gallery' => 'Upload from gallery',
			'attachments.upload_from_camera' => 'Take photo',
			'attachments.empty_state' => 'No attachments',
			'nitido_ai.voice_settings_title' => 'Voice input',
			'nitido_ai.voice_settings_subtitle' => 'Dictate expenses and ask the assistant',
			'nitido_ai.voice_permission_title' => 'Microphone access',
			'nitido_ai.voice_permission_body' => 'NITIDO needs the microphone to transcribe what you dictate and turn it into transactions or questions. Audio is never stored.',
			'nitido_ai.voice_permission_cta' => 'Got it, continue',
			'nitido_ai.voice_permission_denied_title' => 'Microphone permission denied',
			'nitido_ai.voice_permission_denied_body' => 'To dictate or voice-chat, enable the permission in your system settings.',
			'nitido_ai.voice_permission_denied_snackbar' => 'Microphone permission denied',
			'nitido_ai.voice_permission_open_settings' => 'Open settings',
			'nitido_ai.voice_offline_hint' => 'Check your internet connection to use voice dictation.',
			'nitido_ai.voice_stt_unavailable' => 'Speech recognition isn\'t available on this device.',
			'nitido_ai.voice_empty_transcript' => 'I didn\'t hear anything, try again.',
			'nitido_ai.voice_fab_tooltip' => 'Dictate expense',
			'nitido_ai.voice_listening_title' => 'Listening...',
			'nitido_ai.voice_listening_subtitle' => 'Tell me the expense in one phrase.',
			'nitido_ai.voice_listening_hint' => 'E.g. "I spent 20 dollars on lunch"',
			'nitido_ai.voice_error_title' => 'Something went wrong',
			'nitido_ai.voice_error_fallback' => 'Recognition error',
			'nitido_ai.voice_cancel' => 'Cancel',
			'nitido_ai.voice_done' => 'Done',
			'nitido_ai.voice_retry' => 'Retry',
			'nitido_ai.voice_processing' => 'Processing...',
			'nitido_ai.voice_review_title' => 'New voice transaction',
			'nitido_ai.voice_review_tap_to_edit' => 'Tap to edit',
			'nitido_ai.voice_review_account_label' => 'Account',
			'nitido_ai.voice_review_auto_countdown' => ({required Object seconds}) => 'Auto ${seconds}s',
			'nitido_ai.voice_review_save' => 'Save',
			'nitido_ai.voice_review_edit_more' => 'Edit more',
			'nitido_ai.voice_review_description_placeholder' => 'Description',
			'nitido_ai.voice_review_amount_placeholder' => 'Amount',
			'nitido_ai.voice_review_category_placeholder' => 'Category',
			'nitido_ai.voice_review_category_none' => 'No category',
			'nitido_ai.voice_review_date_placeholder' => 'Date',
			'nitido_ai.voice_review_date_today' => 'Today',
			'nitido_ai.voice_review_account_placeholder' => 'Select account',
			'nitido_ai.voice_review_description_hint' => 'What was it for...?',
			'nitido_ai.voice_save_success_auto' => 'Expense saved',
			'nitido_ai.voice_save_success_manual' => 'Done, saved.',
			'nitido_ai.voice_save_undo_label' => 'Undo',
			'nitido_ai.voice_save_undo_success' => 'Deleted',
			'nitido_ai.voice_validation_amount_zero' => 'Add an amount greater than 0 to continue.',
			'nitido_ai.voice_validation_account_missing' => 'Select an account.',
			'nitido_ai.voice_validation_category_missing' => 'Select a category.',
			'nitido_ai.voice_flow_no_proposal' => 'I couldn\'t extract an expense from what you said.',
			'nitido_ai.voice_flow_error_title' => 'I couldn\'t interpret that',
			'nitido_ai.voice_flow_gateway_unavailable_title' => 'AI service unavailable',
			'nitido_ai.voice_flow_gateway_unavailable' => 'The AI service is not available. Please try again in a moment.',
			'nitido_ai.chat_input_hint_default' => 'Ask about your finances...',
			'nitido_ai.chat_input_hint_using_tools' => 'Looking up your data...',
			'nitido_ai.chat_error_generic' => 'I couldn\'t process your question, try again.',
			'nitido_ai.chat_error_loop_cap' => 'I couldn\'t complete the query.',
			'nitido_ai.chat_tool_create_transaction_expense' => 'Create expense',
			'nitido_ai.chat_tool_create_transaction_income' => 'Register income',
			'nitido_ai.chat_tool_create_transfer' => 'Create transfer',
			'nitido_ai.chat_tool_review_subtitle' => 'Check the details before confirming.',
			'nitido_ai.chat_tool_cta_approve' => 'Approve and run',
			'nitido_ai.chat_tool_cta_cancel' => 'Cancel',
			'nitido_ai.chat_tool_field_amount' => 'Amount',
			'nitido_ai.chat_tool_field_description' => 'Description',
			'nitido_ai.chat_tool_field_category' => 'Category',
			'nitido_ai.chat_tool_field_account' => 'Account',
			'nitido_ai.chat_tool_field_date' => 'Date',
			'nitido_ai.chat_tool_field_from_account' => 'From',
			'nitido_ai.chat_tool_field_to_account' => 'To',
			'nitido_ai.chat_tool_field_value_in_destiny' => 'Destination amount',
			'nitido_ai.chat_header' => 'Niti',
			_ => null,
		} ?? switch (path) {
			'nitido_ai.chat_disabled' => 'AI chat is disabled in settings.',
			'nitido_ai.chat_welcome_message' => 'Hi! I\'m Niti 🎯, total clarity for your finances. How can I help today?',
			'nitido_ai.ai_error_missing_key' => 'There is no API key for the active AI provider. Add it in Settings > AI.',
			'nitido_ai.ai_error_wrong_key' => 'The AI provider rejected the API key: it is invalid or does not have permission. Check it in Settings > AI.',
			'nitido_ai.ai_error_quota' => 'The quota of your AI provider is used up, or there were too many requests. Try again later.',
			'nitido_ai.ai_error_timeout' => 'The AI provider took too long to answer. Try again.',
			'nitido_ai.ai_error_network' => 'No connection. Check your internet and try again.',
			'nitido_ai.ai_error_http' => ({required Object status}) => 'The AI provider returned an error (HTTP ${status}).',
			'nitido_ai.chat_saved' => 'What you approved is saved.',
			'nitido_ai.chat_save_failed' => 'Something could not be saved. Check your latest transactions before trying again.',
			'nitido_ai.chat_card_no_rate' => 'No rate: not in the total',
			'nitido_ai.chat_tool_field_said_amount' => 'You said',
			'nitido_ai.chat_tool_field_notes' => 'Notes',
			'nitido_ai.voice_review_converted' => ({required Object said, required Object currency, required Object amount}) => 'You said ${said}, and the account is in ${currency}: ${amount} will be saved.',
			'nitido_ai.voice_review_no_rate' => ({required Object said, required Object currency}) => 'You said ${said}, and there is no rate to convert it to ${currency}. Add the rate, or choose an account in the currency you said.',
			'nitido_ai.budget_prediction_pace' => ({required Object percent}) => 'At your current pace, you will use ${percent}% of the budget.',
			'nitido_ai.budget_prediction_history' => ({required Object percent}) => 'If you keep spending as in the previous periods, you will use ${percent}% of the budget.',
			'nitido_ai.wizard_key_privacy' => 'Your API key is stored encrypted on your device, and it is only sent to the provider you choose.',
			'nitido_ai.wizard_choose_features' => 'Choose what to turn on. You can change it later in Settings.',
			'nitido_ai.wizard_feature_ai' => 'Use the AI',
			'nitido_ai.wizard_feature_ai_hint' => ({required Object provider}) => 'The features that you turn on send to ${provider} the data they need. It includes the voice and the receipts, which can be turned off in Settings.',
			'nitido_ai.wizard_feature_categorization' => 'Automatic categorization',
			'nitido_ai.wizard_feature_categorization_hint' => 'Suggests the category of what you import',
			'nitido_ai.wizard_feature_chat' => 'Finance chat',
			'nitido_ai.wizard_feature_chat_hint' => 'Answers questions about your accounts and expenses',
			'nitido_ai.chat_tool_field_status' => 'Status',
			'nitido_ai.chat_tool_pending' => 'Pending: it will not change your balance until you confirm it.',
			'nitido_ai.ai_error_insecure_address' => 'The address of the server has to start with https://.',
			'transfer.display' => 'Transfer',
			'transfer.transfers' => 'Transfers',
			'transfer.transfer_to' => ({required Object account}) => 'Transfer to ${account}',
			'transfer.create' => 'New Transfer',
			'transfer.need_two_accounts_warning_header' => 'Ops!',
			'transfer.need_two_accounts_warning_message' => 'At least two accounts are needed to perform this action. If you need to adjust or edit the current balance of this account, click the edit button',
			'transfer.form.from' => 'Origin account',
			'transfer.form.to' => 'Destination account',
			'transfer.form.received_amount' => 'Received',
			'transfer.form.value_in_destiny.title' => 'Amount transferred at destination',
			'transfer.form.value_in_destiny.required' => 'Enter how much money reaches the destination account',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => '${amount} to target account',
			'recurrent_transactions.title' => 'Recurrent transactions',
			'recurrent_transactions.title_short' => 'Rec. transactions',
			'recurrent_transactions.empty' => 'It looks like you don\'t have any recurring transactions. Create a monthly, yearly, or weekly recurring transaction and it will appear here',
			'recurrent_transactions.total_expense_title' => 'Total expense per period',
			'recurrent_transactions.total_expense_descr' => '* Without the transfers between accounts, and without considering the start and end date of each recurrence',
			'recurrent_transactions.details.title' => 'Recurrent transaction',
			'recurrent_transactions.details.descr' => 'The next moves for this transaction are shown below. You can accept the first move or skip this move',
			'recurrent_transactions.details.last_payment_info' => 'This movement is the last of the recurring rule, so this rule will be automatically deleted when confirming this action',
			'recurrent_transactions.details.delete_header' => 'Delete recurring transaction',
			'recurrent_transactions.details.delete_message' => 'This action is irreversible and will not affect transactions you have already confirmed/paid for',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => 'Delayed by ${x}d',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'In ${n} day', other: 'In ${n} days', ), 
			'recurrent_transactions.all' => 'All',
			'recurrent_transactions.total_income_title' => 'Total income per period',
			'recurrent_transactions.total_balance_title' => 'Balance per period',
			'account.details' => 'Account details',
			'account.date' => 'Opening date',
			'account.close_date' => 'Closing date',
			'account.reopen' => 'Re-open account',
			'account.reopen_short' => 'Re-open',
			'account.reopen_descr' => 'Are you sure you want to reopen this account?',
			'account.balance' => 'Account balance',
			'account.n_transactions' => 'Number of transactions',
			'account.add_money' => 'Add money',
			'account.withdraw_money' => 'Withdraw money',
			'account.no_accounts' => 'No accounts found to display here. Add an account by clicking the \'+\' button at the bottom',
			'account.types.title' => 'Account type',
			'account.types.warning' => 'Once the type of account has been chosen, it cannot be changed in the future',
			'account.types.normal' => 'Normal account',
			'account.types.normal_descr' => 'Useful to record your day-to-day finances. It is the most common account, it allows you to add expenses, income...',
			'account.types.saving' => 'Savings account',
			'account.types.saving_descr' => 'You will only be able to add and withdraw money from it from other accounts. Perfect to start saving money',
			'account.types.to_saving' => 'Change it to a savings account?',
			'account.types.to_saving_descr' => 'The transactions that it already has will be kept. You will not be able to choose it anymore when adding an income or an expense by hand, and the Hidden Mode will hide it.',
			'account.form.name' => 'Account name',
			'account.form.name_placeholder' => 'Ex: Savings account',
			'account.form.notes' => 'Notes',
			'account.form.notes_placeholder' => 'Type some notes/description about this account',
			'account.form.initial_balance' => 'Initial balance',
			'account.form.current_balance' => 'Current balance',
			'account.form.create' => 'Create account',
			'account.form.edit' => 'Edit account',
			'account.form.currency_not_found_warn' => 'You do not have information on exchange rates for this currency. 1.0 will be used as the default exchange rate. You can modify this in the settings',
			'account.form.already_exists' => 'There is already another one with the same name, please write another',
			'account.form.tr_before_opening_date' => 'There are transactions in this account with a date before the opening date',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.form.tracked_since' => 'Track since',
			'account.form.tracked_since_hint' => 'Optional',
			'account.form.tracked_since_info' => 'Transactions before this date will appear in history but will not affect balance.',
			'account.form.tracked_since_validation_after_closing' => 'Track-since date cannot be later than the account closing date.',
			'account.form.gone' => 'This account no longer exists',
			'account.badge.pre_tracking' => 'Historical',
			'account.badge.pre_tracking_tooltip' => 'Does not affect current balance',
			'account.retroactive.preview_title' => 'Balance impact',
			'account.retroactive.preview_message' => ({required Object current, required Object simulated}) => 'Current balance: ${current} → New balance: ${simulated}',
			'account.retroactive.strong_confirm_hint' => 'Type CONFIRM to proceed',
			'account.retroactive.strong_confirm_mismatch' => 'Text does not match. Change canceled.',
			'account.retroactive.accept' => 'Accept',
			'account.retroactive.cancel' => 'Cancel',
			'account.retroactive.new_visible_rows' => ({required Object n}) => '${n} transactions will start to count for the balance.',
			'account.delete.warning_header' => 'Delete account?',
			'account.delete.warning_text' => 'This action will delete this account and all its transactions',
			'account.delete.success' => 'Account deleted successfully',
			'account.close.title' => 'Close account',
			'account.close.title_short' => 'Close',
			'account.close.warn' => 'This account will no longer appear in certain listings and you will not be able to create transactions in it with a date later than the one specified below. This action does not affect any transactions or balance, and you can also reopen this account at any time. ',
			'account.close.should_have_zero_balance' => 'You must have a current balance of 0 in this account to close it. Please edit the account before continuing',
			'account.close.should_have_no_transactions' => 'This account has transactions after the specified close date. Delete them or edit the account close date before continuing',
			'account.close.success' => 'Account closed successfully',
			'account.close.unarchive_succes' => 'Account successfully re-opened',
			'account.select.one' => 'Select an account',
			'account.select.all' => 'All accounts',
			'account.select.multiple' => 'Select accounts',
			'account.balance_correction.binance_title' => 'Adjust to the Binance balance',
			'account.balance_correction.binance_body' => 'Today\'s balance of your Binance account will be the one that Binance says, saved as a balance correction. The balances of before and your transactions do not change.',
			'account.balance_correction.binance_confirm' => 'Adjust',
			'account.balance_correction.binance_done' => 'Binance balance adjusted',
			'account.balance_correction.binance_failed' => 'It could not be adjusted. Check the connection and that you have an account called Binance in USD.',
			'account.balance_correction.title' => 'Correct balance',
			'account.balance_correction.app_balance' => 'Balance in the app',
			'account.balance_correction.real_balance' => 'Real balance now',
			'account.balance_correction.difference' => 'Difference',
			'account.balance_correction.info' => 'Everything before this moment is included in it: confirming it later will not change the balance.',
			'account.balance_correction.pending' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'This account has ${n} movement to confirm.', other: 'This account has ${n} movements to confirm.', ), 
			'account.balance_correction.saved' => 'Balance corrected',
			'account.balance_correction.followed' => 'Binance keeps the balance of this account.',
			'account.balance_correction.update_from_binance' => 'Update from Binance',
			'account.balance_correction.last' => 'Last balance correction',
			'account.balance_correction.remove' => 'Remove the correction',
			'account.balance_correction.remove_descr' => 'The balance will be worked out again without it, with what is written in the app.',
			'account.balance_correction.currency_locked' => 'An account with corrected balances cannot change its currency. Remove the corrections first.',
			'account.balance_correction.opening_after' => 'The opening date cannot be after a balance correction.',
			'account.balance_correction.closing_before' => 'The closing date cannot be before the last balance correction.',
			'account.balance_correction.included' => ({required Object accounts}) => 'Already in the corrected balance of ${accounts}: it will not change it.',
			'account.balance_correction.batch_included' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} of them does not change the balance: it is already in the corrected one.', other: '${n} of them do not change the balance: they are already in the corrected one.', ), 
			'account.balance_correction.accept_today' => 'This payment was due before you corrected the balance. If you had already paid it, it is included: accept it with its due date, as with today\'s it would count twice.',
			'currencies.currency_converter' => 'Currency converter',
			'currencies.currency' => 'Currency',
			'currencies.currency_settings' => 'Currency settings',
			'currencies.currency_manager' => 'Currency manager',
			'currencies.currency_manager_descr' => 'Configure your currency and its exchange rates with others',
			'currencies.preferred_currency' => 'Preferred/base currency',
			'currencies.tap_to_change_preferred_currency' => 'Tap to change',
			'currencies.change_preferred_currency_title' => 'Change preferred currency',
			'currencies.change_preferred_currency_msg' => 'All stats and budgets will be displayed in this currency from now on. Accounts and transactions will keep the currency they had. Do you wish to continue?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'The currency cannot be equal to the user currency',
			'currencies.exchange_rate_form.override_existing_warn' => 'An exchange rate for this currency in this date already exists. If you continue, the previous one will be overwritten',
			'currencies.exchange_rate_form.specify_a_currency' => 'Please specify a currency',
			'currencies.exchange_rate_form.last_known' => ({required Object rate}) => 'Last rate: ${rate}',
			'currencies.exchange_rate_form.unusual_rate_warn' => ({required Object rate}) => 'It is very different from the last rate (${rate}). Check that it is not the other way around',
			'currencies.exchange_rate_form.swap_currencies' => 'Type it the other way around',
			'currencies.exchange_rate_form.missing_base_rate' => ({required Object currency}) => 'Add first how much 1 USD is worth in ${currency}',
			'currencies.exchange_rate_form.add' => 'Add exchange rate',
			'currencies.exchange_rate_form.add_success' => 'Exchange rate added successfully',
			'currencies.exchange_rate_form.edit' => 'Edit exchange rate',
			'currencies.exchange_rate_form.edit_success' => 'Exchange rate edited successfully',
			'currencies.exchange_rate_form.remove_all' => 'Delete all exchange rates',
			'currencies.exchange_rate_form.remove_all_warning' => 'This action is irreversible and will delete all exchange rates for this currency',
			'currencies.exchange_rate_refresh.title' => 'Update rates',
			'currencies.exchange_rate_refresh.descr' => 'Official and parallel ones of the bolivar, and the ones of your other currencies',
			'currencies.exchange_rate_refresh.updating' => 'Updating rates…',
			'currencies.exchange_rate_refresh.success' => 'Rates updated',
			'currencies.exchange_rate_refresh.partial' => ({required Object currencies}) => 'Not all the rates of ${currencies} could be updated',
			'currencies.exchange_rate_refresh.error' => 'The rates could not be updated. Check your connection',
			'currencies.exchange_rate_refresh.unavailable' => ({required Object currencies}) => 'There is no automatic rate for ${currencies}. Add it by hand',
			'currencies.types.display' => 'Currency type',
			'currencies.types.fiat' => 'FIAT',
			'currencies.types.crypto' => 'Cryptocurrency',
			'currencies.types.other' => 'Other',
			'currencies.currency_form.name' => 'Display Name',
			'currencies.currency_form.code' => 'Currency Code',
			'currencies.currency_form.symbol' => 'Symbol',
			'currencies.currency_form.decimal_digits' => 'Decimal Digits',
			'currencies.currency_form.create' => 'Create currency',
			'currencies.currency_form.create_success' => 'Currency created successfully',
			'currencies.currency_form.edit' => 'Edit currency',
			'currencies.currency_form.edit_success' => 'Currency edited successfully',
			'currencies.currency_form.delete' => 'Delete currency',
			'currencies.currency_form.delete_success' => 'Currency deleted successfully',
			'currencies.currency_form.already_exists' => 'A currency with this code already exists. You may want to edit it',
			'currencies.currency_form.delete_warning' => 'Its exchange rates will be deleted too. This action is irreversible.',
			'currencies.currency_form.in_use' => 'This currency is in use',
			'currencies.currency_form.in_use_descr' => 'If it were deleted, everything that uses it would be lost too. First change the currency of your accounts and debts, or delete them.',
			'currencies.currency_form.in_use_accounts' => ({required Object names}) => 'Accounts: ${names}',
			'currencies.currency_form.in_use_debts' => ({required Object names}) => 'Debts: ${names}',
			'currencies.currency_form.in_use_display' => 'It is also one of the currencies in which the app displays your totals.',
			'currencies.delete_all_success' => 'Deleted exchange rates successfully',
			'currencies.historical' => 'Historical rates',
			'currencies.historical_empty' => 'No historical exchange rates found for this currency',
			'currencies.exchange_rate' => 'Exchange rate',
			'currencies.exchange_rates' => 'Exchange rates',
			'currencies.exchange_rate_not_available' => 'Rate not available',
			'currencies.min_exchange_rate' => 'Minimum exchange rate',
			'currencies.max_exchange_rate' => 'Maximum exchange rate',
			'currencies.empty' => 'Add exchange rates here so that if you have accounts in currencies other than your base currency our charts are more accurate',
			'currencies.select_a_currency' => 'Select a currency',
			'currencies.search' => 'Search by name or by currency code',
			'currencies.missing_rates_hint' => ({required Object currencies}) => 'No exchange rate for ${currencies}: that money is not in the total. Tap to add it',
			'currencies.missing_rate' => ({required Object currencies}) => 'There is no exchange rate for: ${currencies}',
			'currencies.average_short' => 'Avg.',
			'currencies.mode.title' => 'Currency mode',
			'currencies.mode.descr' => 'Changes how the totals are shown on the dashboard. Your accounts and transactions are not modified.',
			'currencies.mode.single_usd' => 'USD only',
			'currencies.mode.single_usd_descr' => 'Totals in USD.',
			'currencies.mode.single_bs' => 'Bs only',
			'currencies.mode.single_bs_descr' => 'Totals in Bs.',
			'currencies.mode.single_currency' => ({required Object currency}) => '${currency} only',
			'currencies.mode.single_other' => 'Another currency only',
			'currencies.mode.single_other_current' => ({required Object currency}) => 'Current currency: ${currency}. Tap to change.',
			'currencies.mode.single_other_descr' => 'Choose any currency of the catalog.',
			'currencies.mode.dual' => 'Dual',
			'currencies.mode.dual_descr' => 'Two currencies at once. USD/Bs by default.',
			'currencies.mode.dual_pair' => ({required Object primary, required Object secondary}) => 'Dual (${primary} / ${secondary})',
			'currencies.mode.pair' => 'Currencies of the pair',
			'currencies.mode.primary' => 'Main',
			'currencies.mode.secondary' => 'Secondary',
			'currencies.mode.updated_usd' => 'Mode updated: USD only.',
			'currencies.mode.updated_bs' => 'Mode updated: Bs only.',
			'currencies.mode.updated_other' => 'Mode updated: a single currency.',
			'currencies.mode.updated_dual' => 'Mode updated: Dual.',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Label', other: 'Tags', ), 
			'tags.form.name' => 'Tag name',
			'tags.form.description' => 'Description',
			'tags.select.title' => 'Select tags',
			'tags.select.all' => 'All the tags',
			'tags.empty_list' => 'You haven\'t created any tags yet. Tags and categories are a great way to categorize your movements',
			'tags.without_tags' => 'Without tags',
			'tags.add' => 'Add tag',
			'tags.create' => 'Create label',
			'tags.create_success' => 'Label created successfully',
			'tags.already_exists' => 'This tag name already exists. You may want to edit it',
			'tags.edit' => 'Edit tag',
			'tags.edit_success' => 'Tag edited successfully',
			'tags.delete_success' => 'Category deleted successfully',
			'tags.delete_warning_header' => 'Delete tag?',
			'tags.delete_warning_message' => 'This action will not delete transactions that have this tag.',
			'categories.unknown' => 'Unknown category',
			'categories.create' => 'Create category',
			'categories.create_success' => 'Category created correctly',
			'categories.new_category' => 'New category',
			'categories.already_exists' => 'The name of this category already exists. Maybe you want to edit it',
			'categories.edit' => 'Edit category',
			'categories.edit_success' => 'Category edited correctly',
			'categories.name' => 'Category name',
			'categories.type' => 'Category type',
			'categories.both_types' => 'Both types',
			'categories.subcategories' => 'Subcategories',
			'categories.subcategories_add' => 'Add subcategory',
			'categories.make_parent' => 'Make to category',
			'categories.make_child' => 'Make a subcategory',
			'categories.make_child_warning1' => ({required Object destiny}) => 'This category and its subcategories will become subcategories of <b>${destiny}</b>.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'Their transactions <b>(${x})</b> will be moved to the new subcategories created within the <b>${destiny}</b> category.',
			'categories.make_child_success' => 'Subcategories created successfully',
			'categories.merge' => 'Merge with another category',
			'categories.merge_warning1' => ({required Object x, required Object from, required Object destiny}) => 'All transactions (${x}) associated with the category <b>${from}</b> will be moved to the category <b>${destiny}</b>',
			'categories.merge_warning2' => ({required Object from}) => 'The category <b>${from}</b> will be irreversibly deleted.',
			'categories.merge_success' => 'Category merged successfully',
			'categories.delete_success' => 'Category deleted correctly',
			'categories.delete_warning_header' => 'Delete category?',
			'categories.delete_warning_message' => ({required Object x}) => 'This action will irreversibly delete all transactions <b>(${x})</b> related to this category.',
			'categories.select.title' => 'Select categories',
			'categories.select.select_one' => 'Select a category',
			'categories.select.select_subcategory' => 'Choose a subcategory',
			'categories.select.without_subcategory' => 'Without subcategory',
			'categories.select.all' => 'All categories',
			'categories.select.all_short' => 'All',
			'categories.merge_subcategories' => ({required Object destiny}) => 'Its subcategories will be kept, inside <b>${destiny}</b>.',
			'budgets.title' => 'Budgets',
			'budgets.status' => 'Budget status',
			'budgets.repeated' => 'Recurring',
			'budgets.one_time' => 'Once',
			'budgets.actives' => 'Actives',
			'budgets.from_budgeted' => 'left of ',
			'budgets.days_left' => 'days left',
			'budgets.days_to_start' => 'days to start',
			'budgets.since_expiration' => 'days since expiration',
			'budgets.no_budgets' => 'There seem to be no budgets to display in this section. Start by creating a budget by clicking the button below',
			'budgets.delete' => 'Delete budget',
			'budgets.delete_warning' => 'This action is irreversible. Categories and transactions referring to this quote will not be deleted',
			'budgets.form.title' => 'Add a budget',
			'budgets.form.name' => 'Budget name',
			'budgets.form.value' => 'Limit quantity',
			'budgets.form.create' => 'Add budget',
			'budgets.form.create_success' => 'Budget created successfully',
			'budgets.form.edit' => 'Edit budget',
			'budgets.form.edit_success' => 'Budget edited successfully',
			'budgets.form.negative_warn' => 'The budgets can not have a negative amount',
			'budgets.details.title' => 'Budget Details',
			'budgets.details.statistics' => 'Statistics',
			'budgets.details.budget_value' => 'Budgeted',
			'budgets.details.expend_evolution' => 'Expenditure evolution',
			'budgets.details.no_transactions' => 'It seems that you have not made any expenses related to this budget',
			'budgets.target_timeline_statuses.active' => 'Active budget',
			'budgets.target_timeline_statuses.past' => 'Finished budget',
			'budgets.target_timeline_statuses.future' => 'Future budget',
			'budgets.progress.labels.active_on_track' => 'On track',
			'budgets.progress.labels.active_overspending' => 'Overspending',
			'budgets.progress.labels.active_indeterminate' => 'Active',
			'budgets.progress.labels.success' => 'Achieved',
			'budgets.progress.labels.fail' => 'Budget exceeded',
			'budgets.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'You can spend ${dailyAmount} per day. Days left: ${remainingDays}',
			'budgets.progress.description.active_overspending' => ({required Object dailyAmount, required Object remainingDays}) => 'To get back on track, you should limit your spending to ${dailyAmount} per day. Days left: ${remainingDays}',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'You have ${amount} left to spend.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'You have already exceeded your budget limit by ${amount}. If you don\'t find any incomes for this budget, you should stop spending for the rest of its period',
			'budgets.progress.description.success' => 'Great job! This budget has already finish successfully. Keep creating budgets to manage your expenses',
			'budgets.progress.description.fail' => ({required Object amount}) => 'You exceeded the budget by ${amount}. Try to be more careful next time!',
			'budgets.starts_in_days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day to start', other: '${n} days to start', ), 
			'budgets.expired_days_ago' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day since expiration', other: '${n} days since expiration', ), 
			'goals.title' => 'Goals',
			'goals.status' => 'Goal status',
			'goals.type.display' => 'Goal Type',
			'goals.type.income.title' => 'Savings Goal',
			'goals.type.income.descr' => 'Ideal for saving money. You succeed when the balance goes above your target. If you choose accounts, their transfers and expenses count too; if you filter by category, only the income does.',
			'goals.type.expense.title' => 'Spending Goal',
			'goals.type.expense.descr' => 'Track how much you spend and aim to reach a target amount. Works good for donations, charity, leisure spending...',
			'goals.empty_title' => 'No goals found',
			'goals.empty_description' => 'Create a new goal to start tracking your savings!',
			'goals.delete' => 'Delete goal',
			'goals.delete_warning' => 'This action is irreversible. Categories and transactions referring to this goal will not be deleted',
			'goals.form.new_title' => 'New Goal',
			'goals.form.edit_title' => 'Edit Goal',
			'goals.form.target_amount' => 'Target Amount',
			'goals.form.initial_amount' => 'Initial Amount',
			'goals.form.name' => 'Name',
			'goals.form.name_hint' => 'My Saving Goal',
			'goals.form.create_success' => 'Goal created successfully',
			'goals.form.edit_success' => 'Goal edited successfully',
			'goals.form.negative_warn' => 'The goal amount cannot be negative',
			'goals.details.title' => 'Goal Details',
			'goals.details.statistics' => 'Statistics',
			'goals.details.goal_value' => 'Goal Target',
			'goals.details.evolution' => 'Evolution',
			'goals.details.no_transactions' => 'It seems that you have not made any transactions related to this goal',
			'goals.target_timeline_statuses.active' => 'Active goal',
			'goals.target_timeline_statuses.past' => 'Finished goal',
			'goals.target_timeline_statuses.future' => 'Future goal',
			'goals.progress.labels.active_on_track' => 'On track',
			'goals.progress.labels.active_behind_schedule' => 'Behind schedule',
			'goals.progress.labels.active_indeterminate' => 'Active',
			'goals.progress.labels.success' => 'Goal reached',
			'goals.progress.labels.fail' => 'Goal failed',
			'goals.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'You are on track to reach your goal! You have to save ${dailyAmount} per day. Days left: ${remainingDays}',
			'goals.progress.description.active_behind_schedule' => ({required Object dailyAmount, required Object remainingDays}) => 'You are behind schedule. You have to save ${dailyAmount} per day to reach your goal. Days left: ${remainingDays}',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'You need ${amount} more to reach your goal.',
			'goals.progress.description.success' => 'Congratulations! You reached your goal.',
			'goals.progress.description.fail' => ({required Object amount}) => 'You missed your goal by ${amount}.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Debt', other: 'Debts', ), 
			'debts.form.name' => 'Debt name',
			'debts.form.initial_amount' => 'Initial amount',
			'debts.form.total_amount' => 'Total amount',
			'debts.form.step_initial_value' => 'Initial value',
			'debts.form.step_details' => 'Details',
			'debts.form.from_transaction.title' => 'From a transaction',
			'debts.form.from_transaction.tap_to_select' => 'Tap to select a transaction',
			'debts.form.from_amount.title' => 'From an initial amount',
			'debts.form.from_amount.description' => 'This amount will not be taken into account for statistics as an expense/income. It will be used to calculate balances and net worth',
			'debts.direction.lent' => 'Lent',
			'debts.direction.borrowed' => 'Borrowed',
			'debts.status.active' => 'Active',
			'debts.status.close' => 'Closed',
			'debts.details.collected_amount' => 'Collected amount',
			'debts.details.remaining' => 'Remaining',
			'debts.details.no_deadline' => 'No deadline',
			'debts.details.in_days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'In ${n} day', other: 'In ${n} days', ), 
			'debts.details.due_today' => 'Due today',
			'debts.details.days_ago' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'debts.details.overdue_by' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Overdue by ${n} day', other: 'Overdue by ${n} days', ), 
			'debts.details.per_day' => '/ day',
			'debts.details.no_transactions' => 'No transactions found for this debt',
			'debts.empty.no_debts_active' => 'No active debts found. Start by creating a new debt by clicking the button below',
			'debts.empty.no_debts_closed' => 'No closed debts found. A debt is closed when you have collected all the money from it or you have paid all the money you owed.',
			'debts.actions.edit.title' => 'Edit debt',
			'debts.actions.edit.success' => 'Debt edited successfully',
			'debts.actions.delete.warning_header' => 'Delete this debt?',
			'debts.actions.delete.warning_text' => 'This action cannot be undone. Linked transactions will not be deleted but will no longer be associated with this debt.',
			'debts.actions.add_register.title' => 'Add movement',
			'debts.actions.add_register.success' => 'Movement added successfully',
			'debts.actions.add_register.fab_label' => 'Add register',
			'debts.actions.add_register.modal_title' => 'Add register to this debt',
			'debts.actions.add_register.modal_subtitle' => 'Choose one of the following options to link a transaction to this debt',
			'debts.actions.link_transaction.title' => 'Link existing transaction',
			'debts.actions.link_transaction.description' => 'Choose an existing record to link it to this debt',
			'debts.actions.link_transaction.success' => 'Transaction linked to debt',
			'debts.actions.link_transaction.creating' => ({required Object name}) => 'You are creating a transaction linked to the debt ${name}',
			'debts.actions.unlink_transaction.title' => 'Unlink from debt',
			'debts.actions.unlink_transaction.warning_text' => 'This transaction will no longer be associated with this debt.',
			'debts.actions.unlink_transaction.success' => 'Transaction unlinked from debt',
			'debts.actions.new_transaction.title' => 'Add new transaction',
			'debts.actions.new_transaction.description' => 'Manually add or reduce the debt by creating a new transaction linked to this debt',
			'debts.actions.create.title' => 'Create debt',
			'debts.actions.create.success' => 'Debt created successfully',
			'target_timeline_statuses.active' => 'Active',
			'target_timeline_statuses.past' => 'Finished',
			'target_timeline_statuses.future' => 'Future',
			'backup.no_file_selected' => 'No file selected',
			'backup.no_directory_selected' => 'No directory selected',
			'backup.export.title' => 'Export your data',
			'backup.export.title_short' => 'Export',
			'backup.export.type_of_export' => 'Type of export',
			'backup.export.other_options' => 'Options',
			'backup.export.all' => 'Full backup',
			'backup.export.all_descr' => 'Export all your data (accounts, transactions, budgets, settings, receipt photos...). Import them again at any time so you don\'t lose anything.',
			'backup.export.transactions' => 'Transactions backup',
			'backup.export.transactions_descr' => 'Export your transactions in CSV so you can more easily analyze them in other programs or applications.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '1 transaction to export', other: '${n} transactions to export', ), 
			'backup.export.description' => 'Download your data in different formats',
			'backup.export.send_file' => 'Send file',
			'backup.export.see_folder' => 'See folder',
			'backup.export.success' => ({required Object x}) => 'File saved successfully in ${x}',
			'backup.export.save_failed' => 'It could not be saved in that folder. You can share it to save it somewhere else.',
			'backup.export.error' => 'Error downloading the file. Please contact the developer via ramsesdb.dev@gmail.com',
			'backup.export.dialog_title' => 'Save/Send file',
			'backup.import.title' => 'Import your data',
			'backup.import.title_short' => 'Import',
			'backup.import.restore_backup' => 'Restore Backup',
			'backup.import.restore_backup_descr' => 'Import a previously saved database from NITIDO. This action will replace any current application data with the new data',
			'backup.import.restore_backup_warn_description' => 'When importing a new database, you will lose all data currently saved in the app. It is recommended to make a backup before continuing. Do not upload here any file whose origin you do not know, upload only files that you have previously downloaded from NITIDO',
			'backup.import.restore_backup_warn_title' => 'Overwrite all data',
			'backup.import.select_other_file' => 'Select other file',
			'backup.import.tap_to_select_file' => 'Tap to select a file',
			'backup.import.manual_import.title' => 'Manual import',
			'backup.import.manual_import.descr' => 'Import transactions from a .csv file manually',
			'backup.import.manual_import.default_account' => 'Default account',
			'backup.import.manual_import.remove_default_account' => 'Remove default account',
			'backup.import.manual_import.default_category' => 'Default Category',
			'backup.import.manual_import.select_a_column' => 'Select a column from the .csv',
			'backup.import.manual_import.steps.0' => 'Select your file',
			'backup.import.manual_import.steps.1' => 'Column for quantity',
			'backup.import.manual_import.steps.2' => 'Column for account',
			'backup.import.manual_import.steps.3' => 'Column for category',
			'backup.import.manual_import.steps.4' => 'Column for date',
			'backup.import.manual_import.steps.5' => 'other columns',
			'backup.import.manual_import.steps_descr.0' => 'Select a .csv file from your device. Make sure it has a first row that describes the name of each column',
			'backup.import.manual_import.steps_descr.1' => 'Select the column where the value of each transaction is specified. Use negative values for expenses and positive values for income.',
			'backup.import.manual_import.steps_descr.2' => 'Select the column where the account to which each transaction belongs is specified. You can also select a default account in case we cannot find the account you want. If a default account is not specified, we will create one with the same name ',
			'backup.import.manual_import.steps_descr.3' => 'Specify the column where the transaction category name is located. You must specify a default category so that we assign this category to transactions, in case the category cannot be found',
			'backup.import.manual_import.steps_descr.4' => 'Select the column where the date of each transaction is specified. If not specified, transactions will be created with the current date',
			'backup.import.manual_import.steps_descr.5' => 'Specifies the columns for other optional transaction attributes',
			'backup.import.manual_import.success' => ({required Object x}) => 'Successfully imported ${x} transactions',
			'backup.import.manual_import.currency_column' => 'Column for currency',
			'backup.import.manual_import.currency_column_none' => 'If you do not choose one, the amounts are in the currency of each account',
			'backup.import.manual_import.decimal_separator' => 'Decimal separator',
			'backup.import.manual_import.decimal_separator_point' => 'Point (1,234.56)',
			'backup.import.manual_import.decimal_separator_comma' => 'Comma (1.234,56)',
			'backup.import.manual_import.decimal_separator_ask' => ({required Object x}) => 'We cannot tell if amounts such as ${x} have decimals. Choose it before continuing.',
			'backup.import.manual_import.date_format' => 'Date format',
			'backup.import.manual_import.note_column' => 'Note column',
			'backup.import.manual_import.title_column' => 'Title column',
			'backup.import.manual_import.skipped_duplicates' => ({required Object x}) => '${x} were already in the app and were skipped.',
			'backup.import.manual_import.skipped_transfers' => ({required Object x}) => '${x} transfer rows were skipped because the other account is missing.',
			'backup.import.manual_import.errors.empty' => 'The file has no rows to import',
			'backup.import.manual_import.errors.amount' => ({required Object row, required Object x}) => 'Row ${row}: "${x}" is not a valid amount',
			'backup.import.manual_import.errors.date' => ({required Object row, required Object x, required Object format}) => 'Row ${row}: "${x}" is not a date with the format ${format}',
			'backup.import.manual_import.errors.currency' => ({required Object row, required Object x}) => 'Row ${row}: the currency "${x}" does not exist',
			'backup.import.manual_import.errors.currency_mismatch' => ({required Object row, required Object x, required Object account, required Object y}) => 'Row ${row}: the amount is in ${x}, but the account "${account}" is in ${y}',
			'backup.import.manual_import.errors.nothing_saved' => 'Nothing was imported',
			'backup.import.manual_import.errors.columns' => ({required Object row}) => 'Row ${row} has more columns than the first row. If the amounts have commas (1,234.56), they must be in quotes, or the file must use another separator.',
			'backup.import.manual_import.possible_duplicates.title' => 'Possible repeated movements',
			'backup.import.manual_import.possible_duplicates.descr' => ({required Object x}) => '${x} movements of the file have the same day, account and amount as others that you already have, and the file has no description to tell them apart. What do you want to do with them?',
			'backup.import.manual_import.possible_duplicates.skip' => 'Skip them',
			'backup.import.manual_import.possible_duplicates.import_all' => 'Import them',
			'backup.import.manual_import.more_rows' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '+${n} row', other: '+${n} rows', ), 
			'backup.import.success' => 'Import performed successfully',
			'backup.import.error' => 'Error importing file. Please contact developer via ramsesdb.dev@gmail.com',
			'backup.import.cancelled' => 'Import was cancelled by the user',
			'backup.import.invalid_file' => 'This file is not a Nitido backup, or it is damaged. Your data has not changed.',
			'backup.import.newer_version' => 'This backup was made with a newer version of Nitido. Update the app and try again. Your data has not changed.',
			'backup.import.undo_restore' => 'Undo the last restore',
			'backup.import.undo_restore_descr' => 'Go back to the data you had before restoring a backup',
			'backup.import.undo_restore_warn' => 'The current data will be replaced by the data you had before the last restore. You can undo this too.',
			'backup.import.recover_failed_restore' => 'Recover the data from a failed restore',
			'backup.import.recover_failed_restore_descr' => 'Go back to what you had before a restore that failed',
			'backup.import.recover_failed_restore_warn' => 'The current data will be replaced by the data you had before the restore that failed. You can undo this too.',
			'backup.import.incomplete_title' => 'The latest may be missing',
			'backup.import.incomplete_message' => 'This file may come from a previous version of Nitido, which sometimes left out the last things that you had added. If you still have that data on another phone, update the app there and make a new backup. If you restore this one, check your transactions: you can go back with "Undo the last restore".',
			'backup.import.copy_failed' => 'We could not save a copy of your current data, so nothing was restored. Check the free space of your phone and try again.',
			'backup.import.hidden_mode_lost' => 'The hidden mode was on in this backup, but its PIN is not saved in it. It is off now, so the hidden accounts can be seen.',
			'backup.import.rollback_failed' => 'The backup could not be restored, and your data could not be put back. A copy of it was saved: use "Undo the last restore" to get it back.',
			'backup.import.storage_failed' => 'Nitido could not read or write on your phone, so nothing was restored. Check the free space and try again.',
			'backup.import.sync_on_again' => 'Cloud synchronization is on again, as it was before restoring.',
			'backup.about.title' => 'Information about your database',
			'backup.about.create_date' => 'Creation date',
			'backup.about.modify_date' => 'Last modified',
			'backup.about.last_backup' => 'Last backup',
			'backup.about.size' => 'Size',
			'backup.repair.orphans.title' => 'Delete unused files?',
			'backup.repair.orphans.descr' => 'The photos and files that are not linked to any transaction will be deleted forever. If you restored an old backup, this includes the receipts that you added later.',
			'backup.repair.restored' => ({required Object x}) => '${x} categories created again',
			'backup.repair.nothing_missing' => 'No category was missing',
			'backup.sync.done' => ({required Object uploaded, required Object downloaded}) => 'Synchronized: ${uploaded} uploaded, ${downloaded} downloaded.',
			'backup.sync.skipped' => ({required Object n}) => '${n} items of the cloud could not be saved in this device yet.',
			'backup.sync.rejected' => ({required Object n}) => '${n} items could not be uploaded.',
			'backup.sync.offline' => 'There is no connection. Your changes will be uploaded later.',
			'backup.sync.signed_out' => 'Sign in to synchronize your data.',
			'backup.sync.disabled' => 'The synchronization is turned off.',
			'backup.sync.not_owner' => 'The data of this device belongs to another account, so it was not synchronized.',
			'backup.sync.restored_backup' => 'You have restored a backup. Choose whether to upload it to the cloud or to download what the cloud has.',
			'backup.sync.failed' => 'The synchronization failed. Try again later.',
			'backup.sync.title' => 'Copy in the cloud',
			'backup.sync.upload' => 'Upload to the cloud',
			'backup.sync.upload_descr' => 'Compares everything and uploads what is missing there',
			'backup.sync.upload_confirm' => 'What this device has and the cloud does not will be uploaded. If something changed in both, the most recent change stays.',
			'backup.sync.download' => 'Download from the cloud',
			'backup.sync.download_descr' => 'Brings here what the cloud has',
			'backup.sync.download_confirm' => 'What the cloud has will replace what is different in this device, and what was deleted there will be deleted here too. The changes that you have not uploaded yet are kept.',
			'backup.sync.last' => ({required Object date}) => 'Last synchronization: ${date}',
			'backup.sync.never' => 'Not synchronized yet',
			'backup.sync.pending' => ({required Object n}) => '${n} changes to upload',
			'backup.sync.running' => 'Synchronizing...',
			'backup.sync.sign_in' => 'Sign in',
			'backup.sync.sign_in_descr' => 'Without an account, your data is only in this device. Sign in to have a copy in the cloud.',
			_ => null,
		} ?? switch (path) {
			'backup.sync.turn_on' => 'Turn on the synchronization',
			'backup.sync.turn_on_descr' => 'It is off: your changes are not being uploaded',
			'backup.sync.restored_title' => 'What do we do with the cloud?',
			'backup.sync.restored_message' => 'You have restored a backup, and the cloud has other data. If you keep the backup, whatever is not in it will also be deleted from the cloud and from your other devices. If you use the cloud, what was deleted there will be deleted from this device again, and what is different there will replace what the backup has. What you have changed since restoring is kept.',
			'backup.sync.restored_other_owner' => ({required Object email}) => 'The backup was not from this account. If you keep it, the cloud of ${email} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.',
			'backup.sync.keep_backup' => 'Keep the backup',
			'backup.sync.keep_confirm_title' => 'Delete from the cloud what the backup does not have?',
			'backup.sync.keep_confirm_message' => 'The cloud will be the same as this device: what is not in the backup will be deleted from it and from your other devices. This can not be undone.',
			'backup.sync.keep_confirm' => 'Delete from the cloud',
			'backup.sync.use_cloud' => 'Use the cloud',
			'backup.sync.not_now' => 'Not now',
			'backup.sync.restored_unknown_owner' => ({required Object email}) => 'We do not know which account this backup is from. If you keep it, the cloud of ${email} will be the same as this device, and what is not here will be deleted. If you use the cloud, the backup will be removed from this device.',
			'backup.auto.title' => 'Automatic backups',
			'backup.auto.enabled' => 'On',
			'backup.auto.disabled' => 'Off',
			'backup.auto.descr' => 'Nitido saves copies on its own in a folder of your phone and keeps the latest ones. It checks when you open or leave the app.',
			'backup.auto.warning' => 'The copies are not encrypted and include the Hidden Mode accounts and the receipt photos. Whoever can open the folder, other apps too, can read them.',
			'backup.auto.folder' => 'Folder',
			'backup.auto.no_folder' => 'None',
			'backup.auto.frequency' => 'How often',
			'backup.auto.weekly' => 'Weekly',
			'backup.auto.monthly' => 'Monthly',
			'backup.auto.keep' => 'Copies to keep',
			'backup.auto.keep_descr' => 'The oldest ones are deleted, never those of another phone or from before restoring or deleting the data.',
			'backup.auto.last' => 'Last copy',
			'backup.auto.never' => 'None yet',
			'backup.auto.back_up_now' => 'Back up now',
			'backup.auto.done' => 'Copy saved',
			'backup.auto.channel' => 'Backups',
			'backup.auto.notification_title' => 'The automatic backup failed',
			'backup.auto.notification_body' => 'Open Nitido to check the folder',
			'backup.auto.deletion_notice' => 'Deleting the data of the phone turns the automatic backups off. The copies already in your folder are not deleted.',
			'backup.auto.off_after_restore' => 'Automatic backups were turned off. You can turn them on again in Data > Automatic backups.',
			'backup.auto.errors.folder_unavailable' => 'The folder no longer exists or Nitido can not use it anymore. Choose it again.',
			'backup.auto.errors.incomplete' => 'The copy was not saved completely. Check the free space of your phone.',
			'backup.auto.errors.failed' => 'The copy could not be saved. Try with another folder.',
			'backup.auto.errors.missing_files' => 'Some receipt photos are missing on this phone, so the last copy does not have them. The last copy that had them all is kept.',
			'backup.reminder.title' => 'Back up your data',
			'backup.reminder.descr' => ({required Object x}) => 'You have ${x} or more changes without a backup.',
			'backup.reminder.action' => 'Back up',
			'backup.reminder.later' => 'Later',
			'backup.reminder.failing_title' => 'Check your automatic backups',
			'backup.reminder.review' => 'Check',
			'profile.your_avatar' => 'Your avatar',
			'profile.upload_photo' => 'Upload photo',
			'profile.replace_photo' => 'Replace',
			'profile.your_photo_badge' => 'Your photo',
			'profile.name_label' => 'Your visible name',
			'profile.options_count' => ({required Object count}) => '${count} options',
			'settings.title_long' => 'Settings & Customization',
			'settings.title_short' => 'Settings',
			'settings.description' => 'Theme, Language, Data and more',
			'settings.edit_profile' => 'Edit profile',
			'settings.general.menu_title' => 'General Settings',
			'settings.general.menu_descr' => 'Language, privacy, and more',
			'settings.general.show_all_decimals' => 'Show all decimal places',
			'settings.general.show_all_decimals_descr' => 'Whether to show all decimals places even if there are trailing zeros',
			'settings.general.language.section' => 'Language and texts',
			'settings.general.language.title' => 'App language',
			'settings.general.language.descr' => 'Language in which the texts will be displayed in the app',
			'settings.general.language.help' => 'If you want to collaborate with the translations of this app, you can consult <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>our guide</a>',
			'settings.general.locale.title' => 'Region',
			'settings.general.locale.auto' => 'System',
			'settings.general.locale.descr' => 'Set the format to use for dates, numbers...',
			'settings.general.locale.warn' => 'When changing region the app will update',
			'settings.general.locale.first_day_of_week' => 'First day of week',
			'settings.security.title' => 'Security',
			'settings.security.private_mode_at_launch' => 'Private mode at launch',
			'settings.security.private_mode_at_launch_descr' => 'Launch the app in private mode by default',
			'settings.security.private_mode' => 'Private mode',
			'settings.security.private_mode_descr' => 'Hide all monetary values',
			'settings.security.private_mode_activated' => 'Private mode activated',
			'settings.security.private_mode_deactivated' => 'Private mode disabled',
			'settings.security.biometric.title' => 'Use fingerprint/biometrics',
			'settings.security.biometric.descr' => 'Require authentication when opening the app and when returning to it after 30 seconds',
			'settings.security.biometric.section_title' => 'Biometric lock',
			'settings.security.biometric.reason' => 'Unlock Nitido to access your finances',
			'settings.security.biometric.tap_to_unlock' => 'Tap to unlock',
			'settings.security.biometric.failed' => 'Your identity could not be verified',
			'settings.security.biometric.no_credentials' => 'First set a PIN, a pattern or a fingerprint in the settings of your phone',
			'settings.security.crash_reports' => 'Send crash reports',
			'settings.security.crash_reports_descr' => 'Sends the error and information about your phone to Google (Firebase Crashlytics). The app tries to remove your data from it first.',
			'settings.hidden_mode.title' => 'Hidden Mode',
			'settings.hidden_mode.menu_descr' => 'Hide your savings accounts behind a PIN',
			'settings.hidden_mode.enable' => 'Enable Hidden Mode',
			'settings.hidden_mode.description' => 'When active, your savings accounts and their transactions are hidden from balances, charts and lists. To see the real balance: long-press your profile picture on the home screen and enter your PIN.',
			'settings.hidden_mode.change_pin' => 'Change PIN',
			'settings.hidden_mode.change_pin_descr' => 'Replace your current PIN with a new one',
			'settings.hidden_mode.enabled_badge' => 'Active',
			'settings.hidden_mode.pin.setup_title' => 'Create your PIN',
			'settings.hidden_mode.pin.setup_subtitle' => 'This PIN will unlock your hidden accounts',
			'settings.hidden_mode.pin.confirm_title' => 'Confirm your PIN',
			'settings.hidden_mode.pin.unlock_title' => 'Enter your PIN',
			'settings.hidden_mode.pin.change_old_title' => 'Enter your current PIN',
			'settings.hidden_mode.pin.change_new_title' => 'Create a new PIN',
			'settings.hidden_mode.pin.change_confirm_title' => 'Confirm the new PIN',
			'settings.hidden_mode.pin.disable_title' => 'Confirm your PIN to disable Hidden Mode',
			'settings.hidden_mode.pin.mismatch' => 'PINs do not match',
			'settings.hidden_mode.pin.incorrect' => 'Incorrect PIN',
			'settings.hidden_mode.pin.too_many_attempts' => ({required Object seconds}) => 'Too many attempts. Try again in ${seconds}s',
			'settings.hidden_mode.pin.use_biometric' => 'Use fingerprint',
			'settings.hidden_mode.pin.biometric_reason' => 'Unlock NITIDO',
			'settings.hidden_mode.pin.pin_changed' => 'PIN updated',
			'settings.hidden_mode.pin.unlocked' => 'Full view unlocked',
			'settings.hidden_mode.pin.forgot' => 'I forgot my PIN',
			'settings.hidden_mode.pin.unreadable' => 'The saved PIN could not be read',
			'settings.hidden_mode.hidden_account' => 'This account is hidden',
			'settings.hidden_mode.hidden_accounts' => ({required Object n}) => 'Hidden accounts: ${n}',
			'settings.transactions.menu_title' => 'Transactions',
			'settings.transactions.menu_descr' => 'Configure the behavior of your transactions',
			'settings.transactions.title' => 'Transactions Settings',
			'settings.transactions.style.title' => 'Transaction style',
			'settings.transactions.style.subtitle' => 'Configure how transactions look in the different lists of the app',
			'settings.transactions.style.show_tags' => 'Show Tags',
			'settings.transactions.style.show_time' => 'Show Time',
			'settings.transactions.swipe_actions.title' => 'Swipe actions',
			'settings.transactions.swipe_actions.choose_description' => 'Choose what action will be triggered when you swipe a transaction item in the list using this swipe direction',
			'settings.transactions.swipe_actions.swipe_left' => 'Swipe left',
			'settings.transactions.swipe_actions.swipe_right' => 'Swipe right',
			'settings.transactions.swipe_actions.none' => 'No action',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Toggle reconciled',
			'settings.transactions.swipe_actions.toggle_pending' => 'Toggle pending',
			'settings.transactions.swipe_actions.toggle_voided' => 'Toggle voided',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Toggle unreconciled',
			'settings.transactions.swipe_actions.remove_status' => 'Remove status',
			'settings.transactions.default_values.title' => 'Default Form Values',
			'settings.transactions.default_values.page_title' => 'New Transaction: Default Form Values',
			'settings.transactions.default_values.reuse_last_transaction' => 'Reuse Last Transaction Values',
			'settings.transactions.default_values.reuse_last_transaction_descr' => 'Automatically fill the form with some values from the last created transaction',
			'settings.transactions.default_values.fields_to_reuse' => 'Fields to reuse',
			'settings.transactions.default_values.reuse_last_values_modal_descr' => 'Select the fields that should be pre-filled with the values from the last created transaction.',
			'settings.transactions.default_values.default_values_separator' => 'Default Values',
			'settings.transactions.default_values.default_category' => 'Default Category',
			'settings.transactions.default_values.default_status' => 'Default Status',
			'settings.transactions.default_values.default_tags' => 'Default Tags',
			'settings.transactions.default_values.no_tags_selected' => 'No tags selected',
			'settings.transactions.default_type.title' => 'Default Type',
			'settings.transactions.default_type.modal_title' => 'Select Default Type',
			'settings.auto_import.menu_title' => 'Bank auto-import',
			'settings.auto_import.listener.connected' => 'Nitido receives the notifications of your bank',
			'settings.auto_import.listener.last_event' => ({required Object date}) => 'Last one: ${date}',
			'settings.auto_import.listener.no_events' => 'None has arrived yet',
			'settings.auto_import.listener.disconnected' => 'Android has not connected Nitido to your notifications',
			'settings.auto_import.listener.disconnected_descr' => 'Tap to try again. If it stays the same, check the permissions.',
			'settings.auto_import.listener.no_permission' => 'Nitido cannot read the notifications of your bank',
			'settings.auto_import.listener.no_permission_descr' => 'Tap to give the notification access. If you had given it, this version needs it again.',
			'settings.auto_import.listener.enable' => 'Turn on',
			'settings.auto_import.sms' => 'Bank SMS',
			'settings.auto_import.sms_descr' => 'Read from the notification of your messages app, without the SMS permission',
			'settings.auto_import.binance_descr' => 'Checked when you open the app, and every 15 minutes while you use it',
			'settings.auto_import.ai.title' => 'Read other banks with AI',
			'settings.auto_import.ai.descr' => 'The text of the notification is sent to your AI provider, also that of the Banco de Venezuela notifications that the app does not understand. The ones that seem to have codes are not sent.',
			'settings.auto_import.ai.needs_ai' => 'The AI is off',
			'settings.auto_import.ai.needs_ai_descr' => 'Without it, these banks are not read',
			'settings.auto_import.ai.badge' => 'Needs AI',
			'settings.auto_import.ai.no_banks' => 'There are no other banks installed',
			'settings.appearance.menu_title' => 'Theme & Style',
			'settings.appearance.menu_descr' => 'Theme selection, colors and other things related to the app appearance',
			'settings.appearance.theme_and_colors' => 'Theme and colors',
			'settings.appearance.theme.title' => 'Theme',
			'settings.appearance.theme.auto' => 'System',
			'settings.appearance.theme.light' => 'Light',
			'settings.appearance.theme.dark' => 'Dark',
			'settings.appearance.amoled_mode' => 'AMOLED mode',
			'settings.appearance.amoled_mode_descr' => 'Use a pure black wallpaper when possible. This will slightly help the battery of devices with AMOLED screens',
			'settings.appearance.dynamic_colors' => 'Dynamic colors',
			'settings.appearance.dynamic_colors_descr' => 'Use your system accent color whenever possible',
			'settings.appearance.accent_color' => 'Accent color',
			'settings.appearance.accent_color_descr' => 'Choose the color the app will use to emphasize certain parts of the interface',
			'settings.appearance.text' => 'Text',
			'settings.appearance.font' => 'Font',
			'settings.appearance.font_platform' => 'Platform',
			'settings.reminders.channel' => 'Reminders',
			'settings.reminders.channel_descr' => 'Payments that are due and movements left to review',
			'settings.reminders.to_review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} movement to review', other: '${n} movements to review', ), 
			'settings.reminders.title' => 'Reminders',
			'settings.reminders.payments' => 'Payments due',
			'settings.reminders.payments_descr' => 'On the day a recurring or scheduled payment is due',
			'settings.reminders.review' => 'Movements to review',
			'settings.reminders.review_descr' => 'The next day, if there are imported movements left to review',
			'settings.reminders.time' => 'Reminder time',
			'settings.reminders.privacy' => 'Reminders never show names or amounts. Your phone may delay them a few minutes.',
			'settings.reminders.blocked' => 'Notifications are turned off',
			'settings.reminders.blocked_descr' => 'Tap to allow them in the system settings',
			'settings.reminders.due_on' => ({required num n, required Object date}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} payment is due on ${date}', other: '${n} payments are due on ${date}', ), 
			'statement_import.title' => 'Import account statement',
			'statement_import.subtitle' => 'We will process the movements with AI',
			'statement_import.ai_badge' => 'The image is sent to the AI provider that you chose to read it',
			'statement_import.capture.cta_camera' => 'Take a photo',
			'statement_import.capture.cta_file' => 'Upload PDF or image',
			'statement_import.capture.pdf_warning_title' => 'Multi-page PDF',
			'statement_import.capture.pdf_warning_body' => ({required Object pages}) => 'This PDF has ${pages} pages. We will only process page 1.',
			'statement_import.capture.pdf_warning_continue' => 'Continue',
			'statement_import.capture.date_picker_title' => 'When did you take the capture?',
			'statement_import.capture.error_read' => 'Could not read the image',
			'statement_import.capture.multi_count' => ({required Object n}) => '${n} images',
			'statement_import.capture.cap_reached' => ({required Object max}) => 'Maximum ${max} images per session',
			'statement_import.capture.continue_cta' => ({required Object n}) => 'Continue · ${n} images',
			'statement_import.capture.missing_pivot_title' => 'Pending dates',
			'statement_import.capture.missing_pivot_body' => 'Some images do not have a date in their metadata. Assign one for each.',
			'statement_import.capture.missing_pivot_all_today' => 'Use today for all',
			'statement_import.capture.missing_pivot_continue' => 'Continue',
			'statement_import.capture.missing_pivot_select' => 'Select a date',
			'statement_import.capture.missing_pivot_image_label' => ({required Object n}) => 'Image ${n}',
			'statement_import.processing.title' => 'Reading account statement…',
			'statement_import.processing.analyzing' => 'Analyzing…',
			'statement_import.processing.found' => ({required Object n}) => '${n} found',
			'statement_import.processing.cancel' => 'Cancel',
			'statement_import.processing.error_timeout' => 'Could not read in time. Try again',
			'statement_import.processing.error_generic' => 'Could not read. Try again',
			'statement_import.processing.retry' => 'Retry',
			'statement_import.processing.back' => 'Back',
			'statement_import.processing.progress' => ({required Object current, required Object total}) => 'Processing ${current} of ${total}',
			'statement_import.processing.all_failed' => 'Could not extract anything from the images',
			'statement_import.review.title' => 'Review movements',
			'statement_import.review.empty' => 'No movements detected',
			'statement_import.review.toggle_all' => 'All',
			'statement_import.review.toggle_none' => 'None',
			'statement_import.review.continue_cta' => ({required Object n}) => 'Continue · ${n} movements',
			'statement_import.review.and_label' => ({required Object n}) => 'AND · only rows meeting ${n} criteria',
			'statement_import.review.clear' => 'Clear',
			'statement_import.review.informative_warning' => 'Some rows have a date after Fresh Start. They will be included in the history but will not affect the balance.',
			'statement_import.review.fresh_start_dialog_title' => 'Configure Fresh Start first',
			'statement_import.review.fresh_start_dialog_body' => 'To import informative movements (history) you need to configure the date from which you track this account.',
			'statement_import.review.fresh_start_configure' => 'Configure now',
			'statement_import.review.tag_exists' => 'Already exists',
			'statement_import.review.tag_fee' => 'Fee',
			'statement_import.review.tag_prefresh' => 'Pre-Fresh',
			'statement_import.review.image_failed' => ({required Object index}) => 'Image ${index}: no movements extracted',
			'statement_import.review.incomplete' => 'The whole document could not be read. Some movements may be missing.',
			'statement_import.review.existing_skipped' => ({required Object n}) => '${n} movements seem to be in the app already and were left unchecked.',
			'statement_import.review.unknown_dates' => ({required Object n}) => '${n} movements do not have a readable date and were left unchecked. Tap the date to correct it.',
			'statement_import.review.repeated_hidden' => ({required Object n}) => '${n} movements seemed to be repeated and were hidden. Check that none is missing.',
			'statement_import.review.tag_unknown_date' => 'Unclear date',
			'statement_import.review.tag_maybe_exists' => 'May already exist',
			'statement_import.modes.missing' => 'Missing',
			'statement_import.modes.income' => 'Income',
			'statement_import.modes.expense' => 'Expenses',
			'statement_import.modes.fees' => 'Fees',
			'statement_import.modes.informative' => 'Informative',
			'statement_import.confirm.title' => 'Confirm import',
			'statement_import.confirm.movements' => ({required Object n}) => '${n} movements',
			'statement_import.confirm.informative_chip' => 'History · does not affect balance',
			'statement_import.confirm.breakdown_title' => 'Breakdown',
			'statement_import.confirm.breakdown_income' => 'Income',
			'statement_import.confirm.breakdown_expense' => 'Expenses',
			'statement_import.confirm.breakdown_fees' => 'Fees',
			'statement_import.confirm.breakdown_total' => 'Net total',
			'statement_import.confirm.undo_hint' => 'If something is imported incorrectly you can undo from the account history in the next 7 days.',
			'statement_import.confirm.back' => 'Back',
			'statement_import.confirm.import_cta' => 'Import',
			'statement_import.confirm.error' => 'Could not save. Try again.',
			'statement_import.confirm.existing_warning' => ({required Object n}) => '${n} of these movements seem to be in the app already. If you import them, they will be duplicated.',
			'statement_import.confirm.before_opening_title' => 'Movements before the account',
			'statement_import.confirm.before_opening_body' => ({required Object n, required Object date, required Object balance}) => '${n} movements are from before the account was opened (${date}). Does the current balance (${balance}) already include them?',
			'statement_import.confirm.before_opening_new_balance' => ({required Object balance}) => 'If it does not, the balance will become ${balance}.',
			'statement_import.confirm.before_opening_yes' => 'Yes, it includes them',
			'statement_import.confirm.before_opening_no' => 'No, change the balance',
			'statement_import.success.title' => ({required Object n}) => '${n} movements imported',
			'statement_import.success.view_history' => 'View in history',
			'statement_import.success.done' => 'Done',
			'statement_import.undo.banner_title' => 'Recent import',
			'statement_import.undo.banner_body' => ({required Object n, required Object date}) => '${n} movements · ${date}',
			'statement_import.undo.undo_cta' => 'Undo',
			'statement_import.undo.dialog_title' => 'Undo import?',
			'statement_import.undo.dialog_body' => ({required Object n}) => '${n} imported movements will be deleted.',
			'statement_import.undo.dialog_confirm' => 'Undo',
			'statement_import.undo.dialog_cancel' => 'Cancel',
			'statement_import.undo.success' => 'Import undone',
			'statement_import.pre_fresh.auto_adjust_title' => 'Adjust tracking date',
			'statement_import.pre_fresh.auto_adjust_body' => ({required Object date}) => 'These movements are older than your tracking date. Move the tracking start to ${date}?',
			'statement_import.entry_point' => 'Import account statement',
			'statement_import.ai_unavailable' => 'To read statements you need to turn on the AI and set up the key of your provider. Nothing has been sent.',
			'statement_import.ai_settings_cta' => 'Open AI settings',
			'more.title' => 'More',
			'more.title_long' => 'More actions',
			'more.search.hint' => 'Search settings…',
			'more.sections.quick_access' => 'Quick access',
			'more.sections.management' => 'Management',
			'more.sections.configuration' => 'Configuration',
			'more.sections.data' => 'Data',
			'more.sections.tools' => 'Tools',
			'more.sections.about' => 'About',
			'more.account.sign_out' => 'Sign out',
			'more.account.sync_active' => 'Synced',
			'more.account.sync_inactive' => 'Sync disabled',
			'more.account.no_account' => 'No account linked',
			'more.account.fallback_name' => 'Your account',
			'more.account.firebase_sync' => 'Firebase Sync',
			'more.account.sign_in' => 'Sign in',
			'more.account.sign_in_failed' => 'You could not sign in. Try again.',
			'more.account.sign_in_offline' => 'There is no connection, and we do not know if you already have data. Try again.',
			'more.account.other_owner_title' => 'There is data of another account',
			'more.account.other_owner_message' => 'To sign in with this account, what is in this device has to be deleted. What was not uploaded to the other account will be lost.',
			'more.account.other_owner_confirm' => 'Delete and continue',
			'more.account.both_title' => 'You have data in two places',
			'more.account.both_message' => 'This device has data without an account, and your account already has other data in the cloud. If you join them, something could be repeated. If you use the cloud, what is in this device will be deleted.',
			'more.account.both_merge' => 'Join them',
			'more.account.both_cloud' => 'Use the cloud',
			'more.account.continue_failed' => 'We could not continue. Try again.',
			'more.account.sign_out_message' => 'You can leave your data in this device, or delete it. If you leave it, whoever opens the app will be able to see it.',
			'more.account.sign_out_keep' => 'Leave it here',
			'more.account.sign_out_delete' => 'Delete it',
			'more.account.sign_out_delete_message' => 'Your data will be deleted from this device, but not from the cloud. Some things are only here and will be lost: the photos of the receipts, the Binance and AI keys, the connection with Claude, and the PIN.',
			'more.account.sign_out_unsynced' => 'Attention: there are changes that could not be uploaded to the cloud. If you continue, you will lose them forever.',
			'more.account.sign_out_failed' => 'The session could not be closed. Try again.',
			'more.account.delete' => 'Delete account',
			'more.account.delete_message' => ({required Object email}) => 'Your account ${email} and everything it has in the cloud will be deleted forever. What is in this device stays here. First you will have to choose your account again, to confirm that it is you.',
			'more.account.delete_done' => 'Your account and your data in the cloud were deleted',
			'more.account.delete_not_verified' => 'We could not confirm that the account is yours. Nothing was deleted.',
			'more.account.delete_cloud_failed' => 'Not everything could be deleted from the cloud, so your account is still there. Check your connection and try again.',
			'more.account.delete_account_failed' => 'Your data in the cloud was deleted, but not the account. The synchronization is off. Try again.',
			'more.account.unowned_title' => 'This device already has data',
			'more.account.unowned_message' => ({required Object email}) => 'It does not belong to any account. If it is yours, you can upload it to ${email}. If you start clean, it will be deleted from this device forever.',
			'more.account.unowned_keep' => 'It is mine, upload it',
			'more.account.unowned_discard' => 'Start clean',
			'more.account.sign_out_pending_imports' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Attention: you have ${n} movement to review that is only here. If you continue, you will lose it.', other: 'Attention: you have ${n} movements to review that are only here. If you continue, you will lose them.', ), 
			'more.account.discard_confirm_title' => 'Delete what is on this phone?',
			'more.account.discard_confirm_message' => 'The accounts, the transactions and everything else on this phone will be deleted. Without a backup you will not be able to get them back.',
			'more.account.discard_confirm' => 'Delete everything',
			'more.theme.title' => 'Theme',
			'more.theme.system' => 'System',
			'more.theme.light' => 'Light',
			'more.theme.dark' => 'Dark',
			'more.theme.amoled' => 'AMOLED mode',
			'more.theme.more_options' => 'More appearance options',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Set up your financial assistant',
			'more.ai.active_with' => 'Active · {provider}',
			'more.data.display' => 'Data',
			'more.data.display_descr' => 'Export and import your data so you don\'t lose anything',
			'more.data.delete_all' => 'Delete my data',
			'more.data.delete_all_header1' => 'Stop right there padawan ⚠️⚠️',
			'more.data.delete_all_message1' => 'All the data of this device will be deleted: accounts, transactions, budgets, receipts, settings and keys. It cannot be recovered.',
			'more.data.delete_all_header2' => 'One last step ⚠️⚠️',
			'more.data.delete_all_message2' => 'This cannot be undone. If you want to keep something, export a backup first. Do you want to delete everything?',
			'more.data.delete_all_where' => ({required Object email}) => 'You have signed in with ${email}. If you only delete this device, the copy in the cloud will come back when you sign in again.',
			'more.data.delete_all_device' => 'Only this device',
			'more.data.delete_all_cloud' => 'Also the cloud',
			'more.data.delete_all_cloud_failed' => 'Not everything could be deleted from the cloud, so we have not deleted anything from this device. Check your connection and try again.',
			'more.data.delete_all_device_failed' => 'The data of this device could not be deleted. Close the app and try again.',
			'more.data.delete_all_incomplete_title' => 'Something could not be deleted',
			'more.data.delete_all_incomplete' => 'Your accounts and transactions are not here anymore, but some file or key could be left. To delete it, clear the data of NITIDO in the Android settings, or uninstall it.',
			'more.about_us.display' => 'App information',
			'more.about_us.description' => 'Find NITIDO’s terms, important info, and connect by reporting bugs or sharing ideas',
			'more.about_us.legal.display' => 'Legal information',
			'more.about_us.legal.privacy' => 'Privacy policy',
			'more.about_us.legal.terms' => 'Terms of use',
			'more.about_us.legal.licenses' => 'Licenses',
			'more.about_us.legal.app_license' => 'App license',
			'more.about_us.legal.upstream' => 'Based on Monekin',
			'more.about_us.legal.upstream_author' => '© Enrique Lozano',
			'more.about_us.project.display' => 'Project',
			'more.about_us.project.contributors' => 'Collaborators',
			'more.about_us.project.contributors_descr' => 'All the developers who have made NITIDO grow',
			'more.about_us.project.contact' => 'Contact us',
			'more.help_us.display' => 'Help us',
			'more.help_us.description' => 'Find out how you can help NITIDO become better and better',
			'more.help_us.rate_us' => 'Rate us',
			'more.help_us.rate_us_descr' => 'Any rate is welcome!',
			'more.help_us.share' => 'Share NITIDO',
			'more.help_us.share_descr' => 'Share our app to friends and family',
			'more.help_us.share_text' => 'NITIDO! The best personal finance app. Download it here',
			'more.help_us.thanks' => 'Thank you!',
			'more.help_us.thanks_long' => 'Your contributions to NITIDO and other open source projects, big and small, make great projects like this possible. Thank you for taking the time to contribute.',
			'more.help_us.report' => 'Report bugs, leave suggestions...',
			'onboarding.restricted_settings.title' => 'Allow restricted settings',
			'onboarding.restricted_settings.subtitle' => 'Android blocks some permissions for apps installed outside Play Store. We\'ll fix it in 3 taps.',
			'onboarding.restricted_settings.step1' => 'Tap the ⋮ menu in the top-right.',
			'onboarding.restricted_settings.step2' => 'Select "Allow restricted settings".',
			'onboarding.restricted_settings.step3' => 'Toggle it on and return to NITIDO.',
			'onboarding.restricted_settings.step1_xiaomi' => 'Scroll to the bottom of the page.',
			'onboarding.restricted_settings.step2_xiaomi' => 'Toggle on "Allow restricted settings".',
			'onboarding.restricted_settings.cta_primary' => 'Open app info',
			'onboarding.restricted_settings.cta_skip' => 'Skip for now',
			'onboarding.restricted_settings.cta_done' => 'Done, continue',
			'onboarding.restricted_settings.still_blocked_hint' => 'If you already enabled it, open app info again.',
			'onboarding.restricted_settings.success_toast' => 'Done, settings unlocked',
			'onboarding.seeding_error.title' => 'We could not prepare your accounts',
			'onboarding.seeding_error.message' => 'Nothing was saved. You can try again, or continue and create your accounts later.',
			'onboarding.seeding_error.retry' => 'Try again',
			'onboarding.auto_import.sell_title' => 'Your movements, almost by themselves.',
			'onboarding.auto_import.sell_descr' => 'Nitido reads the notifications of your bank and prepares each movement. You only confirm it.',
			'onboarding.auto_import.sell_bank_title' => 'Payment sent',
			'onboarding.auto_import.sell_bank_body' => 'You sent a Pago Móvil of Bs. 1.250,00',
			'onboarding.auto_import.sell_nitido_title' => '1 movement to review',
			'onboarding.auto_import.sell_nitido_body' => 'Tap it to confirm it',
			'onboarding.auto_import.listener_descr' => 'With the notification access, Nitido only reads the notifications of the banks that you choose, and the SMS of your bank from your messages app. It ignores the rest.',
			'onboarding.auto_import.open_extra_steps' => 'Open these settings',
			'onboarding.auto_import.ai_banks_note' => 'The banks with "Needs AI" work once you turn on the AI in Settings. The text of their notifications, and of the Banco de Venezuela ones that the app does not understand, is sent to your AI provider.',
			'onboarding.auto_import.binance_badge' => 'With your API key',
			'onboarding.auto_import.ready_on' => 'The movements of your bank, ready to confirm',
			'onboarding.auto_import.ready_off' => 'The reading of bank notifications is off. You can turn it on in Settings.',
			'startup_error.title' => 'Nitido could not open your data',
			'startup_error.description' => 'Your data is still on this device. Do not uninstall the app: first export a copy of the database and keep it in a safe place.',
			'startup_error.export' => 'Export database',
			'startup_error.export_failed' => 'The database could not be exported',
			'pending_imports.select_many' => 'Select several',
			'pending_imports.selected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} selected', other: '${n} selected', ), 
			'pending_imports.discard_before' => 'Discard older than a date',
			'pending_imports.discard_title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Discard ${n} proposal?', other: 'Discard ${n} proposals?', ), 
			'pending_imports.discard_body' => 'Nothing is recorded, and they will not come back in future captures.',
			'pending_imports.discard_before_body' => ({required Object date}) => 'They are the ones dated before ${date}.',
			'pending_imports.nothing_before' => 'There are no proposals before that date',
			'pending_imports.discarded' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} proposal discarded', other: '${n} proposals discarded', ), 
			'pending_imports.batch_title' => 'Confirm several',
			'pending_imports.batch_ready' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} movement will be saved:', other: '${n} movements will be saved:', ), 
			'pending_imports.batch_nothing' => 'None of these can be confirmed without reviewing it.',
			'pending_imports.converted' => ({required Object original, required Object converted}) => '${original} is saved as ${converted}',
			'pending_imports.batch_left' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} is left to review:', other: '${n} are left to review:', ), 
			'pending_imports.save_n' => ({required Object n}) => 'Save ${n}',
			'pending_imports.saved' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} movement saved', other: '${n} movements saved', ), 
			'pending_imports.undone' => 'Undone',
			'pending_imports.failed' => 'It could not be done. Nothing changed.',
			'pending_imports.reasons.already_reviewed' => 'Already reviewed',
			'pending_imports.reasons.possible_duplicate' => 'Possible duplicate',
			'pending_imports.reasons.p2p' => 'P2P order, or a movement that may be its other side',
			'pending_imports.reasons.no_amount' => 'No valid amount',
			'pending_imports.reasons.no_account' => 'No account',
			'pending_imports.reasons.no_category' => 'No category',
			'pending_imports.reasons.no_rate' => 'Another currency, with no rate to convert it',
			'pending_imports.reasons.no_destination' => 'Transfer without destination account or amount received',
			'pending_imports.reasons.low_confidence' => 'Not read for sure',
			'pending_imports.reasons.other_currency' => 'In another currency than the account',
			'pending_imports.reasons.before_opening' => 'Dated before the account was opened',
			'pending_imports.learned' => 'As the last time with this payee',
			'pending_imports.forget' => 'Forget',
			'pending_imports.forgotten' => 'It will not be proposed for this payee anymore',
			'pending_imports.union.title' => 'Is it the same money?',
			'pending_imports.union.help' => 'If it is, unite them into a single transfer so it is not counted twice.',
			'pending_imports.union.bank' => 'Bank movement',
			'pending_imports.union.sale' => 'P2P sale',
			'pending_imports.union.purchase' => 'P2P purchase',
			'pending_imports.union.written' => 'Transfer already recorded',
			'pending_imports.union.saved' => 'already saved',
			'pending_imports.union.to_review' => 'to review',
			'pending_imports.union.unite' => 'Unite',
			'pending_imports.union.confirm_title' => 'Unite into one transfer',
			'pending_imports.union.confirm_result' => ({required Object from, required Object to, required Object sent, required Object received}) => 'From ${from} to ${to}: ${sent} → ${received}',
			'pending_imports.union.confirm_saved' => 'What was already saved becomes this transfer, without being added twice.',
			'pending_imports.union.coins_account' => 'Crypto account',
			'pending_imports.union.bank_account' => 'Bank account',
			'pending_imports.union.united' => 'United into a transfer',
			'pending_imports.union.changed' => 'Something changed in the meantime. Open it again.',
			'pending_imports.union.undo_failed' => 'It could not be undone: the transfer changed.',
			'pending_imports.union.separate_title' => 'Save separately?',
			'pending_imports.union.separate_body' => 'It may be the same money as the movement above. Saved on its own, it would count twice.',
			'pending_imports.union.separate' => 'Save separately',
			'pending_imports.union.duplicate' => 'possible duplicate',
			'pending_imports.transfer_tile' => ({required Object sent, required Object received}) => 'Transfer ${sent} → ${received}',
			'pending_imports.transfer_tile_unknown' => ({required Object sent}) => 'Transfer ${sent}',
			'pending_imports.batch_categories' => ({required Object list}) => 'Categories: ${list}',
			'pending_imports.before_opening' => ({required Object account, required Object date}) => '${account} was opened on ${date}. If its balance already has this movement, reject it. If not, move the opening date of the account before the movement.',
			'ai_paste.added_by_ai' => 'Added by AI',
			'ai_paste.unknown_origin' => 'Other source',
			'ai_paste.currency_mismatch' => ({required Object account, required Object currency, required Object amountCurrency}) => 'The AI named ${account}, which is in ${currency}, but the amount is in ${amountCurrency}. Check the currency and the amount.',
			'ai_paste.paste' => 'Paste from AI',
			'ai_paste.instructions' => 'Instructions for my AI',
			'ai_paste.summary' => 'Copy a summary for my AI',
			'ai_paste.instructions_help' => 'Copy them once into a Claude project or a Gemini Gem. When the AI gives you the block, use "Copy" (never "Share", which creates a public link) and tap "Paste from AI".',
			'ai_paste.summary_help' => 'Paste it in the chat to ask about your accounts. It has totals and balances, without merchants, notes or references.',
			'ai_paste.accounts' => 'Accounts',
			'ai_paste.accounts_help' => 'Only the checked ones are included, with the name you write here.',
			'ai_paste.categories' => 'Categories',
			'ai_paste.categories_selected' => ({required Object n, required Object total}) => '${n} of ${total} checked',
			'ai_paste.name_taken' => 'Another account already has this name',
			'ai_paste.preview' => 'Preview',
			'ai_paste.copy' => 'Copy',
			'ai_paste.copied' => 'Copied. Paste it in your AI.',
			'ai_paste.period.this_month' => 'This month',
			'ai_paste.period.last_month' => 'Last month',
			'ai_paste.period.last_30_days' => 'Last 30 days',
			'ai_paste.period.custom' => 'Other dates',
			'ai_paste.result_title' => 'Pasted from AI',
			'ai_paste.found' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} movement found.', other: '${n} movements found.', ), 
			'ai_paste.already' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} had already been pasted.', other: '${n} had already been pasted.', ), 
			'ai_paste.rejected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} can not be added:', other: '${n} can not be added:', ), 
			'ai_paste.review_later' => 'Review later',
			'ai_paste.unnamed' => 'No description',
			'ai_paste.error_title' => 'Nothing was pasted',
			'ai_paste.errors.empty' => 'The clipboard is empty. First copy the block in the chat of the AI.',
			'ai_paste.errors.too_big' => 'The text is too long. Copy only the block of the AI.',
			'ai_paste.errors.not_found' => 'There is no block of movements in what you copied. With "Instructions for my AI", the AI will know how to write it.',
			'ai_paste.errors.cut_off' => 'The block is cut: a part is missing. Copy all of it, or ask the AI for shorter blocks.',
			'ai_paste.errors.invalid' => 'The block has a format error. Ask the AI to write it again.',
			'ai_paste.errors.several_blocks' => 'There are several blocks. Copy and paste one at a time.',
			'ai_paste.errors.unknown_version' => 'The block has a format that this version does not know. Copy the instructions for your AI again.',
			'ai_paste.errors.no_rows' => 'The block has no movements.',
			'ai_paste.errors.too_many_rows' => 'The block has more than 100 movements. Ask the AI to split them.',
			'ai_paste.rejection.type' => 'it does not say whether it is an expense, an income or a transfer',
			'ai_paste.rejection.amount' => 'invalid amount',
			'ai_paste.rejection.currency' => 'unknown currency',
			'ai_paste.rejection.date' => 'invalid date',
			'ai_paste.rejection.future_date' => 'date in the future',
			'ai_paste.rejection.closed_account' => 'the account is closed',
			'ai_paste.prompt.intro' => 'You are going to write down my money movements for the Nitido app. When I tell you what I spent, earned or moved from one account to another, or send you a photo of a receipt, answer with a block like this one, inside a code block so that I can copy it. Keep the field names and the values of "tipo" as they are, in Spanish, and change only the rest:',
			'ai_paste.prompt.rules' => 'Rules:\n- tipo: "gasto" (expense), "ingreso" (income) or "transferencia" (between two accounts of mine).\n- importe: greater than zero, with a decimal point and no thousands separator.\n- moneda: the code of the currency it was paid in (USD, VES, USDT...). Do not convert.\n- fecha: the day of the movement, as YYYY-MM-DD. If I do not say it, it is today; if you do not know what day is today, ask me. Never a date in the future.\n- concepto: short, what for or to whom.\n- cuenta and categoria: an exact name of the lists below, or null. Do not make them up.\n- In a transfer, cuenta is where the money leaves and cuenta_destino where it arrives. If their currencies differ, importe_destino is what arrived.\n- Up to 100 movements in a block, and only the new ones: do not repeat those of earlier blocks.\n- You do not save or delete anything: I review and confirm in the app.',
			'ai_paste.prompt.accounts' => 'My accounts:',
			'ai_paste.prompt.expense_categories' => 'Expense categories:',
			'ai_paste.prompt.income_categories' => 'Income categories:',
			'ai_paste.prompt.copied_on' => ({required Object date}) => '(Copied on ${date}. If my accounts change, I will copy it to you again.)',
			'ai_paste.summary_text.title' => ({required Object from, required Object to}) => 'Summary of my accounts in Nitido, from ${from} to ${to}.',
			'ai_paste.summary_text.accounts' => 'Accounts:',
			'ai_paste.summary_text.account' => ({required Object name, required Object currency, required Object income, required Object expense, required Object sent, required Object received, required Object date, required Object balance}) => '${name} (${currency}): income ${income}, expenses ${expense}, sent to other accounts ${sent}, received from other accounts ${received}. Balance on ${date}: ${balance}.',
			'ai_paste.summary_text.expenses' => 'Expenses by category:',
			'ai_paste.summary_text.incomes' => 'Income by category:',
			'ai_paste.summary_text.other_categories' => 'Others',
			'ai_paste.summary_text.only_totals' => 'Totals only: no merchants, notes or references.',
			'ai_paste.unnamed_account' => 'Account',
			'ai_paste.closed_account' => 'Closed account',
			'ai_paste.add_again' => 'They are other movements: add them',
			'ai_paste.added_again' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} is in To review, as a possible duplicate.', other: '${n} are in To review, as possible duplicates.', ), 
			_ => null,
		} ?? switch (path) {
			'ai_mailbox.title' => 'Connect with Claude',
			'ai_mailbox.intro' => 'Claude can propose movements from its app, its website or Claude Code. They wait in “To review”, tagged “Added by AI”, until you confirm them. Claude cannot delete, edit or confirm anything.',
			'ai_mailbox.intro_server' => 'It needs a mailbox in your Cloudflare account (the free plan is enough). Only the names that you choose to share and what Claude proposes go there, until the app collects it.',
			'ai_mailbox.start' => 'Start',
			'ai_mailbox.steps.server' => '1. Create the mailbox in Cloudflare',
			'ai_mailbox.steps.server_help' => 'In dash.cloudflare.com, in Workers & Pages > Create application, import your copy of the repository of the app from GitHub. Project name: nitido-buzon. Build command: npm ci. Deploy command: npx wrangler deploy. Root directory: connector. The full guide is in connector/README.md.',
			'ai_mailbox.steps.keys' => '2. Save these keys in the mailbox',
			'ai_mailbox.steps.keys_help' => 'In the Worker, in Settings > Variables and Secrets, add two secrets of type Secret with these names and values, and tap Deploy.',
			'ai_mailbox.steps.address' => '3. Write the address of the mailbox',
			'ai_mailbox.steps.address_help' => 'It is in Settings > Domains & Routes and ends in .workers.dev.',
			'ai_mailbox.address' => 'Address of the mailbox',
			'ai_mailbox.test' => 'Test and connect',
			'ai_mailbox.connected' => 'Connected',
			'ai_mailbox.last_ai_use' => ({required Object date}) => 'Claude last used it: ${date}',
			'ai_mailbox.no_ai_use' => 'Claude has not used it yet',
			'ai_mailbox.last_collect' => ({required Object date}) => 'Last collected: ${date}',
			'ai_mailbox.collect_now' => 'Collect now',
			'ai_mailbox.collected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} new proposal in To review', other: '${n} new proposals in To review', ), 
			'ai_mailbox.nothing_new' => 'There are no new proposals',
			'ai_mailbox.expired' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} proposal expired in the mailbox before the app collected it.', other: '${n} proposals expired in the mailbox before the app collected them.', ), 
			'ai_mailbox.understood' => 'Got it',
			'ai_mailbox.rejected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} proposal from Claude cannot be added:', other: '${n} proposals from Claude cannot be added:', ), 
			'ai_mailbox.discard_rejected' => 'Discard them',
			'ai_mailbox.sharing.title' => 'What Claude sees',
			'ai_mailbox.sharing.none' => 'Claude does not see your accounts or categories yet.',
			'ai_mailbox.sharing.summary' => ({required Object accounts, required Object categories}) => 'Shared accounts: ${accounts}. Categories: ${categories}.',
			'ai_mailbox.sharing.choose' => 'Choose what to share',
			'ai_mailbox.sharing.help' => 'Claude only sees the checked names and the currency of each account: never balances or transactions. New accounts and categories are not shared until you come back here.',
			'ai_mailbox.sharing.savings_hidden' => 'While Hidden Mode is on, saving accounts are not shared.',
			'ai_mailbox.sharing.share' => 'Share with Claude',
			'ai_mailbox.sharing.shared' => 'Done. Claude can see this now.',
			'ai_mailbox.sharing.not_sent' => 'Saved. It will be sent when the mailbox can be reached.',
			'ai_mailbox.claude.title' => 'Connect Claude (only once)',
			'ai_mailbox.claude.help' => 'In claude.ai/customize/connectors, tap “Add custom connector”, name it Nitido and use this:',
			'ai_mailbox.claude.api_key_help' => 'Send it as Authorization: Bearer.',
			'ai_mailbox.claude.no_sign_in' => 'If “API key” is not there: choose “No sign-in” and add the request header authorization with this value.',
			'ai_mailbox.claude.notes' => 'The phone, the web and Claude Code use the same connector and key: one cannot be disconnected alone. The key cannot be edited: to change it, remove the connector and add it again. In Research mode turn the connector off: there Claude uses the tools without asking.',
			'ai_mailbox.keys_title' => 'Keys of the mailbox',
			'ai_mailbox.show' => 'Show',
			'ai_mailbox.hide' => 'Hide',
			'ai_mailbox.copied' => 'Copied',
			'ai_mailbox.disconnect' => 'Disconnect',
			'ai_mailbox.disconnect_message' => 'What the mailbox has and the keys of this phone are deleted; new keys are made when you connect again. Also remove the connector in claude.ai. To remove the mailbox for good, delete the Worker in Cloudflare.',
			'ai_mailbox.disconnect_offline' => 'The mailbox could not be emptied. If you disconnect anyway, what it has expires in 30 days; you can also delete the Worker in Cloudflare.',
			'ai_mailbox.disconnect_anyway' => 'Disconnect anyway',
			'ai_mailbox.delete_keys' => 'Delete the keys',
			'ai_mailbox.delete_keys_message' => 'The keys of this phone are deleted, and they will be others when you start again. If you already put them in Cloudflare or Claude, you will have to change them there.',
			'ai_mailbox.review' => 'Check',
			'ai_mailbox.errors.bad_address' => 'Write the address of the mailbox. It has to start with https://.',
			'ai_mailbox.errors.unreachable' => 'The mailbox could not be reached. Check the address and your connection.',
			'ai_mailbox.errors.server' => 'The mailbox had an error. Try again.',
			'ai_mailbox.errors.wrong_app_key' => 'The mailbox does not take the key of the app. Check CLAVE_APP in Cloudflare and tap Deploy.',
			'ai_mailbox.errors.wrong_ai_key' => 'The mailbox does not take the key of Claude. Check CLAVE_IA in Cloudflare and tap Deploy.',
			'ai_mailbox.errors.same_keys' => 'CLAVE_IA and CLAVE_APP have to be different.',
			'ai_mailbox.errors.daily_limit' => 'The mailbox reached its limit of today. Try tomorrow.',
			'ai_mailbox.errors.unexpected' => 'That address does not answer like the Nitido mailbox.',
			'ai_mailbox.errors.failed' => 'Something went wrong. Try again.',
			'ai_mailbox.collect_failed' => ({required Object reason}) => 'What Claude proposed could not be collected. ${reason}',
			'ai_mailbox.result_title' => 'Proposed by Claude',
			'ai_mailbox.proposed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Claude proposed ${n} movement.', other: 'Claude proposed ${n} movements.', ), 
			_ => null,
		};
	}
}
