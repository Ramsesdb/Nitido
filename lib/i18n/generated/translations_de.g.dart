///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'translations.g.dart';

// Path: <root>
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$ui_actions$de ui_actions = _Translations$ui_actions$de._(_root);
	@override late final _Translations$general$de general = _Translations$general$de._(_root);
	@override late final _Translations$home$de home = _Translations$home$de._(_root);
	@override late final _Translations$financial_health$de financial_health = _Translations$financial_health$de._(_root);
	@override late final _Translations$stats$de stats = _Translations$stats$de._(_root);
	@override late final _Translations$icon_selector$de icon_selector = _Translations$icon_selector$de._(_root);
	@override late final _Translations$transaction$de transaction = _Translations$transaction$de._(_root);
	@override late final _Translations$attachments$de attachments = _Translations$attachments$de._(_root);
	@override late final _Translations$transfer$de transfer = _Translations$transfer$de._(_root);
	@override late final _Translations$recurrent_transactions$de recurrent_transactions = _Translations$recurrent_transactions$de._(_root);
	@override late final _Translations$account$de account = _Translations$account$de._(_root);
	@override late final _Translations$currencies$de currencies = _Translations$currencies$de._(_root);
	@override late final _Translations$tags$de tags = _Translations$tags$de._(_root);
	@override late final _Translations$categories$de categories = _Translations$categories$de._(_root);
	@override late final _Translations$budgets$de budgets = _Translations$budgets$de._(_root);
	@override late final _Translations$goals$de goals = _Translations$goals$de._(_root);
	@override late final _Translations$debts$de debts = _Translations$debts$de._(_root);
	@override late final _Translations$target_timeline_statuses$de target_timeline_statuses = _Translations$target_timeline_statuses$de._(_root);
	@override late final _Translations$backup$de backup = _Translations$backup$de._(_root);
	@override late final _Translations$settings$de settings = _Translations$settings$de._(_root);
	@override late final _Translations$more$de more = _Translations$more$de._(_root);
}

// Path: ui_actions
class _Translations$ui_actions$de extends Translations$ui_actions$en {
	_Translations$ui_actions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Abbrechen';
	@override String get confirm => 'Bestätigen';
	@override String get continue_text => 'Weiter';
	@override String get save => 'Speichern';
	@override String get save_changes => 'Änderungen speichern';
	@override String get close_and_save => 'Speichern und schließen';
	@override String get add => 'Hinzufügen';
	@override String get edit => 'Bearbeiten';
	@override String get delete => 'Löschen';
	@override String get see_more => 'Mehr anzeigen';
	@override String get select_all => 'Alles auswählen';
	@override String get deselect_all => 'Alles abwählen';
	@override String get select => 'Auswählen';
	@override String get search => 'Suchen';
	@override String get filter => 'Filtern';
	@override String get reset => 'Zurücksetzen';
	@override String get submit => 'Absenden';
	@override String get next => 'Weiter';
	@override String get previous => 'Zurück';
	@override String get back => 'Zurück';
	@override String get reload => 'Neu laden';
	@override String get view => 'Ansehen';
	@override String get download => 'Herunterladen';
	@override String get upload => 'Hochladen';
	@override String get retry => 'Erneut versuchen';
	@override String get copy => 'Kopieren';
	@override String get paste => 'Einfügen';
	@override String get undo => 'Rückgängig';
	@override String get redo => 'Wiederholen';
	@override String get open => 'Öffnen';
	@override String get close => 'Schließen';
	@override String get apply => 'Anwenden';
	@override String get discard => 'Verwerfen';
	@override String get refresh => 'Aktualisieren';
	@override String get share => 'Teilen';
}

// Path: general
class _Translations$general$de extends Translations$general$en {
	_Translations$general$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get or => 'oder';
	@override String get understood => 'Verstanden';
	@override String get unspecified => 'Nicht spezifiziert';
	@override String get quick_actions => 'Schnelle Aktionen';
	@override String get details => 'Details';
	@override String get balance => 'Kontostand';
	@override String get account => 'Konto';
	@override String get accounts => 'Konten';
	@override String get categories => 'Kategorien';
	@override String get category => 'Kategorie';
	@override String get today => 'Heute';
	@override String get yesterday => 'Gestern';
	@override String get filters => 'Filter';
	@override String get empty_warn => 'Ops! Das ist sehr leer';
	@override String get search_no_results => 'Keine Artikel entsprechen Ihren Suchkriterien';
	@override String get insufficient_data => 'Unzureichende Daten';
	@override String get show_more_fields => 'Weitere Felder anzeigen';
	@override String get show_less_fields => 'Weniger Felder anzeigen';
	@override String get tap_to_search => 'Zum Suchen tippen';
	@override String get delete_success => 'Element erfolgreich gelöscht';
	@override late final _Translations$general$leave_without_saving$de leave_without_saving = _Translations$general$leave_without_saving$de._(_root);
	@override late final _Translations$general$clipboard$de clipboard = _Translations$general$clipboard$de._(_root);
	@override late final _Translations$general$time$de time = _Translations$general$time$de._(_root);
	@override late final _Translations$general$transaction_order$de transaction_order = _Translations$general$transaction_order$de._(_root);
	@override late final _Translations$general$validations$de validations = _Translations$general$validations$de._(_root);
}

// Path: home
class _Translations$home$de extends Translations$home$en {
	_Translations$home$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Übersicht';
	@override String get filter_transactions => 'Transaktionen filtern';
	@override String get hello_day => 'Guten Morgen,';
	@override String get hello_night => 'Gute Nacht,';
	@override String get thanks_for_trusting => 'Danke für dein Vertrauen ❤️';
	@override String get total_balance => 'Gesamtbilanz';
	@override String get my_accounts => 'Meine Konten';
	@override String get active_accounts => 'Aktive Konten';
	@override String get no_accounts => 'Es wurden noch keine Konten erstellt';
	@override String get no_accounts_descr => 'Beginne, die ganze Magie von NITIDO zu nutzen. ';
	@override String get last_transactions => 'Letzte Transaktionen';
	@override String get should_create_account_header => 'Hoppla!';
	@override String get should_create_account_message => 'Du musst über mindestens ein nicht archiviertes Konto verfügen, bevor Du mit der Erstellung von Transaktionen beginnen kannst';
}

// Path: financial_health
class _Translations$financial_health$de extends Translations$financial_health$en {
	_Translations$financial_health$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Finanzielle Lage';
	@override late final _Translations$financial_health$review$de review = _Translations$financial_health$review$de._(_root);
	@override late final _Translations$financial_health$months_without_income$de months_without_income = _Translations$financial_health$months_without_income$de._(_root);
	@override late final _Translations$financial_health$savings_percentage$de savings_percentage = _Translations$financial_health$savings_percentage$de._(_root);
}

// Path: stats
class _Translations$stats$de extends Translations$stats$en {
	_Translations$stats$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Statistiken';
	@override String get balance => 'Kontostand';
	@override String get final_balance => 'Schlussstand';
	@override String get balance_by_account => 'Saldo nach Konten';
	@override String get balance_by_account_subtitle => 'Wo habe ich das meiste Geld?';
	@override String get balance_by_currency => 'Saldo nach Währung';
	@override String get balance_by_currency_subtitle => 'Wie viel Geld habe ich in Fremdwährung?';
	@override String get balance_evolution => 'Trend';
	@override String get balance_evolution_subtitle => 'Habe ich mehr Geld als vorher?';
	@override String get compared_to_previous_period => 'Im Vergleich zur Vorperiode';
	@override String get cash_flow => 'Cashflow';
	@override String get cash_flow_subtitle => 'Gebe ich weniger aus, als ich verdiene?';
	@override String get by_periods => 'Nach Perioden';
	@override String get by_categories => 'Nach Kategorien';
	@override String get by_tags => 'Nach Tags';
	@override String get distribution => 'Verteilung';
	@override String get finance_health_resume => 'Zusammenfassung';
	@override String get finance_health_breakdown => 'Auflüsselung';
}

// Path: icon_selector
class _Translations$icon_selector$de extends Translations$icon_selector$en {
	_Translations$icon_selector$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Name:';
	@override String get icon => 'Symbol';
	@override String get color => 'Farbe';
	@override String get select_icon => 'Wähle ein Symbol aus';
	@override String get select_color => 'Wähle eine Farbe';
	@override String get custom_color => 'Benutzerdefinierte Farbe';
	@override String get current_color_selection => 'Aktuelle Auswahl';
	@override String get select_account_icon => 'Identifiziere Dein Konto';
	@override String get select_category_icon => 'Identifiziere Deine Kategorie';
	@override late final _Translations$icon_selector$scopes$de scopes = _Translations$icon_selector$scopes$de._(_root);
}

// Path: transaction
class _Translations$transaction$de extends Translations$transaction$en {
	_Translations$transaction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Transaktion',
		other: 'Transaktionen',
	);
	@override String get select => 'Select a transaction';
	@override String get create => 'Neue Transaktion';
	@override String get new_income => 'Neues Einkommen';
	@override String get new_expense => 'Neue Ausgabe';
	@override String get new_success => 'Transaktion erfolgreich erstellt';
	@override String get edit => 'Transaktion bearbeiten';
	@override String get edit_success => 'Transaktion erfolgreich bearbeitet';
	@override String get edit_multiple => 'Bearbeite Deine Transaktionen';
	@override String edit_multiple_success({required Object x}) => '${x} Transaktionen erfolgreich bearbeitet';
	@override String get duplicate => 'Transaktion klonen';
	@override String get duplicate_short => 'Klon';
	@override String get duplicate_warning_message => 'Eine mit dieser identische Transaktion wird mit demselben Datum erstellt. Möchtest Du fortfahren?';
	@override String get duplicate_success => 'Transaktion erfolgreich geklont';
	@override String get delete => 'Transaktion löschen';
	@override String get delete_warning_message => 'Diese Aktion ist irreversibel. ';
	@override String get delete_success => 'Transaktion korrekt gelöscht';
	@override String get delete_multiple => 'Transaktionen löschen';
	@override String delete_multiple_warning_message({required Object x}) => 'Diese Aktion ist irreversibel und wird entfernt ${x} Transaktionen. ';
	@override String delete_multiple_success({required Object x}) => '${x} Transaktionen korrekt gelöscht';
	@override String get details => 'Bewegungsdetails';
	@override late final _Translations$transaction$next_payments$de next_payments = _Translations$transaction$next_payments$de._(_root);
	@override late final _Translations$transaction$list$de list = _Translations$transaction$list$de._(_root);
	@override late final _Translations$transaction$filters$de filters = _Translations$transaction$filters$de._(_root);
	@override late final _Translations$transaction$form$de form = _Translations$transaction$form$de._(_root);
	@override late final _Translations$transaction$reversed$de reversed = _Translations$transaction$reversed$de._(_root);
	@override late final _Translations$transaction$status$de status = _Translations$transaction$status$de._(_root);
	@override late final _Translations$transaction$types$de types = _Translations$transaction$types$de._(_root);
	@override String get receipt_attached => 'Receipt attached';
	@override String get view_receipt => 'View receipt';
	@override late final _Translations$transaction$receipt_import$de receipt_import = _Translations$transaction$receipt_import$de._(_root);
}

// Path: attachments
class _Translations$attachments$de extends Translations$attachments$en {
	_Translations$attachments$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get view => 'View attachment';
	@override String get remove => 'Remove attachment';
	@override String get replace => 'Replace';
	@override String get upload_from_gallery => 'Upload from gallery';
	@override String get upload_from_camera => 'Take photo';
	@override String get empty_state => 'No attachments';
}

// Path: transfer
class _Translations$transfer$de extends Translations$transfer$en {
	_Translations$transfer$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Überweisen';
	@override String get transfers => 'Überweisungen';
	@override String transfer_to({required Object account}) => 'Überweisen an ${account}';
	@override String get create => 'Neue Überweisung';
	@override String get need_two_accounts_warning_header => 'Ops!';
	@override String get need_two_accounts_warning_message => 'Um diese Aktion auszuführen, sind mindestens zwei Konten erforderlich. Wenn Du den aktuellen Saldo dieses Kontos anpassen oder bearbeiten möchtest, klicke auf die Schaltfläche Bearbeiten';
	@override late final _Translations$transfer$form$de form = _Translations$transfer$form$de._(_root);
}

// Path: recurrent_transactions
class _Translations$recurrent_transactions$de extends Translations$recurrent_transactions$en {
	_Translations$recurrent_transactions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wiederkehrende Transaktionen';
	@override String get title_short => 'Wiederk. Transakt.';
	@override String get empty => 'Anscheinend hast Du keine wiederkehrenden Transaktionen. Erstelle eine monatliche, jährliche oder wöchentliche wiederkehrende Transaktion, die hier angezeigt wird.';
	@override String get total_expense_title => 'Gesamtausgaben pro Periode';
	@override String get total_expense_descr => '* Ohne Berücksichtigung des Start- und Enddatums jeder Wiederholung';
	@override late final _Translations$recurrent_transactions$details$de details = _Translations$recurrent_transactions$details$de._(_root);
	@override late final _Translations$recurrent_transactions$status$de status = _Translations$recurrent_transactions$status$de._(_root);
}

// Path: account
class _Translations$account$de extends Translations$account$en {
	_Translations$account$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get details => 'Kontodaten';
	@override String get date => 'Eröffnungsdatum';
	@override String get close_date => 'Einsendeschluss';
	@override String get reopen => 'Konto erneut eröffnen';
	@override String get reopen_short => 'Wieder öffnen';
	@override String get reopen_descr => 'Möchtest Du dieses Konto wirklich wieder eröffnen?';
	@override String get balance => 'Kontostand';
	@override String get n_transactions => 'Anzahl der Transaktionen';
	@override String get add_money => 'Geld hinzufügen';
	@override String get withdraw_money => 'Geld abheben';
	@override String get no_accounts => 'Es wurden keine Transaktionen gefunden, die hier angezeigt werden könnten. Füge eine Transaktion hinzu, indem Du auf die Schaltfläche „+“ am unteren Rand klickst.';
	@override late final _Translations$account$types$de types = _Translations$account$types$de._(_root);
	@override late final _Translations$account$form$de form = _Translations$account$form$de._(_root);
	@override late final _Translations$account$delete$de delete = _Translations$account$delete$de._(_root);
	@override late final _Translations$account$close$de close = _Translations$account$close$de._(_root);
	@override late final _Translations$account$select$de select = _Translations$account$select$de._(_root);
}

// Path: currencies
class _Translations$currencies$de extends Translations$currencies$en {
	_Translations$currencies$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get currency_converter => 'Währungsrechner';
	@override String get currency => 'Währung';
	@override String get currency_settings => 'Währungseinstellungen';
	@override String get currency_manager => 'Währungsmanager';
	@override String get currency_manager_descr => 'Konfiguriere Deine Währung und deren Wechselkurse mit anderen';
	@override String get preferred_currency => 'Bevorzugte/Basis Währung';
	@override String get tap_to_change_preferred_currency => 'Zum Ändern tippen';
	@override String get change_preferred_currency_title => 'Änder die bevorzugte Währung';
	@override String get change_preferred_currency_msg => 'Alle Statistiken und Budgets werden ab sofort in dieser Währung angezeigt. Konten und Transaktionen behalten die Währung, die sie hatten. Möchtest Du fortfahren?';
	@override late final _Translations$currencies$exchange_rate_form$de exchange_rate_form = _Translations$currencies$exchange_rate_form$de._(_root);
	@override late final _Translations$currencies$types$de types = _Translations$currencies$types$de._(_root);
	@override late final _Translations$currencies$currency_form$de currency_form = _Translations$currencies$currency_form$de._(_root);
	@override String get delete_all_success => 'Wechselkurse erfolgreich gelöscht';
	@override String get historical => 'Historische Kurse';
	@override String get historical_empty => 'Für diese Währung wurden keine historischen Wechselkurse gefunden';
	@override String get exchange_rate => 'Wechselkurs';
	@override String get exchange_rates => 'Wechselkurse';
	@override String get min_exchange_rate => 'Mindestwechselkurs';
	@override String get max_exchange_rate => 'Maximaler Wechselkurs';
	@override String get empty => 'Füge hier Wechselkurse hinzu, damit unsere Diagramme genauer sind, wenn Du Konten in anderen Währungen als Deiner Basiswährung hast';
	@override String get select_a_currency => 'Wähle eine Währung aus';
	@override String get search => 'Suche nach Name oder Währungscode';
}

// Path: tags
class _Translations$tags$de extends Translations$tags$en {
	_Translations$tags$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Label',
		other: 'Schlagworte',
	);
	@override late final _Translations$tags$form$de form = _Translations$tags$form$de._(_root);
	@override late final _Translations$tags$select$de select = _Translations$tags$select$de._(_root);
	@override String get empty_list => 'Du hast noch keine Schlagworte erstellt. Schlagworte und Kategorien sind eine gute Möglichkeit, Deine Bewegungen zu kategorisieren';
	@override String get without_tags => 'Ohne Schlagworte';
	@override String get add => 'Schlagwort hinzufügen';
	@override String get create => 'Label erstellen';
	@override String get create_success => 'Label erfolgreich erstellt';
	@override String get already_exists => 'Dieser Schlagwort-Name existiert bereits. ';
	@override String get edit => 'Schlagwort bearbeiten';
	@override String get edit_success => 'Schlagwort erfolgreich bearbeitet';
	@override String get delete_success => 'Kategorie erfolgreich gelöscht';
	@override String get delete_warning_header => 'Schlagwort löschen?';
	@override String get delete_warning_message => 'Durch diese Aktion werden keine Transaktionen gelöscht, die dieses Schlagwort haben.';
}

// Path: categories
class _Translations$categories$de extends Translations$categories$en {
	_Translations$categories$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get unknown => 'Unbekannte Kategorie';
	@override String get create => 'Kategorie erstellen';
	@override String get create_success => 'Kategorie korrekt erstellt';
	@override String get new_category => 'Neue Kategorie';
	@override String get already_exists => 'Der Name dieser Kategorie existiert bereits. Willst du es verändern?';
	@override String get edit => 'Kategorie bearbeiten';
	@override String get edit_success => 'Kategorie korrekt bearbeitet';
	@override String get name => 'Kategoriename';
	@override String get type => 'Kategorietyp';
	@override String get both_types => 'Beide Typen';
	@override String get subcategories => 'Unterkategorien';
	@override String get subcategories_add => 'Unterkategorie hinzufügen';
	@override String get make_parent => 'Zur Kategorie hinzufügen';
	@override String get make_child => 'Erstelle eine Unterkategorie';
	@override String make_child_warning1({required Object destiny}) => 'Diese Kategorie und ihre Unterkategorien werden zu Unterkategorien von <b>${destiny}</b>.';
	@override String make_child_warning2({required Object x, required Object destiny}) => 'Deine Transaktionen <b>(${x})</b> werden in die neuen Unterkategorien verschoben, die innerhalb der Kategorie <b>${destiny}</b> erstellt wurden.';
	@override String get make_child_success => 'Unterkategorien erfolgreich erstellt';
	@override String get merge => 'Mit einer anderen Kategorie zusammenführen';
	@override String merge_warning1({required Object x, required Object from, required Object destiny}) => 'Alle Transaktionen (${x}), die mit der Kategorie <b>${from}</b> verknüpft sind werden in die Kategorie <b>${destiny}</b> verschoben';
	@override String merge_warning2({required Object from}) => 'Die Kategorie <b>${from}</b> werden unwiderruflich gelöscht.';
	@override String get merge_success => 'Die Kategorie wurde erfolgreich zusammengeführt';
	@override String get delete_success => 'Kategorie wurde korrekt gelöscht';
	@override String get delete_warning_header => 'Kategorie löschen?';
	@override String delete_warning_message({required Object x}) => 'Durch diese Aktion werden alle Transaktionen unwiderruflich gelöscht <b>(${x})</b> im Zusammenhang mit dieser Kategorie.';
	@override late final _Translations$categories$select$de select = _Translations$categories$select$de._(_root);
}

// Path: budgets
class _Translations$budgets$de extends Translations$budgets$en {
	_Translations$budgets$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Budgets';
	@override String get status => 'Budgetstatus';
	@override String get repeated => 'Wiederkehrend';
	@override String get one_time => 'Einmalig';
	@override String get actives => 'Aktive';
	@override String get from_budgeted => 'übrig von ';
	@override String get days_left => 'Tage übrig';
	@override String get days_to_start => 'Tage bis Start';
	@override String get since_expiration => 'Tage seit Ablauf';
	@override String get no_budgets => 'Es scheint, dass in diesem Abschnitt keine Budgets angezeigt werden können. Beginne mit der Erstellung eines Budgets, indem Du auf die Schaltfläche unten klickst';
	@override String get delete => 'Budget löschen';
	@override String get delete_warning => 'Diese Aktion ist irreversibel. ';
	@override late final _Translations$budgets$form$de form = _Translations$budgets$form$de._(_root);
	@override late final _Translations$budgets$details$de details = _Translations$budgets$details$de._(_root);
	@override late final _Translations$budgets$target_timeline_statuses$de target_timeline_statuses = _Translations$budgets$target_timeline_statuses$de._(_root);
	@override late final _Translations$budgets$progress$de progress = _Translations$budgets$progress$de._(_root);
}

// Path: goals
class _Translations$goals$de extends Translations$goals$en {
	_Translations$goals$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ziele';
	@override String get status => 'Zielstatus';
	@override late final _Translations$goals$type$de type = _Translations$goals$type$de._(_root);
	@override String get empty_title => 'Keine Ziele gefunden';
	@override String get empty_description => 'Erstellen Sie ein neues Ziel, um Ihre Ersparnisse zu verfolgen!';
	@override String get delete => 'Ziel löschen';
	@override String get delete_warning => 'Diese Aktion ist unwiderruflich. Kategorien und Transaktionen, die sich auf dieses Ziel beziehen, werden nicht gelöscht.';
	@override late final _Translations$goals$form$de form = _Translations$goals$form$de._(_root);
	@override late final _Translations$goals$details$de details = _Translations$goals$details$de._(_root);
	@override late final _Translations$goals$target_timeline_statuses$de target_timeline_statuses = _Translations$goals$target_timeline_statuses$de._(_root);
	@override late final _Translations$goals$progress$de progress = _Translations$goals$progress$de._(_root);
}

// Path: debts
class _Translations$debts$de extends Translations$debts$en {
	_Translations$debts$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Debt',
		other: 'Debts',
	);
	@override late final _Translations$debts$form$de form = _Translations$debts$form$de._(_root);
	@override late final _Translations$debts$direction$de direction = _Translations$debts$direction$de._(_root);
	@override late final _Translations$debts$status$de status = _Translations$debts$status$de._(_root);
	@override late final _Translations$debts$details$de details = _Translations$debts$details$de._(_root);
	@override late final _Translations$debts$empty$de empty = _Translations$debts$empty$de._(_root);
	@override late final _Translations$debts$actions$de actions = _Translations$debts$actions$de._(_root);
}

// Path: target_timeline_statuses
class _Translations$target_timeline_statuses$de extends Translations$target_timeline_statuses$en {
	_Translations$target_timeline_statuses$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktiv';
	@override String get past => 'Abgeschlossen';
	@override String get future => 'Zukunft';
}

// Path: backup
class _Translations$backup$de extends Translations$backup$en {
	_Translations$backup$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get no_file_selected => 'Keine Datei ausgewählt';
	@override String get no_directory_selected => 'Kein Verzeichnis ausgewählt';
	@override late final _Translations$backup$export$de export = _Translations$backup$export$de._(_root);
	@override late final _Translations$backup$import$de import = _Translations$backup$import$de._(_root);
	@override late final _Translations$backup$about$de about = _Translations$backup$about$de._(_root);
}

// Path: settings
class _Translations$settings$de extends Translations$settings$en {
	_Translations$settings$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title_long => 'Einstellungen & Anpassung';
	@override String get title_short => 'Einstellungen';
	@override String get description => 'Thema, Sprache, Daten und mehr';
	@override String get edit_profile => 'Profil bearbeiten';
	@override late final _Translations$settings$general$de general = _Translations$settings$general$de._(_root);
	@override late final _Translations$settings$security$de security = _Translations$settings$security$de._(_root);
	@override late final _Translations$settings$transactions$de transactions = _Translations$settings$transactions$de._(_root);
	@override late final _Translations$settings$auto_import$de auto_import = _Translations$settings$auto_import$de._(_root);
	@override late final _Translations$settings$appearance$de appearance = _Translations$settings$appearance$de._(_root);
}

// Path: more
class _Translations$more$de extends Translations$more$en {
	_Translations$more$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Mehr';
	@override String get title_long => 'Weitere Aktionen';
	@override late final _Translations$more$search$de search = _Translations$more$search$de._(_root);
	@override late final _Translations$more$sections$de sections = _Translations$more$sections$de._(_root);
	@override late final _Translations$more$account$de account = _Translations$more$account$de._(_root);
	@override late final _Translations$more$theme$de theme = _Translations$more$theme$de._(_root);
	@override late final _Translations$more$ai$de ai = _Translations$more$ai$de._(_root);
	@override late final _Translations$more$data$de data = _Translations$more$data$de._(_root);
	@override late final _Translations$more$about_us$de about_us = _Translations$more$about_us$de._(_root);
	@override late final _Translations$more$help_us$de help_us = _Translations$more$help_us$de._(_root);
}

// Path: general.leave_without_saving
class _Translations$general$leave_without_saving$de extends Translations$general$leave_without_saving$en {
	_Translations$general$leave_without_saving$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ohne zu speichern verlassen?';
	@override String get message => 'Sie haben noch nicht gespeicherte Änderungen. Möchten Sie die Seite wirklich verlassen, ohne sie zu speichern?';
}

// Path: general.clipboard
class _Translations$general$clipboard$de extends Translations$general$clipboard$en {
	_Translations$general$clipboard$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String success({required Object x}) => '${x} in die Zwischenablage kopiert';
	@override String get error => 'Fehler beim Kopieren';
}

// Path: general.time
class _Translations$general$time$de extends Translations$general$time$en {
	_Translations$general$time$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get start_date => 'Startdatum';
	@override String get end_date => 'Enddatum';
	@override String get from_date => 'Ab Datum';
	@override String get until_date => 'Bis heute';
	@override String get date => 'Datum';
	@override String get datetime => 'Datum/Uhrzeit';
	@override String get time => 'Zeit';
	@override String get each => 'Jede';
	@override String get after => 'Nach';
	@override late final _Translations$general$time$ranges$de ranges = _Translations$general$time$ranges$de._(_root);
	@override late final _Translations$general$time$periodicity$de periodicity = _Translations$general$time$periodicity$de._(_root);
	@override late final _Translations$general$time$current$de current = _Translations$general$time$current$de._(_root);
	@override late final _Translations$general$time$all$de all = _Translations$general$time$all$de._(_root);
}

// Path: general.transaction_order
class _Translations$general$transaction_order$de extends Translations$general$transaction_order$en {
	_Translations$general$transaction_order$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Bestellvorgänge';
	@override String get category => 'Nach Kategorie';
	@override String get quantity => 'Nach Menge';
	@override String get date => 'Nach Datum';
}

// Path: general.validations
class _Translations$general$validations$de extends Translations$general$validations$en {
	_Translations$general$validations$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get form_error => 'Korrigiere die angegebenen Felder, um fortzufahren';
	@override String get required => 'Erforderliches Feld';
	@override String get positive => 'Sollte positiv sein';
	@override String min_number({required Object x}) => 'Sollte größer sein als ${x}';
	@override String max_number({required Object x}) => 'Sollte kleiner sein als ${x}';
}

// Path: financial_health.review
class _Translations$financial_health$review$de extends Translations$financial_health$review$en {
	_Translations$financial_health$review$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Sehr gut!';
			case GenderContext.female:
				return 'Sehr gut!';
		}
	}
	@override String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Gut';
			case GenderContext.female:
				return 'Gut';
		}
	}
	@override String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Durchschnitt';
			case GenderContext.female:
				return 'Durchschnitt';
		}
	}
	@override String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Mäßig';
			case GenderContext.female:
				return 'Mäßig';
		}
	}
	@override String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Sehr schlecht';
			case GenderContext.female:
				return 'Sehr schlecht';
		}
	}
	@override String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Unzureichende Daten';
			case GenderContext.female:
				return 'Unzureichende Daten';
		}
	}
	@override late final _Translations$financial_health$review$descr$de descr = _Translations$financial_health$review$descr$de._(_root);
}

// Path: financial_health.months_without_income
class _Translations$financial_health$months_without_income$de extends Translations$financial_health$months_without_income$en {
	_Translations$financial_health$months_without_income$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Überlebensrate';
	@override String get subtitle => 'Angesichts Deines Guthabens, wie viel Zeit kannst Du ohne Einkommen auskommen?';
	@override String get text_zero => 'Bei diesem Ausgabenniveau kannst Du keinen Monat ohne Einkommen überleben!';
	@override String get text_one => 'Bei diesem Ausgabenniveau kannst Du kaum etwa einen Monat ohne Einkommen überleben!';
	@override String text_other({required Object n}) => 'Du könntest ungefähr <b>${n} Monate</b> ohne Einkommen bei dieser Ausgabenrate überleben.';
	@override String get text_infinite => 'Du könntest ungefähr <b>Dein ganzes Leben lang</b> ohne Einkommen bei dieser Ausgabenrate überleben.';
	@override String get suggestion => 'Denke daran, dass es ratsam ist, dieses Verhältnis immer mindestens über 5 Monate zu halten. Wenn Du feststellst, dass Du nicht über ein ausreichendes Sparpolster verfügst, solltest Du unnötige Ausgaben reduzieren.';
	@override String get insufficient_data => 'Offenbar haben wir nicht genügend Ausgaben, um zu berechnen, wie viele Monate Du ohne Einkommen überleben könntest. Gib ein paar Transaktionen ein und komme hierher zurück, um Deine Finanzen zu überprüfen.';
}

// Path: financial_health.savings_percentage
class _Translations$financial_health$savings_percentage$de extends Translations$financial_health$savings_percentage$en {
	_Translations$financial_health$savings_percentage$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sparprozentsatz';
	@override String get subtitle => 'Welcher Teil Deines Einkommens wird in diesem Zeitraum nicht ausgegeben?';
	@override late final _Translations$financial_health$savings_percentage$text$de text = _Translations$financial_health$savings_percentage$text$de._(_root);
	@override String get suggestion => 'Denk daran, dass es ratsam ist, mindestens 15-20 % Deines Einkommens zu sparen.';
}

// Path: icon_selector.scopes
class _Translations$icon_selector$scopes$de extends Translations$icon_selector$scopes$en {
	_Translations$icon_selector$scopes$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get transport => 'Transport';
	@override String get money => 'Geld';
	@override String get food => 'Essen';
	@override String get medical => 'Gesundheit';
	@override String get entertainment => 'Freizeit';
	@override String get technology => 'Technologie';
	@override String get other => 'Andere';
	@override String get logos_financial_institutions => 'Finanzinstitute';
}

// Path: transaction.next_payments
class _Translations$transaction$next_payments$de extends Translations$transaction$next_payments$en {
	_Translations$transaction$next_payments$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get accept => 'Akzeptieren';
	@override String get skip => 'Überspringen';
	@override String get skip_success => 'Transaktion erfolgreich übersprungen';
	@override String get skip_dialog_title => 'Transaktion überspringen';
	@override String skip_dialog_msg({required Object date}) => 'Diese Aktion ist irreversibel.  ${date}';
	@override String get accept_today => 'Akzeptiere noch heute';
	@override String accept_in_required_date({required Object date}) => 'Akzeptierst Du das gewünschte Datum (${date})';
	@override String get accept_dialog_title => 'Akzeptierst Du die Transaktion';
	@override String get accept_dialog_msg_single => 'Der neue Status der Transaktion ist null. ';
	@override String accept_dialog_msg({required Object date}) => 'Diese Aktion erstellt eine neue Transaktion mit Datum ${date}. Du kannst die Details dieser Transaktion auf der Transaktionsseite überprüfen';
	@override String get recurrent_rule_finished => 'Die wiederkehrende Regel ist abgeschlossen, es sind keine weiteren Zahlungen mehr zu leisten!';
}

// Path: transaction.list
class _Translations$transaction$list$de extends Translations$transaction$list$en {
	_Translations$transaction$list$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get all => 'Alle Transaktionen';
	@override String get empty => 'Es wurden keine Transaktionen gefunden, die hier angezeigt werden könnten. ';
	@override String get searcher_placeholder => 'Suche nach Kategorie, Beschreibung...';
	@override String get searcher_no_results => 'Es wurden keine Transaktionen gefunden, die den Suchkriterien entsprechen';
	@override String get loading => 'Weitere Transaktionen werden geladen...';
	@override String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} ausgewählt',
		other: '${n} ausgewählt',
	);
	@override String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${n} Transaktion ausgewählt',
		other: '${n} Transaktionen ausgewählt',
	);
	@override late final _Translations$transaction$list$bulk_edit$de bulk_edit = _Translations$transaction$list$bulk_edit$de._(_root);
}

// Path: transaction.filters
class _Translations$transaction$filters$de extends Translations$transaction$filters$en {
	_Translations$transaction$filters$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transaktionsfilter';
	@override String get from_value => 'Ab Betrag';
	@override String get to_value => 'Bis zum Betrag';
	@override String from_value_def({required Object x}) => 'Von ${x}';
	@override String to_value_def({required Object x}) => 'Bis zu ${x}';
	@override String from_date_def({required Object date}) => 'Von der ${date}';
	@override String to_date_def({required Object date}) => 'Bis zum ${date}';
	@override String get reset => 'Filter zurücksetzen';
	@override late final _Translations$transaction$filters$saved$de saved = _Translations$transaction$filters$saved$de._(_root);
}

// Path: transaction.form
class _Translations$transaction$form$de extends Translations$transaction$form$en {
	_Translations$transaction$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$transaction$form$validators$de validators = _Translations$transaction$form$validators$de._(_root);
	@override String get title => 'Transaktionstitel';
	@override String get title_short => 'Titel';
	@override String get value => 'Wert der Transaktion';
	@override String get tap_to_see_more => 'Tippen, um weitere Details anzuzeigen';
	@override String get no_tags => '– Keine Tags –';
	@override String get description => 'Beschreibung';
	@override String get description_info => 'Tippe hier, um eine detailliertere Beschreibung dieser Transaktion einzugeben';
	@override String exchange_to_preferred_title({required Object currency}) => 'Wechselkurs zu ${currency}';
	@override String get exchange_to_preferred_in_date => 'Am Transaktionsdatum';
}

// Path: transaction.reversed
class _Translations$transaction$reversed$de extends Translations$transaction$reversed$en {
	_Translations$transaction$reversed$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Umgekehrte Transaktion';
	@override String get title_short => 'Umgekehrte Tr.';
	@override String get description_for_expenses => 'Obwohl es sich um eine Spesentransaktion handelt, weist sie einen positiven Betrag auf. ';
	@override String get description_for_incomes => 'Obwohl es sich um eine Einkommenstransaktion handelt, weist sie einen negativen Betrag auf. ';
}

// Path: transaction.status
class _Translations$transaction$status$de extends Translations$transaction$status$en {
	_Translations$transaction$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Status',
		other: 'Status',
	);
	@override String get display_long => 'Transaktionsstatus';
	@override String tr_status({required Object status}) => '${status} Transaktion';
	@override String get none => 'Ohne Status';
	@override String get none_descr => 'Transaktion ohne bestimmten Status';
	@override String get reconciled => 'Ausgeglichen';
	@override String get reconciled_descr => 'Diese Transaktion wurde bereits validiert und entspricht einer echten Transaktion Deiner Bank';
	@override String get unreconciled => 'Unausgeglichen';
	@override String get unreconciled_descr => 'Diese Transaktion wurde noch nicht validiert und erscheint daher noch nicht auf Deinem echten Bankkonten. ';
	@override String get pending => 'Ausstehend';
	@override String get pending_descr => 'Diese Transaktion steht noch aus und wird daher bei der Berechnung von Salden und Statistiken nicht berücksichtigt';
	@override String get voided => 'Entwertet';
	@override String get voided_descr => 'Transaktion aufgrund eines Zahlungsfehlers oder aus einem anderen Grund ungültig/storniert. ';
}

// Path: transaction.types
class _Translations$transaction$types$de extends Translations$transaction$types$en {
	_Translations$transaction$types$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Transaktionstyp',
		other: 'Transaktiontypen',
	);
	@override String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Einkommen',
		other: 'Einkommen',
	);
	@override String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Ausgaben',
		other: 'Ausgaben',
	);
	@override String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Überweisen',
		other: 'Überweisungen',
	);
}

// Path: transaction.receipt_import
class _Translations$transaction$receipt_import$de extends Translations$transaction$receipt_import$en {
	_Translations$transaction$receipt_import$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get entry_gallery => 'From receipt (gallery)';
	@override String get entry_camera => 'From receipt (camera)';
	@override String get processing_ocr => 'Processing OCR...';
	@override String get processing_ai => 'Processing AI...';
	@override String get processing_done => 'Done';
	@override String get review_title => 'Review receipt';
	@override String get review_subtitle => 'Validate and edit fields before creating the transaction';
	@override String get review_cta_continue => 'Continue';
	@override String get review_cta_retry => 'Retry';
	@override late final _Translations$transaction$receipt_import$error$de error = _Translations$transaction$receipt_import$error$de._(_root);
	@override late final _Translations$transaction$receipt_import$field$de field = _Translations$transaction$receipt_import$field$de._(_root);
}

// Path: transfer.form
class _Translations$transfer$form$de extends Translations$transfer$form$en {
	_Translations$transfer$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get from => 'Origin-Konto';
	@override String get to => 'Zielkonto';
	@override late final _Translations$transfer$form$value_in_destiny$de value_in_destiny = _Translations$transfer$form$value_in_destiny$de._(_root);
}

// Path: recurrent_transactions.details
class _Translations$recurrent_transactions$details$de extends Translations$recurrent_transactions$details$en {
	_Translations$recurrent_transactions$details$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wiederkehrende Transaktion';
	@override String get descr => 'Die nächsten Schritte für diese Transaktion werden unten angezeigt. Du kannst den ersten Schritt akzeptieren oder diesen Schritt auslassen';
	@override String get last_payment_info => 'Diese Bewegung ist die letzte der wiederkehrenden Regel, daher wird diese Regel beim Bestätigen dieser Aktion automatisch gelöscht';
	@override String get delete_header => 'Wiederkehrende Transaktion löschen';
	@override String get delete_message => 'Diese Aktion ist unumkehrbar und hat keinen Einfluss auf Transaktionen, die Du bereits bestätigt/bezahlt habst';
}

// Path: recurrent_transactions.status
class _Translations$recurrent_transactions$status$de extends Translations$recurrent_transactions$status$en {
	_Translations$recurrent_transactions$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String delayed_by({required Object x}) => 'Verzögert um ${x}d';
	@override String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'In ${n} Tag',
		other: 'In ${n} Tagen',
	);
}

// Path: account.types
class _Translations$account$types$de extends Translations$account$types$en {
	_Translations$account$types$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kontotyp';
	@override String get warning => 'Sobald der Kontotyp ausgewählt wurde, kann er in Zukunft nicht mehr geändert werden';
	@override String get normal => 'Normales Konto';
	@override String get normal_descr => 'Nützlich, um Deine täglichen Finanzen aufzuzeichnen. Es ist das gebräuchlichste Konto, das es Dir ermöglicht, Ausgaben, Einnahmen hinzuzufügen';
	@override String get saving => 'Sparkonto';
	@override String get saving_descr => 'Du kannst nur Geld von anderen Konten einzahlen und abheben. Perfekt geignet, um Geld zu sparen';
}

// Path: account.form
class _Translations$account$form$de extends Translations$account$form$en {
	_Translations$account$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Kontoname';
	@override String get name_placeholder => 'Beispiel: Sparkonto';
	@override String get notes => 'Notizen';
	@override String get notes_placeholder => 'Gebe einige Notizen/Beschreibungen zu diesem Konto ein';
	@override String get initial_balance => 'Anfangssaldo';
	@override String get current_balance => 'Aktueller Kontostand';
	@override String get create => 'Konto erstellen';
	@override String get edit => 'Konto bearbeiten';
	@override String get currency_not_found_warn => 'Du hast keine Informationen zu den Wechselkursen für diese Währung. Als Standardwechselkurs wird 1,0 verwendet. Du kannst das in den Einstellungen ändern';
	@override String get already_exists => 'Es gibt bereits ein Konto mit demselben Namen, bitte nutze einen anderen';
	@override String get tr_before_opening_date => 'Auf diesem Konto liegen Transaktionen vor, deren Datum vor dem Eröffnungsdatum liegt';
	@override String get iban => 'IBAN';
	@override String get swift => 'SWIFT';
}

// Path: account.delete
class _Translations$account$delete$de extends Translations$account$delete$en {
	_Translations$account$delete$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Konto löschen?';
	@override String get warning_text => 'Durch diese Aktion werden dieses Konto und alle seine Transaktionen gelöscht';
	@override String get success => 'Konto erfolgreich gelöscht';
}

// Path: account.close
class _Translations$account$close$de extends Translations$account$close$en {
	_Translations$account$close$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Konto schließen';
	@override String get title_short => 'Schließen';
	@override String get warn => 'Dieses Konto wird in bestimmten Einträgen nicht mehr angezeigt und Du kannst darin keine Transaktionen mit einem späteren als dem unten angegebenen Datum erstellen. Diese Aktion hat keine Auswirkungen auf Transaktionen oder Guthaben, und Du kannst dieses Konto auch jederzeit wieder eröffnen.';
	@override String get should_have_zero_balance => 'Um das Konto schließen zu können, muss der aktuelle Kontostand 0 betragen.  Bitte bearbeite das Konto, bevor du fortfährst';
	@override String get should_have_no_transactions => 'Auf diesem Konto liegen Transaktionen nach dem angegebenen Schlussdatum vor. Lösche sie oder bearbeite das Datum der Kontoschließung, bevor Du fortfährst';
	@override String get success => 'Konto erfolgreich geschlossen';
	@override String get unarchive_succes => 'Konto erfolgreich wiedereröffnet';
}

// Path: account.select
class _Translations$account$select$de extends Translations$account$select$en {
	_Translations$account$select$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get one => 'Wähle ein Konto aus';
	@override String get all => 'Alle Konten';
	@override String get multiple => 'Wähle Konten aus';
}

// Path: currencies.exchange_rate_form
class _Translations$currencies$exchange_rate_form$de extends Translations$currencies$exchange_rate_form$en {
	_Translations$currencies$exchange_rate_form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get equal_to_preferred_warn => 'Die Währung darf nicht mit der Benutzerwährung übereinstimmen';
	@override String get override_existing_warn => 'Für diese Währung existiert für dieses Datum bereits ein Wechselkurs. Wenn Sie fortfahren, wird die vorherige überschrieben';
	@override String get specify_a_currency => 'Bitte gib eine Währung an';
	@override String get add => 'Wechselkurs hinzufügen';
	@override String get add_success => 'Wechselkurs erfolgreich hinzugefügt';
	@override String get edit => 'Wechselkurs bearbeiten';
	@override String get edit_success => 'Wechselkurs erfolgreich bearbeitet';
	@override String get remove_all => 'Alle Wechselkurse löschen';
	@override String get remove_all_warning => 'Diese Aktion ist unwiderruflich und löscht alle Wechselkurse für diese Währung';
}

// Path: currencies.types
class _Translations$currencies$types$de extends Translations$currencies$types$en {
	_Translations$currencies$types$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Währungstyp';
	@override String get fiat => 'FIAT';
	@override String get crypto => 'Kryptowährung';
	@override String get other => 'Andere';
}

// Path: currencies.currency_form
class _Translations$currencies$currency_form$de extends Translations$currencies$currency_form$en {
	_Translations$currencies$currency_form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Anzeigename';
	@override String get code => 'Währungscode';
	@override String get symbol => 'Symbol';
	@override String get decimal_digits => 'Dezimalstellen';
	@override String get create => 'Währung erstellen';
	@override String get create_success => 'Währung erfolgreich erstellt';
	@override String get edit => 'Währung bearbeiten';
	@override String get edit_success => 'Währung erfolgreich bearbeitet';
	@override String get delete => 'Währung löschen';
	@override String get delete_success => 'Währung erfolgreich gelöscht';
	@override String get already_exists => 'Eine Währung mit diesem Code existiert bereits. Möglicherweise möchten Sie es bearbeiten';
}

// Path: tags.form
class _Translations$tags$form$de extends Translations$tags$form$en {
	_Translations$tags$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Schlagworte-Name';
	@override String get description => 'Beschreibung';
}

// Path: tags.select
class _Translations$tags$select$de extends Translations$tags$select$en {
	_Translations$tags$select$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Schlagworte auswählen';
	@override String get all => 'Alle Schlagworte';
}

// Path: categories.select
class _Translations$categories$select$de extends Translations$categories$select$en {
	_Translations$categories$select$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kategorien auswählen';
	@override String get select_one => 'Wähle eine Kategorie aus';
	@override String get select_subcategory => 'Wähle eine Unterkategorie';
	@override String get without_subcategory => 'Ohne Unterkategorie';
	@override String get all => 'Alle Kategorien';
	@override String get all_short => 'Alle';
}

// Path: budgets.form
class _Translations$budgets$form$de extends Translations$budgets$form$en {
	_Translations$budgets$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Budget hinzufügen';
	@override String get name => 'Budgetname';
	@override String get value => 'Menge begrenzen';
	@override String get create => 'Budget hinzufügen';
	@override String get create_success => 'Budget erfolgreich erstellt';
	@override String get edit => 'Budget bearbeiten';
	@override String get edit_success => 'Budget erfolgreich bearbeitet';
	@override String get negative_warn => 'Die Budgets dürfen keinen negativen Betrag haben';
}

// Path: budgets.details
class _Translations$budgets$details$de extends Translations$budgets$details$en {
	_Translations$budgets$details$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Budgetdetails';
	@override String get statistics => 'Statistiken';
	@override String get budget_value => 'Budgetiert';
	@override String get expend_evolution => 'Ausgabenentwicklung';
	@override String get no_transactions => 'Es scheint, dass Du im Zusammenhang mit diesem Budget keine Ausgaben getätigt hast';
}

// Path: budgets.target_timeline_statuses
class _Translations$budgets$target_timeline_statuses$de extends Translations$budgets$target_timeline_statuses$en {
	_Translations$budgets$target_timeline_statuses$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktives Budget';
	@override String get past => 'Abgeschlossenes Budget';
	@override String get future => 'Zukünftiges Budget';
}

// Path: budgets.progress
class _Translations$budgets$progress$de extends Translations$budgets$progress$en {
	_Translations$budgets$progress$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$budgets$progress$labels$de labels = _Translations$budgets$progress$labels$de._(_root);
	@override late final _Translations$budgets$progress$description$de description = _Translations$budgets$progress$description$de._(_root);
}

// Path: goals.type
class _Translations$goals$type$de extends Translations$goals$type$en {
	_Translations$goals$type$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Zieltyp';
	@override late final _Translations$goals$type$income$de income = _Translations$goals$type$income$de._(_root);
	@override late final _Translations$goals$type$expense$de expense = _Translations$goals$type$expense$de._(_root);
}

// Path: goals.form
class _Translations$goals$form$de extends Translations$goals$form$en {
	_Translations$goals$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get new_title => 'Neues Ziel';
	@override String get edit_title => 'Ziel bearbeiten';
	@override String get target_amount => 'Zielbetrag';
	@override String get initial_amount => 'Anfangsbetrag';
	@override String get name => 'Name';
	@override String get name_hint => 'Mein Sparziel';
	@override String get create_success => 'Ziel erfolgreich erstellt';
	@override String get edit_success => 'Ziel erfolgreich bearbeitet';
	@override String get negative_warn => 'Der Zielbetrag kann nicht negativ sein';
}

// Path: goals.details
class _Translations$goals$details$de extends Translations$goals$details$en {
	_Translations$goals$details$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Zieldetails';
	@override String get statistics => 'Statistiken';
	@override String get goal_value => 'Zielwert';
	@override String get evolution => 'Entwicklung';
	@override String get no_transactions => 'Es scheint, dass Sie keine Transaktionen im Zusammenhang mit diesem Ziel getätigt haben';
}

// Path: goals.target_timeline_statuses
class _Translations$goals$target_timeline_statuses$de extends Translations$goals$target_timeline_statuses$en {
	_Translations$goals$target_timeline_statuses$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktives Ziel';
	@override String get past => 'Abgeschlossenes Ziel';
	@override String get future => 'Zukünftiges Ziel';
}

// Path: goals.progress
class _Translations$goals$progress$de extends Translations$goals$progress$en {
	_Translations$goals$progress$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$goals$progress$labels$de labels = _Translations$goals$progress$labels$de._(_root);
	@override late final _Translations$goals$progress$description$de description = _Translations$goals$progress$description$de._(_root);
}

// Path: debts.form
class _Translations$debts$form$de extends Translations$debts$form$en {
	_Translations$debts$form$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get name => 'Debt name';
	@override String get initial_amount => 'Initial amount';
	@override String get total_amount => 'Total amount';
	@override String get step_initial_value => 'Initial value';
	@override String get step_details => 'Details';
	@override late final _Translations$debts$form$from_transaction$de from_transaction = _Translations$debts$form$from_transaction$de._(_root);
	@override late final _Translations$debts$form$from_amount$de from_amount = _Translations$debts$form$from_amount$de._(_root);
}

// Path: debts.direction
class _Translations$debts$direction$de extends Translations$debts$direction$en {
	_Translations$debts$direction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get lent => 'Lent';
	@override String get borrowed => 'Borrowed';
}

// Path: debts.status
class _Translations$debts$status$de extends Translations$debts$status$en {
	_Translations$debts$status$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active => 'Active';
	@override String get close => 'Closed';
}

// Path: debts.details
class _Translations$debts$details$de extends Translations$debts$details$en {
	_Translations$debts$details$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get collected_amount => 'Collected amount';
	@override String get remaining => 'Remaining';
	@override String get no_deadline => 'No deadline';
	@override String get due_today => 'Due today';
	@override String get per_day => '/ day';
	@override String get no_transactions => 'No transactions found';
}

// Path: debts.empty
class _Translations$debts$empty$de extends Translations$debts$empty$en {
	_Translations$debts$empty$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get no_debts_active => 'No active debts found';
	@override String get no_debts_closed => 'No closed debts found';
}

// Path: debts.actions
class _Translations$debts$actions$de extends Translations$debts$actions$en {
	_Translations$debts$actions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$debts$actions$edit$de edit = _Translations$debts$actions$edit$de._(_root);
	@override late final _Translations$debts$actions$delete$de delete = _Translations$debts$actions$delete$de._(_root);
	@override late final _Translations$debts$actions$add_register$de add_register = _Translations$debts$actions$add_register$de._(_root);
	@override late final _Translations$debts$actions$link_transaction$de link_transaction = _Translations$debts$actions$link_transaction$de._(_root);
	@override late final _Translations$debts$actions$unlink_transaction$de unlink_transaction = _Translations$debts$actions$unlink_transaction$de._(_root);
	@override late final _Translations$debts$actions$new_transaction$de new_transaction = _Translations$debts$actions$new_transaction$de._(_root);
	@override late final _Translations$debts$actions$create$de create = _Translations$debts$actions$create$de._(_root);
}

// Path: backup.export
class _Translations$backup$export$de extends Translations$backup$export$en {
	_Translations$backup$export$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Daten exportieren';
	@override String get title_short => 'Export';
	@override String get type_of_export => 'Art des Exports';
	@override String get other_options => 'Optionen';
	@override String get all => 'Vollständige Sicherung';
	@override String get all_descr => 'Exportiere alle Deine Daten (Konten, Transaktionen, Budgets, Einstellungen...). ';
	@override String get transactions => 'Sicherung der Transaktionen';
	@override String get transactions_descr => 'Exportiere Deine Transaktionen im CSV-Format, damit Du sie einfacher in anderen Programmen oder Anwendungen analysieren kannst.';
	@override String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '1 Transaktion zum Exportieren',
		other: '${n} Transaktionen zum Exportieren',
	);
	@override String get description => 'Lade Deine Daten in verschiedenen Formaten herunter';
	@override String get send_file => 'Datei senden';
	@override String get see_folder => 'Siehe Ordner';
	@override String success({required Object x}) => 'Datei erfolgreich gespeichert/heruntergeladen in ${x}';
	@override String get error => 'Fehler beim Herunterladen der Datei. ';
	@override String get dialog_title => 'Datei speichern/senden';
}

// Path: backup.import
class _Translations$backup$import$de extends Translations$backup$import$en {
	_Translations$backup$import$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Daten importieren';
	@override String get title_short => 'Import';
	@override String get restore_backup => 'Sicherung wiederherstellen';
	@override String get restore_backup_descr => 'Importiere eine zuvor gespeicherte Datenbank von NITIDO. Diese Aktion ersetzt alle aktuellen Anwendungsdaten durch die neuen Daten';
	@override String get restore_backup_warn_description => 'Beim Importieren einer neuen Datenbank gehen alle derzeit in der App gespeicherten Daten verloren. Es wird empfohlen, eine Sicherungskopie zu erstellen, bevor Du fortfährst. Lade hier keine Dateien hoch, deren Herkunft Du nicht kennst. Lade nur Dateien hoch, die Du zuvor von NITIDO heruntergeladen hast.';
	@override String get restore_backup_warn_title => 'Alle Daten überschreiben';
	@override String get select_other_file => 'Andere Datei auswählen';
	@override String get tap_to_select_file => 'Tippe, um eine Datei auszuwählen';
	@override late final _Translations$backup$import$manual_import$de manual_import = _Translations$backup$import$manual_import$de._(_root);
	@override String get success => 'Der Import wurde erfolgreich durchgeführt';
	@override String get error => 'Fehler beim Importieren der Datei. Bitte kontaktiere den Entwickler ramsesdb.dev@gmail.com';
	@override String get cancelled => 'Der Import wurde vom Benutzer abgebrochen';
}

// Path: backup.about
class _Translations$backup$about$de extends Translations$backup$about$en {
	_Translations$backup$about$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Informationen zu Deiner Datenbank';
	@override String get create_date => 'Erstellungsdatum';
	@override String get modify_date => 'Zuletzt geändert';
	@override String get last_backup => 'Letzte Sicherung';
	@override String get size => 'Größe';
}

// Path: settings.general
class _Translations$settings$general$de extends Translations$settings$general$en {
	_Translations$settings$general$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Allgemeine Einstellungen';
	@override String get menu_descr => 'Sprache, Datenschutz und mehr';
	@override String get show_all_decimals => 'Alle Nachkommastellen anzeigen';
	@override String get show_all_decimals_descr => 'Alle Dezimalstellen anzeigen, auch bei nachgestellten Nullen';
	@override late final _Translations$settings$general$language$de language = _Translations$settings$general$language$de._(_root);
	@override late final _Translations$settings$general$locale$de locale = _Translations$settings$general$locale$de._(_root);
}

// Path: settings.security
class _Translations$settings$security$de extends Translations$settings$security$en {
	_Translations$settings$security$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sicherheit';
	@override String get private_mode_at_launch => 'Privatmodus beim Start';
	@override String get private_mode_at_launch_descr => 'Starte die App standardmäßig im privaten Modus';
	@override String get private_mode => 'Privatmodus';
	@override String get private_mode_descr => 'Alle Geldwerte ausblenden';
	@override String get private_mode_activated => 'Privatmodus aktiviert';
	@override String get private_mode_deactivated => 'Privatmodus deaktiviert';
	@override late final _Translations$settings$security$biometric$de biometric = _Translations$settings$security$biometric$de._(_root);
}

// Path: settings.transactions
class _Translations$settings$transactions$de extends Translations$settings$transactions$en {
	_Translations$settings$transactions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Transaktionen';
	@override String get menu_descr => 'Konfigurieren Sie das Verhalten Ihrer Transaktionen';
	@override String get title => 'Transaktionseinstellungen';
	@override late final _Translations$settings$transactions$style$de style = _Translations$settings$transactions$style$de._(_root);
	@override late final _Translations$settings$transactions$swipe_actions$de swipe_actions = _Translations$settings$transactions$swipe_actions$de._(_root);
	@override late final _Translations$settings$transactions$default_values$de default_values = _Translations$settings$transactions$default_values$de._(_root);
	@override late final _Translations$settings$transactions$default_type$de default_type = _Translations$settings$transactions$default_type$de._(_root);
}

// Path: settings.auto_import
class _Translations$settings$auto_import$de extends Translations$settings$auto_import$en {
	_Translations$settings$auto_import$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Bank-Autoimport';
}

// Path: settings.appearance
class _Translations$settings$appearance$de extends Translations$settings$appearance$en {
	_Translations$settings$appearance$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Thema & Stil';
	@override String get menu_descr => 'Themenauswahl, Farben und andere Dinge im Zusammenhang mit dem Erscheinungsbild der App';
	@override String get theme_and_colors => 'Thema und Farben';
	@override late final _Translations$settings$appearance$theme$de theme = _Translations$settings$appearance$theme$de._(_root);
	@override String get amoled_mode => 'AMOLED-Modus';
	@override String get amoled_mode_descr => 'Verwende nach Möglichkeit einn rein schwarzen Hintergrund. Das wird den Akku von Geräten mit AMOLED-Bildschirmen etwas schonen.';
	@override String get dynamic_colors => 'Dynamische Farben';
	@override String get dynamic_colors_descr => 'Verwende wann immer möglich die Akzentfarbe des Systems';
	@override String get accent_color => 'Akzentfarbe';
	@override String get accent_color_descr => 'Wähle die Farbe aus, mit der die App bestimmte Teile der Benutzeroberfläche hervorhebt';
	@override String get text => 'Text';
	@override String get font => 'Schriftart';
	@override String get font_platform => 'Plattform';
}

// Path: more.search
class _Translations$more$search$de extends Translations$more$search$en {
	_Translations$more$search$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Search settings…';
}

// Path: more.sections
class _Translations$more$sections$de extends Translations$more$sections$en {
	_Translations$more$sections$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get quick_access => 'Quick access';
	@override String get management => 'Management';
	@override String get configuration => 'Configuration';
	@override String get data => 'Data';
	@override String get tools => 'Tools';
	@override String get about => 'About';
}

// Path: more.account
class _Translations$more$account$de extends Translations$more$account$en {
	_Translations$more$account$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get sign_out => 'Sign out';
	@override String get sync_active => 'Synced';
	@override String get sync_inactive => 'Sync disabled';
	@override String get no_account => 'No account linked';
	@override String get fallback_name => 'Your account';
	@override String get firebase_sync => 'Firebase-Synchronisation';
}

// Path: more.theme
class _Translations$more$theme$de extends Translations$more$theme$en {
	_Translations$more$theme$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Theme';
	@override String get system => 'System';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
	@override String get amoled => 'AMOLED mode';
	@override String get more_options => 'More appearance options';
}

// Path: more.ai
class _Translations$more$ai$de extends Translations$more$ai$en {
	_Translations$more$ai$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Niti';
	@override String get configure => 'Set up your financial assistant';
	@override String get active_with => 'Active · {provider}';
}

// Path: more.data
class _Translations$more$data$de extends Translations$more$data$en {
	_Translations$more$data$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Daten';
	@override String get display_descr => 'Exportiere und importiere Deine Daten, damit Du nichts verlierst';
	@override String get delete_all => 'Meine Daten löschen';
	@override String get delete_all_header1 => 'Höre genau dort auf, Padawan ⚠️⚠️';
	@override String get delete_all_message1 => 'Bist Du sicher, dass Du fortfahren möchtest? Alle Daten werden endgültig gelöscht und können nicht wiederhergestellt werden.';
	@override String get delete_all_header2 => 'Ein letzter Schritt ⚠️⚠️';
	@override String get delete_all_message2 => 'Durch das Löschen eines Kontos löschst Du alle Deine gespeicherten persönlichen Daten. Deine Konten, Transaktionen, Budgets und Kategorien werden gelöscht und können nicht wiederhergestellt werden. Bist Du damit einverstanden?';
}

// Path: more.about_us
class _Translations$more$about_us$de extends Translations$more$about_us$en {
	_Translations$more$about_us$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'App-Informationen';
	@override String get description => 'Finden Sie die Bedingungen von NITIDO und wichtige Informationen, und nehmen Sie Kontakt auf, um Fehler zu melden oder Ideen zu teilen';
	@override late final _Translations$more$about_us$legal$de legal = _Translations$more$about_us$legal$de._(_root);
	@override late final _Translations$more$about_us$project$de project = _Translations$more$about_us$project$de._(_root);
}

// Path: more.help_us
class _Translations$more$help_us$de extends Translations$more$help_us$en {
	_Translations$more$help_us$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Hilf uns';
	@override String get description => 'Finde heraus, wie Du NITIDO dabei helfen kannst, immer besser zu werden';
	@override String get rate_us => 'Bewerte uns';
	@override String get rate_us_descr => 'Jede Hilfe ist willkommen!';
	@override String get share => 'Teile  NITIDO';
	@override String get share_descr => 'Teile  unsere App mit Freunden und Familie';
	@override String get share_text => 'NITIDO! ';
	@override String get thanks => 'Danke schön!';
	@override String get thanks_long => 'Deine Beiträge zu NITIDO und anderen großen und kleinen Open-Source-Projekten machen großartige Projekte wie dieses möglich. Danke, dass Du dir die Zeit nimmst teilzunehmen';
	@override String get report => 'Melde Fehler, hinterlasse Vorschläge ...';
}

// Path: general.time.ranges
class _Translations$general$time$ranges$de extends Translations$general$time$ranges$en {
	_Translations$general$time$ranges$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Zeitbereich';
	@override String get it_repeat => 'Wiederholt';
	@override String get it_ends => 'Endet';
	@override String get forever => 'Für immer';
	@override late final _Translations$general$time$ranges$types$de types = _Translations$general$time$ranges$types$de._(_root);
	@override String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Jeder ${range}',
		other: 'Jeder ${n} ${range}',
	);
	@override String each_range_until_date({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Jeder ${range} bis ${day}',
		other: 'Jeder ${n} ${range} bis ${day}',
	);
	@override String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Jeder ${range} ${limit} mal',
		other: 'Jeder ${n} ${range} ${limit} mal',
	);
	@override String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Jeder ${range} einmal',
		other: 'Jeder ${n} ${range} einmal',
	);
	@override String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Monat',
		other: 'Monate',
	);
	@override String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Jahr',
		other: 'Jahre',
	);
	@override String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Tag',
		other: 'Tage',
	);
	@override String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Woche',
		other: 'Wochen',
	);
}

// Path: general.time.periodicity
class _Translations$general$time$periodicity$de extends Translations$general$time$periodicity$en {
	_Translations$general$time$periodicity$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Wiederholung';
	@override String get no_repeat => 'Keine Wiederholung';
	@override String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Wiederholung',
		other: 'Wiederholungen',
	);
	@override String get diary => 'Täglich';
	@override String get monthly => 'Monatlich';
	@override String get annually => 'Jährlich';
	@override String get quaterly => 'Vierteljährlich';
	@override String get weekly => 'Wöchentlich';
	@override String get custom => 'Brauch';
	@override String get infinite => 'Stets';
}

// Path: general.time.current
class _Translations$general$time$current$de extends Translations$general$time$current$en {
	_Translations$general$time$current$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get monthly => 'Diesen Monat';
	@override String get annually => 'Dieses Jahr';
	@override String get quaterly => 'Dieses Quartal';
	@override String get weekly => 'Diese Woche';
	@override String get infinite => 'Für immer';
	@override String get custom => 'Benutzerdefinierter Zeitraum';
}

// Path: general.time.all
class _Translations$general$time$all$de extends Translations$general$time$all$en {
	_Translations$general$time$all$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get diary => 'Täglich';
	@override String get monthly => 'Jeden Monat';
	@override String get annually => 'Jährlich';
	@override String get quaterly => 'Vierteljährlich';
	@override String get weekly => 'Jede Woche';
}

// Path: financial_health.review.descr
class _Translations$financial_health$review$descr$de extends Translations$financial_health$review$descr$en {
	_Translations$financial_health$review$descr$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get insufficient_data => 'Es sieht so aus, als hätten wir nicht genügend Ausgaben, um Deine finanzielle Lage zu berechnen. Füge in diesem Zeitraum einige Ausgaben/Einnahmen hinzu, damit wir Dir helfen können!';
	@override String get very_good => 'Glückwunsch! ';
	@override String get good => 'Großartig! ';
	@override String get normal => 'Deine finanzielle Lage entspricht in diesem Zeitraum mehr oder weniger dem Durchschnitt der übrigen Bevölkerung';
	@override String get bad => 'Es scheint, dass Deine finanzielle Situation noch nicht die beste ist. Erkunde den Rest der Diagramme, um mehr über Deine Finanzen zu erfahren';
	@override String get very_bad => 'Hmm, Deine finanzielle Lage ist weit unter dem, was sie sein sollte. Erkunde den Rest der Diagramme, um mehr über Deine Finanzen zu erfahren';
}

// Path: financial_health.savings_percentage.text
class _Translations$financial_health$savings_percentage$text$de extends Translations$financial_health$savings_percentage$text$en {
	_Translations$financial_health$savings_percentage$text$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String good({required Object value}) => 'Herzlichen Glückwunsch! Du hast es geschafft, während dieses Zeitraums <b>${value}%</b> Deines Einkommens zu sparen. Es scheint, dass Du bereits ein Experte sind, mache weiter so! ';
	@override String normal({required Object value}) => 'Herzlichen Glückwunsch! Du hast es geschafft, während dieses Zeitraums <b>${value}%</b> Deines Einkommens zu sparen';
	@override String bad({required Object value}) => 'Du hast es geschafft <b>${value}%</b> Deines Einkommens in diesem Zeitraum zu sparen . ';
	@override String get very_bad => 'Wow, du hast es in dieser Zeit nicht geschafft, etwas zu sparen.';
}

// Path: transaction.list.bulk_edit
class _Translations$transaction$list$bulk_edit$de extends Translations$transaction$list$bulk_edit$en {
	_Translations$transaction$list$bulk_edit$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get dates => 'Daten bearbeiten';
	@override String get categories => 'Kategorien bearbeiten';
	@override String get status => 'Status bearbeiten';
}

// Path: transaction.filters.saved
class _Translations$transaction$filters$saved$de extends Translations$transaction$filters$saved$en {
	_Translations$transaction$filters$saved$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gespeicherte Filter';
	@override String get new_title => 'Neuer Filter';
	@override String get edit_title => 'Filter bearbeiten';
	@override String get name_label => 'Filtername';
	@override String get name_hint => 'Mein benutzerdefinierter Filter';
	@override String get save_dialog_title => 'Filter speichern';
	@override String get save_tooltip => 'Aktuellen Filter speichern';
	@override String get load_tooltip => 'Gespeicherten Filter laden';
	@override String get empty_title => 'Keine gespeicherten Filter gefunden';
	@override String get empty_description => 'Speichern Sie Filter hier, um später schnell darauf zugreifen zu können.';
	@override String get save_success => 'Filter erfolgreich gespeichert';
	@override String get delete_success => 'Filter erfolgreich gelöscht';
}

// Path: transaction.form.validators
class _Translations$transaction$form$validators$de extends Translations$transaction$form$validators$en {
	_Translations$transaction$form$validators$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get zero => 'Der Wert einer Transaktion kann nicht gleich Null sein';
	@override String get date_max => 'Das ausgewählte Datum liegt nach dem aktuellen. ';
	@override String get date_after_account_creation => 'Du kannst keine Transaktion erstellen, deren Datum vor dem Erstellungsdatum des Kontos liegt, zu dem sie gehört';
	@override String get negative_transfer => 'Der Geldwert einer Überweisung darf nicht negativ sein';
	@override String get transfer_between_same_accounts => 'Das Ursprungs- und das Zielkonto dürfen nicht identisch sein';
	@override String get category_required => 'Wähle eine Kategorie, bevor du speicherst';
}

// Path: transaction.receipt_import.error
class _Translations$transaction$receipt_import$error$de extends Translations$transaction$receipt_import$error$en {
	_Translations$transaction$receipt_import$error$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get ocr_empty => 'No text was detected in the image';
	@override String get ai_failed => 'AI processing failed, local extraction was used';
	@override String get image_corrupt => 'The image appears to be corrupted';
	@override String get no_amount => 'Could not detect an amount';
	@override String get ambiguous_currency => 'Ambiguous currency, please review it before continuing';
}

// Path: transaction.receipt_import.field
class _Translations$transaction$receipt_import$field$de extends Translations$transaction$receipt_import$field$en {
	_Translations$transaction$receipt_import$field$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get amount => 'Amount';
	@override String get currency => 'Currency';
	@override String get date => 'Date';
	@override String get type => 'Type';
	@override String get counterparty => 'Counterparty';
	@override String get reference => 'Reference';
}

// Path: transfer.form.value_in_destiny
class _Translations$transfer$form$value_in_destiny$de extends Translations$transfer$form$value_in_destiny$en {
	_Translations$transfer$form$value_in_destiny$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Am Zielkonto überwiesener Betrag';
	@override String amount_short({required Object amount}) => '${amount} zum Zielkonto';
}

// Path: budgets.progress.labels
class _Translations$budgets$progress$labels$de extends Translations$budgets$progress$labels$en {
	_Translations$budgets$progress$labels$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Auf Kurs';
	@override String get active_overspending => 'Mehrausgaben';
	@override String get active_indeterminate => 'Aktiv';
	@override String get success => 'Erreicht';
	@override String get fail => 'Budget überschritten';
}

// Path: budgets.progress.description
class _Translations$budgets$progress$description$de extends Translations$budgets$progress$description$en {
	_Translations$budgets$progress$description$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Sie können ${dailyAmount} pro Tag für die verbleibenden ${remainingDays} Tage ausgeben';
	@override String active_overspending({required Object dailyAmount, required Object remainingDays}) => 'Um wieder auf Kurs zu kommen, sollten Sie Ihre Ausgaben auf ${dailyAmount} pro Tag für die verbleibenden ${remainingDays} Tage begrenzen';
	@override String active_indeterminate({required Object amount}) => 'Sie haben noch ${amount} zum Ausgeben übrig.';
	@override String active_exceeded({required Object amount}) => 'Sie haben Ihr Budgetlimit bereits um ${amount} überschritten. Wenn Sie keine Einnahmen für dieses Budget finden, sollten Sie für den Rest des Zeitraums keine Ausgaben mehr tätigen';
	@override String get success => 'Gute Arbeit! Dieses Budget wurde erfolgreich abgeschlossen. Erstellen Sie weiterhin Budgets, um Ihre Ausgaben zu verwalten';
	@override String fail({required Object amount}) => 'Sie haben das Budget um ${amount} überschritten. Versuchen Sie beim nächsten Mal vorsichtiger zu sein!';
}

// Path: goals.type.income
class _Translations$goals$type$income$de extends Translations$goals$type$income$en {
	_Translations$goals$type$income$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sparziel';
	@override String get descr => 'Ideal zum Sparen. Du bist erfolgreich, wenn der Saldo dein Ziel übersteigt.';
}

// Path: goals.type.expense
class _Translations$goals$type$expense$de extends Translations$goals$type$expense$en {
	_Translations$goals$type$expense$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ausgabenziel';
	@override String get descr => 'Verfolge, wie viel du ausgibst, und versuche, einen Zielbetrag zu erreichen. Gut für Spenden, Wohltätigkeit...';
}

// Path: goals.progress.labels
class _Translations$goals$progress$labels$de extends Translations$goals$progress$labels$en {
	_Translations$goals$progress$labels$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Auf dem richtigen Weg';
	@override String get active_behind_schedule => 'Hinter dem Zeitplan';
	@override String get active_indeterminate => 'Aktiv';
	@override String get success => 'Ziel erreicht';
	@override String get fail => 'Ziel gescheitert';
}

// Path: goals.progress.description
class _Translations$goals$progress$description$de extends Translations$goals$progress$description$en {
	_Translations$goals$progress$description$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object remainingDays, required Object dailyAmount}) => 'Sie sind auf dem richtigen Weg, Ihr Ziel zu erreichen! Sie müssen für die verbleibenden ${remainingDays} Tage pro Tag ${dailyAmount} sparen';
	@override String active_behind_schedule({required Object dailyAmount, required Object remainingDays}) => 'Sie sind im Rückstand. Sie müssen ${dailyAmount} pro Tag sparen, um Ihr Ziel in ${remainingDays} Tagen zu erreichen';
	@override String active_indeterminate({required Object amount}) => 'Sie benötigen ${amount} mehr, um Ihr Ziel zu erreichen.';
	@override String get success => 'Glückwunsch! Du hast dein Ziel erreicht.';
	@override String fail({required Object amount}) => 'Sie haben Ihr Ziel um ${amount} verfehlt.';
}

// Path: debts.form.from_transaction
class _Translations$debts$form$from_transaction$de extends Translations$debts$form$from_transaction$en {
	_Translations$debts$form$from_transaction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'From a transaction';
	@override String get tap_to_select => 'Tap to select a transaction';
}

// Path: debts.form.from_amount
class _Translations$debts$form$from_amount$de extends Translations$debts$form$from_amount$en {
	_Translations$debts$form$from_amount$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'From an initial amount';
	@override String get description => 'This amount will not be taken into account for statistics';
}

// Path: debts.actions.edit
class _Translations$debts$actions$edit$de extends Translations$debts$actions$edit$en {
	_Translations$debts$actions$edit$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Edit debt';
	@override String get success => 'Debt edited successfully';
}

// Path: debts.actions.delete
class _Translations$debts$actions$delete$de extends Translations$debts$actions$delete$en {
	_Translations$debts$actions$delete$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Delete this debt?';
	@override String get warning_text => 'This action cannot be undone.';
}

// Path: debts.actions.add_register
class _Translations$debts$actions$add_register$de extends Translations$debts$actions$add_register$en {
	_Translations$debts$actions$add_register$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add movement';
	@override String get success => 'Movement added';
	@override String get fab_label => 'Add register';
	@override String get modal_title => 'Add register to this debt';
	@override String get modal_subtitle => 'Choose an option';
}

// Path: debts.actions.link_transaction
class _Translations$debts$actions$link_transaction$de extends Translations$debts$actions$link_transaction$en {
	_Translations$debts$actions$link_transaction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Link existing transaction';
	@override String get description => 'Choose a record to link';
	@override String get success => 'Transaction linked';
	@override String creating({required Object name}) => 'Creating a transaction linked to ${name}';
}

// Path: debts.actions.unlink_transaction
class _Translations$debts$actions$unlink_transaction$de extends Translations$debts$actions$unlink_transaction$en {
	_Translations$debts$actions$unlink_transaction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unlink from debt';
	@override String get warning_text => 'This transaction will no longer be associated.';
	@override String get success => 'Transaction unlinked';
}

// Path: debts.actions.new_transaction
class _Translations$debts$actions$new_transaction$de extends Translations$debts$actions$new_transaction$en {
	_Translations$debts$actions$new_transaction$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add new transaction';
	@override String get description => 'Create a new transaction linked to this debt';
}

// Path: debts.actions.create
class _Translations$debts$actions$create$de extends Translations$debts$actions$create$en {
	_Translations$debts$actions$create$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create debt';
	@override String get success => 'Debt created successfully';
}

// Path: backup.import.manual_import
class _Translations$backup$import$manual_import$de extends Translations$backup$import$manual_import$en {
	_Translations$backup$import$manual_import$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Manueller Import';
	@override String get descr => 'Importiere Transaktionen manuell aus einer CSV-Datei';
	@override String get default_account => 'Standardkonto';
	@override String get remove_default_account => 'Standardkonto entfernen';
	@override String get default_category => 'Standardkategorie';
	@override String get select_a_column => 'Wählen eine Spalte aus der CSV-Datei aus';
	@override List<String> get steps => [
		'Wähle Deine Datei aus',
		'Spalte für Menge',
		'Spalte für Konto',
		'Spalte für Kategorie',
		'Spalte für Datum',
		'andere Spalten',
	];
	@override List<String> get steps_descr => [
		'Wähle eine CSV-Datei von Deinem Gerät aus. Stelle sicher, dass die erste Zeile den Namen der einzelnen Spalten enthält',
		'Wählen die Spalte aus, in der der Wert jeder Transaktion angegeben ist. Verwende negative Werte für Ausgaben und positive Werte für Einnahmen. Verwende einen Punkt als Dezimaltrennzeichen',
		'Wähle die Spalte aus, in der das Konto angegeben ist, zu dem jede Transaktion gehört. Du kannst auch ein Standardkonto auswählen, falls wir das von Dir gewünschte Konto nicht finden können. Wenn Du kein Standardkonto angibst, wird eines mit demselben Namen erstellt ',
		'Gebe die Spalte an, in der sich der Name der Transaktionskategorie befindet. Du musst eine Standardkategorie angeben, damit wir diese Kategorie den Transaktionen zuordnen können, falls die Kategorie nicht gefunden werden kann.',
		'Wähle die Spalte aus, in der das Datum jeder Transaktion angegeben ist. Wird nichts angegeben, werden die Transaktionen mit dem aktuellen Datum erstellt.',
		'Gibt die Spalten für andere optionale Transaktionsattribute an',
	];
	@override String success({required Object x}) => 'Erfolgreich ${x} Transaktionen importiert';
}

// Path: settings.general.language
class _Translations$settings$general$language$de extends Translations$settings$general$language$en {
	_Translations$settings$general$language$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get section => 'Sprache und Texte';
	@override String get title => 'App-Sprache';
	@override String get descr => 'Sprache, in der die Texte in der App angezeigt werden';
	@override String get help => 'Wenn an den Übersetzungen dieser App mitarbeiten möchten, kannst du dich an <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>unser Beschreibung</a> wenden';
}

// Path: settings.general.locale
class _Translations$settings$general$locale$de extends Translations$settings$general$locale$en {
	_Translations$settings$general$locale$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Region';
	@override String get auto => 'System';
	@override String get descr => 'Lege das für Datumsangaben, Zahlen usw. zu verwendende Format fest.';
	@override String get warn => 'Wenn Du die Region änderst, wird die App aktualisiert';
	@override String get first_day_of_week => 'Erster Tag der Woche';
}

// Path: settings.security.biometric
class _Translations$settings$security$biometric$de extends Translations$settings$security$biometric$en {
	_Translations$settings$security$biometric$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Use fingerprint/biometrics';
	@override String get descr => 'Require authentication when opening the app';
	@override String get section_title => 'Biometrische Sperre';
}

// Path: settings.transactions.style
class _Translations$settings$transactions$style$de extends Translations$settings$transactions$style$en {
	_Translations$settings$transactions$style$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transaktionsstil';
	@override String get subtitle => 'Konfigurieren Sie das Aussehen von Transaktionen in Listen';
	@override String get show_tags => 'Tags anzeigen';
	@override String get show_time => 'Zeit anzeigen';
}

// Path: settings.transactions.swipe_actions
class _Translations$settings$transactions$swipe_actions$de extends Translations$settings$transactions$swipe_actions$en {
	_Translations$settings$transactions$swipe_actions$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Wischaktionen';
	@override String get choose_description => 'Wählen Sie aus, welche Aktion ausgelöst wird, wenn Sie mit dieser Wischrichtung über ein Transaktionselement in der Liste wischen';
	@override String get swipe_left => 'Wischen Sie nach links';
	@override String get swipe_right => 'Wischen Sie nach rechts';
	@override String get none => 'Keine Aktion';
	@override String get toggle_reconciled => 'Toggle abgeglichen';
	@override String get toggle_pending => 'Umschalten steht aus';
	@override String get toggle_voided => 'Umschalten ungültig';
	@override String get toggle_unreconciled => 'Nicht abgestimmt umschalten';
	@override String get remove_status => 'Status entfernen';
}

// Path: settings.transactions.default_values
class _Translations$settings$transactions$default_values$de extends Translations$settings$transactions$default_values$en {
	_Translations$settings$transactions$default_values$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Default Form Values';
	@override String get page_title => 'New Transaction: Default Form Values';
	@override String get reuse_last_transaction => 'Reuse Last Transaction Values';
	@override String get reuse_last_transaction_descr => 'Automatically fill the form with some values from the last created transaction';
	@override String get fields_to_reuse => 'Fields to reuse';
	@override String get reuse_last_values_modal_descr => 'Select the fields that should be pre-filled with the values from the last created transaction.';
	@override String get default_values_separator => 'Default Values';
	@override String get default_category => 'Default Category';
	@override String get default_status => 'Default Status';
	@override String get default_tags => 'Default Tags';
	@override String get no_tags_selected => 'No tags selected';
}

// Path: settings.transactions.default_type
class _Translations$settings$transactions$default_type$de extends Translations$settings$transactions$default_type$en {
	_Translations$settings$transactions$default_type$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Default Type';
	@override String get modal_title => 'Select Default Type';
}

// Path: settings.appearance.theme
class _Translations$settings$appearance$theme$de extends Translations$settings$appearance$theme$en {
	_Translations$settings$appearance$theme$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Thema';
	@override String get auto => 'System';
	@override String get light => 'Hell';
	@override String get dark => 'Dunkel';
}

// Path: more.about_us.legal
class _Translations$more$about_us$legal$de extends Translations$more$about_us$legal$en {
	_Translations$more$about_us$legal$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Rechtliche Informationen';
	@override String get privacy => 'Datenschutzrichtlinie';
	@override String get terms => 'Nutzungsbedingungen';
	@override String get licenses => 'Lizenzen';
}

// Path: more.about_us.project
class _Translations$more$about_us$project$de extends Translations$more$about_us$project$en {
	_Translations$more$about_us$project$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get display => 'Projekt';
	@override String get contributors => 'Mitarbeiter';
	@override String get contributors_descr => 'Alle Entwickler, die NITIDO wachsen lassen haben';
	@override String get contact => 'Kontaktiere uns';
}

// Path: general.time.ranges.types
class _Translations$general$time$ranges$types$de extends Translations$general$time$ranges$types$en {
	_Translations$general$time$ranges$types$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get cycle => 'Zyklen';
	@override String get last_days => 'Letzte Tage';
	@override String last_days_form({required Object x}) => '${x} Vortage';
	@override String get all => 'Immer';
	@override String get date_range => 'Benutzerdefinierter Zeitraum';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'Abbrechen',
			'ui_actions.confirm' => 'Bestätigen',
			'ui_actions.continue_text' => 'Weiter',
			'ui_actions.save' => 'Speichern',
			'ui_actions.save_changes' => 'Änderungen speichern',
			'ui_actions.close_and_save' => 'Speichern und schließen',
			'ui_actions.add' => 'Hinzufügen',
			'ui_actions.edit' => 'Bearbeiten',
			'ui_actions.delete' => 'Löschen',
			'ui_actions.see_more' => 'Mehr anzeigen',
			'ui_actions.select_all' => 'Alles auswählen',
			'ui_actions.deselect_all' => 'Alles abwählen',
			'ui_actions.select' => 'Auswählen',
			'ui_actions.search' => 'Suchen',
			'ui_actions.filter' => 'Filtern',
			'ui_actions.reset' => 'Zurücksetzen',
			'ui_actions.submit' => 'Absenden',
			'ui_actions.next' => 'Weiter',
			'ui_actions.previous' => 'Zurück',
			'ui_actions.back' => 'Zurück',
			'ui_actions.reload' => 'Neu laden',
			'ui_actions.view' => 'Ansehen',
			'ui_actions.download' => 'Herunterladen',
			'ui_actions.upload' => 'Hochladen',
			'ui_actions.retry' => 'Erneut versuchen',
			'ui_actions.copy' => 'Kopieren',
			'ui_actions.paste' => 'Einfügen',
			'ui_actions.undo' => 'Rückgängig',
			'ui_actions.redo' => 'Wiederholen',
			'ui_actions.open' => 'Öffnen',
			'ui_actions.close' => 'Schließen',
			'ui_actions.apply' => 'Anwenden',
			'ui_actions.discard' => 'Verwerfen',
			'ui_actions.refresh' => 'Aktualisieren',
			'ui_actions.share' => 'Teilen',
			'general.or' => 'oder',
			'general.understood' => 'Verstanden',
			'general.unspecified' => 'Nicht spezifiziert',
			'general.quick_actions' => 'Schnelle Aktionen',
			'general.details' => 'Details',
			'general.balance' => 'Kontostand',
			'general.account' => 'Konto',
			'general.accounts' => 'Konten',
			'general.categories' => 'Kategorien',
			'general.category' => 'Kategorie',
			'general.today' => 'Heute',
			'general.yesterday' => 'Gestern',
			'general.filters' => 'Filter',
			'general.empty_warn' => 'Ops! Das ist sehr leer',
			'general.search_no_results' => 'Keine Artikel entsprechen Ihren Suchkriterien',
			'general.insufficient_data' => 'Unzureichende Daten',
			'general.show_more_fields' => 'Weitere Felder anzeigen',
			'general.show_less_fields' => 'Weniger Felder anzeigen',
			'general.tap_to_search' => 'Zum Suchen tippen',
			'general.delete_success' => 'Element erfolgreich gelöscht',
			'general.leave_without_saving.title' => 'Ohne zu speichern verlassen?',
			'general.leave_without_saving.message' => 'Sie haben noch nicht gespeicherte Änderungen. Möchten Sie die Seite wirklich verlassen, ohne sie zu speichern?',
			'general.clipboard.success' => ({required Object x}) => '${x} in die Zwischenablage kopiert',
			'general.clipboard.error' => 'Fehler beim Kopieren',
			'general.time.start_date' => 'Startdatum',
			'general.time.end_date' => 'Enddatum',
			'general.time.from_date' => 'Ab Datum',
			'general.time.until_date' => 'Bis heute',
			'general.time.date' => 'Datum',
			'general.time.datetime' => 'Datum/Uhrzeit',
			'general.time.time' => 'Zeit',
			'general.time.each' => 'Jede',
			'general.time.after' => 'Nach',
			'general.time.ranges.display' => 'Zeitbereich',
			'general.time.ranges.it_repeat' => 'Wiederholt',
			'general.time.ranges.it_ends' => 'Endet',
			'general.time.ranges.forever' => 'Für immer',
			'general.time.ranges.types.cycle' => 'Zyklen',
			'general.time.ranges.types.last_days' => 'Letzte Tage',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => '${x} Vortage',
			'general.time.ranges.types.all' => 'Immer',
			'general.time.ranges.types.date_range' => 'Benutzerdefinierter Zeitraum',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Jeder ${range}', other: 'Jeder ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Jeder ${range} bis ${day}', other: 'Jeder ${n} ${range} bis ${day}', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Jeder ${range} ${limit} mal', other: 'Jeder ${n} ${range} ${limit} mal', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Jeder ${range} einmal', other: 'Jeder ${n} ${range} einmal', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Monat', other: 'Monate', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Jahr', other: 'Jahre', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Tag', other: 'Tage', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Woche', other: 'Wochen', ), 
			'general.time.periodicity.display' => 'Wiederholung',
			'general.time.periodicity.no_repeat' => 'Keine Wiederholung',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Wiederholung', other: 'Wiederholungen', ), 
			'general.time.periodicity.diary' => 'Täglich',
			'general.time.periodicity.monthly' => 'Monatlich',
			'general.time.periodicity.annually' => 'Jährlich',
			'general.time.periodicity.quaterly' => 'Vierteljährlich',
			'general.time.periodicity.weekly' => 'Wöchentlich',
			'general.time.periodicity.custom' => 'Brauch',
			'general.time.periodicity.infinite' => 'Stets',
			'general.time.current.monthly' => 'Diesen Monat',
			'general.time.current.annually' => 'Dieses Jahr',
			'general.time.current.quaterly' => 'Dieses Quartal',
			'general.time.current.weekly' => 'Diese Woche',
			'general.time.current.infinite' => 'Für immer',
			'general.time.current.custom' => 'Benutzerdefinierter Zeitraum',
			'general.time.all.diary' => 'Täglich',
			'general.time.all.monthly' => 'Jeden Monat',
			'general.time.all.annually' => 'Jährlich',
			'general.time.all.quaterly' => 'Vierteljährlich',
			'general.time.all.weekly' => 'Jede Woche',
			'general.transaction_order.display' => 'Bestellvorgänge',
			'general.transaction_order.category' => 'Nach Kategorie',
			'general.transaction_order.quantity' => 'Nach Menge',
			'general.transaction_order.date' => 'Nach Datum',
			'general.validations.form_error' => 'Korrigiere die angegebenen Felder, um fortzufahren',
			'general.validations.required' => 'Erforderliches Feld',
			'general.validations.positive' => 'Sollte positiv sein',
			'general.validations.min_number' => ({required Object x}) => 'Sollte größer sein als ${x}',
			'general.validations.max_number' => ({required Object x}) => 'Sollte kleiner sein als ${x}',
			'home.title' => 'Übersicht',
			'home.filter_transactions' => 'Transaktionen filtern',
			'home.hello_day' => 'Guten Morgen,',
			'home.hello_night' => 'Gute Nacht,',
			'home.thanks_for_trusting' => 'Danke für dein Vertrauen ❤️',
			'home.total_balance' => 'Gesamtbilanz',
			'home.my_accounts' => 'Meine Konten',
			'home.active_accounts' => 'Aktive Konten',
			'home.no_accounts' => 'Es wurden noch keine Konten erstellt',
			'home.no_accounts_descr' => 'Beginne, die ganze Magie von NITIDO zu nutzen. ',
			'home.last_transactions' => 'Letzte Transaktionen',
			'home.should_create_account_header' => 'Hoppla!',
			'home.should_create_account_message' => 'Du musst über mindestens ein nicht archiviertes Konto verfügen, bevor Du mit der Erstellung von Transaktionen beginnen kannst',
			'financial_health.display' => 'Finanzielle Lage',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Sehr gut!'; case GenderContext.female: return 'Sehr gut!'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Gut'; case GenderContext.female: return 'Gut'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Durchschnitt'; case GenderContext.female: return 'Durchschnitt'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Mäßig'; case GenderContext.female: return 'Mäßig'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Sehr schlecht'; case GenderContext.female: return 'Sehr schlecht'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Unzureichende Daten'; case GenderContext.female: return 'Unzureichende Daten'; } }, 
			'financial_health.review.descr.insufficient_data' => 'Es sieht so aus, als hätten wir nicht genügend Ausgaben, um Deine finanzielle Lage zu berechnen. Füge in diesem Zeitraum einige Ausgaben/Einnahmen hinzu, damit wir Dir helfen können!',
			'financial_health.review.descr.very_good' => 'Glückwunsch! ',
			'financial_health.review.descr.good' => 'Großartig! ',
			'financial_health.review.descr.normal' => 'Deine finanzielle Lage entspricht in diesem Zeitraum mehr oder weniger dem Durchschnitt der übrigen Bevölkerung',
			'financial_health.review.descr.bad' => 'Es scheint, dass Deine finanzielle Situation noch nicht die beste ist. Erkunde den Rest der Diagramme, um mehr über Deine Finanzen zu erfahren',
			'financial_health.review.descr.very_bad' => 'Hmm, Deine finanzielle Lage ist weit unter dem, was sie sein sollte. Erkunde den Rest der Diagramme, um mehr über Deine Finanzen zu erfahren',
			'financial_health.months_without_income.title' => 'Überlebensrate',
			'financial_health.months_without_income.subtitle' => 'Angesichts Deines Guthabens, wie viel Zeit kannst Du ohne Einkommen auskommen?',
			'financial_health.months_without_income.text_zero' => 'Bei diesem Ausgabenniveau kannst Du keinen Monat ohne Einkommen überleben!',
			'financial_health.months_without_income.text_one' => 'Bei diesem Ausgabenniveau kannst Du kaum etwa einen Monat ohne Einkommen überleben!',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'Du könntest ungefähr <b>${n} Monate</b> ohne Einkommen bei dieser Ausgabenrate überleben.',
			'financial_health.months_without_income.text_infinite' => 'Du könntest ungefähr <b>Dein ganzes Leben lang</b> ohne Einkommen bei dieser Ausgabenrate überleben.',
			'financial_health.months_without_income.suggestion' => 'Denke daran, dass es ratsam ist, dieses Verhältnis immer mindestens über 5 Monate zu halten. Wenn Du feststellst, dass Du nicht über ein ausreichendes Sparpolster verfügst, solltest Du unnötige Ausgaben reduzieren.',
			'financial_health.months_without_income.insufficient_data' => 'Offenbar haben wir nicht genügend Ausgaben, um zu berechnen, wie viele Monate Du ohne Einkommen überleben könntest. Gib ein paar Transaktionen ein und komme hierher zurück, um Deine Finanzen zu überprüfen.',
			'financial_health.savings_percentage.title' => 'Sparprozentsatz',
			'financial_health.savings_percentage.subtitle' => 'Welcher Teil Deines Einkommens wird in diesem Zeitraum nicht ausgegeben?',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Herzlichen Glückwunsch! Du hast es geschafft, während dieses Zeitraums <b>${value}%</b> Deines Einkommens zu sparen. Es scheint, dass Du bereits ein Experte sind, mache weiter so! ',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Herzlichen Glückwunsch! Du hast es geschafft, während dieses Zeitraums <b>${value}%</b> Deines Einkommens zu sparen',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'Du hast es geschafft <b>${value}%</b> Deines Einkommens in diesem Zeitraum zu sparen . ',
			'financial_health.savings_percentage.text.very_bad' => 'Wow, du hast es in dieser Zeit nicht geschafft, etwas zu sparen.',
			'financial_health.savings_percentage.suggestion' => 'Denk daran, dass es ratsam ist, mindestens 15-20 % Deines Einkommens zu sparen.',
			'stats.title' => 'Statistiken',
			'stats.balance' => 'Kontostand',
			'stats.final_balance' => 'Schlussstand',
			'stats.balance_by_account' => 'Saldo nach Konten',
			'stats.balance_by_account_subtitle' => 'Wo habe ich das meiste Geld?',
			'stats.balance_by_currency' => 'Saldo nach Währung',
			'stats.balance_by_currency_subtitle' => 'Wie viel Geld habe ich in Fremdwährung?',
			'stats.balance_evolution' => 'Trend',
			'stats.balance_evolution_subtitle' => 'Habe ich mehr Geld als vorher?',
			'stats.compared_to_previous_period' => 'Im Vergleich zur Vorperiode',
			'stats.cash_flow' => 'Cashflow',
			'stats.cash_flow_subtitle' => 'Gebe ich weniger aus, als ich verdiene?',
			'stats.by_periods' => 'Nach Perioden',
			'stats.by_categories' => 'Nach Kategorien',
			'stats.by_tags' => 'Nach Tags',
			'stats.distribution' => 'Verteilung',
			'stats.finance_health_resume' => 'Zusammenfassung',
			'stats.finance_health_breakdown' => 'Auflüsselung',
			'icon_selector.name' => 'Name:',
			'icon_selector.icon' => 'Symbol',
			'icon_selector.color' => 'Farbe',
			'icon_selector.select_icon' => 'Wähle ein Symbol aus',
			'icon_selector.select_color' => 'Wähle eine Farbe',
			'icon_selector.custom_color' => 'Benutzerdefinierte Farbe',
			'icon_selector.current_color_selection' => 'Aktuelle Auswahl',
			'icon_selector.select_account_icon' => 'Identifiziere Dein Konto',
			'icon_selector.select_category_icon' => 'Identifiziere Deine Kategorie',
			'icon_selector.scopes.transport' => 'Transport',
			'icon_selector.scopes.money' => 'Geld',
			'icon_selector.scopes.food' => 'Essen',
			'icon_selector.scopes.medical' => 'Gesundheit',
			'icon_selector.scopes.entertainment' => 'Freizeit',
			'icon_selector.scopes.technology' => 'Technologie',
			'icon_selector.scopes.other' => 'Andere',
			'icon_selector.scopes.logos_financial_institutions' => 'Finanzinstitute',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Transaktion', other: 'Transaktionen', ), 
			'transaction.select' => 'Select a transaction',
			'transaction.create' => 'Neue Transaktion',
			'transaction.new_income' => 'Neues Einkommen',
			'transaction.new_expense' => 'Neue Ausgabe',
			'transaction.new_success' => 'Transaktion erfolgreich erstellt',
			'transaction.edit' => 'Transaktion bearbeiten',
			'transaction.edit_success' => 'Transaktion erfolgreich bearbeitet',
			'transaction.edit_multiple' => 'Bearbeite Deine Transaktionen',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} Transaktionen erfolgreich bearbeitet',
			'transaction.duplicate' => 'Transaktion klonen',
			'transaction.duplicate_short' => 'Klon',
			'transaction.duplicate_warning_message' => 'Eine mit dieser identische Transaktion wird mit demselben Datum erstellt. Möchtest Du fortfahren?',
			'transaction.duplicate_success' => 'Transaktion erfolgreich geklont',
			'transaction.delete' => 'Transaktion löschen',
			'transaction.delete_warning_message' => 'Diese Aktion ist irreversibel. ',
			'transaction.delete_success' => 'Transaktion korrekt gelöscht',
			'transaction.delete_multiple' => 'Transaktionen löschen',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'Diese Aktion ist irreversibel und wird entfernt ${x} Transaktionen. ',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} Transaktionen korrekt gelöscht',
			'transaction.details' => 'Bewegungsdetails',
			'transaction.next_payments.accept' => 'Akzeptieren',
			'transaction.next_payments.skip' => 'Überspringen',
			'transaction.next_payments.skip_success' => 'Transaktion erfolgreich übersprungen',
			'transaction.next_payments.skip_dialog_title' => 'Transaktion überspringen',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'Diese Aktion ist irreversibel.  ${date}',
			'transaction.next_payments.accept_today' => 'Akzeptiere noch heute',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Akzeptierst Du das gewünschte Datum (${date})',
			'transaction.next_payments.accept_dialog_title' => 'Akzeptierst Du die Transaktion',
			'transaction.next_payments.accept_dialog_msg_single' => 'Der neue Status der Transaktion ist null. ',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'Diese Aktion erstellt eine neue Transaktion mit Datum ${date}. Du kannst die Details dieser Transaktion auf der Transaktionsseite überprüfen',
			'transaction.next_payments.recurrent_rule_finished' => 'Die wiederkehrende Regel ist abgeschlossen, es sind keine weiteren Zahlungen mehr zu leisten!',
			'transaction.list.all' => 'Alle Transaktionen',
			'transaction.list.empty' => 'Es wurden keine Transaktionen gefunden, die hier angezeigt werden könnten. ',
			'transaction.list.searcher_placeholder' => 'Suche nach Kategorie, Beschreibung...',
			'transaction.list.searcher_no_results' => 'Es wurden keine Transaktionen gefunden, die den Suchkriterien entsprechen',
			'transaction.list.loading' => 'Weitere Transaktionen werden geladen...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} ausgewählt', other: '${n} ausgewählt', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${n} Transaktion ausgewählt', other: '${n} Transaktionen ausgewählt', ), 
			'transaction.list.bulk_edit.dates' => 'Daten bearbeiten',
			'transaction.list.bulk_edit.categories' => 'Kategorien bearbeiten',
			'transaction.list.bulk_edit.status' => 'Status bearbeiten',
			'transaction.filters.title' => 'Transaktionsfilter',
			'transaction.filters.from_value' => 'Ab Betrag',
			'transaction.filters.to_value' => 'Bis zum Betrag',
			'transaction.filters.from_value_def' => ({required Object x}) => 'Von ${x}',
			'transaction.filters.to_value_def' => ({required Object x}) => 'Bis zu ${x}',
			'transaction.filters.from_date_def' => ({required Object date}) => 'Von der ${date}',
			'transaction.filters.to_date_def' => ({required Object date}) => 'Bis zum ${date}',
			'transaction.filters.reset' => 'Filter zurücksetzen',
			'transaction.filters.saved.title' => 'Gespeicherte Filter',
			'transaction.filters.saved.new_title' => 'Neuer Filter',
			'transaction.filters.saved.edit_title' => 'Filter bearbeiten',
			'transaction.filters.saved.name_label' => 'Filtername',
			'transaction.filters.saved.name_hint' => 'Mein benutzerdefinierter Filter',
			'transaction.filters.saved.save_dialog_title' => 'Filter speichern',
			'transaction.filters.saved.save_tooltip' => 'Aktuellen Filter speichern',
			'transaction.filters.saved.load_tooltip' => 'Gespeicherten Filter laden',
			'transaction.filters.saved.empty_title' => 'Keine gespeicherten Filter gefunden',
			'transaction.filters.saved.empty_description' => 'Speichern Sie Filter hier, um später schnell darauf zugreifen zu können.',
			'transaction.filters.saved.save_success' => 'Filter erfolgreich gespeichert',
			'transaction.filters.saved.delete_success' => 'Filter erfolgreich gelöscht',
			'transaction.form.validators.zero' => 'Der Wert einer Transaktion kann nicht gleich Null sein',
			'transaction.form.validators.date_max' => 'Das ausgewählte Datum liegt nach dem aktuellen. ',
			'transaction.form.validators.date_after_account_creation' => 'Du kannst keine Transaktion erstellen, deren Datum vor dem Erstellungsdatum des Kontos liegt, zu dem sie gehört',
			'transaction.form.validators.negative_transfer' => 'Der Geldwert einer Überweisung darf nicht negativ sein',
			'transaction.form.validators.transfer_between_same_accounts' => 'Das Ursprungs- und das Zielkonto dürfen nicht identisch sein',
			'transaction.form.validators.category_required' => 'Wähle eine Kategorie, bevor du speicherst',
			'transaction.form.title' => 'Transaktionstitel',
			'transaction.form.title_short' => 'Titel',
			'transaction.form.value' => 'Wert der Transaktion',
			'transaction.form.tap_to_see_more' => 'Tippen, um weitere Details anzuzeigen',
			'transaction.form.no_tags' => '– Keine Tags –',
			'transaction.form.description' => 'Beschreibung',
			'transaction.form.description_info' => 'Tippe hier, um eine detailliertere Beschreibung dieser Transaktion einzugeben',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => 'Wechselkurs zu ${currency}',
			'transaction.form.exchange_to_preferred_in_date' => 'Am Transaktionsdatum',
			'transaction.reversed.title' => 'Umgekehrte Transaktion',
			'transaction.reversed.title_short' => 'Umgekehrte Tr.',
			'transaction.reversed.description_for_expenses' => 'Obwohl es sich um eine Spesentransaktion handelt, weist sie einen positiven Betrag auf. ',
			'transaction.reversed.description_for_incomes' => 'Obwohl es sich um eine Einkommenstransaktion handelt, weist sie einen negativen Betrag auf. ',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Status', other: 'Status', ), 
			'transaction.status.display_long' => 'Transaktionsstatus',
			'transaction.status.tr_status' => ({required Object status}) => '${status} Transaktion',
			'transaction.status.none' => 'Ohne Status',
			'transaction.status.none_descr' => 'Transaktion ohne bestimmten Status',
			'transaction.status.reconciled' => 'Ausgeglichen',
			'transaction.status.reconciled_descr' => 'Diese Transaktion wurde bereits validiert und entspricht einer echten Transaktion Deiner Bank',
			'transaction.status.unreconciled' => 'Unausgeglichen',
			'transaction.status.unreconciled_descr' => 'Diese Transaktion wurde noch nicht validiert und erscheint daher noch nicht auf Deinem echten Bankkonten. ',
			'transaction.status.pending' => 'Ausstehend',
			'transaction.status.pending_descr' => 'Diese Transaktion steht noch aus und wird daher bei der Berechnung von Salden und Statistiken nicht berücksichtigt',
			'transaction.status.voided' => 'Entwertet',
			'transaction.status.voided_descr' => 'Transaktion aufgrund eines Zahlungsfehlers oder aus einem anderen Grund ungültig/storniert. ',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Transaktionstyp', other: 'Transaktiontypen', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Einkommen', other: 'Einkommen', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Ausgaben', other: 'Ausgaben', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Überweisen', other: 'Überweisungen', ), 
			'transaction.receipt_attached' => 'Receipt attached',
			'transaction.view_receipt' => 'View receipt',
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
			'transaction.receipt_import.field.amount' => 'Amount',
			'transaction.receipt_import.field.currency' => 'Currency',
			'transaction.receipt_import.field.date' => 'Date',
			'transaction.receipt_import.field.type' => 'Type',
			'transaction.receipt_import.field.counterparty' => 'Counterparty',
			'transaction.receipt_import.field.reference' => 'Reference',
			'attachments.view' => 'View attachment',
			'attachments.remove' => 'Remove attachment',
			'attachments.replace' => 'Replace',
			'attachments.upload_from_gallery' => 'Upload from gallery',
			'attachments.upload_from_camera' => 'Take photo',
			'attachments.empty_state' => 'No attachments',
			'transfer.display' => 'Überweisen',
			'transfer.transfers' => 'Überweisungen',
			'transfer.transfer_to' => ({required Object account}) => 'Überweisen an ${account}',
			'transfer.create' => 'Neue Überweisung',
			'transfer.need_two_accounts_warning_header' => 'Ops!',
			'transfer.need_two_accounts_warning_message' => 'Um diese Aktion auszuführen, sind mindestens zwei Konten erforderlich. Wenn Du den aktuellen Saldo dieses Kontos anpassen oder bearbeiten möchtest, klicke auf die Schaltfläche Bearbeiten',
			'transfer.form.from' => 'Origin-Konto',
			'transfer.form.to' => 'Zielkonto',
			'transfer.form.value_in_destiny.title' => 'Am Zielkonto überwiesener Betrag',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => '${amount} zum Zielkonto',
			'recurrent_transactions.title' => 'Wiederkehrende Transaktionen',
			'recurrent_transactions.title_short' => 'Wiederk. Transakt.',
			'recurrent_transactions.empty' => 'Anscheinend hast Du keine wiederkehrenden Transaktionen. Erstelle eine monatliche, jährliche oder wöchentliche wiederkehrende Transaktion, die hier angezeigt wird.',
			'recurrent_transactions.total_expense_title' => 'Gesamtausgaben pro Periode',
			'recurrent_transactions.total_expense_descr' => '* Ohne Berücksichtigung des Start- und Enddatums jeder Wiederholung',
			'recurrent_transactions.details.title' => 'Wiederkehrende Transaktion',
			'recurrent_transactions.details.descr' => 'Die nächsten Schritte für diese Transaktion werden unten angezeigt. Du kannst den ersten Schritt akzeptieren oder diesen Schritt auslassen',
			'recurrent_transactions.details.last_payment_info' => 'Diese Bewegung ist die letzte der wiederkehrenden Regel, daher wird diese Regel beim Bestätigen dieser Aktion automatisch gelöscht',
			'recurrent_transactions.details.delete_header' => 'Wiederkehrende Transaktion löschen',
			'recurrent_transactions.details.delete_message' => 'Diese Aktion ist unumkehrbar und hat keinen Einfluss auf Transaktionen, die Du bereits bestätigt/bezahlt habst',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => 'Verzögert um ${x}d',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'In ${n} Tag', other: 'In ${n} Tagen', ), 
			'account.details' => 'Kontodaten',
			'account.date' => 'Eröffnungsdatum',
			'account.close_date' => 'Einsendeschluss',
			'account.reopen' => 'Konto erneut eröffnen',
			'account.reopen_short' => 'Wieder öffnen',
			'account.reopen_descr' => 'Möchtest Du dieses Konto wirklich wieder eröffnen?',
			'account.balance' => 'Kontostand',
			'account.n_transactions' => 'Anzahl der Transaktionen',
			'account.add_money' => 'Geld hinzufügen',
			'account.withdraw_money' => 'Geld abheben',
			'account.no_accounts' => 'Es wurden keine Transaktionen gefunden, die hier angezeigt werden könnten. Füge eine Transaktion hinzu, indem Du auf die Schaltfläche „+“ am unteren Rand klickst.',
			'account.types.title' => 'Kontotyp',
			'account.types.warning' => 'Sobald der Kontotyp ausgewählt wurde, kann er in Zukunft nicht mehr geändert werden',
			'account.types.normal' => 'Normales Konto',
			'account.types.normal_descr' => 'Nützlich, um Deine täglichen Finanzen aufzuzeichnen. Es ist das gebräuchlichste Konto, das es Dir ermöglicht, Ausgaben, Einnahmen hinzuzufügen',
			'account.types.saving' => 'Sparkonto',
			'account.types.saving_descr' => 'Du kannst nur Geld von anderen Konten einzahlen und abheben. Perfekt geignet, um Geld zu sparen',
			'account.form.name' => 'Kontoname',
			'account.form.name_placeholder' => 'Beispiel: Sparkonto',
			'account.form.notes' => 'Notizen',
			'account.form.notes_placeholder' => 'Gebe einige Notizen/Beschreibungen zu diesem Konto ein',
			'account.form.initial_balance' => 'Anfangssaldo',
			'account.form.current_balance' => 'Aktueller Kontostand',
			'account.form.create' => 'Konto erstellen',
			'account.form.edit' => 'Konto bearbeiten',
			'account.form.currency_not_found_warn' => 'Du hast keine Informationen zu den Wechselkursen für diese Währung. Als Standardwechselkurs wird 1,0 verwendet. Du kannst das in den Einstellungen ändern',
			'account.form.already_exists' => 'Es gibt bereits ein Konto mit demselben Namen, bitte nutze einen anderen',
			'account.form.tr_before_opening_date' => 'Auf diesem Konto liegen Transaktionen vor, deren Datum vor dem Eröffnungsdatum liegt',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.delete.warning_header' => 'Konto löschen?',
			'account.delete.warning_text' => 'Durch diese Aktion werden dieses Konto und alle seine Transaktionen gelöscht',
			'account.delete.success' => 'Konto erfolgreich gelöscht',
			'account.close.title' => 'Konto schließen',
			'account.close.title_short' => 'Schließen',
			'account.close.warn' => 'Dieses Konto wird in bestimmten Einträgen nicht mehr angezeigt und Du kannst darin keine Transaktionen mit einem späteren als dem unten angegebenen Datum erstellen. Diese Aktion hat keine Auswirkungen auf Transaktionen oder Guthaben, und Du kannst dieses Konto auch jederzeit wieder eröffnen.',
			'account.close.should_have_zero_balance' => 'Um das Konto schließen zu können, muss der aktuelle Kontostand 0 betragen.  Bitte bearbeite das Konto, bevor du fortfährst',
			'account.close.should_have_no_transactions' => 'Auf diesem Konto liegen Transaktionen nach dem angegebenen Schlussdatum vor. Lösche sie oder bearbeite das Datum der Kontoschließung, bevor Du fortfährst',
			'account.close.success' => 'Konto erfolgreich geschlossen',
			'account.close.unarchive_succes' => 'Konto erfolgreich wiedereröffnet',
			'account.select.one' => 'Wähle ein Konto aus',
			'account.select.all' => 'Alle Konten',
			'account.select.multiple' => 'Wähle Konten aus',
			'currencies.currency_converter' => 'Währungsrechner',
			'currencies.currency' => 'Währung',
			'currencies.currency_settings' => 'Währungseinstellungen',
			'currencies.currency_manager' => 'Währungsmanager',
			'currencies.currency_manager_descr' => 'Konfiguriere Deine Währung und deren Wechselkurse mit anderen',
			'currencies.preferred_currency' => 'Bevorzugte/Basis Währung',
			'currencies.tap_to_change_preferred_currency' => 'Zum Ändern tippen',
			'currencies.change_preferred_currency_title' => 'Änder die bevorzugte Währung',
			'currencies.change_preferred_currency_msg' => 'Alle Statistiken und Budgets werden ab sofort in dieser Währung angezeigt. Konten und Transaktionen behalten die Währung, die sie hatten. Möchtest Du fortfahren?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'Die Währung darf nicht mit der Benutzerwährung übereinstimmen',
			'currencies.exchange_rate_form.override_existing_warn' => 'Für diese Währung existiert für dieses Datum bereits ein Wechselkurs. Wenn Sie fortfahren, wird die vorherige überschrieben',
			'currencies.exchange_rate_form.specify_a_currency' => 'Bitte gib eine Währung an',
			'currencies.exchange_rate_form.add' => 'Wechselkurs hinzufügen',
			'currencies.exchange_rate_form.add_success' => 'Wechselkurs erfolgreich hinzugefügt',
			'currencies.exchange_rate_form.edit' => 'Wechselkurs bearbeiten',
			'currencies.exchange_rate_form.edit_success' => 'Wechselkurs erfolgreich bearbeitet',
			'currencies.exchange_rate_form.remove_all' => 'Alle Wechselkurse löschen',
			'currencies.exchange_rate_form.remove_all_warning' => 'Diese Aktion ist unwiderruflich und löscht alle Wechselkurse für diese Währung',
			'currencies.types.display' => 'Währungstyp',
			'currencies.types.fiat' => 'FIAT',
			'currencies.types.crypto' => 'Kryptowährung',
			'currencies.types.other' => 'Andere',
			'currencies.currency_form.name' => 'Anzeigename',
			'currencies.currency_form.code' => 'Währungscode',
			'currencies.currency_form.symbol' => 'Symbol',
			'currencies.currency_form.decimal_digits' => 'Dezimalstellen',
			'currencies.currency_form.create' => 'Währung erstellen',
			'currencies.currency_form.create_success' => 'Währung erfolgreich erstellt',
			'currencies.currency_form.edit' => 'Währung bearbeiten',
			'currencies.currency_form.edit_success' => 'Währung erfolgreich bearbeitet',
			'currencies.currency_form.delete' => 'Währung löschen',
			'currencies.currency_form.delete_success' => 'Währung erfolgreich gelöscht',
			'currencies.currency_form.already_exists' => 'Eine Währung mit diesem Code existiert bereits. Möglicherweise möchten Sie es bearbeiten',
			'currencies.delete_all_success' => 'Wechselkurse erfolgreich gelöscht',
			'currencies.historical' => 'Historische Kurse',
			'currencies.historical_empty' => 'Für diese Währung wurden keine historischen Wechselkurse gefunden',
			'currencies.exchange_rate' => 'Wechselkurs',
			'currencies.exchange_rates' => 'Wechselkurse',
			'currencies.min_exchange_rate' => 'Mindestwechselkurs',
			'currencies.max_exchange_rate' => 'Maximaler Wechselkurs',
			'currencies.empty' => 'Füge hier Wechselkurse hinzu, damit unsere Diagramme genauer sind, wenn Du Konten in anderen Währungen als Deiner Basiswährung hast',
			'currencies.select_a_currency' => 'Wähle eine Währung aus',
			'currencies.search' => 'Suche nach Name oder Währungscode',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Label', other: 'Schlagworte', ), 
			'tags.form.name' => 'Schlagworte-Name',
			'tags.form.description' => 'Beschreibung',
			'tags.select.title' => 'Schlagworte auswählen',
			'tags.select.all' => 'Alle Schlagworte',
			'tags.empty_list' => 'Du hast noch keine Schlagworte erstellt. Schlagworte und Kategorien sind eine gute Möglichkeit, Deine Bewegungen zu kategorisieren',
			'tags.without_tags' => 'Ohne Schlagworte',
			'tags.add' => 'Schlagwort hinzufügen',
			'tags.create' => 'Label erstellen',
			'tags.create_success' => 'Label erfolgreich erstellt',
			'tags.already_exists' => 'Dieser Schlagwort-Name existiert bereits. ',
			'tags.edit' => 'Schlagwort bearbeiten',
			'tags.edit_success' => 'Schlagwort erfolgreich bearbeitet',
			'tags.delete_success' => 'Kategorie erfolgreich gelöscht',
			'tags.delete_warning_header' => 'Schlagwort löschen?',
			'tags.delete_warning_message' => 'Durch diese Aktion werden keine Transaktionen gelöscht, die dieses Schlagwort haben.',
			'categories.unknown' => 'Unbekannte Kategorie',
			'categories.create' => 'Kategorie erstellen',
			'categories.create_success' => 'Kategorie korrekt erstellt',
			'categories.new_category' => 'Neue Kategorie',
			'categories.already_exists' => 'Der Name dieser Kategorie existiert bereits. Willst du es verändern?',
			'categories.edit' => 'Kategorie bearbeiten',
			'categories.edit_success' => 'Kategorie korrekt bearbeitet',
			'categories.name' => 'Kategoriename',
			'categories.type' => 'Kategorietyp',
			'categories.both_types' => 'Beide Typen',
			'categories.subcategories' => 'Unterkategorien',
			'categories.subcategories_add' => 'Unterkategorie hinzufügen',
			'categories.make_parent' => 'Zur Kategorie hinzufügen',
			'categories.make_child' => 'Erstelle eine Unterkategorie',
			'categories.make_child_warning1' => ({required Object destiny}) => 'Diese Kategorie und ihre Unterkategorien werden zu Unterkategorien von <b>${destiny}</b>.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'Deine Transaktionen <b>(${x})</b> werden in die neuen Unterkategorien verschoben, die innerhalb der Kategorie <b>${destiny}</b> erstellt wurden.',
			'categories.make_child_success' => 'Unterkategorien erfolgreich erstellt',
			'categories.merge' => 'Mit einer anderen Kategorie zusammenführen',
			'categories.merge_warning1' => ({required Object x, required Object from, required Object destiny}) => 'Alle Transaktionen (${x}), die mit der Kategorie <b>${from}</b> verknüpft sind werden in die Kategorie <b>${destiny}</b> verschoben',
			'categories.merge_warning2' => ({required Object from}) => 'Die Kategorie <b>${from}</b> werden unwiderruflich gelöscht.',
			'categories.merge_success' => 'Die Kategorie wurde erfolgreich zusammengeführt',
			'categories.delete_success' => 'Kategorie wurde korrekt gelöscht',
			'categories.delete_warning_header' => 'Kategorie löschen?',
			'categories.delete_warning_message' => ({required Object x}) => 'Durch diese Aktion werden alle Transaktionen unwiderruflich gelöscht <b>(${x})</b> im Zusammenhang mit dieser Kategorie.',
			'categories.select.title' => 'Kategorien auswählen',
			'categories.select.select_one' => 'Wähle eine Kategorie aus',
			'categories.select.select_subcategory' => 'Wähle eine Unterkategorie',
			'categories.select.without_subcategory' => 'Ohne Unterkategorie',
			'categories.select.all' => 'Alle Kategorien',
			'categories.select.all_short' => 'Alle',
			'budgets.title' => 'Budgets',
			'budgets.status' => 'Budgetstatus',
			'budgets.repeated' => 'Wiederkehrend',
			'budgets.one_time' => 'Einmalig',
			'budgets.actives' => 'Aktive',
			'budgets.from_budgeted' => 'übrig von ',
			'budgets.days_left' => 'Tage übrig',
			'budgets.days_to_start' => 'Tage bis Start',
			'budgets.since_expiration' => 'Tage seit Ablauf',
			'budgets.no_budgets' => 'Es scheint, dass in diesem Abschnitt keine Budgets angezeigt werden können. Beginne mit der Erstellung eines Budgets, indem Du auf die Schaltfläche unten klickst',
			'budgets.delete' => 'Budget löschen',
			'budgets.delete_warning' => 'Diese Aktion ist irreversibel. ',
			'budgets.form.title' => 'Budget hinzufügen',
			'budgets.form.name' => 'Budgetname',
			'budgets.form.value' => 'Menge begrenzen',
			'budgets.form.create' => 'Budget hinzufügen',
			'budgets.form.create_success' => 'Budget erfolgreich erstellt',
			'budgets.form.edit' => 'Budget bearbeiten',
			'budgets.form.edit_success' => 'Budget erfolgreich bearbeitet',
			'budgets.form.negative_warn' => 'Die Budgets dürfen keinen negativen Betrag haben',
			'budgets.details.title' => 'Budgetdetails',
			'budgets.details.statistics' => 'Statistiken',
			'budgets.details.budget_value' => 'Budgetiert',
			'budgets.details.expend_evolution' => 'Ausgabenentwicklung',
			'budgets.details.no_transactions' => 'Es scheint, dass Du im Zusammenhang mit diesem Budget keine Ausgaben getätigt hast',
			'budgets.target_timeline_statuses.active' => 'Aktives Budget',
			'budgets.target_timeline_statuses.past' => 'Abgeschlossenes Budget',
			'budgets.target_timeline_statuses.future' => 'Zukünftiges Budget',
			'budgets.progress.labels.active_on_track' => 'Auf Kurs',
			'budgets.progress.labels.active_overspending' => 'Mehrausgaben',
			'budgets.progress.labels.active_indeterminate' => 'Aktiv',
			'budgets.progress.labels.success' => 'Erreicht',
			'budgets.progress.labels.fail' => 'Budget überschritten',
			'budgets.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Sie können ${dailyAmount} pro Tag für die verbleibenden ${remainingDays} Tage ausgeben',
			'budgets.progress.description.active_overspending' => ({required Object dailyAmount, required Object remainingDays}) => 'Um wieder auf Kurs zu kommen, sollten Sie Ihre Ausgaben auf ${dailyAmount} pro Tag für die verbleibenden ${remainingDays} Tage begrenzen',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'Sie haben noch ${amount} zum Ausgeben übrig.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'Sie haben Ihr Budgetlimit bereits um ${amount} überschritten. Wenn Sie keine Einnahmen für dieses Budget finden, sollten Sie für den Rest des Zeitraums keine Ausgaben mehr tätigen',
			'budgets.progress.description.success' => 'Gute Arbeit! Dieses Budget wurde erfolgreich abgeschlossen. Erstellen Sie weiterhin Budgets, um Ihre Ausgaben zu verwalten',
			'budgets.progress.description.fail' => ({required Object amount}) => 'Sie haben das Budget um ${amount} überschritten. Versuchen Sie beim nächsten Mal vorsichtiger zu sein!',
			'goals.title' => 'Ziele',
			'goals.status' => 'Zielstatus',
			_ => null,
		} ?? switch (path) {
			'goals.type.display' => 'Zieltyp',
			'goals.type.income.title' => 'Sparziel',
			'goals.type.income.descr' => 'Ideal zum Sparen. Du bist erfolgreich, wenn der Saldo dein Ziel übersteigt.',
			'goals.type.expense.title' => 'Ausgabenziel',
			'goals.type.expense.descr' => 'Verfolge, wie viel du ausgibst, und versuche, einen Zielbetrag zu erreichen. Gut für Spenden, Wohltätigkeit...',
			'goals.empty_title' => 'Keine Ziele gefunden',
			'goals.empty_description' => 'Erstellen Sie ein neues Ziel, um Ihre Ersparnisse zu verfolgen!',
			'goals.delete' => 'Ziel löschen',
			'goals.delete_warning' => 'Diese Aktion ist unwiderruflich. Kategorien und Transaktionen, die sich auf dieses Ziel beziehen, werden nicht gelöscht.',
			'goals.form.new_title' => 'Neues Ziel',
			'goals.form.edit_title' => 'Ziel bearbeiten',
			'goals.form.target_amount' => 'Zielbetrag',
			'goals.form.initial_amount' => 'Anfangsbetrag',
			'goals.form.name' => 'Name',
			'goals.form.name_hint' => 'Mein Sparziel',
			'goals.form.create_success' => 'Ziel erfolgreich erstellt',
			'goals.form.edit_success' => 'Ziel erfolgreich bearbeitet',
			'goals.form.negative_warn' => 'Der Zielbetrag kann nicht negativ sein',
			'goals.details.title' => 'Zieldetails',
			'goals.details.statistics' => 'Statistiken',
			'goals.details.goal_value' => 'Zielwert',
			'goals.details.evolution' => 'Entwicklung',
			'goals.details.no_transactions' => 'Es scheint, dass Sie keine Transaktionen im Zusammenhang mit diesem Ziel getätigt haben',
			'goals.target_timeline_statuses.active' => 'Aktives Ziel',
			'goals.target_timeline_statuses.past' => 'Abgeschlossenes Ziel',
			'goals.target_timeline_statuses.future' => 'Zukünftiges Ziel',
			'goals.progress.labels.active_on_track' => 'Auf dem richtigen Weg',
			'goals.progress.labels.active_behind_schedule' => 'Hinter dem Zeitplan',
			'goals.progress.labels.active_indeterminate' => 'Aktiv',
			'goals.progress.labels.success' => 'Ziel erreicht',
			'goals.progress.labels.fail' => 'Ziel gescheitert',
			'goals.progress.description.active_on_track' => ({required Object remainingDays, required Object dailyAmount}) => 'Sie sind auf dem richtigen Weg, Ihr Ziel zu erreichen! Sie müssen für die verbleibenden ${remainingDays} Tage pro Tag ${dailyAmount} sparen',
			'goals.progress.description.active_behind_schedule' => ({required Object dailyAmount, required Object remainingDays}) => 'Sie sind im Rückstand. Sie müssen ${dailyAmount} pro Tag sparen, um Ihr Ziel in ${remainingDays} Tagen zu erreichen',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'Sie benötigen ${amount} mehr, um Ihr Ziel zu erreichen.',
			'goals.progress.description.success' => 'Glückwunsch! Du hast dein Ziel erreicht.',
			'goals.progress.description.fail' => ({required Object amount}) => 'Sie haben Ihr Ziel um ${amount} verfehlt.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Debt', other: 'Debts', ), 
			'debts.form.name' => 'Debt name',
			'debts.form.initial_amount' => 'Initial amount',
			'debts.form.total_amount' => 'Total amount',
			'debts.form.step_initial_value' => 'Initial value',
			'debts.form.step_details' => 'Details',
			'debts.form.from_transaction.title' => 'From a transaction',
			'debts.form.from_transaction.tap_to_select' => 'Tap to select a transaction',
			'debts.form.from_amount.title' => 'From an initial amount',
			'debts.form.from_amount.description' => 'This amount will not be taken into account for statistics',
			'debts.direction.lent' => 'Lent',
			'debts.direction.borrowed' => 'Borrowed',
			'debts.status.active' => 'Active',
			'debts.status.close' => 'Closed',
			'debts.details.collected_amount' => 'Collected amount',
			'debts.details.remaining' => 'Remaining',
			'debts.details.no_deadline' => 'No deadline',
			'debts.details.due_today' => 'Due today',
			'debts.details.per_day' => '/ day',
			'debts.details.no_transactions' => 'No transactions found',
			'debts.empty.no_debts_active' => 'No active debts found',
			'debts.empty.no_debts_closed' => 'No closed debts found',
			'debts.actions.edit.title' => 'Edit debt',
			'debts.actions.edit.success' => 'Debt edited successfully',
			'debts.actions.delete.warning_header' => 'Delete this debt?',
			'debts.actions.delete.warning_text' => 'This action cannot be undone.',
			'debts.actions.add_register.title' => 'Add movement',
			'debts.actions.add_register.success' => 'Movement added',
			'debts.actions.add_register.fab_label' => 'Add register',
			'debts.actions.add_register.modal_title' => 'Add register to this debt',
			'debts.actions.add_register.modal_subtitle' => 'Choose an option',
			'debts.actions.link_transaction.title' => 'Link existing transaction',
			'debts.actions.link_transaction.description' => 'Choose a record to link',
			'debts.actions.link_transaction.success' => 'Transaction linked',
			'debts.actions.link_transaction.creating' => ({required Object name}) => 'Creating a transaction linked to ${name}',
			'debts.actions.unlink_transaction.title' => 'Unlink from debt',
			'debts.actions.unlink_transaction.warning_text' => 'This transaction will no longer be associated.',
			'debts.actions.unlink_transaction.success' => 'Transaction unlinked',
			'debts.actions.new_transaction.title' => 'Add new transaction',
			'debts.actions.new_transaction.description' => 'Create a new transaction linked to this debt',
			'debts.actions.create.title' => 'Create debt',
			'debts.actions.create.success' => 'Debt created successfully',
			'target_timeline_statuses.active' => 'Aktiv',
			'target_timeline_statuses.past' => 'Abgeschlossen',
			'target_timeline_statuses.future' => 'Zukunft',
			'backup.no_file_selected' => 'Keine Datei ausgewählt',
			'backup.no_directory_selected' => 'Kein Verzeichnis ausgewählt',
			'backup.export.title' => 'Daten exportieren',
			'backup.export.title_short' => 'Export',
			'backup.export.type_of_export' => 'Art des Exports',
			'backup.export.other_options' => 'Optionen',
			'backup.export.all' => 'Vollständige Sicherung',
			'backup.export.all_descr' => 'Exportiere alle Deine Daten (Konten, Transaktionen, Budgets, Einstellungen...). ',
			'backup.export.transactions' => 'Sicherung der Transaktionen',
			'backup.export.transactions_descr' => 'Exportiere Deine Transaktionen im CSV-Format, damit Du sie einfacher in anderen Programmen oder Anwendungen analysieren kannst.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '1 Transaktion zum Exportieren', other: '${n} Transaktionen zum Exportieren', ), 
			'backup.export.description' => 'Lade Deine Daten in verschiedenen Formaten herunter',
			'backup.export.send_file' => 'Datei senden',
			'backup.export.see_folder' => 'Siehe Ordner',
			'backup.export.success' => ({required Object x}) => 'Datei erfolgreich gespeichert/heruntergeladen in ${x}',
			'backup.export.error' => 'Fehler beim Herunterladen der Datei. ',
			'backup.export.dialog_title' => 'Datei speichern/senden',
			'backup.import.title' => 'Daten importieren',
			'backup.import.title_short' => 'Import',
			'backup.import.restore_backup' => 'Sicherung wiederherstellen',
			'backup.import.restore_backup_descr' => 'Importiere eine zuvor gespeicherte Datenbank von NITIDO. Diese Aktion ersetzt alle aktuellen Anwendungsdaten durch die neuen Daten',
			'backup.import.restore_backup_warn_description' => 'Beim Importieren einer neuen Datenbank gehen alle derzeit in der App gespeicherten Daten verloren. Es wird empfohlen, eine Sicherungskopie zu erstellen, bevor Du fortfährst. Lade hier keine Dateien hoch, deren Herkunft Du nicht kennst. Lade nur Dateien hoch, die Du zuvor von NITIDO heruntergeladen hast.',
			'backup.import.restore_backup_warn_title' => 'Alle Daten überschreiben',
			'backup.import.select_other_file' => 'Andere Datei auswählen',
			'backup.import.tap_to_select_file' => 'Tippe, um eine Datei auszuwählen',
			'backup.import.manual_import.title' => 'Manueller Import',
			'backup.import.manual_import.descr' => 'Importiere Transaktionen manuell aus einer CSV-Datei',
			'backup.import.manual_import.default_account' => 'Standardkonto',
			'backup.import.manual_import.remove_default_account' => 'Standardkonto entfernen',
			'backup.import.manual_import.default_category' => 'Standardkategorie',
			'backup.import.manual_import.select_a_column' => 'Wählen eine Spalte aus der CSV-Datei aus',
			'backup.import.manual_import.steps.0' => 'Wähle Deine Datei aus',
			'backup.import.manual_import.steps.1' => 'Spalte für Menge',
			'backup.import.manual_import.steps.2' => 'Spalte für Konto',
			'backup.import.manual_import.steps.3' => 'Spalte für Kategorie',
			'backup.import.manual_import.steps.4' => 'Spalte für Datum',
			'backup.import.manual_import.steps.5' => 'andere Spalten',
			'backup.import.manual_import.steps_descr.0' => 'Wähle eine CSV-Datei von Deinem Gerät aus. Stelle sicher, dass die erste Zeile den Namen der einzelnen Spalten enthält',
			'backup.import.manual_import.steps_descr.1' => 'Wählen die Spalte aus, in der der Wert jeder Transaktion angegeben ist. Verwende negative Werte für Ausgaben und positive Werte für Einnahmen. Verwende einen Punkt als Dezimaltrennzeichen',
			'backup.import.manual_import.steps_descr.2' => 'Wähle die Spalte aus, in der das Konto angegeben ist, zu dem jede Transaktion gehört. Du kannst auch ein Standardkonto auswählen, falls wir das von Dir gewünschte Konto nicht finden können. Wenn Du kein Standardkonto angibst, wird eines mit demselben Namen erstellt ',
			'backup.import.manual_import.steps_descr.3' => 'Gebe die Spalte an, in der sich der Name der Transaktionskategorie befindet. Du musst eine Standardkategorie angeben, damit wir diese Kategorie den Transaktionen zuordnen können, falls die Kategorie nicht gefunden werden kann.',
			'backup.import.manual_import.steps_descr.4' => 'Wähle die Spalte aus, in der das Datum jeder Transaktion angegeben ist. Wird nichts angegeben, werden die Transaktionen mit dem aktuellen Datum erstellt.',
			'backup.import.manual_import.steps_descr.5' => 'Gibt die Spalten für andere optionale Transaktionsattribute an',
			'backup.import.manual_import.success' => ({required Object x}) => 'Erfolgreich ${x} Transaktionen importiert',
			'backup.import.success' => 'Der Import wurde erfolgreich durchgeführt',
			'backup.import.error' => 'Fehler beim Importieren der Datei. Bitte kontaktiere den Entwickler ramsesdb.dev@gmail.com',
			'backup.import.cancelled' => 'Der Import wurde vom Benutzer abgebrochen',
			'backup.about.title' => 'Informationen zu Deiner Datenbank',
			'backup.about.create_date' => 'Erstellungsdatum',
			'backup.about.modify_date' => 'Zuletzt geändert',
			'backup.about.last_backup' => 'Letzte Sicherung',
			'backup.about.size' => 'Größe',
			'settings.title_long' => 'Einstellungen & Anpassung',
			'settings.title_short' => 'Einstellungen',
			'settings.description' => 'Thema, Sprache, Daten und mehr',
			'settings.edit_profile' => 'Profil bearbeiten',
			'settings.general.menu_title' => 'Allgemeine Einstellungen',
			'settings.general.menu_descr' => 'Sprache, Datenschutz und mehr',
			'settings.general.show_all_decimals' => 'Alle Nachkommastellen anzeigen',
			'settings.general.show_all_decimals_descr' => 'Alle Dezimalstellen anzeigen, auch bei nachgestellten Nullen',
			'settings.general.language.section' => 'Sprache und Texte',
			'settings.general.language.title' => 'App-Sprache',
			'settings.general.language.descr' => 'Sprache, in der die Texte in der App angezeigt werden',
			'settings.general.language.help' => 'Wenn an den Übersetzungen dieser App mitarbeiten möchten, kannst du dich an <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>unser Beschreibung</a> wenden',
			'settings.general.locale.title' => 'Region',
			'settings.general.locale.auto' => 'System',
			'settings.general.locale.descr' => 'Lege das für Datumsangaben, Zahlen usw. zu verwendende Format fest.',
			'settings.general.locale.warn' => 'Wenn Du die Region änderst, wird die App aktualisiert',
			'settings.general.locale.first_day_of_week' => 'Erster Tag der Woche',
			'settings.security.title' => 'Sicherheit',
			'settings.security.private_mode_at_launch' => 'Privatmodus beim Start',
			'settings.security.private_mode_at_launch_descr' => 'Starte die App standardmäßig im privaten Modus',
			'settings.security.private_mode' => 'Privatmodus',
			'settings.security.private_mode_descr' => 'Alle Geldwerte ausblenden',
			'settings.security.private_mode_activated' => 'Privatmodus aktiviert',
			'settings.security.private_mode_deactivated' => 'Privatmodus deaktiviert',
			'settings.security.biometric.title' => 'Use fingerprint/biometrics',
			'settings.security.biometric.descr' => 'Require authentication when opening the app',
			'settings.security.biometric.section_title' => 'Biometrische Sperre',
			'settings.transactions.menu_title' => 'Transaktionen',
			'settings.transactions.menu_descr' => 'Konfigurieren Sie das Verhalten Ihrer Transaktionen',
			'settings.transactions.title' => 'Transaktionseinstellungen',
			'settings.transactions.style.title' => 'Transaktionsstil',
			'settings.transactions.style.subtitle' => 'Konfigurieren Sie das Aussehen von Transaktionen in Listen',
			'settings.transactions.style.show_tags' => 'Tags anzeigen',
			'settings.transactions.style.show_time' => 'Zeit anzeigen',
			'settings.transactions.swipe_actions.title' => 'Wischaktionen',
			'settings.transactions.swipe_actions.choose_description' => 'Wählen Sie aus, welche Aktion ausgelöst wird, wenn Sie mit dieser Wischrichtung über ein Transaktionselement in der Liste wischen',
			'settings.transactions.swipe_actions.swipe_left' => 'Wischen Sie nach links',
			'settings.transactions.swipe_actions.swipe_right' => 'Wischen Sie nach rechts',
			'settings.transactions.swipe_actions.none' => 'Keine Aktion',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Toggle abgeglichen',
			'settings.transactions.swipe_actions.toggle_pending' => 'Umschalten steht aus',
			'settings.transactions.swipe_actions.toggle_voided' => 'Umschalten ungültig',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Nicht abgestimmt umschalten',
			'settings.transactions.swipe_actions.remove_status' => 'Status entfernen',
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
			'settings.auto_import.menu_title' => 'Bank-Autoimport',
			'settings.appearance.menu_title' => 'Thema & Stil',
			'settings.appearance.menu_descr' => 'Themenauswahl, Farben und andere Dinge im Zusammenhang mit dem Erscheinungsbild der App',
			'settings.appearance.theme_and_colors' => 'Thema und Farben',
			'settings.appearance.theme.title' => 'Thema',
			'settings.appearance.theme.auto' => 'System',
			'settings.appearance.theme.light' => 'Hell',
			'settings.appearance.theme.dark' => 'Dunkel',
			'settings.appearance.amoled_mode' => 'AMOLED-Modus',
			'settings.appearance.amoled_mode_descr' => 'Verwende nach Möglichkeit einn rein schwarzen Hintergrund. Das wird den Akku von Geräten mit AMOLED-Bildschirmen etwas schonen.',
			'settings.appearance.dynamic_colors' => 'Dynamische Farben',
			'settings.appearance.dynamic_colors_descr' => 'Verwende wann immer möglich die Akzentfarbe des Systems',
			'settings.appearance.accent_color' => 'Akzentfarbe',
			'settings.appearance.accent_color_descr' => 'Wähle die Farbe aus, mit der die App bestimmte Teile der Benutzeroberfläche hervorhebt',
			'settings.appearance.text' => 'Text',
			'settings.appearance.font' => 'Schriftart',
			'settings.appearance.font_platform' => 'Plattform',
			'more.title' => 'Mehr',
			'more.title_long' => 'Weitere Aktionen',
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
			'more.account.firebase_sync' => 'Firebase-Synchronisation',
			'more.theme.title' => 'Theme',
			'more.theme.system' => 'System',
			'more.theme.light' => 'Light',
			'more.theme.dark' => 'Dark',
			'more.theme.amoled' => 'AMOLED mode',
			'more.theme.more_options' => 'More appearance options',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Set up your financial assistant',
			'more.ai.active_with' => 'Active · {provider}',
			'more.data.display' => 'Daten',
			'more.data.display_descr' => 'Exportiere und importiere Deine Daten, damit Du nichts verlierst',
			'more.data.delete_all' => 'Meine Daten löschen',
			'more.data.delete_all_header1' => 'Höre genau dort auf, Padawan ⚠️⚠️',
			'more.data.delete_all_message1' => 'Bist Du sicher, dass Du fortfahren möchtest? Alle Daten werden endgültig gelöscht und können nicht wiederhergestellt werden.',
			'more.data.delete_all_header2' => 'Ein letzter Schritt ⚠️⚠️',
			'more.data.delete_all_message2' => 'Durch das Löschen eines Kontos löschst Du alle Deine gespeicherten persönlichen Daten. Deine Konten, Transaktionen, Budgets und Kategorien werden gelöscht und können nicht wiederhergestellt werden. Bist Du damit einverstanden?',
			'more.about_us.display' => 'App-Informationen',
			'more.about_us.description' => 'Finden Sie die Bedingungen von NITIDO und wichtige Informationen, und nehmen Sie Kontakt auf, um Fehler zu melden oder Ideen zu teilen',
			'more.about_us.legal.display' => 'Rechtliche Informationen',
			'more.about_us.legal.privacy' => 'Datenschutzrichtlinie',
			'more.about_us.legal.terms' => 'Nutzungsbedingungen',
			'more.about_us.legal.licenses' => 'Lizenzen',
			'more.about_us.project.display' => 'Projekt',
			'more.about_us.project.contributors' => 'Mitarbeiter',
			'more.about_us.project.contributors_descr' => 'Alle Entwickler, die NITIDO wachsen lassen haben',
			'more.about_us.project.contact' => 'Kontaktiere uns',
			'more.help_us.display' => 'Hilf uns',
			'more.help_us.description' => 'Finde heraus, wie Du NITIDO dabei helfen kannst, immer besser zu werden',
			'more.help_us.rate_us' => 'Bewerte uns',
			'more.help_us.rate_us_descr' => 'Jede Hilfe ist willkommen!',
			'more.help_us.share' => 'Teile  NITIDO',
			'more.help_us.share_descr' => 'Teile  unsere App mit Freunden und Familie',
			'more.help_us.share_text' => 'NITIDO! ',
			'more.help_us.thanks' => 'Danke schön!',
			'more.help_us.thanks_long' => 'Deine Beiträge zu NITIDO und anderen großen und kleinen Open-Source-Projekten machen großartige Projekte wie dieses möglich. Danke, dass Du dir die Zeit nimmst teilzunehmen',
			'more.help_us.report' => 'Melde Fehler, hinterlasse Vorschläge ...',
			_ => null,
		};
	}
}
