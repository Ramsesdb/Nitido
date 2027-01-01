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
class TranslationsHu extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsHu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.hu,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <hu>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsHu _root = this; // ignore: unused_field

	@override 
	TranslationsHu $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsHu(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$ui_actions$hu ui_actions = _Translations$ui_actions$hu._(_root);
	@override late final _Translations$general$hu general = _Translations$general$hu._(_root);
	@override late final _Translations$home$hu home = _Translations$home$hu._(_root);
	@override late final _Translations$financial_health$hu financial_health = _Translations$financial_health$hu._(_root);
	@override late final _Translations$stats$hu stats = _Translations$stats$hu._(_root);
	@override late final _Translations$icon_selector$hu icon_selector = _Translations$icon_selector$hu._(_root);
	@override late final _Translations$transaction$hu transaction = _Translations$transaction$hu._(_root);
	@override late final _Translations$transfer$hu transfer = _Translations$transfer$hu._(_root);
	@override late final _Translations$recurrent_transactions$hu recurrent_transactions = _Translations$recurrent_transactions$hu._(_root);
	@override late final _Translations$account$hu account = _Translations$account$hu._(_root);
	@override late final _Translations$currencies$hu currencies = _Translations$currencies$hu._(_root);
	@override late final _Translations$tags$hu tags = _Translations$tags$hu._(_root);
	@override late final _Translations$categories$hu categories = _Translations$categories$hu._(_root);
	@override late final _Translations$budgets$hu budgets = _Translations$budgets$hu._(_root);
	@override late final _Translations$goals$hu goals = _Translations$goals$hu._(_root);
	@override late final _Translations$debts$hu debts = _Translations$debts$hu._(_root);
	@override late final _Translations$target_timeline_statuses$hu target_timeline_statuses = _Translations$target_timeline_statuses$hu._(_root);
	@override late final _Translations$backup$hu backup = _Translations$backup$hu._(_root);
	@override late final _Translations$settings$hu settings = _Translations$settings$hu._(_root);
	@override late final _Translations$more$hu more = _Translations$more$hu._(_root);
}

// Path: ui_actions
class _Translations$ui_actions$hu extends Translations$ui_actions$en {
	_Translations$ui_actions$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Mégse';
	@override String get confirm => 'Megerősítés';
	@override String get continue_text => 'Folytatás';
	@override String get save => 'Mentés';
	@override String get save_changes => 'Módosítások mentése';
	@override String get close_and_save => 'Mentés és bezárás';
	@override String get add => 'Hozzáad';
	@override String get edit => 'Szerkesztés';
	@override String get delete => 'Törlés';
	@override String get see_more => 'Továbbiak megtekintése';
	@override String get select_all => 'Összes kijelölése';
	@override String get deselect_all => 'Összes kijelölésének megszüntetése';
	@override String get select => 'Kiválasztás';
	@override String get search => 'Keresés';
	@override String get filter => 'Szűrés';
	@override String get reset => 'Alaphelyzetbe állítás';
	@override String get submit => 'Beküldés';
	@override String get next => 'Következő';
	@override String get previous => 'Előző';
	@override String get back => 'Vissza';
	@override String get reload => 'Újratöltés';
	@override String get view => 'Megtekintés';
	@override String get download => 'Letöltés';
	@override String get upload => 'Feltöltés';
	@override String get retry => 'Újrapróbálkozás';
	@override String get copy => 'Másolás';
	@override String get paste => 'Beillesztés';
	@override String get undo => 'Visszavonás';
	@override String get redo => 'Újra';
	@override String get open => 'Megnyitás';
	@override String get close => 'Bezárás';
	@override String get apply => 'Alkalmaz';
	@override String get discard => 'Elvetés';
	@override String get refresh => 'Frissítés';
	@override String get share => 'Megosztás';
}

// Path: general
class _Translations$general$hu extends Translations$general$en {
	_Translations$general$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get or => 'vagy';
	@override String get understood => 'Megértve';
	@override String get unspecified => 'Meghatározatlan';
	@override String get quick_actions => 'Gyorsműveletek';
	@override String get details => 'Részletek';
	@override String get balance => 'Egyenleg';
	@override String get account => 'Számla';
	@override String get accounts => 'Számlák';
	@override String get categories => 'Kategóriák';
	@override String get category => 'Kategória';
	@override String get today => 'Ma';
	@override String get yesterday => 'Tegnap';
	@override String get filters => 'Szűrők';
	@override String get empty_warn => 'Hoppá! Ez nagyon üres.';
	@override String get search_no_results => 'Egyetlen elem sem felel meg a keresési feltételeknek';
	@override String get insufficient_data => 'Hiányos adatok';
	@override String get show_more_fields => 'Több mező mutatása';
	@override String get show_less_fields => 'Kevesebb mező mutatása';
	@override String get tap_to_search => 'Koppintson a kereséshez';
	@override String get delete_success => 'Az elem sikeresen törölve';
	@override late final _Translations$general$leave_without_saving$hu leave_without_saving = _Translations$general$leave_without_saving$hu._(_root);
	@override late final _Translations$general$clipboard$hu clipboard = _Translations$general$clipboard$hu._(_root);
	@override late final _Translations$general$time$hu time = _Translations$general$time$hu._(_root);
	@override late final _Translations$general$transaction_order$hu transaction_order = _Translations$general$transaction_order$hu._(_root);
	@override late final _Translations$general$validations$hu validations = _Translations$general$validations$hu._(_root);
}

// Path: home
class _Translations$home$hu extends Translations$home$en {
	_Translations$home$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kezdőlap';
	@override String get filter_transactions => 'Tranzakciók szűrése';
	@override String get hello_day => 'Jó reggelt,';
	@override String get hello_night => 'Jó éjszakát,';
	@override String get thanks_for_trusting => 'Köszönjük a bizalmat ❤️';
	@override String get total_balance => 'Teljes egyenleg';
	@override String get my_accounts => 'Saját számláim';
	@override String get active_accounts => 'Aktív számlák';
	@override String get no_accounts => 'Még nincsenek számlák létrehozva';
	@override String get no_accounts_descr => 'Kezdje el élvezni a NITIDO összes varázsát. A tranzakciók hozzáadásához legalább egy számlát hozzon létre.';
	@override String get last_transactions => 'Legutóbbi tranzakciók';
	@override String get should_create_account_header => 'Hoppá!';
	@override String get should_create_account_message => 'A tranzakciók létrehozásához legalább egy nem archivált számlával kell rendelkeznie';
}

// Path: financial_health
class _Translations$financial_health$hu extends Translations$financial_health$en {
	_Translations$financial_health$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Pénzügyi állapot';
	@override late final _Translations$financial_health$review$hu review = _Translations$financial_health$review$hu._(_root);
	@override late final _Translations$financial_health$months_without_income$hu months_without_income = _Translations$financial_health$months_without_income$hu._(_root);
	@override late final _Translations$financial_health$savings_percentage$hu savings_percentage = _Translations$financial_health$savings_percentage$hu._(_root);
}

// Path: stats
class _Translations$stats$hu extends Translations$stats$en {
	_Translations$stats$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Statisztika';
	@override String get balance => 'Egyenleg';
	@override String get final_balance => 'Végső egyenleg';
	@override String get balance_by_account => 'Számlák szerinti egyenleg';
	@override String get balance_by_account_subtitle => 'Hol van a legtöbb pénzem?';
	@override String get balance_by_currency => 'Egyenleg pénznemenként';
	@override String get balance_by_currency_subtitle => 'Mennyi pénzem van devizában?';
	@override String get balance_evolution => 'Egyenleg alakulása';
	@override String get balance_evolution_subtitle => 'Több pénzem van, mint korábban?';
	@override String get compared_to_previous_period => 'Az előző időszakhoz képest';
	@override String get cash_flow => 'Pénzforgalom';
	@override String get cash_flow_subtitle => 'Kevesebbet költök, mint amennyit megkeresek?';
	@override String get by_periods => 'Időszakonként';
	@override String get by_categories => 'Kategóriánként';
	@override String get by_tags => 'Címkék szerint';
	@override String get distribution => 'Megoszlás';
	@override String get finance_health_resume => 'Folytatás';
	@override String get finance_health_breakdown => 'Csőd';
}

// Path: icon_selector
class _Translations$icon_selector$hu extends Translations$icon_selector$en {
	_Translations$icon_selector$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Név:';
	@override String get icon => 'Ikon';
	@override String get color => 'Szín';
	@override String get select_icon => 'Ikon kiválasztása';
	@override String get select_color => 'Szín kiválasztása';
	@override String get custom_color => 'Egyedi szín';
	@override String get current_color_selection => 'Jelenlegi kiválasztás';
	@override String get select_account_icon => 'Számla azonosítása';
	@override String get select_category_icon => 'Kategória azonosítása';
	@override late final _Translations$icon_selector$scopes$hu scopes = _Translations$icon_selector$scopes$hu._(_root);
}

// Path: transaction
class _Translations$transaction$hu extends Translations$transaction$en {
	_Translations$transaction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Tranzakció',
		other: 'Tranzakciók',
	);
	@override String get select => 'Select a transaction';
	@override String get create => 'Új tranzakció';
	@override String get new_income => 'Új bevétel';
	@override String get new_expense => 'Új kiadás';
	@override String get new_success => 'A tranzakció sikeresen létrehozva';
	@override String get edit => 'Tranzakció szerkesztése';
	@override String get edit_success => 'A tranzakció sikeresen szerkesztve';
	@override String get edit_multiple => 'Tranzakciók szerkesztése';
	@override String edit_multiple_success({required Object x}) => '${x} tranzakció sikeresen szerkesztve';
	@override String get duplicate => 'Tranzakció klónozása';
	@override String get duplicate_short => 'Klónozás';
	@override String get duplicate_warning_message => 'Egy ezzel megegyező tranzakció jön létre ugyanazzal a dátummal, folytatni szeretné?';
	@override String get duplicate_success => 'A tranzakció sikeresen klónozva';
	@override String get delete => 'Tranzakció törlése';
	@override String get delete_warning_message => 'Ez a művelet visszafordíthatatlan. A számlák aktuális egyenlege és az összes statisztikája újraszámításra kerül.';
	@override String get delete_success => 'A tranzakció sikeresen törölve';
	@override String get delete_multiple => 'Tranzakciók törlése';
	@override String delete_multiple_warning_message({required Object x}) => 'Ez a művelet visszafordíthatatlan, és eltávolít ${x} tranzakciót. A számlái aktuális egyenlege és minden statisztikája újraszámításra kerül.';
	@override String delete_multiple_success({required Object x}) => '${x} tranzakció megfelelően törölve';
	@override String get details => 'A mozgás részletei';
	@override late final _Translations$transaction$next_payments$hu next_payments = _Translations$transaction$next_payments$hu._(_root);
	@override late final _Translations$transaction$list$hu list = _Translations$transaction$list$hu._(_root);
	@override late final _Translations$transaction$filters$hu filters = _Translations$transaction$filters$hu._(_root);
	@override late final _Translations$transaction$form$hu form = _Translations$transaction$form$hu._(_root);
	@override late final _Translations$transaction$reversed$hu reversed = _Translations$transaction$reversed$hu._(_root);
	@override late final _Translations$transaction$status$hu status = _Translations$transaction$status$hu._(_root);
	@override late final _Translations$transaction$types$hu types = _Translations$transaction$types$hu._(_root);
}

// Path: transfer
class _Translations$transfer$hu extends Translations$transfer$en {
	_Translations$transfer$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Áthelyezés';
	@override String get transfers => 'Áthelyezések';
	@override String transfer_to({required Object account}) => 'Áthelyezés ide: ${account}';
	@override String get create => 'Új átvitel';
	@override String get need_two_accounts_warning_header => 'Hoppá!';
	@override String get need_two_accounts_warning_message => 'A művelet végrehajtásához legalább kettő számlára van szükség. Ha módosítani vagy szerkeszteni szeretné a számla aktuális egyenlegét, kattintson a szerkesztés gombra.';
	@override late final _Translations$transfer$form$hu form = _Translations$transfer$form$hu._(_root);
}

// Path: recurrent_transactions
class _Translations$recurrent_transactions$hu extends Translations$recurrent_transactions$en {
	_Translations$recurrent_transactions$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ismétlődő tranzakciók';
	@override String get title_short => 'Ism. tranzakciók';
	@override String get empty => 'Úgy tűnik, hogy nincsenek ismétlődő tranzakciói. Hozzon létre havi, éves vagy heti ismétlődő tranzakciót, és az itt fog megjelenni.';
	@override String get total_expense_title => 'Összes kiadás periódusonként';
	@override String get total_expense_descr => '* Az egyes ismétlődések kezdő és befejező időpontjának figyelembevétele nélkül';
	@override late final _Translations$recurrent_transactions$details$hu details = _Translations$recurrent_transactions$details$hu._(_root);
	@override late final _Translations$recurrent_transactions$status$hu status = _Translations$recurrent_transactions$status$hu._(_root);
}

// Path: account
class _Translations$account$hu extends Translations$account$en {
	_Translations$account$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get details => 'Számlaadatok';
	@override String get date => 'Megnyitás dátuma';
	@override String get close_date => 'Lezárás dátuma';
	@override String get reopen => 'Számla újranyitása';
	@override String get reopen_short => 'Újranyitás';
	@override String get reopen_descr => 'Biztos, hogy újra meg akarja nyitni ezt a számlát?';
	@override String get balance => 'Számlaegyenleg';
	@override String get n_transactions => 'Tranzakciók száma';
	@override String get add_money => 'Hozzáadás';
	@override String get withdraw_money => 'Pénzfelvétel';
	@override String get no_accounts => 'Nem található itt megjeleníthető tranzakció. Adjon hozzá egy tranzakciót az alul található „+” gombra kattintva.';
	@override late final _Translations$account$types$hu types = _Translations$account$types$hu._(_root);
	@override late final _Translations$account$form$hu form = _Translations$account$form$hu._(_root);
	@override late final _Translations$account$delete$hu delete = _Translations$account$delete$hu._(_root);
	@override late final _Translations$account$close$hu close = _Translations$account$close$hu._(_root);
	@override late final _Translations$account$select$hu select = _Translations$account$select$hu._(_root);
}

// Path: currencies
class _Translations$currencies$hu extends Translations$currencies$en {
	_Translations$currencies$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get currency_converter => 'Valutaváltó';
	@override String get currency => 'Pénznem';
	@override String get currency_settings => 'Pénznem beállítások';
	@override String get currency_manager => 'Valutakezelő';
	@override String get currency_manager_descr => 'Konfigurálja a pénznemet és annak árfolyamait másokkal együtt';
	@override String get preferred_currency => 'Kedvelt/alap pénznem';
	@override String get tap_to_change_preferred_currency => 'Érintse meg a módosításhoz';
	@override String get change_preferred_currency_title => 'Kedvelt pénznem módosítása';
	@override String get change_preferred_currency_msg => 'Mostantól minden statisztika és költségvetés ebben a pénznemben jelenik meg. A számlák és tranzakciók megtartják a korábbi pénznemet. Szeretné folytatni?';
	@override late final _Translations$currencies$exchange_rate_form$hu exchange_rate_form = _Translations$currencies$exchange_rate_form$hu._(_root);
	@override late final _Translations$currencies$types$hu types = _Translations$currencies$types$hu._(_root);
	@override late final _Translations$currencies$currency_form$hu currency_form = _Translations$currencies$currency_form$hu._(_root);
	@override String get delete_all_success => 'Az árfolyamok sikeresen törlésre kerültek';
	@override String get historical => 'Árfolyamtörténetek';
	@override String get historical_empty => 'Ehhez a pénznemhez nem található történelmi átváltási árfolyam';
	@override String get exchange_rate => 'Árfolyam';
	@override String get exchange_rates => 'Árfolyamok';
	@override String get min_exchange_rate => 'Minimális árfolyam';
	@override String get max_exchange_rate => 'Maximális árfolyam';
	@override String get empty => 'Adja hozzá az árfolyamokat, hogy ha az alapvalutától eltérő valutában vezetett számlái vannak, és így a grafikonok pontosabbak legyenek.';
	@override String get select_a_currency => 'Válasszon ki egy pénznemet';
	@override String get search => 'Keresés név vagy pénznemkód alapján';
}

// Path: tags
class _Translations$tags$hu extends Translations$tags$en {
	_Translations$tags$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Felirat',
		other: 'Címkék',
	);
	@override late final _Translations$tags$form$hu form = _Translations$tags$form$hu._(_root);
	@override late final _Translations$tags$select$hu select = _Translations$tags$select$hu._(_root);
	@override String get empty_list => 'Még nem hozott létre címkéket. A címkék és kategóriák nagyszerű lehetőséget kínálnak a pénzmozgások kategorizálására.';
	@override String get without_tags => 'Címkék nélkül';
	@override String get add => 'Hozzáadás';
	@override String get create => 'Felirat készítése';
	@override String get create_success => 'A felirat sikeresen létrehozva';
	@override String get already_exists => 'Ez a címkenév már létezik. Érdemes lehet átszerkeszteni';
	@override String get edit => 'Címke szerkesztése';
	@override String get edit_success => 'A címke sikeresen szerkesztésre került';
	@override String get delete_success => 'A kategória sikeresen törölve';
	@override String get delete_warning_header => 'Törli a címkét?';
	@override String get delete_warning_message => 'Ez a művelet nem törli az ezzel a címkével rendelkező tranzakciókat.';
}

// Path: categories
class _Translations$categories$hu extends Translations$categories$en {
	_Translations$categories$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get unknown => 'Ismeretlen kategória';
	@override String get create => 'Kategória létrehozása';
	@override String get create_success => 'A kategória sikeresen létrehozva';
	@override String get new_category => 'Új kategória';
	@override String get already_exists => 'Ez a kategórianév már létezik. Talán szeretné szerkeszteni?';
	@override String get edit => 'Kategória szerkesztése';
	@override String get edit_success => 'A kategória sikeresen szerkesztve lett';
	@override String get name => 'Kategória neve';
	@override String get type => 'Kategória típusa';
	@override String get both_types => 'Mindkét típus';
	@override String get subcategories => 'Alkategóriák';
	@override String get subcategories_add => 'Hozzáadás';
	@override String get make_parent => 'Kategória létrehozása';
	@override String get make_child => 'Alkategória létrehozása';
	@override String make_child_warning1({required Object destiny}) => 'Ez a kategória és alkategóriái a(z) <b>${destiny}</b> alkategóriái lesznek.';
	@override String make_child_warning2({required Object x, required Object destiny}) => 'A tranzakcióik <b>(${x})</b> átkerülnek a(z) <b>${destiny}</b> kategóriában létrehozott új alkategóriákba.';
	@override String get make_child_success => 'Az alkategóriák sikeresen létrehozva';
	@override String get merge => 'Összevonás másik kategóriával';
	@override String merge_warning1({required Object from, required Object x, required Object destiny}) => 'A(z) <b>${from}</b> kategóriához tartozó összes tranzakció (${x}) átkerül a(z) <b>${destiny}</b> kategóriába.';
	@override String merge_warning2({required Object from}) => 'A(z) <b>${from}</b> kategória visszafordíthatatlanul törlésre kerül.';
	@override String get merge_success => 'A kategória sikeresen egyesítve';
	@override String get delete_success => 'A kategória sikeresen törölve';
	@override String get delete_warning_header => 'Törli a kategóriát?';
	@override String delete_warning_message({required Object x}) => 'Ez a művelet visszafordíthatatlanul törli az összes <b>(${x})</b> tranzakciót, amely ehhez a kategóriához kapcsolódik.';
	@override late final _Translations$categories$select$hu select = _Translations$categories$select$hu._(_root);
}

// Path: budgets
class _Translations$budgets$hu extends Translations$budgets$en {
	_Translations$budgets$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Költségvetések';
	@override String get status => 'Költségkeret állapota';
	@override String get repeated => 'Ismétlődő';
	@override String get one_time => 'Egyszer';
	@override String get actives => 'Aktívok';
	@override String get from_budgeted => 'maradt ';
	@override String get days_left => 'nap van hátra';
	@override String get days_to_start => 'nap van a kezdésig';
	@override String get since_expiration => 'napja lejárt';
	@override String get no_budgets => 'Úgy tűnik, hogy ebben a szakaszban nincs megjelenítendő költségvetés. Kezdje a költségvetés létrehozásával az alábbi gombra kattintva.';
	@override String get delete => 'Költségvetés törlése';
	@override String get delete_warning => 'Ez a művelet visszafordíthatatlan. Az erre az ajánlatra hivatkozó kategóriák és tranzakciók nem törlődnek.';
	@override late final _Translations$budgets$form$hu form = _Translations$budgets$form$hu._(_root);
	@override late final _Translations$budgets$details$hu details = _Translations$budgets$details$hu._(_root);
	@override late final _Translations$budgets$target_timeline_statuses$hu target_timeline_statuses = _Translations$budgets$target_timeline_statuses$hu._(_root);
	@override late final _Translations$budgets$progress$hu progress = _Translations$budgets$progress$hu._(_root);
}

// Path: goals
class _Translations$goals$hu extends Translations$goals$en {
	_Translations$goals$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Célok';
	@override String get status => 'A cél állapota';
	@override late final _Translations$goals$type$hu type = _Translations$goals$type$hu._(_root);
	@override String get empty_title => 'Nincsenek célok';
	@override String get empty_description => 'Hozzon létre új célt megtakarításai követéséhez!';
	@override String get delete => 'Cél törlése';
	@override String get delete_warning => 'Ez a művelet visszafordíthatatlan. A célhoz kapcsolódó kategóriák és tranzakciók nem törlődnek';
	@override late final _Translations$goals$form$hu form = _Translations$goals$form$hu._(_root);
	@override late final _Translations$goals$details$hu details = _Translations$goals$details$hu._(_root);
	@override late final _Translations$goals$target_timeline_statuses$hu target_timeline_statuses = _Translations$goals$target_timeline_statuses$hu._(_root);
	@override late final _Translations$goals$progress$hu progress = _Translations$goals$progress$hu._(_root);
}

// Path: debts
class _Translations$debts$hu extends Translations$debts$en {
	_Translations$debts$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Debt',
		other: 'Debts',
	);
	@override late final _Translations$debts$form$hu form = _Translations$debts$form$hu._(_root);
	@override late final _Translations$debts$direction$hu direction = _Translations$debts$direction$hu._(_root);
	@override late final _Translations$debts$status$hu status = _Translations$debts$status$hu._(_root);
	@override late final _Translations$debts$details$hu details = _Translations$debts$details$hu._(_root);
	@override late final _Translations$debts$empty$hu empty = _Translations$debts$empty$hu._(_root);
	@override late final _Translations$debts$actions$hu actions = _Translations$debts$actions$hu._(_root);
}

// Path: target_timeline_statuses
class _Translations$target_timeline_statuses$hu extends Translations$target_timeline_statuses$en {
	_Translations$target_timeline_statuses$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktív';
	@override String get past => 'Befejezve';
	@override String get future => 'Jövő';
}

// Path: backup
class _Translations$backup$hu extends Translations$backup$en {
	_Translations$backup$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get no_file_selected => 'Nincs kiválasztva fájl';
	@override String get no_directory_selected => 'Nincs kiválasztott könyvtár';
	@override late final _Translations$backup$export$hu export = _Translations$backup$export$hu._(_root);
	@override late final _Translations$backup$import$hu import = _Translations$backup$import$hu._(_root);
	@override late final _Translations$backup$about$hu about = _Translations$backup$about$hu._(_root);
}

// Path: settings
class _Translations$settings$hu extends Translations$settings$en {
	_Translations$settings$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title_long => 'Beállítások és Testreszabás';
	@override String get title_short => 'Beállítások';
	@override String get description => 'Téma, Nyelv, Adatok és egyebek';
	@override String get edit_profile => 'Profil szerkesztése';
	@override late final _Translations$settings$general$hu general = _Translations$settings$general$hu._(_root);
	@override late final _Translations$settings$security$hu security = _Translations$settings$security$hu._(_root);
	@override late final _Translations$settings$transactions$hu transactions = _Translations$settings$transactions$hu._(_root);
	@override late final _Translations$settings$auto_import$hu auto_import = _Translations$settings$auto_import$hu._(_root);
	@override late final _Translations$settings$appearance$hu appearance = _Translations$settings$appearance$hu._(_root);
}

// Path: more
class _Translations$more$hu extends Translations$more$en {
	_Translations$more$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Továbbiak';
	@override String get title_long => 'További műveletek';
	@override late final _Translations$more$search$hu search = _Translations$more$search$hu._(_root);
	@override late final _Translations$more$sections$hu sections = _Translations$more$sections$hu._(_root);
	@override late final _Translations$more$account$hu account = _Translations$more$account$hu._(_root);
	@override late final _Translations$more$theme$hu theme = _Translations$more$theme$hu._(_root);
	@override late final _Translations$more$ai$hu ai = _Translations$more$ai$hu._(_root);
	@override late final _Translations$more$data$hu data = _Translations$more$data$hu._(_root);
	@override late final _Translations$more$about_us$hu about_us = _Translations$more$about_us$hu._(_root);
	@override late final _Translations$more$help_us$hu help_us = _Translations$more$help_us$hu._(_root);
}

// Path: general.leave_without_saving
class _Translations$general$leave_without_saving$hu extends Translations$general$leave_without_saving$en {
	_Translations$general$leave_without_saving$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Mentés nélkül távozik?';
	@override String get message => 'Vannak nem mentett módosításai. Biztos, hogy mentés nélkül kilép?';
}

// Path: general.clipboard
class _Translations$general$clipboard$hu extends Translations$general$clipboard$en {
	_Translations$general$clipboard$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String success({required Object x}) => '${x} a vágólapra másolva';
	@override String get error => 'Másolási hiba';
}

// Path: general.time
class _Translations$general$time$hu extends Translations$general$time$en {
	_Translations$general$time$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get start_date => 'Kezdő dátum';
	@override String get end_date => 'Befejezés dátuma';
	@override String get from_date => 'Ettől kezdve';
	@override String get until_date => 'Dátumig';
	@override String get date => 'Dátum';
	@override String get datetime => 'Időpont';
	@override String get time => 'Idő';
	@override String get each => 'Minden';
	@override String get after => 'Után';
	@override late final _Translations$general$time$ranges$hu ranges = _Translations$general$time$ranges$hu._(_root);
	@override late final _Translations$general$time$periodicity$hu periodicity = _Translations$general$time$periodicity$hu._(_root);
	@override late final _Translations$general$time$current$hu current = _Translations$general$time$current$hu._(_root);
	@override late final _Translations$general$time$all$hu all = _Translations$general$time$all$hu._(_root);
}

// Path: general.transaction_order
class _Translations$general$transaction_order$hu extends Translations$general$transaction_order$en {
	_Translations$general$transaction_order$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Tranzakciók rendezése';
	@override String get category => 'Kategóriánként';
	@override String get quantity => 'Mennyiség szerint';
	@override String get date => 'Dátum szerint';
}

// Path: general.validations
class _Translations$general$validations$hu extends Translations$general$validations$en {
	_Translations$general$validations$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get form_error => 'A folytatáshoz javítsa ki a megadott mezőket';
	@override String get required => 'Kötelező mező';
	@override String get positive => 'Pozitívnak kell lennie';
	@override String min_number({required Object x}) => 'Nagyobbnak kell lennie, mint ${x}';
	@override String max_number({required Object x}) => 'Kevesebbnek kell lennie, mint ${x}';
}

// Path: financial_health.review
class _Translations$financial_health$review$hu extends Translations$financial_health$review$en {
	_Translations$financial_health$review$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Nagyon jó!';
			case GenderContext.female:
				return 'Nagyon jó!';
		}
	}
	@override String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Jó';
			case GenderContext.female:
				return 'Jó';
		}
	}
	@override String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Átlagos';
			case GenderContext.female:
				return 'Átlagos';
		}
	}
	@override String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Korrekt';
			case GenderContext.female:
				return 'Korrekt';
		}
	}
	@override String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Nagyon rossz';
			case GenderContext.female:
				return 'Nagyon rossz';
		}
	}
	@override String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Hiányos adatok';
			case GenderContext.female:
				return 'Hiányos adatok';
		}
	}
	@override late final _Translations$financial_health$review$descr$hu descr = _Translations$financial_health$review$descr$hu._(_root);
}

// Path: financial_health.months_without_income
class _Translations$financial_health$months_without_income$hu extends Translations$financial_health$months_without_income$en {
	_Translations$financial_health$months_without_income$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Túlélési arány';
	@override String get subtitle => 'Egyenlegét tekintve, mennyi ideig maradhat bevétel nélkül';
	@override String get text_zero => 'Ilyen kiadás mellett egy hónapot sem bírna ki bevétel nélkül!';
	@override String get text_one => 'Ilyen mértékű kiadások mellett aligha tudna akár egy hónapot is túlélni bevétel nélkül!';
	@override String text_other({required Object n}) => 'Ezzel a költési aránnyal körülbelül <b>${n} hónapot</b> tudna túlélni jövedelem nélkül.';
	@override String get text_infinite => 'Ezzel a költési aránnyal nagyjából <b>az egész életében</b> meg tudna élni jövedelem nélkül.';
	@override String get suggestion => 'Ne feledje, hogy célszerű ezt az arányt mindig legalább 5 hónap felett tartani. Ha úgy látja, hogy nem rendelkezik elegendő megtakarítási tartalékkal, csökkentse a felesleges kiadásokat.';
	@override String get insufficient_data => 'Úgy tűnik, nincs elég rögzített kiadásunk ahhoz, hogy kiszámolhassuk, hány hónapig tudna bevétel nélkül megélni. Adjon meg néhány tranzakciót, és térjen vissza ide, hogy ellenőrizze a pénzügyi helyzetét.';
}

// Path: financial_health.savings_percentage
class _Translations$financial_health$savings_percentage$hu extends Translations$financial_health$savings_percentage$en {
	_Translations$financial_health$savings_percentage$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Megtakarítási százalék';
	@override String get subtitle => 'A jövedelmének mekkora részét nem költi el ebben az időszakban';
	@override late final _Translations$financial_health$savings_percentage$text$hu text = _Translations$financial_health$savings_percentage$text$hu._(_root);
	@override String get suggestion => 'Ne feledje, hogy a jövedelmének legalább 15-20%-át célszerű megtakarítani.';
}

// Path: icon_selector.scopes
class _Translations$icon_selector$scopes$hu extends Translations$icon_selector$scopes$en {
	_Translations$icon_selector$scopes$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get transport => 'Közlekedés';
	@override String get money => 'Pénz';
	@override String get food => 'Élelmiszer';
	@override String get medical => 'Egészség';
	@override String get entertainment => 'Szabadidő';
	@override String get technology => 'Technológia';
	@override String get other => 'Egyebek';
	@override String get logos_financial_institutions => 'Pénzintézetek';
}

// Path: transaction.next_payments
class _Translations$transaction$next_payments$hu extends Translations$transaction$next_payments$en {
	_Translations$transaction$next_payments$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get accept => 'Elfogadás';
	@override String get skip => 'Kihagyás';
	@override String get skip_success => 'A tranzakció sikeresen kihagyásra került';
	@override String get skip_dialog_title => 'Tranzakció kihagyása';
	@override String skip_dialog_msg({required Object date}) => 'Ez a művelet visszafordíthatatlan. A következő átvitel dátumát módosítjuk erre: ${date}';
	@override String get accept_today => 'Elfogadom ma';
	@override String accept_in_required_date({required Object date}) => 'Elfogadás a szükséges időpontban: (${date})';
	@override String get accept_dialog_title => 'Tranzakció elfogadása';
	@override String get accept_dialog_msg_single => 'A tranzakció új állapota nulla lesz. A tranzakció státuszát bármikor újra módosíthatja, amikor csak akarja.';
	@override String accept_dialog_msg({required Object date}) => 'Ez a művelet egy új tranzakciót hoz létre ${date} dátummal. A tranzakció részleteit a tranzakciós oldalon ellenőrizheti.';
	@override String get recurrent_rule_finished => 'Az ismétlődő szabály teljesült, nincs több kifizetés!';
}

// Path: transaction.list
class _Translations$transaction$list$hu extends Translations$transaction$list$en {
	_Translations$transaction$list$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get all => 'Minden tranzakció';
	@override String get empty => 'Nem található itt megjeleníthető tranzakció. Adjon hozzá néhány tranzakciót az alkalmazásban, és talán legközelebb több szerencséje lesz.';
	@override String get searcher_placeholder => 'Keresés kategória, leírás alapján...';
	@override String get searcher_no_results => 'Nincs a keresési feltételeknek megfelelő tranzakció';
	@override String get loading => 'További tranzakciók betöltése...';
	@override String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: '${n} kiválasztva',
		other: '${n} kiválasztva',
	);
	@override String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: '${n} tranzakció kiválasztva',
		other: '${n} tranzakció kiválasztva',
	);
	@override late final _Translations$transaction$list$bulk_edit$hu bulk_edit = _Translations$transaction$list$bulk_edit$hu._(_root);
}

// Path: transaction.filters
class _Translations$transaction$filters$hu extends Translations$transaction$filters$en {
	_Translations$transaction$filters$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tranzakciós szűrők';
	@override String get from_value => 'Ebből az összegből';
	@override String get to_value => 'Eddig az összegig';
	@override String from_value_def({required Object x}) => 'Innen: ${x}';
	@override String to_value_def({required Object x}) => 'Ide: ${x}';
	@override String from_date_def({required Object date}) => 'Ettől: ${date}';
	@override String to_date_def({required Object date}) => 'Eddig: ${date}';
	@override String get reset => 'Szűrők visszaállítása';
	@override late final _Translations$transaction$filters$saved$hu saved = _Translations$transaction$filters$saved$hu._(_root);
}

// Path: transaction.form
class _Translations$transaction$form$hu extends Translations$transaction$form$en {
	_Translations$transaction$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$transaction$form$validators$hu validators = _Translations$transaction$form$validators$hu._(_root);
	@override String get title => 'Tranzakció megnevezése';
	@override String get title_short => 'Cím';
	@override String get value => 'A tranzakció értéke';
	@override String get tap_to_see_more => 'Koppintson a további részletek megtekintéséhez';
	@override String get no_tags => '-- Nincsenek címkék --';
	@override String get description => 'Leírás';
	@override String get description_info => 'Koppintson ide a tranzakció részletesebb leírásának megadásához.';
	@override String exchange_to_preferred_title({required Object currency}) => '${currency} átváltási árfolyam';
	@override String get exchange_to_preferred_in_date => 'A tranzakció napján';
}

// Path: transaction.reversed
class _Translations$transaction$reversed$hu extends Translations$transaction$reversed$en {
	_Translations$transaction$reversed$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Megfordított tranzakció';
	@override String get title_short => 'Megfordított';
	@override String get description_for_expenses => 'Annak ellenére, hogy költségtranzakció, pozitív összegű. Az ilyen típusú tranzakciókat egy korábban elszámolt kiadás visszatérülésének, például visszatérítésnek vagy egy tartozás kifizetésének megjelenítésére lehet használni.';
	@override String get description_for_incomes => 'Annak ellenére, hogy bevételi tranzakció, negatív összegű. Az ilyen típusú tranzakciók felhasználhatók a helytelenül elszámolt bevétel érvénytelenítésére vagy helyesbítésére, pénzvisszatérítés vagy pénzvisszatérítés tükrözésére, illetve tartozások kifizetésének rögzítésére.';
}

// Path: transaction.status
class _Translations$transaction$status$hu extends Translations$transaction$status$en {
	_Translations$transaction$status$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Állapot',
		other: 'Állapotok',
	);
	@override String get display_long => 'Tranzakció állapota';
	@override String tr_status({required Object status}) => '${status} tranzakció';
	@override String get none => 'Állapot nélküli';
	@override String get none_descr => 'Konkrét állapot nélküli tranzakció';
	@override String get reconciled => 'Egyeztetett';
	@override String get reconciled_descr => 'Ezt a tranzakciót már érvényesítették, és megfelel a bankja valós tranzakciójának.';
	@override String get unreconciled => 'Nem egyeztetett';
	@override String get unreconciled_descr => 'Ezt a tranzakciót még nem ellenőrizték, ezért még nem jelenik meg a valódi bankszámláin. Ez azonban szükséges a NITIDO egyenlegeinek és statisztikáinak kiszámításához.';
	@override String get pending => 'Függőben';
	@override String get pending_descr => 'Ez a tranzakció függőben van, ezért az egyenlegek és statisztikák kiszámításakor nem kerül figyelembevételbe.';
	@override String get voided => 'Érvénytelenítve';
	@override String get voided_descr => 'Fizetési hiba vagy bármilyen más ok miatt érvénytelenített/törölt tranzakció. Ezt nem vesszük figyelembe az egyenlegek és statisztikák kiszámításakor.';
}

// Path: transaction.types
class _Translations$transaction$types$hu extends Translations$transaction$types$en {
	_Translations$transaction$types$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Tranzakció típusa',
		other: 'Tranzakciótípusok',
	);
	@override String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Bevétel',
		other: 'Bevételek',
	);
	@override String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Kiadás',
		other: 'Kiadások',
	);
	@override String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Áthelyezés',
		other: 'Áthelyezések',
	);
}

// Path: transfer.form
class _Translations$transfer$form$hu extends Translations$transfer$form$en {
	_Translations$transfer$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get from => 'Eredeti számla';
	@override String get to => 'Célszámla';
	@override late final _Translations$transfer$form$value_in_destiny$hu value_in_destiny = _Translations$transfer$form$value_in_destiny$hu._(_root);
}

// Path: recurrent_transactions.details
class _Translations$recurrent_transactions$details$hu extends Translations$recurrent_transactions$details$en {
	_Translations$recurrent_transactions$details$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ismétlődő tranzakció';
	@override String get descr => 'A tranzakció következő lépései az alábbiakban láthatók. Elfogadhatja az első lépést, vagy kihagyhatja ezt a lépést.';
	@override String get last_payment_info => 'Ez a mozgatás az utolsó az ismétlődő szabályban, így ez a szabály automatikusan törlődik a művelet megerősítésekor.';
	@override String get delete_header => 'Ismétlődő tranzakció törlése';
	@override String get delete_message => 'Ez a művelet visszafordíthatatlan, és nem érinti a már visszaigazolt/befizetett tranzakciókat.';
}

// Path: recurrent_transactions.status
class _Translations$recurrent_transactions$status$hu extends Translations$recurrent_transactions$status$en {
	_Translations$recurrent_transactions$status$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String delayed_by({required Object x}) => 'Késés: ${x}d';
	@override String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: '${n} napon belül',
		other: '${n} napon belül',
	);
}

// Path: account.types
class _Translations$account$types$hu extends Translations$account$types$en {
	_Translations$account$types$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Számlatípus';
	@override String get warning => 'A számlatípus kiválasztása után az a jövőben nem változtatható meg.';
	@override String get normal => 'Normál számla';
	@override String get normal_descr => 'Hasznos a napi pénzügyek rögzítéséhez. Ez a leggyakoribb számla, amely lehetővé teszi kiadások, bevételek hozzáadását...';
	@override String get saving => 'Megtakarítási számla';
	@override String get saving_descr => 'Csak más számlákról tud pénzt hozzáadni és kivenni belőle. Tökéletes a megtakarítás megkezdéséhez.';
}

// Path: account.form
class _Translations$account$form$hu extends Translations$account$form$en {
	_Translations$account$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Számla neve';
	@override String get name_placeholder => 'Pl.: Megtakarítási számla';
	@override String get notes => 'Megjegyzések';
	@override String get notes_placeholder => 'Írjon néhány megjegyzést/leírást erről a számláról.';
	@override String get initial_balance => 'Kezdőegyenleg';
	@override String get current_balance => 'Aktuális egyenleg';
	@override String get create => 'Számla létrehozása';
	@override String get edit => 'Számla szerkesztése';
	@override String get currency_not_found_warn => 'Nincs információja ennek a pénznemnek az árfolyamairól. 1,0 lesz az alapértelmezett átváltási árfolyam. Ezt a beállításokban tudja majd módosítani.';
	@override String get already_exists => 'Ugyanezzel a névvel már van egy másik is. Kérjük, adjon meg egy másikat.';
	@override String get tr_before_opening_date => 'A számlán a nyitási dátumot megelőző dátumú tranzakciók vannak.';
	@override String get iban => 'IBAN';
	@override String get swift => 'SWIFT';
}

// Path: account.delete
class _Translations$account$delete$hu extends Translations$account$delete$en {
	_Translations$account$delete$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Törli a számlát?';
	@override String get warning_text => 'Ez a művelet törli ezt a számlát és annak az összes tranzakcióját.';
	@override String get success => 'A számla sikeresen törlésre került';
}

// Path: account.close
class _Translations$account$close$hu extends Translations$account$close$en {
	_Translations$account$close$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Számla lezárása';
	@override String get title_short => 'Lezárás';
	@override String get warn => 'Ez a számla többé nem jelenik meg bizonyos listákban, és nem tud benne tranzakciókat létrehozni az alább megadott dátumnál későbbi dátummal. Ez a művelet semmilyen tranzakciót vagy egyenleget nem érint, és ezt a számlát bármikor újra megnyithatja. ';
	@override String get should_have_zero_balance => 'A számla lezárásához 0-nak kell lennie az aktuális egyenlegnek. Kérjük, a folytatás előtt szerkessze át a számlát.';
	@override String get should_have_no_transactions => 'Ez a számla a megadott zárási dátumot követő tranzakciókat tartalmaz. Törölje őket, vagy szerkessze a számla zárási dátumát, mielőtt folytatná.';
	@override String get success => 'A számla sikeresen lezárva';
	@override String get unarchive_succes => 'A számla sikeresen újranyitásra került';
}

// Path: account.select
class _Translations$account$select$hu extends Translations$account$select$en {
	_Translations$account$select$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get one => 'Egy számla kiválasztása';
	@override String get all => 'Összes számla';
	@override String get multiple => 'Számlák kiválasztása';
}

// Path: currencies.exchange_rate_form
class _Translations$currencies$exchange_rate_form$hu extends Translations$currencies$exchange_rate_form$en {
	_Translations$currencies$exchange_rate_form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get equal_to_preferred_warn => 'A pénznem nem lehet azonos a felhasználói pénznemmel';
	@override String get override_existing_warn => 'Ebben a dátumban már létezik árfolyam ehhez a pénznemhez. Ha folytatja, az előző felülírásra kerül';
	@override String get specify_a_currency => 'Kérjük, adjon meg egy pénznemet';
	@override String get add => 'Árfolyam hozzáadása';
	@override String get add_success => 'Az árfolyam sikeresen hozzáadva';
	@override String get edit => 'Árfolyam szerkesztése';
	@override String get edit_success => 'Az árfolyam szerkesztése sikerült';
	@override String get remove_all => 'Törölje az összes árfolyamot';
	@override String get remove_all_warning => 'Ez a művelet visszafordíthatatlan, és törli az összes átváltási árfolyamot ehhez a pénznemhez';
}

// Path: currencies.types
class _Translations$currencies$types$hu extends Translations$currencies$types$en {
	_Translations$currencies$types$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Pénznem típusa';
	@override String get fiat => 'FIAT';
	@override String get crypto => 'Kriptovaluta';
	@override String get other => 'Más';
}

// Path: currencies.currency_form
class _Translations$currencies$currency_form$hu extends Translations$currencies$currency_form$en {
	_Translations$currencies$currency_form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Megjelenítési név';
	@override String get code => 'Pénznem kódja';
	@override String get symbol => 'Szimbólum';
	@override String get decimal_digits => 'Tizedesjegyek';
	@override String get create => 'Pénznem létrehozása';
	@override String get create_success => 'A pénznem sikeresen létrehozva';
	@override String get edit => 'Pénznem szerkesztése';
	@override String get edit_success => 'A pénznem sikeresen szerkesztve';
	@override String get delete => 'Pénznem törlése';
	@override String get delete_success => 'A pénznem sikeresen törölve';
	@override String get already_exists => 'Már létezik ilyen kóddal rendelkező pénznem. Érdemes lehet szerkeszteni';
}

// Path: tags.form
class _Translations$tags$form$hu extends Translations$tags$form$en {
	_Translations$tags$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Címke neve';
	@override String get description => 'Leírás';
}

// Path: tags.select
class _Translations$tags$select$hu extends Translations$tags$select$en {
	_Translations$tags$select$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Címke kiválasztása';
	@override String get all => 'Minden címke';
}

// Path: categories.select
class _Translations$categories$select$hu extends Translations$categories$select$en {
	_Translations$categories$select$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kategóriák kiválasztása';
	@override String get select_one => 'Kategória kiválasztása';
	@override String get select_subcategory => 'Alkategória kiválasztása';
	@override String get without_subcategory => 'Alkategória nélkül';
	@override String get all => 'Összes kategória';
	@override String get all_short => 'Mind';
}

// Path: budgets.form
class _Translations$budgets$form$hu extends Translations$budgets$form$en {
	_Translations$budgets$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hozzáadás';
	@override String get name => 'Költségvetés neve';
	@override String get value => 'Mennyiségkorlátozás';
	@override String get create => 'Hozzáadás';
	@override String get create_success => 'A költségkeret sikeresen létrehozva';
	@override String get edit => 'Szerkesztés';
	@override String get edit_success => 'A költségvetés szerkesztése sikeresen megtörtént';
	@override String get negative_warn => 'A költségvetések nem lehetnek negatív összegűek.';
}

// Path: budgets.details
class _Translations$budgets$details$hu extends Translations$budgets$details$en {
	_Translations$budgets$details$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Költségvetés részletei';
	@override String get statistics => 'Statisztika';
	@override String get budget_value => 'Költségvetésben';
	@override String get expend_evolution => 'Költségek alakulása';
	@override String get no_transactions => 'Úgy tűnik, hogy ezzel a költségvetéssel kapcsolatban semmilyen kiadást nem teljesített.';
}

// Path: budgets.target_timeline_statuses
class _Translations$budgets$target_timeline_statuses$hu extends Translations$budgets$target_timeline_statuses$en {
	_Translations$budgets$target_timeline_statuses$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktív költségvetés';
	@override String get past => 'Befejezett költségvetés';
	@override String get future => 'Jövőbeli költségvetés';
}

// Path: budgets.progress
class _Translations$budgets$progress$hu extends Translations$budgets$progress$en {
	_Translations$budgets$progress$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$budgets$progress$labels$hu labels = _Translations$budgets$progress$labels$hu._(_root);
	@override late final _Translations$budgets$progress$description$hu description = _Translations$budgets$progress$description$hu._(_root);
}

// Path: goals.type
class _Translations$goals$type$hu extends Translations$goals$type$en {
	_Translations$goals$type$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Cél típusa';
	@override late final _Translations$goals$type$income$hu income = _Translations$goals$type$income$hu._(_root);
	@override late final _Translations$goals$type$expense$hu expense = _Translations$goals$type$expense$hu._(_root);
}

// Path: goals.form
class _Translations$goals$form$hu extends Translations$goals$form$en {
	_Translations$goals$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get new_title => 'Új cél';
	@override String get edit_title => 'Cél szerkesztése';
	@override String get target_amount => 'Célösszeg';
	@override String get initial_amount => 'Kezdő összeg';
	@override String get name => 'Név';
	@override String get name_hint => 'Megtakarítási célom';
	@override String get create_success => 'Cél sikeresen létrehozva';
	@override String get edit_success => 'Cél sikeresen szerkesztve';
	@override String get negative_warn => 'A cél összege nem lehet negatív';
}

// Path: goals.details
class _Translations$goals$details$hu extends Translations$goals$details$en {
	_Translations$goals$details$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cél részletei';
	@override String get statistics => 'Statisztikák';
	@override String get goal_value => 'Célérték';
	@override String get evolution => 'Fejlődés';
	@override String get no_transactions => 'Úgy tűnik, nem hajtott végre ehhez a célhoz kapcsolódó tranzakciót';
}

// Path: goals.target_timeline_statuses
class _Translations$goals$target_timeline_statuses$hu extends Translations$goals$target_timeline_statuses$en {
	_Translations$goals$target_timeline_statuses$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktív cél';
	@override String get past => 'Befejezett cél';
	@override String get future => 'Jövőbeli cél';
}

// Path: goals.progress
class _Translations$goals$progress$hu extends Translations$goals$progress$en {
	_Translations$goals$progress$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$goals$progress$labels$hu labels = _Translations$goals$progress$labels$hu._(_root);
	@override late final _Translations$goals$progress$description$hu description = _Translations$goals$progress$description$hu._(_root);
}

// Path: debts.form
class _Translations$debts$form$hu extends Translations$debts$form$en {
	_Translations$debts$form$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get name => 'Debt name';
	@override String get initial_amount => 'Initial amount';
	@override String get total_amount => 'Total amount';
	@override String get step_initial_value => 'Initial value';
	@override String get step_details => 'Details';
	@override late final _Translations$debts$form$from_transaction$hu from_transaction = _Translations$debts$form$from_transaction$hu._(_root);
	@override late final _Translations$debts$form$from_amount$hu from_amount = _Translations$debts$form$from_amount$hu._(_root);
}

// Path: debts.direction
class _Translations$debts$direction$hu extends Translations$debts$direction$en {
	_Translations$debts$direction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get lent => 'Lent';
	@override String get borrowed => 'Borrowed';
}

// Path: debts.status
class _Translations$debts$status$hu extends Translations$debts$status$en {
	_Translations$debts$status$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Active';
	@override String get close => 'Closed';
}

// Path: debts.details
class _Translations$debts$details$hu extends Translations$debts$details$en {
	_Translations$debts$details$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get collected_amount => 'Collected amount';
	@override String get remaining => 'Remaining';
	@override String get no_deadline => 'No deadline';
	@override String get due_today => 'Due today';
	@override String get per_day => '/ day';
	@override String get no_transactions => 'No transactions found';
}

// Path: debts.empty
class _Translations$debts$empty$hu extends Translations$debts$empty$en {
	_Translations$debts$empty$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get no_debts_active => 'No active debts found';
	@override String get no_debts_closed => 'No closed debts found';
}

// Path: debts.actions
class _Translations$debts$actions$hu extends Translations$debts$actions$en {
	_Translations$debts$actions$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override late final _Translations$debts$actions$edit$hu edit = _Translations$debts$actions$edit$hu._(_root);
	@override late final _Translations$debts$actions$delete$hu delete = _Translations$debts$actions$delete$hu._(_root);
	@override late final _Translations$debts$actions$add_register$hu add_register = _Translations$debts$actions$add_register$hu._(_root);
	@override late final _Translations$debts$actions$link_transaction$hu link_transaction = _Translations$debts$actions$link_transaction$hu._(_root);
	@override late final _Translations$debts$actions$unlink_transaction$hu unlink_transaction = _Translations$debts$actions$unlink_transaction$hu._(_root);
	@override late final _Translations$debts$actions$new_transaction$hu new_transaction = _Translations$debts$actions$new_transaction$hu._(_root);
	@override late final _Translations$debts$actions$create$hu create = _Translations$debts$actions$create$hu._(_root);
}

// Path: backup.export
class _Translations$backup$export$hu extends Translations$backup$export$en {
	_Translations$backup$export$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Adatok exportálása';
	@override String get title_short => 'Exportálás';
	@override String get type_of_export => 'Az export típusa';
	@override String get other_options => 'Opciók';
	@override String get all => 'Teljes mentés';
	@override String get all_descr => 'Exportálja az összes adatát (számlák, tranzakciók, költségvetések, beállítások...). Bármikor újra importálhatja őket, így semmit sem veszíthet el.';
	@override String get transactions => 'Tranzakciók mentése';
	@override String get transactions_descr => 'Exportálja tranzakcióit CSV formátumban, így könnyebben elemezheti azokat más programokban vagy alkalmazásokban.';
	@override String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: '1 exportálandó tranzakció',
		other: '${n} exportálandó tranzakció',
	);
	@override String get description => 'Adatok letöltése különböző formátumokban';
	@override String get send_file => 'Fájl küldése';
	@override String get see_folder => 'Lásd a mappát';
	@override String success({required Object x}) => 'A fájl sikeresen mentve/letöltve ide: ${x}';
	@override String get error => 'Hiba a fájl letöltésében. Kérjük, lépjen kapcsolatba a fejlesztővel a ramsesdb.dev@gmail.com címen keresztül.';
	@override String get dialog_title => 'Fájl mentése/küldése';
}

// Path: backup.import
class _Translations$backup$import$hu extends Translations$backup$import$en {
	_Translations$backup$import$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Adatok importálása';
	@override String get title_short => 'Importálás';
	@override String get restore_backup => 'Mentés visszaállítása';
	@override String get restore_backup_descr => 'Importáljon egy korábban mentett adatbázist a Nitidoből. Ez a művelet minden jelenlegi alkalmazásadatot lecseréli az új adatokra.';
	@override String get restore_backup_warn_description => 'Új adatbázis importálásakor az alkalmazásban jelenleg mentett összes adat elveszik. A folytatás előtt ajánlatos biztonsági másolatot készíteni. Ne töltsön fel ide olyan fájlt, amelynek eredetét nem ismeri, csak azokat a fájlokat töltse fel, amelyeket korábban letöltött a NITIDO oldaláról.';
	@override String get restore_backup_warn_title => 'Az összes adat felülírása';
	@override String get select_other_file => 'Másik fájl kiválasztása';
	@override String get tap_to_select_file => 'Koppintson a fájl kiválasztásához';
	@override late final _Translations$backup$import$manual_import$hu manual_import = _Translations$backup$import$manual_import$hu._(_root);
	@override String get success => 'Az importálás sikeresen végrehajtva';
	@override String get error => 'Hiba történt importálásakor. Kérjük, lépjen kapcsolatba a fejlesztővel a ramsesdb.dev@gmail.com címen keresztül.';
	@override String get cancelled => 'Az importálást a felhasználó megszakította';
}

// Path: backup.about
class _Translations$backup$about$hu extends Translations$backup$about$en {
	_Translations$backup$about$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Információk az adatbázisról';
	@override String get create_date => 'Létrehozás dátuma';
	@override String get modify_date => 'Utolsó módosítása';
	@override String get last_backup => 'Utolsó mentés';
	@override String get size => 'Méret';
}

// Path: settings.general
class _Translations$settings$general$hu extends Translations$settings$general$en {
	_Translations$settings$general$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Általános beállítások';
	@override String get menu_descr => 'Nyelv, adatvédelem és egyebek';
	@override String get show_all_decimals => 'Összes tizedesjegy mutatása';
	@override String get show_all_decimals_descr => 'Minden tizedesjegy megjelenítése, még akkor is, ha nullára végződik';
	@override late final _Translations$settings$general$language$hu language = _Translations$settings$general$language$hu._(_root);
	@override late final _Translations$settings$general$locale$hu locale = _Translations$settings$general$locale$hu._(_root);
}

// Path: settings.security
class _Translations$settings$security$hu extends Translations$settings$security$en {
	_Translations$settings$security$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Biztonság';
	@override String get private_mode_at_launch => 'Privát mód indításkor';
	@override String get private_mode_at_launch_descr => 'Az alkalmazás alapértelmezés szerinti indítása privát módban';
	@override String get private_mode => 'Privát mód';
	@override String get private_mode_descr => 'Minden pénzösszeg elrejtése';
	@override String get private_mode_activated => 'Privát mód aktiválva';
	@override String get private_mode_deactivated => 'Privát mód letiltva';
	@override late final _Translations$settings$security$biometric$hu biometric = _Translations$settings$security$biometric$hu._(_root);
}

// Path: settings.transactions
class _Translations$settings$transactions$hu extends Translations$settings$transactions$en {
	_Translations$settings$transactions$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Tranzakciók';
	@override String get menu_descr => 'Konfigurálja tranzakciói viselkedését';
	@override String get title => 'Tranzakciós beállítások';
	@override late final _Translations$settings$transactions$style$hu style = _Translations$settings$transactions$style$hu._(_root);
	@override late final _Translations$settings$transactions$swipe_actions$hu swipe_actions = _Translations$settings$transactions$swipe_actions$hu._(_root);
	@override late final _Translations$settings$transactions$default_values$hu default_values = _Translations$settings$transactions$default_values$hu._(_root);
	@override late final _Translations$settings$transactions$default_type$hu default_type = _Translations$settings$transactions$default_type$hu._(_root);
}

// Path: settings.auto_import
class _Translations$settings$auto_import$hu extends Translations$settings$auto_import$en {
	_Translations$settings$auto_import$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Banki automatikus importálás';
}

// Path: settings.appearance
class _Translations$settings$appearance$hu extends Translations$settings$appearance$en {
	_Translations$settings$appearance$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Téma és stílus';
	@override String get menu_descr => 'Témaválasztás, színek és egyéb, az alkalmazás megjelenésével kapcsolatos dolgok';
	@override String get theme_and_colors => 'Témák és színek';
	@override late final _Translations$settings$appearance$theme$hu theme = _Translations$settings$appearance$theme$hu._(_root);
	@override String get amoled_mode => 'AMOLED mód';
	@override String get amoled_mode_descr => 'Ha lehetséges, használjon tiszta fekete háttérképet. Ez némileg segíti az AMOLED képernyővel rendelkező készülékek akkumulátorát.';
	@override String get dynamic_colors => 'Dinamikus színek';
	@override String get dynamic_colors_descr => 'Amikor csak lehetséges, használja a rendszer kiemelő színét';
	@override String get accent_color => 'Kiemelő szín';
	@override String get accent_color_descr => 'Válassza ki, hogy az alkalmazás milyen színnel emelje ki a felület bizonyos részeit';
	@override String get text => 'Szöveg';
	@override String get font => 'Betűtípus';
	@override String get font_platform => 'Platform';
}

// Path: more.search
class _Translations$more$search$hu extends Translations$more$search$en {
	_Translations$more$search$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Search settings…';
}

// Path: more.sections
class _Translations$more$sections$hu extends Translations$more$sections$en {
	_Translations$more$sections$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get quick_access => 'Quick access';
	@override String get management => 'Management';
	@override String get configuration => 'Configuration';
	@override String get data => 'Data';
	@override String get tools => 'Tools';
	@override String get about => 'About';
}

// Path: more.account
class _Translations$more$account$hu extends Translations$more$account$en {
	_Translations$more$account$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get sign_out => 'Sign out';
	@override String get sync_active => 'Synced';
	@override String get sync_inactive => 'Sync disabled';
	@override String get no_account => 'No account linked';
	@override String get fallback_name => 'Your account';
	@override String get firebase_sync => 'Firebase szinkronizálás';
}

// Path: more.theme
class _Translations$more$theme$hu extends Translations$more$theme$en {
	_Translations$more$theme$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Theme';
	@override String get system => 'System';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
	@override String get amoled => 'AMOLED mode';
	@override String get more_options => 'More appearance options';
}

// Path: more.ai
class _Translations$more$ai$hu extends Translations$more$ai$en {
	_Translations$more$ai$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Niti';
	@override String get configure => 'Set up your financial assistant';
	@override String get active_with => 'Active · {provider}';
}

// Path: more.data
class _Translations$more$data$hu extends Translations$more$data$en {
	_Translations$more$data$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Adatok';
	@override String get display_descr => 'Exportálja és importálja az adatait, hogy ne veszítsen el semmit se';
	@override String get delete_all => 'Adataim törlése';
	@override String get delete_all_header1 => 'Álljon meg ⚠️⚠️';
	@override String get delete_all_message1 => 'Biztosan benne, hogy folytatja? Minden adata véglegesen törlődik, és nem állítható vissza';
	@override String get delete_all_header2 => 'Még egy utolsó lépés ⚠️⚠️';
	@override String get delete_all_message2 => 'A fiók törlésével törli az összes tárolt személyes adatát. A számlái, tranzakciói, költségvetései és kategóriái törlődnek, és nem állíthatók helyre. Egyetért ezzel?';
}

// Path: more.about_us
class _Translations$more$about_us$hu extends Translations$more$about_us$en {
	_Translations$more$about_us$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Alkalmazásinformációk';
	@override String get description => 'Találja meg a NITIDO feltételeit, fontos információkat, és lépjen kapcsolatba hibák bejelentésével vagy ötletek megosztásával';
	@override late final _Translations$more$about_us$legal$hu legal = _Translations$more$about_us$legal$hu._(_root);
	@override late final _Translations$more$about_us$project$hu project = _Translations$more$about_us$project$hu._(_root);
}

// Path: more.help_us
class _Translations$more$help_us$hu extends Translations$more$help_us$en {
	_Translations$more$help_us$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Segítsen nekünk';
	@override String get description => 'Tudja meg, hogyan segíthet a Nitidonek abban, hogy egyre jobb és jobb legyen';
	@override String get rate_us => 'Értékeljen minket';
	@override String get rate_us_descr => 'Bármilyen értékelést szívesen fogadunk!';
	@override String get share => 'NITIDO megosztása';
	@override String get share_descr => 'Ossza meg alkalmazásunkat a barátaival és a családtagjaival';
	@override String get share_text => 'NITIDO! A legjobb személyes pénzügyi alkalmazás. Töltse le innen';
	@override String get thanks => 'Köszönjük!';
	@override String get thanks_long => 'Az Ön hozzájárulása a Nitidohez és más nyílt forráskódú projektekhez, legyen az kicsi vagy nagy, lehetővé teszi az ehhez hasonló nagyszerű projekteket. Köszönjük, hogy időt szán a közreműködésre.';
	@override String get report => 'Hibák jelentése, javaslatok...';
}

// Path: general.time.ranges
class _Translations$general$time$ranges$hu extends Translations$general$time$ranges$en {
	_Translations$general$time$ranges$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Időtartomány';
	@override String get it_repeat => 'Ismétlések';
	@override String get it_ends => 'Vége';
	@override String get forever => 'Mindig';
	@override late final _Translations$general$time$ranges$types$hu types = _Translations$general$time$ranges$types$hu._(_root);
	@override String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Minden ${range}',
		other: 'Minden ${n} ${range}',
	);
	@override String each_range_until_date({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Minden ${range} ${day} -ig',
		other: 'Minden ${n} ${range} ${day} -ig',
	);
	@override String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Minden ${range} ${limit} alkalommal',
		other: 'Minden ${n} ${range} ${limit} alkalommal',
	);
	@override String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Minden ${range} egyszer',
		other: 'Minden ${n} ${range} egyszer',
	);
	@override String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Hónap',
		other: 'Hónap',
	);
	@override String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Év',
		other: 'Év',
	);
	@override String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Nap',
		other: 'Nap',
	);
	@override String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Hét',
		other: 'Hét',
	);
}

// Path: general.time.periodicity
class _Translations$general$time$periodicity$hu extends Translations$general$time$periodicity$en {
	_Translations$general$time$periodicity$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Ismétlődés';
	@override String get no_repeat => 'Nem ismétlődik';
	@override String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n,
		one: 'Ismétlés',
		other: 'Ismétlések',
	);
	@override String get diary => 'Naponta';
	@override String get monthly => 'Havonta';
	@override String get annually => 'Évente';
	@override String get quaterly => 'Negyedévente';
	@override String get weekly => 'Hetente';
	@override String get custom => 'Egyéni';
	@override String get infinite => 'Mindig';
}

// Path: general.time.current
class _Translations$general$time$current$hu extends Translations$general$time$current$en {
	_Translations$general$time$current$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get monthly => 'Ebben a hónapban';
	@override String get annually => 'Ebben az évben';
	@override String get quaterly => 'Ebben a negyedévben';
	@override String get weekly => 'Ezen a héten';
	@override String get infinite => 'Mindig';
	@override String get custom => 'Egyéni tartomány';
}

// Path: general.time.all
class _Translations$general$time$all$hu extends Translations$general$time$all$en {
	_Translations$general$time$all$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get diary => 'Minden nap';
	@override String get monthly => 'Minden hónapban';
	@override String get annually => 'Minden évben';
	@override String get quaterly => 'Minden negyedévben';
	@override String get weekly => 'Minden héten';
}

// Path: financial_health.review.descr
class _Translations$financial_health$review$descr$hu extends Translations$financial_health$review$descr$en {
	_Translations$financial_health$review$descr$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get insufficient_data => 'Úgy tűnik, nincs elég rögzített kiadásunk ahhoz, hogy kiszámítsuk a pénzügyi állapotát. Adjon hozzá néhány kiadást/bevételt ebben az időszakban, hogy tudjunk segíteni Önnek!';
	@override String get very_good => 'Gratulálunk! Az Ön pénzügyi helyzete nagyon rendben van. Reméljük, hogy folytatódik a jó szériája, és továbbra is tanulni fog a NITIDO-nel.';
	@override String get good => 'Nagyszerű! Az Ön pénzügyi helyzete rendben van. Látogasson el az elemzés fülre, hogy megtudja, hogyan takaríthat meg még többet!';
	@override String get normal => 'Az Ön pénzügyi állapota nagyjából a lakosság többi részének átlagában van ebben az időszakban.';
	@override String get bad => 'Úgy tűnik, hogy az Ön pénzügyi helyzete még nem a legjobb. Tekintse át a többi diagramot, hogy többet tudjon meg a pénzügyeiről.';
	@override String get very_bad => 'Hmm, a pénzügyi helyzete messze elmarad attól, aminek lennie kellene. Nézze át a többi diagramot, hogy többet tudjon meg a pénzügyeiről.';
}

// Path: financial_health.savings_percentage.text
class _Translations$financial_health$savings_percentage$text$hu extends Translations$financial_health$savings_percentage$text$en {
	_Translations$financial_health$savings_percentage$text$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String good({required Object value}) => 'Gratulálunk! Ebben az időszakban a bevételének <b>${value}%</b>-át sikerült megtakarítania. Úgy tűnik, már rendelkezik hozzáértéssel, csak így tovább!';
	@override String normal({required Object value}) => 'Gratulálunk, a bevételének <b>${value}%</b>-át sikerült megtakarítania ebben az időszakban.';
	@override String bad({required Object value}) => 'Ebben az időszakban sikerült megtakarítania a jövedelmének <b>${value}%-át</b>. Úgy gondoljuk azonban, hogy ennél még sokkal többet is tehet!';
	@override String get very_bad => 'Hűha, sajnos ebben az időszakban semmit sem sikerült megtakarítania.';
}

// Path: transaction.list.bulk_edit
class _Translations$transaction$list$bulk_edit$hu extends Translations$transaction$list$bulk_edit$en {
	_Translations$transaction$list$bulk_edit$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get dates => 'Dátumok szerkesztése';
	@override String get categories => 'Kategóriák szerkesztése';
	@override String get status => 'Állapotok szerkesztése';
}

// Path: transaction.filters.saved
class _Translations$transaction$filters$saved$hu extends Translations$transaction$filters$saved$en {
	_Translations$transaction$filters$saved$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Mentett szűrők';
	@override String get new_title => 'Új szűrő';
	@override String get edit_title => 'Szűrő szerkesztése';
	@override String get name_label => 'Szűrő neve';
	@override String get name_hint => 'Saját szűrőm';
	@override String get save_dialog_title => 'Szűrő mentése';
	@override String get save_tooltip => 'Jelenlegi szűrő mentése';
	@override String get load_tooltip => 'Mentett szűrő betöltése';
	@override String get empty_title => 'Nincsenek mentett szűrők';
	@override String get empty_description => 'Mentse el a szűrőket itt, hogy később gyorsan elérhesse őket.';
	@override String get save_success => 'Szűrő sikeresen mentve';
	@override String get delete_success => 'Szűrő sikeresen törölve';
}

// Path: transaction.form.validators
class _Translations$transaction$form$validators$hu extends Translations$transaction$form$validators$en {
	_Translations$transaction$form$validators$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get zero => 'A tranzakció értéke nem lehet nulla.';
	@override String get date_max => 'A kiválasztott dátum az aktuális dátum után van. A tranzakció függő tranzakcióként kerül hozzáadásra.';
	@override String get date_after_account_creation => 'Nem hozhat létre olyan tranzakciót, amelynek a dátuma megelőzi a hozzá tartozó számla létrehozásának a dátumát.';
	@override String get negative_transfer => 'Az átutalás pénzbeli értéke nem lehet negatív.';
	@override String get transfer_between_same_accounts => 'A kiindulási és a célszámla nem lehet ugyanaz.';
	@override String get category_required => 'Válassz kategóriát a mentés előtt';
}

// Path: transfer.form.value_in_destiny
class _Translations$transfer$form$value_in_destiny$hu extends Translations$transfer$form$value_in_destiny$en {
	_Translations$transfer$form$value_in_destiny$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'A rendeltetési helyre átutalt összeg';
	@override String amount_short({required Object amount}) => '${amount} a célszámlához';
}

// Path: budgets.progress.labels
class _Translations$budgets$progress$labels$hu extends Translations$budgets$progress$labels$en {
	_Translations$budgets$progress$labels$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Terv szerint';
	@override String get active_overspending => 'Túlköltekezés';
	@override String get active_indeterminate => 'Aktív';
	@override String get success => 'Teljesítve';
	@override String get fail => 'Költségvetés túllépve';
}

// Path: budgets.progress.description
class _Translations$budgets$progress$description$hu extends Translations$budgets$progress$description$en {
	_Translations$budgets$progress$description$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Naponta ${dailyAmount} összeget költhet a hátralévő ${remainingDays} napban';
	@override String active_overspending({required Object dailyAmount, required Object remainingDays}) => 'Hogy visszatérjen a tervhez, korlátoznia kell kiadásait napi ${dailyAmount} összegre a hátralévő ${remainingDays} napban';
	@override String active_indeterminate({required Object amount}) => 'Még ${amount} elkölthető.';
	@override String active_exceeded({required Object amount}) => 'Már túllépte a költségvetési keretet ${amount} összeggel. Ha nem talál bevételt ehhez a költségvetéshez, abba kell hagynia a költekezést az időszak hátralévő részében';
	@override String get success => 'Szép munka! Ez a költségvetés sikeresen lezárult. Hozzon létre további költségvetéseket kiadásai kezeléséhez';
	@override String fail({required Object amount}) => 'Túllépte a költségvetést ${amount} összeggel. Próbáljon meg óvatosabb lenni legközelebb!';
}

// Path: goals.type.income
class _Translations$goals$type$income$hu extends Translations$goals$type$income$en {
	_Translations$goals$type$income$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Megtakarítási cél';
	@override String get descr => 'Ideális pénzmegtakarításhoz. Akkor sikeres, ha az egyenleg meghaladja a célösszeget.';
}

// Path: goals.type.expense
class _Translations$goals$type$expense$hu extends Translations$goals$type$expense$en {
	_Translations$goals$type$expense$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Költési cél';
	@override String get descr => 'Kövesse nyomon kiadásait, és próbáljon meg elérni egy célösszeget. Jól használható adományokhoz...';
}

// Path: goals.progress.labels
class _Translations$goals$progress$labels$hu extends Translations$goals$progress$labels$en {
	_Translations$goals$progress$labels$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Pályán';
	@override String get active_behind_schedule => 'A menetrend lemaradásával';
	@override String get active_indeterminate => 'Aktív';
	@override String get success => 'A cél elérve';
	@override String get fail => 'A gól nem sikerült';
}

// Path: goals.progress.description
class _Translations$goals$progress$description$hu extends Translations$goals$progress$description$en {
	_Translations$goals$progress$description$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Jó úton haladsz a cél felé! Naponta ${dailyAmount} összeget kell megtakarítania a fennmaradó ${remainingDays} napig';
	@override String active_behind_schedule({required Object dailyAmount, required Object remainingDays}) => 'Lemaradsz a menetrendről. Naponta ${dailyAmount} összeget kell megtakarítania, hogy ${remainingDays} napon belül elérje célját';
	@override String active_indeterminate({required Object amount}) => 'További ${amount} kell a cél eléréséhez.';
	@override String get success => 'Gratulálok! Elérted a célodat.';
	@override String fail({required Object amount}) => '${amount} értékkel eltévesztette a célt.';
}

// Path: debts.form.from_transaction
class _Translations$debts$form$from_transaction$hu extends Translations$debts$form$from_transaction$en {
	_Translations$debts$form$from_transaction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'From a transaction';
	@override String get tap_to_select => 'Tap to select a transaction';
}

// Path: debts.form.from_amount
class _Translations$debts$form$from_amount$hu extends Translations$debts$form$from_amount$en {
	_Translations$debts$form$from_amount$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'From an initial amount';
	@override String get description => 'This amount will not be taken into account for statistics';
}

// Path: debts.actions.edit
class _Translations$debts$actions$edit$hu extends Translations$debts$actions$edit$en {
	_Translations$debts$actions$edit$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Edit debt';
	@override String get success => 'Debt edited successfully';
}

// Path: debts.actions.delete
class _Translations$debts$actions$delete$hu extends Translations$debts$actions$delete$en {
	_Translations$debts$actions$delete$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Delete this debt?';
	@override String get warning_text => 'This action cannot be undone.';
}

// Path: debts.actions.add_register
class _Translations$debts$actions$add_register$hu extends Translations$debts$actions$add_register$en {
	_Translations$debts$actions$add_register$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add movement';
	@override String get success => 'Movement added';
	@override String get fab_label => 'Add register';
	@override String get modal_title => 'Add register to this debt';
	@override String get modal_subtitle => 'Choose an option';
}

// Path: debts.actions.link_transaction
class _Translations$debts$actions$link_transaction$hu extends Translations$debts$actions$link_transaction$en {
	_Translations$debts$actions$link_transaction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Link existing transaction';
	@override String get description => 'Choose a record to link';
	@override String get success => 'Transaction linked';
	@override String creating({required Object name}) => 'Creating a transaction linked to ${name}';
}

// Path: debts.actions.unlink_transaction
class _Translations$debts$actions$unlink_transaction$hu extends Translations$debts$actions$unlink_transaction$en {
	_Translations$debts$actions$unlink_transaction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unlink from debt';
	@override String get warning_text => 'This transaction will no longer be associated.';
	@override String get success => 'Transaction unlinked';
}

// Path: debts.actions.new_transaction
class _Translations$debts$actions$new_transaction$hu extends Translations$debts$actions$new_transaction$en {
	_Translations$debts$actions$new_transaction$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add new transaction';
	@override String get description => 'Create a new transaction linked to this debt';
}

// Path: debts.actions.create
class _Translations$debts$actions$create$hu extends Translations$debts$actions$create$en {
	_Translations$debts$actions$create$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create debt';
	@override String get success => 'Debt created successfully';
}

// Path: backup.import.manual_import
class _Translations$backup$import$manual_import$hu extends Translations$backup$import$manual_import$en {
	_Translations$backup$import$manual_import$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kézi importálás';
	@override String get descr => 'Tranzakciók kézi importálása egy .csv fájlból';
	@override String get default_account => 'Alapértelm. számla';
	@override String get remove_default_account => 'Alapértelmezett számla törlése';
	@override String get default_category => 'Alapértelm. kategória';
	@override String get select_a_column => 'Válasszon ki egy oszlopot a .csv fájlból';
	@override List<String> get steps => [
		'Fájl kiválasztása',
		'Mennyiség oszlop',
		'Számlaoszlop',
		'Kategória oszlop',
		'Dátum oszlop',
		'egyéb oszlopok',
	];
	@override List<String> get steps_descr => [
		'Válasszon ki egy .csv fájlt az eszközről. Győződjön meg arról, hogy van egy első sora, amely leírja az egyes oszlopok nevét.',
		'Válassza ki azt az oszlopot, amelyben az egyes tranzakciók dátuma meg van adva. Ha nincs megadva, a tranzakciók az aktuális dátummal jönnek létre. Válassza ki azt az oszlopot, ahol az egyes tranzakciók értéke meg van adva. Használjon negatív értékeket a kiadásokhoz és pozitív értékeket a bevételekhez. Használjon pontot tizedeselválasztóként.',
		'Válassza ki azt az oszlopot, amelyben meg van adva az a számla, amelyhez az egyes tranzakciók tartoznak. Kiválaszthat egy alapértelmezett fiókot is arra az esetre, ha nem találnánk a kívánt fiókot. Ha nincs megadva alapértelmezett fiók, akkor létrehozunk egyet ugyanazzal a névvel. ',
		'Adja meg azt az oszlopot, ahol a tranzakciókategória neve található. Meg kell adnia egy alapértelmezett kategóriát, hogy ezt a kategóriát rendeljük hozzá a tranzakciókhoz, ha a kategória nem található.',
		'Válassza ki azt az oszlopot, amelyben az egyes tranzakciók dátuma meg van adva. Ha nincs megadva, a tranzakciók az aktuális dátummal jönnek létre.',
		'Az egyéb opcionális tranzakciós attribútumok oszlopainak meghatározása',
	];
	@override String success({required Object x}) => '${x} tranzakció sikeresen importálva';
}

// Path: settings.general.language
class _Translations$settings$general$language$hu extends Translations$settings$general$language$en {
	_Translations$settings$general$language$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get section => 'Nyelv és szövegek';
	@override String get title => 'Alkalmazás nyelve';
	@override String get descr => 'Nyelv, amelyen a szövegek megjelennek az alkalmazásban';
	@override String get help => 'Ha együttműködni szeretne ennek az alkalmazásnak a fordításával, tekintse meg a <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'> útmutatónk</a>';
}

// Path: settings.general.locale
class _Translations$settings$general$locale$hu extends Translations$settings$general$locale$en {
	_Translations$settings$general$locale$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Régió';
	@override String get auto => 'Rendszer';
	@override String get descr => 'Dátumok, számformátumok beállítása...';
	@override String get warn => 'Régióváltáskor az alkalmazás frissülni fog';
	@override String get first_day_of_week => 'A hét első napja';
}

// Path: settings.security.biometric
class _Translations$settings$security$biometric$hu extends Translations$settings$security$biometric$en {
	_Translations$settings$security$biometric$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Use fingerprint/biometrics';
	@override String get descr => 'Require authentication when opening the app';
	@override String get section_title => 'Biometrikus zár';
}

// Path: settings.transactions.style
class _Translations$settings$transactions$style$hu extends Translations$settings$transactions$style$en {
	_Translations$settings$transactions$style$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tranzakció stílusa';
	@override String get subtitle => 'Állítsa be, hogyan jelenjenek meg a tranzakciók a listákban';
	@override String get show_tags => 'Címkék mutatása';
	@override String get show_time => 'Idő mutatása';
}

// Path: settings.transactions.swipe_actions
class _Translations$settings$transactions$swipe_actions$hu extends Translations$settings$transactions$swipe_actions$en {
	_Translations$settings$transactions$swipe_actions$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Csúsztatási műveletek';
	@override String get choose_description => 'Válassza ki, hogy milyen művelet induljon el, ha a listában lévő tranzakciós tételt ezzel a csúsztatási irány segítségével csúsztatja';
	@override String get swipe_left => 'Csúsztasson balra';
	@override String get swipe_right => 'Csúsztasson jobbra';
	@override String get none => 'Nincs akció';
	@override String get toggle_reconciled => 'Váltás egyeztetve';
	@override String get toggle_pending => 'Váltás függőben';
	@override String get toggle_voided => 'Váltó érvénytelenítve';
	@override String get toggle_unreconciled => 'Váltás nem egyeztetve';
	@override String get remove_status => 'Állapot eltávolítása';
}

// Path: settings.transactions.default_values
class _Translations$settings$transactions$default_values$hu extends Translations$settings$transactions$default_values$en {
	_Translations$settings$transactions$default_values$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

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
class _Translations$settings$transactions$default_type$hu extends Translations$settings$transactions$default_type$en {
	_Translations$settings$transactions$default_type$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Default Type';
	@override String get modal_title => 'Select Default Type';
}

// Path: settings.appearance.theme
class _Translations$settings$appearance$theme$hu extends Translations$settings$appearance$theme$en {
	_Translations$settings$appearance$theme$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Téma';
	@override String get auto => 'Rendszer';
	@override String get light => 'Világos';
	@override String get dark => 'Sötét';
}

// Path: more.about_us.legal
class _Translations$more$about_us$legal$hu extends Translations$more$about_us$legal$en {
	_Translations$more$about_us$legal$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Jogi információk';
	@override String get privacy => 'Adatvédelem';
	@override String get terms => 'Használati feltételek';
	@override String get licenses => 'Licencek';
}

// Path: more.about_us.project
class _Translations$more$about_us$project$hu extends Translations$more$about_us$project$en {
	_Translations$more$about_us$project$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get display => 'Projekt';
	@override String get contributors => 'Közreműködők';
	@override String get contributors_descr => 'Az összes fejlesztő, akik hozzájárultak a NITIDO létrehozásához';
	@override String get contact => 'Kapcsolatfelvétel';
}

// Path: general.time.ranges.types
class _Translations$general$time$ranges$types$hu extends Translations$general$time$ranges$types$en {
	_Translations$general$time$ranges$types$hu._(TranslationsHu root) : this._root = root, super.internal(root);

	final TranslationsHu _root; // ignore: unused_field

	// Translations
	@override String get cycle => 'Ciklusok';
	@override String get last_days => 'Utolsó nap';
	@override String last_days_form({required Object x}) => '${x} előző nap';
	@override String get all => 'Mindig';
	@override String get date_range => 'Egyéni tartomány';
}

/// The flat map containing all translations for locale <hu>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsHu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'Mégse',
			'ui_actions.confirm' => 'Megerősítés',
			'ui_actions.continue_text' => 'Folytatás',
			'ui_actions.save' => 'Mentés',
			'ui_actions.save_changes' => 'Módosítások mentése',
			'ui_actions.close_and_save' => 'Mentés és bezárás',
			'ui_actions.add' => 'Hozzáad',
			'ui_actions.edit' => 'Szerkesztés',
			'ui_actions.delete' => 'Törlés',
			'ui_actions.see_more' => 'Továbbiak megtekintése',
			'ui_actions.select_all' => 'Összes kijelölése',
			'ui_actions.deselect_all' => 'Összes kijelölésének megszüntetése',
			'ui_actions.select' => 'Kiválasztás',
			'ui_actions.search' => 'Keresés',
			'ui_actions.filter' => 'Szűrés',
			'ui_actions.reset' => 'Alaphelyzetbe állítás',
			'ui_actions.submit' => 'Beküldés',
			'ui_actions.next' => 'Következő',
			'ui_actions.previous' => 'Előző',
			'ui_actions.back' => 'Vissza',
			'ui_actions.reload' => 'Újratöltés',
			'ui_actions.view' => 'Megtekintés',
			'ui_actions.download' => 'Letöltés',
			'ui_actions.upload' => 'Feltöltés',
			'ui_actions.retry' => 'Újrapróbálkozás',
			'ui_actions.copy' => 'Másolás',
			'ui_actions.paste' => 'Beillesztés',
			'ui_actions.undo' => 'Visszavonás',
			'ui_actions.redo' => 'Újra',
			'ui_actions.open' => 'Megnyitás',
			'ui_actions.close' => 'Bezárás',
			'ui_actions.apply' => 'Alkalmaz',
			'ui_actions.discard' => 'Elvetés',
			'ui_actions.refresh' => 'Frissítés',
			'ui_actions.share' => 'Megosztás',
			'general.or' => 'vagy',
			'general.understood' => 'Megértve',
			'general.unspecified' => 'Meghatározatlan',
			'general.quick_actions' => 'Gyorsműveletek',
			'general.details' => 'Részletek',
			'general.balance' => 'Egyenleg',
			'general.account' => 'Számla',
			'general.accounts' => 'Számlák',
			'general.categories' => 'Kategóriák',
			'general.category' => 'Kategória',
			'general.today' => 'Ma',
			'general.yesterday' => 'Tegnap',
			'general.filters' => 'Szűrők',
			'general.empty_warn' => 'Hoppá! Ez nagyon üres.',
			'general.search_no_results' => 'Egyetlen elem sem felel meg a keresési feltételeknek',
			'general.insufficient_data' => 'Hiányos adatok',
			'general.show_more_fields' => 'Több mező mutatása',
			'general.show_less_fields' => 'Kevesebb mező mutatása',
			'general.tap_to_search' => 'Koppintson a kereséshez',
			'general.delete_success' => 'Az elem sikeresen törölve',
			'general.leave_without_saving.title' => 'Mentés nélkül távozik?',
			'general.leave_without_saving.message' => 'Vannak nem mentett módosításai. Biztos, hogy mentés nélkül kilép?',
			'general.clipboard.success' => ({required Object x}) => '${x} a vágólapra másolva',
			'general.clipboard.error' => 'Másolási hiba',
			'general.time.start_date' => 'Kezdő dátum',
			'general.time.end_date' => 'Befejezés dátuma',
			'general.time.from_date' => 'Ettől kezdve',
			'general.time.until_date' => 'Dátumig',
			'general.time.date' => 'Dátum',
			'general.time.datetime' => 'Időpont',
			'general.time.time' => 'Idő',
			'general.time.each' => 'Minden',
			'general.time.after' => 'Után',
			'general.time.ranges.display' => 'Időtartomány',
			'general.time.ranges.it_repeat' => 'Ismétlések',
			'general.time.ranges.it_ends' => 'Vége',
			'general.time.ranges.forever' => 'Mindig',
			'general.time.ranges.types.cycle' => 'Ciklusok',
			'general.time.ranges.types.last_days' => 'Utolsó nap',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => '${x} előző nap',
			'general.time.ranges.types.all' => 'Mindig',
			'general.time.ranges.types.date_range' => 'Egyéni tartomány',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Minden ${range}', other: 'Minden ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Minden ${range} ${day} -ig', other: 'Minden ${n} ${range} ${day} -ig', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Minden ${range} ${limit} alkalommal', other: 'Minden ${n} ${range} ${limit} alkalommal', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Minden ${range} egyszer', other: 'Minden ${n} ${range} egyszer', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Hónap', other: 'Hónap', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Év', other: 'Év', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Nap', other: 'Nap', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Hét', other: 'Hét', ), 
			'general.time.periodicity.display' => 'Ismétlődés',
			'general.time.periodicity.no_repeat' => 'Nem ismétlődik',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Ismétlés', other: 'Ismétlések', ), 
			'general.time.periodicity.diary' => 'Naponta',
			'general.time.periodicity.monthly' => 'Havonta',
			'general.time.periodicity.annually' => 'Évente',
			'general.time.periodicity.quaterly' => 'Negyedévente',
			'general.time.periodicity.weekly' => 'Hetente',
			'general.time.periodicity.custom' => 'Egyéni',
			'general.time.periodicity.infinite' => 'Mindig',
			'general.time.current.monthly' => 'Ebben a hónapban',
			'general.time.current.annually' => 'Ebben az évben',
			'general.time.current.quaterly' => 'Ebben a negyedévben',
			'general.time.current.weekly' => 'Ezen a héten',
			'general.time.current.infinite' => 'Mindig',
			'general.time.current.custom' => 'Egyéni tartomány',
			'general.time.all.diary' => 'Minden nap',
			'general.time.all.monthly' => 'Minden hónapban',
			'general.time.all.annually' => 'Minden évben',
			'general.time.all.quaterly' => 'Minden negyedévben',
			'general.time.all.weekly' => 'Minden héten',
			'general.transaction_order.display' => 'Tranzakciók rendezése',
			'general.transaction_order.category' => 'Kategóriánként',
			'general.transaction_order.quantity' => 'Mennyiség szerint',
			'general.transaction_order.date' => 'Dátum szerint',
			'general.validations.form_error' => 'A folytatáshoz javítsa ki a megadott mezőket',
			'general.validations.required' => 'Kötelező mező',
			'general.validations.positive' => 'Pozitívnak kell lennie',
			'general.validations.min_number' => ({required Object x}) => 'Nagyobbnak kell lennie, mint ${x}',
			'general.validations.max_number' => ({required Object x}) => 'Kevesebbnek kell lennie, mint ${x}',
			'home.title' => 'Kezdőlap',
			'home.filter_transactions' => 'Tranzakciók szűrése',
			'home.hello_day' => 'Jó reggelt,',
			'home.hello_night' => 'Jó éjszakát,',
			'home.thanks_for_trusting' => 'Köszönjük a bizalmat ❤️',
			'home.total_balance' => 'Teljes egyenleg',
			'home.my_accounts' => 'Saját számláim',
			'home.active_accounts' => 'Aktív számlák',
			'home.no_accounts' => 'Még nincsenek számlák létrehozva',
			'home.no_accounts_descr' => 'Kezdje el élvezni a NITIDO összes varázsát. A tranzakciók hozzáadásához legalább egy számlát hozzon létre.',
			'home.last_transactions' => 'Legutóbbi tranzakciók',
			'home.should_create_account_header' => 'Hoppá!',
			'home.should_create_account_message' => 'A tranzakciók létrehozásához legalább egy nem archivált számlával kell rendelkeznie',
			'financial_health.display' => 'Pénzügyi állapot',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Nagyon jó!'; case GenderContext.female: return 'Nagyon jó!'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Jó'; case GenderContext.female: return 'Jó'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Átlagos'; case GenderContext.female: return 'Átlagos'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Korrekt'; case GenderContext.female: return 'Korrekt'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Nagyon rossz'; case GenderContext.female: return 'Nagyon rossz'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Hiányos adatok'; case GenderContext.female: return 'Hiányos adatok'; } }, 
			'financial_health.review.descr.insufficient_data' => 'Úgy tűnik, nincs elég rögzített kiadásunk ahhoz, hogy kiszámítsuk a pénzügyi állapotát. Adjon hozzá néhány kiadást/bevételt ebben az időszakban, hogy tudjunk segíteni Önnek!',
			'financial_health.review.descr.very_good' => 'Gratulálunk! Az Ön pénzügyi helyzete nagyon rendben van. Reméljük, hogy folytatódik a jó szériája, és továbbra is tanulni fog a NITIDO-nel.',
			'financial_health.review.descr.good' => 'Nagyszerű! Az Ön pénzügyi helyzete rendben van. Látogasson el az elemzés fülre, hogy megtudja, hogyan takaríthat meg még többet!',
			'financial_health.review.descr.normal' => 'Az Ön pénzügyi állapota nagyjából a lakosság többi részének átlagában van ebben az időszakban.',
			'financial_health.review.descr.bad' => 'Úgy tűnik, hogy az Ön pénzügyi helyzete még nem a legjobb. Tekintse át a többi diagramot, hogy többet tudjon meg a pénzügyeiről.',
			'financial_health.review.descr.very_bad' => 'Hmm, a pénzügyi helyzete messze elmarad attól, aminek lennie kellene. Nézze át a többi diagramot, hogy többet tudjon meg a pénzügyeiről.',
			'financial_health.months_without_income.title' => 'Túlélési arány',
			'financial_health.months_without_income.subtitle' => 'Egyenlegét tekintve, mennyi ideig maradhat bevétel nélkül',
			'financial_health.months_without_income.text_zero' => 'Ilyen kiadás mellett egy hónapot sem bírna ki bevétel nélkül!',
			'financial_health.months_without_income.text_one' => 'Ilyen mértékű kiadások mellett aligha tudna akár egy hónapot is túlélni bevétel nélkül!',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'Ezzel a költési aránnyal körülbelül <b>${n} hónapot</b> tudna túlélni jövedelem nélkül.',
			'financial_health.months_without_income.text_infinite' => 'Ezzel a költési aránnyal nagyjából <b>az egész életében</b> meg tudna élni jövedelem nélkül.',
			'financial_health.months_without_income.suggestion' => 'Ne feledje, hogy célszerű ezt az arányt mindig legalább 5 hónap felett tartani. Ha úgy látja, hogy nem rendelkezik elegendő megtakarítási tartalékkal, csökkentse a felesleges kiadásokat.',
			'financial_health.months_without_income.insufficient_data' => 'Úgy tűnik, nincs elég rögzített kiadásunk ahhoz, hogy kiszámolhassuk, hány hónapig tudna bevétel nélkül megélni. Adjon meg néhány tranzakciót, és térjen vissza ide, hogy ellenőrizze a pénzügyi helyzetét.',
			'financial_health.savings_percentage.title' => 'Megtakarítási százalék',
			'financial_health.savings_percentage.subtitle' => 'A jövedelmének mekkora részét nem költi el ebben az időszakban',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Gratulálunk! Ebben az időszakban a bevételének <b>${value}%</b>-át sikerült megtakarítania. Úgy tűnik, már rendelkezik hozzáértéssel, csak így tovább!',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Gratulálunk, a bevételének <b>${value}%</b>-át sikerült megtakarítania ebben az időszakban.',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'Ebben az időszakban sikerült megtakarítania a jövedelmének <b>${value}%-át</b>. Úgy gondoljuk azonban, hogy ennél még sokkal többet is tehet!',
			'financial_health.savings_percentage.text.very_bad' => 'Hűha, sajnos ebben az időszakban semmit sem sikerült megtakarítania.',
			'financial_health.savings_percentage.suggestion' => 'Ne feledje, hogy a jövedelmének legalább 15-20%-át célszerű megtakarítani.',
			'stats.title' => 'Statisztika',
			'stats.balance' => 'Egyenleg',
			'stats.final_balance' => 'Végső egyenleg',
			'stats.balance_by_account' => 'Számlák szerinti egyenleg',
			'stats.balance_by_account_subtitle' => 'Hol van a legtöbb pénzem?',
			'stats.balance_by_currency' => 'Egyenleg pénznemenként',
			'stats.balance_by_currency_subtitle' => 'Mennyi pénzem van devizában?',
			'stats.balance_evolution' => 'Egyenleg alakulása',
			'stats.balance_evolution_subtitle' => 'Több pénzem van, mint korábban?',
			'stats.compared_to_previous_period' => 'Az előző időszakhoz képest',
			'stats.cash_flow' => 'Pénzforgalom',
			'stats.cash_flow_subtitle' => 'Kevesebbet költök, mint amennyit megkeresek?',
			'stats.by_periods' => 'Időszakonként',
			'stats.by_categories' => 'Kategóriánként',
			'stats.by_tags' => 'Címkék szerint',
			'stats.distribution' => 'Megoszlás',
			'stats.finance_health_resume' => 'Folytatás',
			'stats.finance_health_breakdown' => 'Csőd',
			'icon_selector.name' => 'Név:',
			'icon_selector.icon' => 'Ikon',
			'icon_selector.color' => 'Szín',
			'icon_selector.select_icon' => 'Ikon kiválasztása',
			'icon_selector.select_color' => 'Szín kiválasztása',
			'icon_selector.custom_color' => 'Egyedi szín',
			'icon_selector.current_color_selection' => 'Jelenlegi kiválasztás',
			'icon_selector.select_account_icon' => 'Számla azonosítása',
			'icon_selector.select_category_icon' => 'Kategória azonosítása',
			'icon_selector.scopes.transport' => 'Közlekedés',
			'icon_selector.scopes.money' => 'Pénz',
			'icon_selector.scopes.food' => 'Élelmiszer',
			'icon_selector.scopes.medical' => 'Egészség',
			'icon_selector.scopes.entertainment' => 'Szabadidő',
			'icon_selector.scopes.technology' => 'Technológia',
			'icon_selector.scopes.other' => 'Egyebek',
			'icon_selector.scopes.logos_financial_institutions' => 'Pénzintézetek',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Tranzakció', other: 'Tranzakciók', ), 
			'transaction.select' => 'Select a transaction',
			'transaction.create' => 'Új tranzakció',
			'transaction.new_income' => 'Új bevétel',
			'transaction.new_expense' => 'Új kiadás',
			'transaction.new_success' => 'A tranzakció sikeresen létrehozva',
			'transaction.edit' => 'Tranzakció szerkesztése',
			'transaction.edit_success' => 'A tranzakció sikeresen szerkesztve',
			'transaction.edit_multiple' => 'Tranzakciók szerkesztése',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} tranzakció sikeresen szerkesztve',
			'transaction.duplicate' => 'Tranzakció klónozása',
			'transaction.duplicate_short' => 'Klónozás',
			'transaction.duplicate_warning_message' => 'Egy ezzel megegyező tranzakció jön létre ugyanazzal a dátummal, folytatni szeretné?',
			'transaction.duplicate_success' => 'A tranzakció sikeresen klónozva',
			'transaction.delete' => 'Tranzakció törlése',
			'transaction.delete_warning_message' => 'Ez a művelet visszafordíthatatlan. A számlák aktuális egyenlege és az összes statisztikája újraszámításra kerül.',
			'transaction.delete_success' => 'A tranzakció sikeresen törölve',
			'transaction.delete_multiple' => 'Tranzakciók törlése',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'Ez a művelet visszafordíthatatlan, és eltávolít ${x} tranzakciót. A számlái aktuális egyenlege és minden statisztikája újraszámításra kerül.',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} tranzakció megfelelően törölve',
			'transaction.details' => 'A mozgás részletei',
			'transaction.next_payments.accept' => 'Elfogadás',
			'transaction.next_payments.skip' => 'Kihagyás',
			'transaction.next_payments.skip_success' => 'A tranzakció sikeresen kihagyásra került',
			'transaction.next_payments.skip_dialog_title' => 'Tranzakció kihagyása',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'Ez a művelet visszafordíthatatlan. A következő átvitel dátumát módosítjuk erre: ${date}',
			'transaction.next_payments.accept_today' => 'Elfogadom ma',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Elfogadás a szükséges időpontban: (${date})',
			'transaction.next_payments.accept_dialog_title' => 'Tranzakció elfogadása',
			'transaction.next_payments.accept_dialog_msg_single' => 'A tranzakció új állapota nulla lesz. A tranzakció státuszát bármikor újra módosíthatja, amikor csak akarja.',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'Ez a művelet egy új tranzakciót hoz létre ${date} dátummal. A tranzakció részleteit a tranzakciós oldalon ellenőrizheti.',
			'transaction.next_payments.recurrent_rule_finished' => 'Az ismétlődő szabály teljesült, nincs több kifizetés!',
			'transaction.list.all' => 'Minden tranzakció',
			'transaction.list.empty' => 'Nem található itt megjeleníthető tranzakció. Adjon hozzá néhány tranzakciót az alkalmazásban, és talán legközelebb több szerencséje lesz.',
			'transaction.list.searcher_placeholder' => 'Keresés kategória, leírás alapján...',
			'transaction.list.searcher_no_results' => 'Nincs a keresési feltételeknek megfelelő tranzakció',
			'transaction.list.loading' => 'További tranzakciók betöltése...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: '${n} kiválasztva', other: '${n} kiválasztva', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: '${n} tranzakció kiválasztva', other: '${n} tranzakció kiválasztva', ), 
			'transaction.list.bulk_edit.dates' => 'Dátumok szerkesztése',
			'transaction.list.bulk_edit.categories' => 'Kategóriák szerkesztése',
			'transaction.list.bulk_edit.status' => 'Állapotok szerkesztése',
			'transaction.filters.title' => 'Tranzakciós szűrők',
			'transaction.filters.from_value' => 'Ebből az összegből',
			'transaction.filters.to_value' => 'Eddig az összegig',
			'transaction.filters.from_value_def' => ({required Object x}) => 'Innen: ${x}',
			'transaction.filters.to_value_def' => ({required Object x}) => 'Ide: ${x}',
			'transaction.filters.from_date_def' => ({required Object date}) => 'Ettől: ${date}',
			'transaction.filters.to_date_def' => ({required Object date}) => 'Eddig: ${date}',
			'transaction.filters.reset' => 'Szűrők visszaállítása',
			'transaction.filters.saved.title' => 'Mentett szűrők',
			'transaction.filters.saved.new_title' => 'Új szűrő',
			'transaction.filters.saved.edit_title' => 'Szűrő szerkesztése',
			'transaction.filters.saved.name_label' => 'Szűrő neve',
			'transaction.filters.saved.name_hint' => 'Saját szűrőm',
			'transaction.filters.saved.save_dialog_title' => 'Szűrő mentése',
			'transaction.filters.saved.save_tooltip' => 'Jelenlegi szűrő mentése',
			'transaction.filters.saved.load_tooltip' => 'Mentett szűrő betöltése',
			'transaction.filters.saved.empty_title' => 'Nincsenek mentett szűrők',
			'transaction.filters.saved.empty_description' => 'Mentse el a szűrőket itt, hogy később gyorsan elérhesse őket.',
			'transaction.filters.saved.save_success' => 'Szűrő sikeresen mentve',
			'transaction.filters.saved.delete_success' => 'Szűrő sikeresen törölve',
			'transaction.form.validators.zero' => 'A tranzakció értéke nem lehet nulla.',
			'transaction.form.validators.date_max' => 'A kiválasztott dátum az aktuális dátum után van. A tranzakció függő tranzakcióként kerül hozzáadásra.',
			'transaction.form.validators.date_after_account_creation' => 'Nem hozhat létre olyan tranzakciót, amelynek a dátuma megelőzi a hozzá tartozó számla létrehozásának a dátumát.',
			'transaction.form.validators.negative_transfer' => 'Az átutalás pénzbeli értéke nem lehet negatív.',
			'transaction.form.validators.transfer_between_same_accounts' => 'A kiindulási és a célszámla nem lehet ugyanaz.',
			'transaction.form.validators.category_required' => 'Válassz kategóriát a mentés előtt',
			'transaction.form.title' => 'Tranzakció megnevezése',
			'transaction.form.title_short' => 'Cím',
			'transaction.form.value' => 'A tranzakció értéke',
			'transaction.form.tap_to_see_more' => 'Koppintson a további részletek megtekintéséhez',
			'transaction.form.no_tags' => '-- Nincsenek címkék --',
			'transaction.form.description' => 'Leírás',
			'transaction.form.description_info' => 'Koppintson ide a tranzakció részletesebb leírásának megadásához.',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => '${currency} átváltási árfolyam',
			'transaction.form.exchange_to_preferred_in_date' => 'A tranzakció napján',
			'transaction.reversed.title' => 'Megfordított tranzakció',
			'transaction.reversed.title_short' => 'Megfordított',
			'transaction.reversed.description_for_expenses' => 'Annak ellenére, hogy költségtranzakció, pozitív összegű. Az ilyen típusú tranzakciókat egy korábban elszámolt kiadás visszatérülésének, például visszatérítésnek vagy egy tartozás kifizetésének megjelenítésére lehet használni.',
			'transaction.reversed.description_for_incomes' => 'Annak ellenére, hogy bevételi tranzakció, negatív összegű. Az ilyen típusú tranzakciók felhasználhatók a helytelenül elszámolt bevétel érvénytelenítésére vagy helyesbítésére, pénzvisszatérítés vagy pénzvisszatérítés tükrözésére, illetve tartozások kifizetésének rögzítésére.',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Állapot', other: 'Állapotok', ), 
			'transaction.status.display_long' => 'Tranzakció állapota',
			'transaction.status.tr_status' => ({required Object status}) => '${status} tranzakció',
			'transaction.status.none' => 'Állapot nélküli',
			'transaction.status.none_descr' => 'Konkrét állapot nélküli tranzakció',
			'transaction.status.reconciled' => 'Egyeztetett',
			'transaction.status.reconciled_descr' => 'Ezt a tranzakciót már érvényesítették, és megfelel a bankja valós tranzakciójának.',
			'transaction.status.unreconciled' => 'Nem egyeztetett',
			'transaction.status.unreconciled_descr' => 'Ezt a tranzakciót még nem ellenőrizték, ezért még nem jelenik meg a valódi bankszámláin. Ez azonban szükséges a NITIDO egyenlegeinek és statisztikáinak kiszámításához.',
			'transaction.status.pending' => 'Függőben',
			'transaction.status.pending_descr' => 'Ez a tranzakció függőben van, ezért az egyenlegek és statisztikák kiszámításakor nem kerül figyelembevételbe.',
			'transaction.status.voided' => 'Érvénytelenítve',
			'transaction.status.voided_descr' => 'Fizetési hiba vagy bármilyen más ok miatt érvénytelenített/törölt tranzakció. Ezt nem vesszük figyelembe az egyenlegek és statisztikák kiszámításakor.',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Tranzakció típusa', other: 'Tranzakciótípusok', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Bevétel', other: 'Bevételek', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Kiadás', other: 'Kiadások', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Áthelyezés', other: 'Áthelyezések', ), 
			'transfer.display' => 'Áthelyezés',
			'transfer.transfers' => 'Áthelyezések',
			'transfer.transfer_to' => ({required Object account}) => 'Áthelyezés ide: ${account}',
			'transfer.create' => 'Új átvitel',
			'transfer.need_two_accounts_warning_header' => 'Hoppá!',
			'transfer.need_two_accounts_warning_message' => 'A művelet végrehajtásához legalább kettő számlára van szükség. Ha módosítani vagy szerkeszteni szeretné a számla aktuális egyenlegét, kattintson a szerkesztés gombra.',
			'transfer.form.from' => 'Eredeti számla',
			'transfer.form.to' => 'Célszámla',
			'transfer.form.value_in_destiny.title' => 'A rendeltetési helyre átutalt összeg',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => '${amount} a célszámlához',
			'recurrent_transactions.title' => 'Ismétlődő tranzakciók',
			'recurrent_transactions.title_short' => 'Ism. tranzakciók',
			'recurrent_transactions.empty' => 'Úgy tűnik, hogy nincsenek ismétlődő tranzakciói. Hozzon létre havi, éves vagy heti ismétlődő tranzakciót, és az itt fog megjelenni.',
			'recurrent_transactions.total_expense_title' => 'Összes kiadás periódusonként',
			'recurrent_transactions.total_expense_descr' => '* Az egyes ismétlődések kezdő és befejező időpontjának figyelembevétele nélkül',
			'recurrent_transactions.details.title' => 'Ismétlődő tranzakció',
			'recurrent_transactions.details.descr' => 'A tranzakció következő lépései az alábbiakban láthatók. Elfogadhatja az első lépést, vagy kihagyhatja ezt a lépést.',
			'recurrent_transactions.details.last_payment_info' => 'Ez a mozgatás az utolsó az ismétlődő szabályban, így ez a szabály automatikusan törlődik a művelet megerősítésekor.',
			'recurrent_transactions.details.delete_header' => 'Ismétlődő tranzakció törlése',
			'recurrent_transactions.details.delete_message' => 'Ez a művelet visszafordíthatatlan, és nem érinti a már visszaigazolt/befizetett tranzakciókat.',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => 'Késés: ${x}d',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: '${n} napon belül', other: '${n} napon belül', ), 
			'account.details' => 'Számlaadatok',
			'account.date' => 'Megnyitás dátuma',
			'account.close_date' => 'Lezárás dátuma',
			'account.reopen' => 'Számla újranyitása',
			'account.reopen_short' => 'Újranyitás',
			'account.reopen_descr' => 'Biztos, hogy újra meg akarja nyitni ezt a számlát?',
			'account.balance' => 'Számlaegyenleg',
			'account.n_transactions' => 'Tranzakciók száma',
			'account.add_money' => 'Hozzáadás',
			'account.withdraw_money' => 'Pénzfelvétel',
			'account.no_accounts' => 'Nem található itt megjeleníthető tranzakció. Adjon hozzá egy tranzakciót az alul található „+” gombra kattintva.',
			'account.types.title' => 'Számlatípus',
			'account.types.warning' => 'A számlatípus kiválasztása után az a jövőben nem változtatható meg.',
			'account.types.normal' => 'Normál számla',
			'account.types.normal_descr' => 'Hasznos a napi pénzügyek rögzítéséhez. Ez a leggyakoribb számla, amely lehetővé teszi kiadások, bevételek hozzáadását...',
			'account.types.saving' => 'Megtakarítási számla',
			'account.types.saving_descr' => 'Csak más számlákról tud pénzt hozzáadni és kivenni belőle. Tökéletes a megtakarítás megkezdéséhez.',
			'account.form.name' => 'Számla neve',
			'account.form.name_placeholder' => 'Pl.: Megtakarítási számla',
			'account.form.notes' => 'Megjegyzések',
			'account.form.notes_placeholder' => 'Írjon néhány megjegyzést/leírást erről a számláról.',
			'account.form.initial_balance' => 'Kezdőegyenleg',
			'account.form.current_balance' => 'Aktuális egyenleg',
			'account.form.create' => 'Számla létrehozása',
			'account.form.edit' => 'Számla szerkesztése',
			'account.form.currency_not_found_warn' => 'Nincs információja ennek a pénznemnek az árfolyamairól. 1,0 lesz az alapértelmezett átváltási árfolyam. Ezt a beállításokban tudja majd módosítani.',
			'account.form.already_exists' => 'Ugyanezzel a névvel már van egy másik is. Kérjük, adjon meg egy másikat.',
			'account.form.tr_before_opening_date' => 'A számlán a nyitási dátumot megelőző dátumú tranzakciók vannak.',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.delete.warning_header' => 'Törli a számlát?',
			'account.delete.warning_text' => 'Ez a művelet törli ezt a számlát és annak az összes tranzakcióját.',
			'account.delete.success' => 'A számla sikeresen törlésre került',
			'account.close.title' => 'Számla lezárása',
			'account.close.title_short' => 'Lezárás',
			'account.close.warn' => 'Ez a számla többé nem jelenik meg bizonyos listákban, és nem tud benne tranzakciókat létrehozni az alább megadott dátumnál későbbi dátummal. Ez a művelet semmilyen tranzakciót vagy egyenleget nem érint, és ezt a számlát bármikor újra megnyithatja. ',
			'account.close.should_have_zero_balance' => 'A számla lezárásához 0-nak kell lennie az aktuális egyenlegnek. Kérjük, a folytatás előtt szerkessze át a számlát.',
			'account.close.should_have_no_transactions' => 'Ez a számla a megadott zárási dátumot követő tranzakciókat tartalmaz. Törölje őket, vagy szerkessze a számla zárási dátumát, mielőtt folytatná.',
			'account.close.success' => 'A számla sikeresen lezárva',
			'account.close.unarchive_succes' => 'A számla sikeresen újranyitásra került',
			'account.select.one' => 'Egy számla kiválasztása',
			'account.select.all' => 'Összes számla',
			'account.select.multiple' => 'Számlák kiválasztása',
			'currencies.currency_converter' => 'Valutaváltó',
			'currencies.currency' => 'Pénznem',
			'currencies.currency_settings' => 'Pénznem beállítások',
			'currencies.currency_manager' => 'Valutakezelő',
			'currencies.currency_manager_descr' => 'Konfigurálja a pénznemet és annak árfolyamait másokkal együtt',
			'currencies.preferred_currency' => 'Kedvelt/alap pénznem',
			'currencies.tap_to_change_preferred_currency' => 'Érintse meg a módosításhoz',
			'currencies.change_preferred_currency_title' => 'Kedvelt pénznem módosítása',
			'currencies.change_preferred_currency_msg' => 'Mostantól minden statisztika és költségvetés ebben a pénznemben jelenik meg. A számlák és tranzakciók megtartják a korábbi pénznemet. Szeretné folytatni?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'A pénznem nem lehet azonos a felhasználói pénznemmel',
			'currencies.exchange_rate_form.override_existing_warn' => 'Ebben a dátumban már létezik árfolyam ehhez a pénznemhez. Ha folytatja, az előző felülírásra kerül',
			'currencies.exchange_rate_form.specify_a_currency' => 'Kérjük, adjon meg egy pénznemet',
			'currencies.exchange_rate_form.add' => 'Árfolyam hozzáadása',
			'currencies.exchange_rate_form.add_success' => 'Az árfolyam sikeresen hozzáadva',
			'currencies.exchange_rate_form.edit' => 'Árfolyam szerkesztése',
			'currencies.exchange_rate_form.edit_success' => 'Az árfolyam szerkesztése sikerült',
			'currencies.exchange_rate_form.remove_all' => 'Törölje az összes árfolyamot',
			'currencies.exchange_rate_form.remove_all_warning' => 'Ez a művelet visszafordíthatatlan, és törli az összes átváltási árfolyamot ehhez a pénznemhez',
			'currencies.types.display' => 'Pénznem típusa',
			'currencies.types.fiat' => 'FIAT',
			'currencies.types.crypto' => 'Kriptovaluta',
			'currencies.types.other' => 'Más',
			'currencies.currency_form.name' => 'Megjelenítési név',
			'currencies.currency_form.code' => 'Pénznem kódja',
			'currencies.currency_form.symbol' => 'Szimbólum',
			'currencies.currency_form.decimal_digits' => 'Tizedesjegyek',
			'currencies.currency_form.create' => 'Pénznem létrehozása',
			'currencies.currency_form.create_success' => 'A pénznem sikeresen létrehozva',
			'currencies.currency_form.edit' => 'Pénznem szerkesztése',
			'currencies.currency_form.edit_success' => 'A pénznem sikeresen szerkesztve',
			'currencies.currency_form.delete' => 'Pénznem törlése',
			'currencies.currency_form.delete_success' => 'A pénznem sikeresen törölve',
			'currencies.currency_form.already_exists' => 'Már létezik ilyen kóddal rendelkező pénznem. Érdemes lehet szerkeszteni',
			'currencies.delete_all_success' => 'Az árfolyamok sikeresen törlésre kerültek',
			'currencies.historical' => 'Árfolyamtörténetek',
			'currencies.historical_empty' => 'Ehhez a pénznemhez nem található történelmi átváltási árfolyam',
			'currencies.exchange_rate' => 'Árfolyam',
			'currencies.exchange_rates' => 'Árfolyamok',
			'currencies.min_exchange_rate' => 'Minimális árfolyam',
			'currencies.max_exchange_rate' => 'Maximális árfolyam',
			'currencies.empty' => 'Adja hozzá az árfolyamokat, hogy ha az alapvalutától eltérő valutában vezetett számlái vannak, és így a grafikonok pontosabbak legyenek.',
			'currencies.select_a_currency' => 'Válasszon ki egy pénznemet',
			'currencies.search' => 'Keresés név vagy pénznemkód alapján',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Felirat', other: 'Címkék', ), 
			'tags.form.name' => 'Címke neve',
			'tags.form.description' => 'Leírás',
			'tags.select.title' => 'Címke kiválasztása',
			'tags.select.all' => 'Minden címke',
			'tags.empty_list' => 'Még nem hozott létre címkéket. A címkék és kategóriák nagyszerű lehetőséget kínálnak a pénzmozgások kategorizálására.',
			'tags.without_tags' => 'Címkék nélkül',
			'tags.add' => 'Hozzáadás',
			'tags.create' => 'Felirat készítése',
			'tags.create_success' => 'A felirat sikeresen létrehozva',
			'tags.already_exists' => 'Ez a címkenév már létezik. Érdemes lehet átszerkeszteni',
			'tags.edit' => 'Címke szerkesztése',
			'tags.edit_success' => 'A címke sikeresen szerkesztésre került',
			'tags.delete_success' => 'A kategória sikeresen törölve',
			'tags.delete_warning_header' => 'Törli a címkét?',
			'tags.delete_warning_message' => 'Ez a művelet nem törli az ezzel a címkével rendelkező tranzakciókat.',
			'categories.unknown' => 'Ismeretlen kategória',
			'categories.create' => 'Kategória létrehozása',
			'categories.create_success' => 'A kategória sikeresen létrehozva',
			'categories.new_category' => 'Új kategória',
			'categories.already_exists' => 'Ez a kategórianév már létezik. Talán szeretné szerkeszteni?',
			'categories.edit' => 'Kategória szerkesztése',
			'categories.edit_success' => 'A kategória sikeresen szerkesztve lett',
			'categories.name' => 'Kategória neve',
			'categories.type' => 'Kategória típusa',
			'categories.both_types' => 'Mindkét típus',
			'categories.subcategories' => 'Alkategóriák',
			'categories.subcategories_add' => 'Hozzáadás',
			'categories.make_parent' => 'Kategória létrehozása',
			'categories.make_child' => 'Alkategória létrehozása',
			'categories.make_child_warning1' => ({required Object destiny}) => 'Ez a kategória és alkategóriái a(z) <b>${destiny}</b> alkategóriái lesznek.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'A tranzakcióik <b>(${x})</b> átkerülnek a(z) <b>${destiny}</b> kategóriában létrehozott új alkategóriákba.',
			'categories.make_child_success' => 'Az alkategóriák sikeresen létrehozva',
			'categories.merge' => 'Összevonás másik kategóriával',
			'categories.merge_warning1' => ({required Object from, required Object x, required Object destiny}) => 'A(z) <b>${from}</b> kategóriához tartozó összes tranzakció (${x}) átkerül a(z) <b>${destiny}</b> kategóriába.',
			'categories.merge_warning2' => ({required Object from}) => 'A(z) <b>${from}</b> kategória visszafordíthatatlanul törlésre kerül.',
			'categories.merge_success' => 'A kategória sikeresen egyesítve',
			'categories.delete_success' => 'A kategória sikeresen törölve',
			'categories.delete_warning_header' => 'Törli a kategóriát?',
			'categories.delete_warning_message' => ({required Object x}) => 'Ez a művelet visszafordíthatatlanul törli az összes <b>(${x})</b> tranzakciót, amely ehhez a kategóriához kapcsolódik.',
			'categories.select.title' => 'Kategóriák kiválasztása',
			'categories.select.select_one' => 'Kategória kiválasztása',
			'categories.select.select_subcategory' => 'Alkategória kiválasztása',
			'categories.select.without_subcategory' => 'Alkategória nélkül',
			'categories.select.all' => 'Összes kategória',
			'categories.select.all_short' => 'Mind',
			'budgets.title' => 'Költségvetések',
			'budgets.status' => 'Költségkeret állapota',
			'budgets.repeated' => 'Ismétlődő',
			'budgets.one_time' => 'Egyszer',
			'budgets.actives' => 'Aktívok',
			'budgets.from_budgeted' => 'maradt ',
			'budgets.days_left' => 'nap van hátra',
			'budgets.days_to_start' => 'nap van a kezdésig',
			'budgets.since_expiration' => 'napja lejárt',
			'budgets.no_budgets' => 'Úgy tűnik, hogy ebben a szakaszban nincs megjelenítendő költségvetés. Kezdje a költségvetés létrehozásával az alábbi gombra kattintva.',
			'budgets.delete' => 'Költségvetés törlése',
			'budgets.delete_warning' => 'Ez a művelet visszafordíthatatlan. Az erre az ajánlatra hivatkozó kategóriák és tranzakciók nem törlődnek.',
			'budgets.form.title' => 'Hozzáadás',
			'budgets.form.name' => 'Költségvetés neve',
			'budgets.form.value' => 'Mennyiségkorlátozás',
			'budgets.form.create' => 'Hozzáadás',
			'budgets.form.create_success' => 'A költségkeret sikeresen létrehozva',
			'budgets.form.edit' => 'Szerkesztés',
			'budgets.form.edit_success' => 'A költségvetés szerkesztése sikeresen megtörtént',
			'budgets.form.negative_warn' => 'A költségvetések nem lehetnek negatív összegűek.',
			'budgets.details.title' => 'Költségvetés részletei',
			'budgets.details.statistics' => 'Statisztika',
			'budgets.details.budget_value' => 'Költségvetésben',
			'budgets.details.expend_evolution' => 'Költségek alakulása',
			'budgets.details.no_transactions' => 'Úgy tűnik, hogy ezzel a költségvetéssel kapcsolatban semmilyen kiadást nem teljesített.',
			'budgets.target_timeline_statuses.active' => 'Aktív költségvetés',
			'budgets.target_timeline_statuses.past' => 'Befejezett költségvetés',
			'budgets.target_timeline_statuses.future' => 'Jövőbeli költségvetés',
			'budgets.progress.labels.active_on_track' => 'Terv szerint',
			'budgets.progress.labels.active_overspending' => 'Túlköltekezés',
			'budgets.progress.labels.active_indeterminate' => 'Aktív',
			'budgets.progress.labels.success' => 'Teljesítve',
			'budgets.progress.labels.fail' => 'Költségvetés túllépve',
			'budgets.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Naponta ${dailyAmount} összeget költhet a hátralévő ${remainingDays} napban',
			'budgets.progress.description.active_overspending' => ({required Object dailyAmount, required Object remainingDays}) => 'Hogy visszatérjen a tervhez, korlátoznia kell kiadásait napi ${dailyAmount} összegre a hátralévő ${remainingDays} napban',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'Még ${amount} elkölthető.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'Már túllépte a költségvetési keretet ${amount} összeggel. Ha nem talál bevételt ehhez a költségvetéshez, abba kell hagynia a költekezést az időszak hátralévő részében',
			'budgets.progress.description.success' => 'Szép munka! Ez a költségvetés sikeresen lezárult. Hozzon létre további költségvetéseket kiadásai kezeléséhez',
			'budgets.progress.description.fail' => ({required Object amount}) => 'Túllépte a költségvetést ${amount} összeggel. Próbáljon meg óvatosabb lenni legközelebb!',
			'goals.title' => 'Célok',
			'goals.status' => 'A cél állapota',
			'goals.type.display' => 'Cél típusa',
			'goals.type.income.title' => 'Megtakarítási cél',
			'goals.type.income.descr' => 'Ideális pénzmegtakarításhoz. Akkor sikeres, ha az egyenleg meghaladja a célösszeget.',
			'goals.type.expense.title' => 'Költési cél',
			'goals.type.expense.descr' => 'Kövesse nyomon kiadásait, és próbáljon meg elérni egy célösszeget. Jól használható adományokhoz...',
			'goals.empty_title' => 'Nincsenek célok',
			'goals.empty_description' => 'Hozzon létre új célt megtakarításai követéséhez!',
			'goals.delete' => 'Cél törlése',
			'goals.delete_warning' => 'Ez a művelet visszafordíthatatlan. A célhoz kapcsolódó kategóriák és tranzakciók nem törlődnek',
			'goals.form.new_title' => 'Új cél',
			'goals.form.edit_title' => 'Cél szerkesztése',
			'goals.form.target_amount' => 'Célösszeg',
			'goals.form.initial_amount' => 'Kezdő összeg',
			'goals.form.name' => 'Név',
			'goals.form.name_hint' => 'Megtakarítási célom',
			'goals.form.create_success' => 'Cél sikeresen létrehozva',
			'goals.form.edit_success' => 'Cél sikeresen szerkesztve',
			'goals.form.negative_warn' => 'A cél összege nem lehet negatív',
			'goals.details.title' => 'Cél részletei',
			'goals.details.statistics' => 'Statisztikák',
			'goals.details.goal_value' => 'Célérték',
			'goals.details.evolution' => 'Fejlődés',
			'goals.details.no_transactions' => 'Úgy tűnik, nem hajtott végre ehhez a célhoz kapcsolódó tranzakciót',
			'goals.target_timeline_statuses.active' => 'Aktív cél',
			'goals.target_timeline_statuses.past' => 'Befejezett cél',
			'goals.target_timeline_statuses.future' => 'Jövőbeli cél',
			'goals.progress.labels.active_on_track' => 'Pályán',
			'goals.progress.labels.active_behind_schedule' => 'A menetrend lemaradásával',
			_ => null,
		} ?? switch (path) {
			'goals.progress.labels.active_indeterminate' => 'Aktív',
			'goals.progress.labels.success' => 'A cél elérve',
			'goals.progress.labels.fail' => 'A gól nem sikerült',
			'goals.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Jó úton haladsz a cél felé! Naponta ${dailyAmount} összeget kell megtakarítania a fennmaradó ${remainingDays} napig',
			'goals.progress.description.active_behind_schedule' => ({required Object dailyAmount, required Object remainingDays}) => 'Lemaradsz a menetrendről. Naponta ${dailyAmount} összeget kell megtakarítania, hogy ${remainingDays} napon belül elérje célját',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'További ${amount} kell a cél eléréséhez.',
			'goals.progress.description.success' => 'Gratulálok! Elérted a célodat.',
			'goals.progress.description.fail' => ({required Object amount}) => '${amount} értékkel eltévesztette a célt.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: 'Debt', other: 'Debts', ), 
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
			'target_timeline_statuses.active' => 'Aktív',
			'target_timeline_statuses.past' => 'Befejezve',
			'target_timeline_statuses.future' => 'Jövő',
			'backup.no_file_selected' => 'Nincs kiválasztva fájl',
			'backup.no_directory_selected' => 'Nincs kiválasztott könyvtár',
			'backup.export.title' => 'Adatok exportálása',
			'backup.export.title_short' => 'Exportálás',
			'backup.export.type_of_export' => 'Az export típusa',
			'backup.export.other_options' => 'Opciók',
			'backup.export.all' => 'Teljes mentés',
			'backup.export.all_descr' => 'Exportálja az összes adatát (számlák, tranzakciók, költségvetések, beállítások...). Bármikor újra importálhatja őket, így semmit sem veszíthet el.',
			'backup.export.transactions' => 'Tranzakciók mentése',
			'backup.export.transactions_descr' => 'Exportálja tranzakcióit CSV formátumban, így könnyebben elemezheti azokat más programokban vagy alkalmazásokban.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('hu'))(n, one: '1 exportálandó tranzakció', other: '${n} exportálandó tranzakció', ), 
			'backup.export.description' => 'Adatok letöltése különböző formátumokban',
			'backup.export.send_file' => 'Fájl küldése',
			'backup.export.see_folder' => 'Lásd a mappát',
			'backup.export.success' => ({required Object x}) => 'A fájl sikeresen mentve/letöltve ide: ${x}',
			'backup.export.error' => 'Hiba a fájl letöltésében. Kérjük, lépjen kapcsolatba a fejlesztővel a ramsesdb.dev@gmail.com címen keresztül.',
			'backup.export.dialog_title' => 'Fájl mentése/küldése',
			'backup.import.title' => 'Adatok importálása',
			'backup.import.title_short' => 'Importálás',
			'backup.import.restore_backup' => 'Mentés visszaállítása',
			'backup.import.restore_backup_descr' => 'Importáljon egy korábban mentett adatbázist a Nitidoből. Ez a művelet minden jelenlegi alkalmazásadatot lecseréli az új adatokra.',
			'backup.import.restore_backup_warn_description' => 'Új adatbázis importálásakor az alkalmazásban jelenleg mentett összes adat elveszik. A folytatás előtt ajánlatos biztonsági másolatot készíteni. Ne töltsön fel ide olyan fájlt, amelynek eredetét nem ismeri, csak azokat a fájlokat töltse fel, amelyeket korábban letöltött a NITIDO oldaláról.',
			'backup.import.restore_backup_warn_title' => 'Az összes adat felülírása',
			'backup.import.select_other_file' => 'Másik fájl kiválasztása',
			'backup.import.tap_to_select_file' => 'Koppintson a fájl kiválasztásához',
			'backup.import.manual_import.title' => 'Kézi importálás',
			'backup.import.manual_import.descr' => 'Tranzakciók kézi importálása egy .csv fájlból',
			'backup.import.manual_import.default_account' => 'Alapértelm. számla',
			'backup.import.manual_import.remove_default_account' => 'Alapértelmezett számla törlése',
			'backup.import.manual_import.default_category' => 'Alapértelm. kategória',
			'backup.import.manual_import.select_a_column' => 'Válasszon ki egy oszlopot a .csv fájlból',
			'backup.import.manual_import.steps.0' => 'Fájl kiválasztása',
			'backup.import.manual_import.steps.1' => 'Mennyiség oszlop',
			'backup.import.manual_import.steps.2' => 'Számlaoszlop',
			'backup.import.manual_import.steps.3' => 'Kategória oszlop',
			'backup.import.manual_import.steps.4' => 'Dátum oszlop',
			'backup.import.manual_import.steps.5' => 'egyéb oszlopok',
			'backup.import.manual_import.steps_descr.0' => 'Válasszon ki egy .csv fájlt az eszközről. Győződjön meg arról, hogy van egy első sora, amely leírja az egyes oszlopok nevét.',
			'backup.import.manual_import.steps_descr.1' => 'Válassza ki azt az oszlopot, amelyben az egyes tranzakciók dátuma meg van adva. Ha nincs megadva, a tranzakciók az aktuális dátummal jönnek létre. Válassza ki azt az oszlopot, ahol az egyes tranzakciók értéke meg van adva. Használjon negatív értékeket a kiadásokhoz és pozitív értékeket a bevételekhez. Használjon pontot tizedeselválasztóként.',
			'backup.import.manual_import.steps_descr.2' => 'Válassza ki azt az oszlopot, amelyben meg van adva az a számla, amelyhez az egyes tranzakciók tartoznak. Kiválaszthat egy alapértelmezett fiókot is arra az esetre, ha nem találnánk a kívánt fiókot. Ha nincs megadva alapértelmezett fiók, akkor létrehozunk egyet ugyanazzal a névvel. ',
			'backup.import.manual_import.steps_descr.3' => 'Adja meg azt az oszlopot, ahol a tranzakciókategória neve található. Meg kell adnia egy alapértelmezett kategóriát, hogy ezt a kategóriát rendeljük hozzá a tranzakciókhoz, ha a kategória nem található.',
			'backup.import.manual_import.steps_descr.4' => 'Válassza ki azt az oszlopot, amelyben az egyes tranzakciók dátuma meg van adva. Ha nincs megadva, a tranzakciók az aktuális dátummal jönnek létre.',
			'backup.import.manual_import.steps_descr.5' => 'Az egyéb opcionális tranzakciós attribútumok oszlopainak meghatározása',
			'backup.import.manual_import.success' => ({required Object x}) => '${x} tranzakció sikeresen importálva',
			'backup.import.success' => 'Az importálás sikeresen végrehajtva',
			'backup.import.error' => 'Hiba történt importálásakor. Kérjük, lépjen kapcsolatba a fejlesztővel a ramsesdb.dev@gmail.com címen keresztül.',
			'backup.import.cancelled' => 'Az importálást a felhasználó megszakította',
			'backup.about.title' => 'Információk az adatbázisról',
			'backup.about.create_date' => 'Létrehozás dátuma',
			'backup.about.modify_date' => 'Utolsó módosítása',
			'backup.about.last_backup' => 'Utolsó mentés',
			'backup.about.size' => 'Méret',
			'settings.title_long' => 'Beállítások és Testreszabás',
			'settings.title_short' => 'Beállítások',
			'settings.description' => 'Téma, Nyelv, Adatok és egyebek',
			'settings.edit_profile' => 'Profil szerkesztése',
			'settings.general.menu_title' => 'Általános beállítások',
			'settings.general.menu_descr' => 'Nyelv, adatvédelem és egyebek',
			'settings.general.show_all_decimals' => 'Összes tizedesjegy mutatása',
			'settings.general.show_all_decimals_descr' => 'Minden tizedesjegy megjelenítése, még akkor is, ha nullára végződik',
			'settings.general.language.section' => 'Nyelv és szövegek',
			'settings.general.language.title' => 'Alkalmazás nyelve',
			'settings.general.language.descr' => 'Nyelv, amelyen a szövegek megjelennek az alkalmazásban',
			'settings.general.language.help' => 'Ha együttműködni szeretne ennek az alkalmazásnak a fordításával, tekintse meg a <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'> útmutatónk</a>',
			'settings.general.locale.title' => 'Régió',
			'settings.general.locale.auto' => 'Rendszer',
			'settings.general.locale.descr' => 'Dátumok, számformátumok beállítása...',
			'settings.general.locale.warn' => 'Régióváltáskor az alkalmazás frissülni fog',
			'settings.general.locale.first_day_of_week' => 'A hét első napja',
			'settings.security.title' => 'Biztonság',
			'settings.security.private_mode_at_launch' => 'Privát mód indításkor',
			'settings.security.private_mode_at_launch_descr' => 'Az alkalmazás alapértelmezés szerinti indítása privát módban',
			'settings.security.private_mode' => 'Privát mód',
			'settings.security.private_mode_descr' => 'Minden pénzösszeg elrejtése',
			'settings.security.private_mode_activated' => 'Privát mód aktiválva',
			'settings.security.private_mode_deactivated' => 'Privát mód letiltva',
			'settings.security.biometric.title' => 'Use fingerprint/biometrics',
			'settings.security.biometric.descr' => 'Require authentication when opening the app',
			'settings.security.biometric.section_title' => 'Biometrikus zár',
			'settings.transactions.menu_title' => 'Tranzakciók',
			'settings.transactions.menu_descr' => 'Konfigurálja tranzakciói viselkedését',
			'settings.transactions.title' => 'Tranzakciós beállítások',
			'settings.transactions.style.title' => 'Tranzakció stílusa',
			'settings.transactions.style.subtitle' => 'Állítsa be, hogyan jelenjenek meg a tranzakciók a listákban',
			'settings.transactions.style.show_tags' => 'Címkék mutatása',
			'settings.transactions.style.show_time' => 'Idő mutatása',
			'settings.transactions.swipe_actions.title' => 'Csúsztatási műveletek',
			'settings.transactions.swipe_actions.choose_description' => 'Válassza ki, hogy milyen művelet induljon el, ha a listában lévő tranzakciós tételt ezzel a csúsztatási irány segítségével csúsztatja',
			'settings.transactions.swipe_actions.swipe_left' => 'Csúsztasson balra',
			'settings.transactions.swipe_actions.swipe_right' => 'Csúsztasson jobbra',
			'settings.transactions.swipe_actions.none' => 'Nincs akció',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Váltás egyeztetve',
			'settings.transactions.swipe_actions.toggle_pending' => 'Váltás függőben',
			'settings.transactions.swipe_actions.toggle_voided' => 'Váltó érvénytelenítve',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Váltás nem egyeztetve',
			'settings.transactions.swipe_actions.remove_status' => 'Állapot eltávolítása',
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
			'settings.auto_import.menu_title' => 'Banki automatikus importálás',
			'settings.appearance.menu_title' => 'Téma és stílus',
			'settings.appearance.menu_descr' => 'Témaválasztás, színek és egyéb, az alkalmazás megjelenésével kapcsolatos dolgok',
			'settings.appearance.theme_and_colors' => 'Témák és színek',
			'settings.appearance.theme.title' => 'Téma',
			'settings.appearance.theme.auto' => 'Rendszer',
			'settings.appearance.theme.light' => 'Világos',
			'settings.appearance.theme.dark' => 'Sötét',
			'settings.appearance.amoled_mode' => 'AMOLED mód',
			'settings.appearance.amoled_mode_descr' => 'Ha lehetséges, használjon tiszta fekete háttérképet. Ez némileg segíti az AMOLED képernyővel rendelkező készülékek akkumulátorát.',
			'settings.appearance.dynamic_colors' => 'Dinamikus színek',
			'settings.appearance.dynamic_colors_descr' => 'Amikor csak lehetséges, használja a rendszer kiemelő színét',
			'settings.appearance.accent_color' => 'Kiemelő szín',
			'settings.appearance.accent_color_descr' => 'Válassza ki, hogy az alkalmazás milyen színnel emelje ki a felület bizonyos részeit',
			'settings.appearance.text' => 'Szöveg',
			'settings.appearance.font' => 'Betűtípus',
			'settings.appearance.font_platform' => 'Platform',
			'more.title' => 'Továbbiak',
			'more.title_long' => 'További műveletek',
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
			'more.account.firebase_sync' => 'Firebase szinkronizálás',
			'more.theme.title' => 'Theme',
			'more.theme.system' => 'System',
			'more.theme.light' => 'Light',
			'more.theme.dark' => 'Dark',
			'more.theme.amoled' => 'AMOLED mode',
			'more.theme.more_options' => 'More appearance options',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Set up your financial assistant',
			'more.ai.active_with' => 'Active · {provider}',
			'more.data.display' => 'Adatok',
			'more.data.display_descr' => 'Exportálja és importálja az adatait, hogy ne veszítsen el semmit se',
			'more.data.delete_all' => 'Adataim törlése',
			'more.data.delete_all_header1' => 'Álljon meg ⚠️⚠️',
			'more.data.delete_all_message1' => 'Biztosan benne, hogy folytatja? Minden adata véglegesen törlődik, és nem állítható vissza',
			'more.data.delete_all_header2' => 'Még egy utolsó lépés ⚠️⚠️',
			'more.data.delete_all_message2' => 'A fiók törlésével törli az összes tárolt személyes adatát. A számlái, tranzakciói, költségvetései és kategóriái törlődnek, és nem állíthatók helyre. Egyetért ezzel?',
			'more.about_us.display' => 'Alkalmazásinformációk',
			'more.about_us.description' => 'Találja meg a NITIDO feltételeit, fontos információkat, és lépjen kapcsolatba hibák bejelentésével vagy ötletek megosztásával',
			'more.about_us.legal.display' => 'Jogi információk',
			'more.about_us.legal.privacy' => 'Adatvédelem',
			'more.about_us.legal.terms' => 'Használati feltételek',
			'more.about_us.legal.licenses' => 'Licencek',
			'more.about_us.project.display' => 'Projekt',
			'more.about_us.project.contributors' => 'Közreműködők',
			'more.about_us.project.contributors_descr' => 'Az összes fejlesztő, akik hozzájárultak a NITIDO létrehozásához',
			'more.about_us.project.contact' => 'Kapcsolatfelvétel',
			'more.help_us.display' => 'Segítsen nekünk',
			'more.help_us.description' => 'Tudja meg, hogyan segíthet a Nitidonek abban, hogy egyre jobb és jobb legyen',
			'more.help_us.rate_us' => 'Értékeljen minket',
			'more.help_us.rate_us_descr' => 'Bármilyen értékelést szívesen fogadunk!',
			'more.help_us.share' => 'NITIDO megosztása',
			'more.help_us.share_descr' => 'Ossza meg alkalmazásunkat a barátaival és a családtagjaival',
			'more.help_us.share_text' => 'NITIDO! A legjobb személyes pénzügyi alkalmazás. Töltse le innen',
			'more.help_us.thanks' => 'Köszönjük!',
			'more.help_us.thanks_long' => 'Az Ön hozzájárulása a Nitidohez és más nyílt forráskódú projektekhez, legyen az kicsi vagy nagy, lehetővé teszi az ehhez hasonló nagyszerű projekteket. Köszönjük, hogy időt szán a közreműködésre.',
			'more.help_us.report' => 'Hibák jelentése, javaslatok...',
			_ => null,
		};
	}
}
