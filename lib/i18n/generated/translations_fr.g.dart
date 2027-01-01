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
class TranslationsFr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$ui_actions$fr ui_actions = _Translations$ui_actions$fr._(_root);
	@override late final _Translations$general$fr general = _Translations$general$fr._(_root);
	@override late final _Translations$home$fr home = _Translations$home$fr._(_root);
	@override late final _Translations$financial_health$fr financial_health = _Translations$financial_health$fr._(_root);
	@override late final _Translations$stats$fr stats = _Translations$stats$fr._(_root);
	@override late final _Translations$icon_selector$fr icon_selector = _Translations$icon_selector$fr._(_root);
	@override late final _Translations$transaction$fr transaction = _Translations$transaction$fr._(_root);
	@override late final _Translations$transfer$fr transfer = _Translations$transfer$fr._(_root);
	@override late final _Translations$recurrent_transactions$fr recurrent_transactions = _Translations$recurrent_transactions$fr._(_root);
	@override late final _Translations$account$fr account = _Translations$account$fr._(_root);
	@override late final _Translations$currencies$fr currencies = _Translations$currencies$fr._(_root);
	@override late final _Translations$tags$fr tags = _Translations$tags$fr._(_root);
	@override late final _Translations$categories$fr categories = _Translations$categories$fr._(_root);
	@override late final _Translations$budgets$fr budgets = _Translations$budgets$fr._(_root);
	@override late final _Translations$goals$fr goals = _Translations$goals$fr._(_root);
	@override late final _Translations$debts$fr debts = _Translations$debts$fr._(_root);
	@override late final _Translations$target_timeline_statuses$fr target_timeline_statuses = _Translations$target_timeline_statuses$fr._(_root);
	@override late final _Translations$backup$fr backup = _Translations$backup$fr._(_root);
	@override late final _Translations$settings$fr settings = _Translations$settings$fr._(_root);
	@override late final _Translations$more$fr more = _Translations$more$fr._(_root);
}

// Path: ui_actions
class _Translations$ui_actions$fr extends Translations$ui_actions$en {
	_Translations$ui_actions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Annuler';
	@override String get confirm => 'Confirmer';
	@override String get continue_text => 'Continuer';
	@override String get save => 'Enregistrer';
	@override String get save_changes => 'Enregistrer les modifications';
	@override String get close_and_save => 'Enregistrer et fermer';
	@override String get add => 'Ajouter';
	@override String get edit => 'Modifier';
	@override String get delete => 'Supprimer';
	@override String get see_more => 'Voir plus';
	@override String get select_all => 'Tout sélectionner';
	@override String get deselect_all => 'Tout désélectionner';
	@override String get select => 'Sélectionner';
	@override String get search => 'Rechercher';
	@override String get filter => 'Filtrer';
	@override String get reset => 'Réinitialiser';
	@override String get submit => 'Valider';
	@override String get next => 'Suivant';
	@override String get previous => 'Précédent';
	@override String get back => 'Retour';
	@override String get reload => 'Recharger';
	@override String get view => 'Voir';
	@override String get download => 'Télécharger';
	@override String get upload => 'Téléverser';
	@override String get retry => 'Réessayer';
	@override String get copy => 'Copier';
	@override String get paste => 'Coller';
	@override String get undo => 'Annuler';
	@override String get redo => 'Rétablir';
	@override String get open => 'Ouvrir';
	@override String get close => 'Fermer';
	@override String get apply => 'Appliquer';
	@override String get discard => 'Abandonner';
	@override String get refresh => 'Actualiser';
	@override String get share => 'Partager';
}

// Path: general
class _Translations$general$fr extends Translations$general$en {
	_Translations$general$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get or => 'ou';
	@override String get understood => 'Compris';
	@override String get unspecified => 'Non spécifié';
	@override String get quick_actions => 'Actions rapides';
	@override String get details => 'Détails';
	@override String get balance => 'Solde';
	@override String get account => 'Compte';
	@override String get accounts => 'Comptes';
	@override String get categories => 'Catégories';
	@override String get category => 'Catégorie';
	@override String get today => 'Aujourd\'hui';
	@override String get yesterday => 'Hier';
	@override String get filters => 'Filtres';
	@override String get empty_warn => 'Oups ! C\'est très vide';
	@override String get search_no_results => 'Aucun élément ne correspond à vos critères de recherche';
	@override String get insufficient_data => 'Données insuffisantes';
	@override String get show_more_fields => 'Afficher plus de champs';
	@override String get show_less_fields => 'Afficher moins de champs';
	@override String get tap_to_search => 'Touchez pour rechercher';
	@override String get delete_success => 'Élément supprimé avec succès';
	@override late final _Translations$general$leave_without_saving$fr leave_without_saving = _Translations$general$leave_without_saving$fr._(_root);
	@override late final _Translations$general$clipboard$fr clipboard = _Translations$general$clipboard$fr._(_root);
	@override late final _Translations$general$time$fr time = _Translations$general$time$fr._(_root);
	@override late final _Translations$general$transaction_order$fr transaction_order = _Translations$general$transaction_order$fr._(_root);
	@override late final _Translations$general$validations$fr validations = _Translations$general$validations$fr._(_root);
}

// Path: home
class _Translations$home$fr extends Translations$home$en {
	_Translations$home$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tableau de bord';
	@override String get filter_transactions => 'Filtrer les transactions';
	@override String get hello_day => 'Bonjour,';
	@override String get hello_night => 'Bonsoir,';
	@override String get thanks_for_trusting => 'Merci de votre confiance ❤️';
	@override String get total_balance => 'Solde total';
	@override String get my_accounts => 'Mes comptes';
	@override String get active_accounts => 'Comptes actifs';
	@override String get no_accounts => 'Aucun compte créé pour le moment';
	@override String get no_accounts_descr => 'Commencez à profiter de toute la magie de NITIDO. Créez au moins un compte pour commencer à ajouter des transactions.';
	@override String get last_transactions => 'Dernières transactions';
	@override String get should_create_account_header => 'Oups !';
	@override String get should_create_account_message => 'Vous devez avoir au moins un compte non archivé avant de pouvoir créer des transactions';
}

// Path: financial_health
class _Translations$financial_health$fr extends Translations$financial_health$en {
	_Translations$financial_health$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Santé financière';
	@override late final _Translations$financial_health$review$fr review = _Translations$financial_health$review$fr._(_root);
	@override late final _Translations$financial_health$months_without_income$fr months_without_income = _Translations$financial_health$months_without_income$fr._(_root);
	@override late final _Translations$financial_health$savings_percentage$fr savings_percentage = _Translations$financial_health$savings_percentage$fr._(_root);
}

// Path: stats
class _Translations$stats$fr extends Translations$stats$en {
	_Translations$stats$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Statistiques';
	@override String get balance => 'Solde';
	@override String get final_balance => 'Solde final';
	@override String get balance_by_account => 'Solde par compte';
	@override String get balance_by_account_subtitle => 'Où ai-je le plus d\'argent ?';
	@override String get balance_by_currency => 'Solde par devise';
	@override String get balance_by_currency_subtitle => 'Combien d\'argent ai-je en devise étrangère ?';
	@override String get balance_evolution => 'Évolution du solde';
	@override String get balance_evolution_subtitle => 'Ai-je plus d\'argent qu\'avant ?';
	@override String get compared_to_previous_period => 'Par rapport à la période précédente';
	@override String get cash_flow => 'Flux de trésorerie';
	@override String get cash_flow_subtitle => 'Est-ce que je dépense moins que ce que je gagne ?';
	@override String get by_periods => 'Par périodes';
	@override String get by_categories => 'Par catégories';
	@override String get by_tags => 'Par tags';
	@override String get distribution => 'Répartition';
	@override String get finance_health_resume => 'Résumé';
	@override String get finance_health_breakdown => 'Détail';
}

// Path: icon_selector
class _Translations$icon_selector$fr extends Translations$icon_selector$en {
	_Translations$icon_selector$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nom :';
	@override String get icon => 'Icône';
	@override String get color => 'Couleur';
	@override String get select_icon => 'Sélectionner une icône';
	@override String get select_color => 'Sélectionner une couleur';
	@override String get custom_color => 'Couleur personnalisée';
	@override String get current_color_selection => 'Sélection actuelle';
	@override String get select_account_icon => 'Identifiez votre compte';
	@override String get select_category_icon => 'Identifiez votre catégorie';
	@override late final _Translations$icon_selector$scopes$fr scopes = _Translations$icon_selector$scopes$fr._(_root);
}

// Path: transaction
class _Translations$transaction$fr extends Translations$transaction$en {
	_Translations$transaction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Transaction',
		other: 'Transactions',
	);
	@override String get select => 'Select a transaction';
	@override String get create => 'Nouvelle transaction';
	@override String get new_income => 'Nouvelle recette';
	@override String get new_expense => 'Nouvelle dépense';
	@override String get new_success => 'Transaction créée avec succès';
	@override String get edit => 'Modifier la transaction';
	@override String get edit_success => 'Transaction modifiée avec succès';
	@override String get edit_multiple => 'Modifier des transactions';
	@override String edit_multiple_success({required Object x}) => '${x} transactions modifiées avec succès';
	@override String get duplicate => 'Cloner la transaction';
	@override String get duplicate_short => 'Cloner';
	@override String get duplicate_warning_message => 'Une transaction identique à celle-ci sera créée avec la même date, voulez-vous continuer ?';
	@override String get duplicate_success => 'Transaction clonée avec succès';
	@override String get delete => 'Supprimer la transaction';
	@override String get delete_warning_message => 'Cette action est irréversible. Le solde actuel de vos comptes et toutes vos statistiques seront recalculés';
	@override String get delete_success => 'Transaction supprimée avec succès';
	@override String get delete_multiple => 'Supprimer des transactions';
	@override String delete_multiple_warning_message({required Object x}) => 'Cette action est irréversible et supprimera ${x} transactions. Le solde actuel de vos comptes et toutes vos statistiques seront recalculés';
	@override String delete_multiple_success({required Object x}) => '${x} transactions supprimées avec succès';
	@override String get details => 'Détails du mouvement';
	@override late final _Translations$transaction$next_payments$fr next_payments = _Translations$transaction$next_payments$fr._(_root);
	@override late final _Translations$transaction$list$fr list = _Translations$transaction$list$fr._(_root);
	@override late final _Translations$transaction$filters$fr filters = _Translations$transaction$filters$fr._(_root);
	@override late final _Translations$transaction$form$fr form = _Translations$transaction$form$fr._(_root);
	@override late final _Translations$transaction$reversed$fr reversed = _Translations$transaction$reversed$fr._(_root);
	@override late final _Translations$transaction$status$fr status = _Translations$transaction$status$fr._(_root);
	@override late final _Translations$transaction$types$fr types = _Translations$transaction$types$fr._(_root);
}

// Path: transfer
class _Translations$transfer$fr extends Translations$transfer$en {
	_Translations$transfer$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Virement';
	@override String get transfers => 'Virements';
	@override String transfer_to({required Object account}) => 'Virement vers ${account}';
	@override String get create => 'Nouveau virement';
	@override String get need_two_accounts_warning_header => 'Oups !';
	@override String get need_two_accounts_warning_message => 'Au moins deux comptes sont nécessaires pour effectuer cette action. Si vous devez ajuster ou modifier le solde actuel de ce compte, cliquez sur le bouton de modification';
	@override late final _Translations$transfer$form$fr form = _Translations$transfer$form$fr._(_root);
}

// Path: recurrent_transactions
class _Translations$recurrent_transactions$fr extends Translations$recurrent_transactions$en {
	_Translations$recurrent_transactions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transactions récurrentes';
	@override String get title_short => 'Trans. récurrentes';
	@override String get empty => 'Il semble que vous n\'ayez pas de transactions récurrentes. Créez une transaction récurrente mensuelle, annuelle ou hebdomadaire et elle apparaîtra ici';
	@override String get total_expense_title => 'Dépense totale par période';
	@override String get total_expense_descr => '* Sans tenir compte de la date de début et de fin de chaque récurrence';
	@override late final _Translations$recurrent_transactions$details$fr details = _Translations$recurrent_transactions$details$fr._(_root);
	@override late final _Translations$recurrent_transactions$status$fr status = _Translations$recurrent_transactions$status$fr._(_root);
}

// Path: account
class _Translations$account$fr extends Translations$account$en {
	_Translations$account$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get details => 'Détails du compte';
	@override String get date => 'Date d\'ouverture';
	@override String get close_date => 'Date de clôture';
	@override String get reopen => 'Rouvrir le compte';
	@override String get reopen_short => 'Rouvrir';
	@override String get reopen_descr => 'Êtes-vous sûr de vouloir rouvrir ce compte ?';
	@override String get balance => 'Solde du compte';
	@override String get n_transactions => 'Nombre de transactions';
	@override String get add_money => 'Ajouter de l\'argent';
	@override String get withdraw_money => 'Retirer de l\'argent';
	@override String get no_accounts => 'Aucun compte trouvé à afficher ici. Ajoutez un compte en cliquant sur le bouton « + » en bas';
	@override late final _Translations$account$types$fr types = _Translations$account$types$fr._(_root);
	@override late final _Translations$account$form$fr form = _Translations$account$form$fr._(_root);
	@override late final _Translations$account$delete$fr delete = _Translations$account$delete$fr._(_root);
	@override late final _Translations$account$close$fr close = _Translations$account$close$fr._(_root);
	@override late final _Translations$account$select$fr select = _Translations$account$select$fr._(_root);
}

// Path: currencies
class _Translations$currencies$fr extends Translations$currencies$en {
	_Translations$currencies$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get currency_converter => 'Convertisseur de devises';
	@override String get currency => 'Devise';
	@override String get currency_settings => 'Paramètres de devise';
	@override String get currency_manager => 'Gestionnaire de devises';
	@override String get currency_manager_descr => 'Configurez votre devise et ses taux de change avec les autres';
	@override String get preferred_currency => 'Devise de base/préférée';
	@override String get tap_to_change_preferred_currency => 'Appuyez pour modifier';
	@override String get change_preferred_currency_title => 'Changer la devise préférée';
	@override String get change_preferred_currency_msg => 'Toutes les statistiques et budgets seront affichés dans cette devise à partir de maintenant. Les comptes et transactions conserveront la devise qu\'ils avaient. Voulez-vous continuer ?';
	@override late final _Translations$currencies$exchange_rate_form$fr exchange_rate_form = _Translations$currencies$exchange_rate_form$fr._(_root);
	@override late final _Translations$currencies$types$fr types = _Translations$currencies$types$fr._(_root);
	@override late final _Translations$currencies$currency_form$fr currency_form = _Translations$currencies$currency_form$fr._(_root);
	@override String get delete_all_success => 'Taux de change supprimés avec succès';
	@override String get historical => 'Taux historiques';
	@override String get historical_empty => 'Aucun taux de change historique trouvé pour cette devise';
	@override String get exchange_rate => 'Taux de change';
	@override String get exchange_rates => 'Taux de change';
	@override String get min_exchange_rate => 'Taux de change minimum';
	@override String get max_exchange_rate => 'Taux de change maximum';
	@override String get empty => 'Ajoutez ici des taux de change pour que, si vous avez des comptes dans d\'autres devises que votre devise de base, nos graphiques soient plus précis';
	@override String get select_a_currency => 'Sélectionnez une devise';
	@override String get search => 'Rechercher par nom ou par code de devise';
}

// Path: tags
class _Translations$tags$fr extends Translations$tags$en {
	_Translations$tags$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Tag',
		other: 'Tags',
	);
	@override late final _Translations$tags$form$fr form = _Translations$tags$form$fr._(_root);
	@override late final _Translations$tags$select$fr select = _Translations$tags$select$fr._(_root);
	@override String get empty_list => 'Vous n\'avez encore créé aucun tag. Les tags et catégories sont un excellent moyen de catégoriser vos mouvements';
	@override String get without_tags => 'Sans tag';
	@override String get add => 'Ajouter un tag';
	@override String get create => 'Créer une étiquette';
	@override String get create_success => 'Étiquette créée avec succès';
	@override String get already_exists => 'Ce nom de tag existe déjà. Vous voulez peut-être le modifier';
	@override String get edit => 'Modifier le tag';
	@override String get edit_success => 'Tag modifié avec succès';
	@override String get delete_success => 'Tag supprimé avec succès';
	@override String get delete_warning_header => 'Supprimer le tag ?';
	@override String get delete_warning_message => 'Cette action ne supprimera pas les transactions qui ont ce tag.';
}

// Path: categories
class _Translations$categories$fr extends Translations$categories$en {
	_Translations$categories$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get unknown => 'Catégorie inconnue';
	@override String get create => 'Créer une catégorie';
	@override String get create_success => 'Catégorie créée avec succès';
	@override String get new_category => 'Nouvelle catégorie';
	@override String get already_exists => 'Le nom de cette catégorie existe déjà. Vous voulez peut-être la modifier';
	@override String get edit => 'Modifier la catégorie';
	@override String get edit_success => 'Catégorie modifiée avec succès';
	@override String get name => 'Nom de la catégorie';
	@override String get type => 'Type de catégorie';
	@override String get both_types => 'Les deux types';
	@override String get subcategories => 'Sous-catégories';
	@override String get subcategories_add => 'Ajouter une sous-catégorie';
	@override String get make_parent => 'Transformer en catégorie';
	@override String get make_child => 'Transformer en sous-catégorie';
	@override String make_child_warning1({required Object destiny}) => 'Cette catégorie et ses sous-catégories deviendront des sous-catégories de <b>${destiny}</b>.';
	@override String make_child_warning2({required Object x, required Object destiny}) => 'Leurs transactions <b>(${x})</b> seront déplacées vers les nouvelles sous-catégories créées dans la catégorie <b>${destiny}</b>.';
	@override String get make_child_success => 'Sous-catégories créées avec succès';
	@override String get merge => 'Fusionner avec une autre catégorie';
	@override String merge_warning1({required Object x, required Object from, required Object destiny}) => 'Toutes les transactions (${x}) associées à la catégorie <b>${from}</b> seront déplacées vers la catégorie <b>${destiny}</b>';
	@override String merge_warning2({required Object from}) => 'La catégorie <b>${from}</b> sera définitivement supprimée.';
	@override String get merge_success => 'Catégorie fusionnée avec succès';
	@override String get delete_success => 'Catégorie supprimée avec succès';
	@override String get delete_warning_header => 'Supprimer la catégorie ?';
	@override String delete_warning_message({required Object x}) => 'Cette action supprimera définitivement toutes les transactions <b>(${x})</b> liées à cette catégorie.';
	@override late final _Translations$categories$select$fr select = _Translations$categories$select$fr._(_root);
}

// Path: budgets
class _Translations$budgets$fr extends Translations$budgets$en {
	_Translations$budgets$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Budgets';
	@override String get status => 'Statut budgétaire';
	@override String get repeated => 'Récurrents';
	@override String get one_time => 'Une fois';
	@override String get actives => 'Actifs';
	@override String get from_budgeted => 'restant sur ';
	@override String get days_left => 'jours restants';
	@override String get days_to_start => 'jours avant le début';
	@override String get since_expiration => 'jours depuis l\'expiration';
	@override String get no_budgets => 'Il ne semble pas y avoir de budgets à afficher dans cette section. Commencez par créer un budget en cliquant sur le bouton ci-dessous';
	@override String get delete => 'Supprimer le budget';
	@override String get delete_warning => 'Cette action est irréversible. Les catégories et transactions faisant référence à ce budget ne seront pas supprimées';
	@override late final _Translations$budgets$form$fr form = _Translations$budgets$form$fr._(_root);
	@override late final _Translations$budgets$details$fr details = _Translations$budgets$details$fr._(_root);
	@override late final _Translations$budgets$target_timeline_statuses$fr target_timeline_statuses = _Translations$budgets$target_timeline_statuses$fr._(_root);
	@override late final _Translations$budgets$progress$fr progress = _Translations$budgets$progress$fr._(_root);
}

// Path: goals
class _Translations$goals$fr extends Translations$goals$en {
	_Translations$goals$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objectifs';
	@override String get status => 'Statut de l\'objectif';
	@override late final _Translations$goals$type$fr type = _Translations$goals$type$fr._(_root);
	@override String get empty_title => 'Aucun objectif trouvé';
	@override String get empty_description => 'Créez un nouvel objectif pour commencer à suivre vos économies !';
	@override String get delete => 'Supprimer l\'objectif';
	@override String get delete_warning => 'Cette action est irréversible. Les catégories et transactions liées à cet objectif ne seront pas supprimées';
	@override late final _Translations$goals$form$fr form = _Translations$goals$form$fr._(_root);
	@override late final _Translations$goals$details$fr details = _Translations$goals$details$fr._(_root);
	@override late final _Translations$goals$target_timeline_statuses$fr target_timeline_statuses = _Translations$goals$target_timeline_statuses$fr._(_root);
	@override late final _Translations$goals$progress$fr progress = _Translations$goals$progress$fr._(_root);
}

// Path: debts
class _Translations$debts$fr extends Translations$debts$en {
	_Translations$debts$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Debt',
		other: 'Debts',
	);
	@override late final _Translations$debts$form$fr form = _Translations$debts$form$fr._(_root);
	@override late final _Translations$debts$direction$fr direction = _Translations$debts$direction$fr._(_root);
	@override late final _Translations$debts$status$fr status = _Translations$debts$status$fr._(_root);
	@override late final _Translations$debts$details$fr details = _Translations$debts$details$fr._(_root);
	@override late final _Translations$debts$empty$fr empty = _Translations$debts$empty$fr._(_root);
	@override late final _Translations$debts$actions$fr actions = _Translations$debts$actions$fr._(_root);
}

// Path: target_timeline_statuses
class _Translations$target_timeline_statuses$fr extends Translations$target_timeline_statuses$en {
	_Translations$target_timeline_statuses$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Actif';
	@override String get past => 'Terminé';
	@override String get future => 'Futur';
}

// Path: backup
class _Translations$backup$fr extends Translations$backup$en {
	_Translations$backup$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get no_file_selected => 'Aucun fichier sélectionné';
	@override String get no_directory_selected => 'Aucun dossier sélectionné';
	@override late final _Translations$backup$export$fr export = _Translations$backup$export$fr._(_root);
	@override late final _Translations$backup$import$fr import = _Translations$backup$import$fr._(_root);
	@override late final _Translations$backup$about$fr about = _Translations$backup$about$fr._(_root);
}

// Path: settings
class _Translations$settings$fr extends Translations$settings$en {
	_Translations$settings$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title_long => 'Paramètres et Personnalisation';
	@override String get title_short => 'Paramètres';
	@override String get description => 'Thème, Langue, Données et plus';
	@override String get edit_profile => 'Modifier le profil';
	@override late final _Translations$settings$general$fr general = _Translations$settings$general$fr._(_root);
	@override late final _Translations$settings$security$fr security = _Translations$settings$security$fr._(_root);
	@override late final _Translations$settings$transactions$fr transactions = _Translations$settings$transactions$fr._(_root);
	@override late final _Translations$settings$auto_import$fr auto_import = _Translations$settings$auto_import$fr._(_root);
	@override late final _Translations$settings$appearance$fr appearance = _Translations$settings$appearance$fr._(_root);
}

// Path: more
class _Translations$more$fr extends Translations$more$en {
	_Translations$more$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Plus';
	@override String get title_long => 'Plus d\'actions';
	@override late final _Translations$more$search$fr search = _Translations$more$search$fr._(_root);
	@override late final _Translations$more$sections$fr sections = _Translations$more$sections$fr._(_root);
	@override late final _Translations$more$account$fr account = _Translations$more$account$fr._(_root);
	@override late final _Translations$more$theme$fr theme = _Translations$more$theme$fr._(_root);
	@override late final _Translations$more$ai$fr ai = _Translations$more$ai$fr._(_root);
	@override late final _Translations$more$data$fr data = _Translations$more$data$fr._(_root);
	@override late final _Translations$more$about_us$fr about_us = _Translations$more$about_us$fr._(_root);
	@override late final _Translations$more$help_us$fr help_us = _Translations$more$help_us$fr._(_root);
}

// Path: general.leave_without_saving
class _Translations$general$leave_without_saving$fr extends Translations$general$leave_without_saving$en {
	_Translations$general$leave_without_saving$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Partir sans économiser ?';
	@override String get message => 'Vous avez des modifications non enregistrées, êtes-vous sûr de vouloir quitter sans les enregistrer ?';
}

// Path: general.clipboard
class _Translations$general$clipboard$fr extends Translations$general$clipboard$en {
	_Translations$general$clipboard$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String success({required Object x}) => '${x} copié dans le presse-papiers';
	@override String get error => 'Erreur lors de la copie';
}

// Path: general.time
class _Translations$general$time$fr extends Translations$general$time$en {
	_Translations$general$time$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get start_date => 'Date de début';
	@override String get end_date => 'Date de fin';
	@override String get from_date => 'À partir de la date';
	@override String get until_date => 'Jusqu\'à la date';
	@override String get date => 'Date';
	@override String get datetime => 'Date et heure';
	@override String get time => 'Heure';
	@override String get each => 'Chaque';
	@override String get after => 'Après';
	@override late final _Translations$general$time$ranges$fr ranges = _Translations$general$time$ranges$fr._(_root);
	@override late final _Translations$general$time$periodicity$fr periodicity = _Translations$general$time$periodicity$fr._(_root);
	@override late final _Translations$general$time$current$fr current = _Translations$general$time$current$fr._(_root);
	@override late final _Translations$general$time$all$fr all = _Translations$general$time$all$fr._(_root);
}

// Path: general.transaction_order
class _Translations$general$transaction_order$fr extends Translations$general$transaction_order$en {
	_Translations$general$transaction_order$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Trier les transactions';
	@override String get category => 'Par catégorie';
	@override String get quantity => 'Par montant';
	@override String get date => 'Par date';
}

// Path: general.validations
class _Translations$general$validations$fr extends Translations$general$validations$en {
	_Translations$general$validations$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get form_error => 'Corrigez les champs indiqués pour continuer';
	@override String get required => 'Champ obligatoire';
	@override String get positive => 'Doit être positif';
	@override String min_number({required Object x}) => 'Doit être supérieur à ${x}';
	@override String max_number({required Object x}) => 'Doit être inférieur à ${x}';
}

// Path: financial_health.review
class _Translations$financial_health$review$fr extends Translations$financial_health$review$en {
	_Translations$financial_health$review$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Excellent !';
			case GenderContext.female:
				return 'Excellent !';
		}
	}
	@override String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Bon';
			case GenderContext.female:
				return 'Bon';
		}
	}
	@override String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Moyen';
			case GenderContext.female:
				return 'Moyen';
		}
	}
	@override String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Passable';
			case GenderContext.female:
				return 'Passable';
		}
	}
	@override String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Très mauvais';
			case GenderContext.female:
				return 'Très mauvais';
		}
	}
	@override String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Données insuffisantes';
			case GenderContext.female:
				return 'Données insuffisantes';
		}
	}
	@override late final _Translations$financial_health$review$descr$fr descr = _Translations$financial_health$review$descr$fr._(_root);
}

// Path: financial_health.months_without_income
class _Translations$financial_health$months_without_income$fr extends Translations$financial_health$months_without_income$en {
	_Translations$financial_health$months_without_income$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Taux de survie';
	@override String get subtitle => 'Compte tenu de votre solde, durée pendant laquelle vous pourriez vivre sans revenus';
	@override String get text_zero => 'Vous ne pourriez pas tenir un mois sans revenus avec ce niveau de dépenses !';
	@override String get text_one => 'Vous pourriez difficilement tenir environ un mois sans revenus avec ce niveau de dépenses !';
	@override String text_other({required Object n}) => 'Vous pourriez survivre environ <b>${n} mois</b> sans revenus avec ce niveau de dépenses.';
	@override String get text_infinite => 'Vous pourriez survivre <b>toute votre vie</b> sans revenus avec ce niveau de dépenses.';
	@override String get suggestion => 'N\'oubliez pas qu\'il est recommandé de garder ce ratio au-dessus d\'au moins 5 mois. Si vous voyez que vous n\'avez pas un coussin d\'épargne suffisant, réduisez les dépenses inutiles.';
	@override String get insufficient_data => 'On dirait que nous n\'avons pas assez de dépenses pour calculer combien de mois vous pourriez survivre sans revenus. Saisissez quelques transactions et revenez ici pour vérifier votre santé financière.';
}

// Path: financial_health.savings_percentage
class _Translations$financial_health$savings_percentage$fr extends Translations$financial_health$savings_percentage$en {
	_Translations$financial_health$savings_percentage$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Pourcentage d\'épargne';
	@override String get subtitle => 'Quelle part de vos revenus n\'est pas dépensée sur cette période';
	@override late final _Translations$financial_health$savings_percentage$text$fr text = _Translations$financial_health$savings_percentage$text$fr._(_root);
	@override String get suggestion => 'N\'oubliez pas qu\'il est conseillé d\'épargner au moins 15 à 20 % de ce que vous gagnez.';
}

// Path: icon_selector.scopes
class _Translations$icon_selector$scopes$fr extends Translations$icon_selector$scopes$en {
	_Translations$icon_selector$scopes$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get transport => 'Transport';
	@override String get money => 'Argent';
	@override String get food => 'Alimentation';
	@override String get medical => 'Santé';
	@override String get entertainment => 'Loisirs';
	@override String get technology => 'Technologie';
	@override String get other => 'Autres';
	@override String get logos_financial_institutions => 'Institutions financières';
}

// Path: transaction.next_payments
class _Translations$transaction$next_payments$fr extends Translations$transaction$next_payments$en {
	_Translations$transaction$next_payments$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get accept => 'Accepter';
	@override String get skip => 'Ignorer';
	@override String get skip_success => 'Transaction ignorée avec succès';
	@override String get skip_dialog_title => 'Ignorer la transaction';
	@override String skip_dialog_msg({required Object date}) => 'Cette action est irréversible. Nous déplacerons la date du prochain mouvement au ${date}';
	@override String get accept_today => 'Accepter aujourd\'hui';
	@override String accept_in_required_date({required Object date}) => 'Accepter à la date prévue (${date})';
	@override String get accept_dialog_title => 'Accepter la transaction';
	@override String get accept_dialog_msg_single => 'Le nouveau statut de la transaction sera nul. Vous pourrez rééditer le statut de cette transaction quand vous le souhaitez';
	@override String accept_dialog_msg({required Object date}) => 'Cette action créera une nouvelle transaction avec la date ${date}. Vous pourrez consulter les détails de cette transaction sur la page des transactions';
	@override String get recurrent_rule_finished => 'La règle récurrente est terminée, il n\'y a plus de paiements à effectuer !';
}

// Path: transaction.list
class _Translations$transaction$list$fr extends Translations$transaction$list$en {
	_Translations$transaction$list$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Toutes les transactions';
	@override String get empty => 'Aucune transaction trouvée à afficher ici. Ajoutez quelques transactions dans l\'application et vous aurez peut-être plus de chance la prochaine fois.';
	@override String get searcher_placeholder => 'Rechercher par catégorie, description...';
	@override String get searcher_no_results => 'Aucune transaction ne correspond aux critères de recherche';
	@override String get loading => 'Chargement de nouvelles transactions...';
	@override String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} sélectionnée',
		other: '${n} sélectionnées',
	);
	@override String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${n} transaction sélectionnée',
		other: '${n} transactions sélectionnées',
	);
	@override late final _Translations$transaction$list$bulk_edit$fr bulk_edit = _Translations$transaction$list$bulk_edit$fr._(_root);
}

// Path: transaction.filters
class _Translations$transaction$filters$fr extends Translations$transaction$filters$en {
	_Translations$transaction$filters$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Filtres de transactions';
	@override String get from_value => 'Montant minimum';
	@override String get to_value => 'Montant maximum';
	@override String from_value_def({required Object x}) => 'À partir de ${x}';
	@override String to_value_def({required Object x}) => 'Jusqu\'à ${x}';
	@override String from_date_def({required Object date}) => 'À partir du ${date}';
	@override String to_date_def({required Object date}) => 'Jusqu\'au ${date}';
	@override String get reset => 'Réinitialiser les filtres';
	@override late final _Translations$transaction$filters$saved$fr saved = _Translations$transaction$filters$saved$fr._(_root);
}

// Path: transaction.form
class _Translations$transaction$form$fr extends Translations$transaction$form$en {
	_Translations$transaction$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$transaction$form$validators$fr validators = _Translations$transaction$form$validators$fr._(_root);
	@override String get title => 'Titre de la transaction';
	@override String get title_short => 'Titre';
	@override String get value => 'Montant de la transaction';
	@override String get tap_to_see_more => 'Touchez pour voir plus de détails';
	@override String get no_tags => '-- Aucun tag --';
	@override String get description => 'Description';
	@override String get description_info => 'Touchez ici pour saisir une description plus détaillée de cette transaction';
	@override String exchange_to_preferred_title({required Object currency}) => 'Taux de change vers ${currency}';
	@override String get exchange_to_preferred_in_date => 'À la date de la transaction';
}

// Path: transaction.reversed
class _Translations$transaction$reversed$fr extends Translations$transaction$reversed$en {
	_Translations$transaction$reversed$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transaction inversée';
	@override String get title_short => 'Trans. inverse';
	@override String get description_for_expenses => 'Bien qu\'il s\'agisse d\'une dépense, elle a un montant positif. Ce type de transaction peut être utilisé pour représenter le retour d\'une dépense déjà enregistrée, comme un remboursement ou le paiement d\'une dette.';
	@override String get description_for_incomes => 'Bien qu\'il s\'agisse d\'une recette, elle a un montant négatif. Ce type de transaction peut être utilisé pour annuler ou corriger un revenu enregistré de manière incorrecte, pour refléter un retour ou un remboursement d\'argent ou pour enregistrer le paiement de dettes.';
}

// Path: transaction.status
class _Translations$transaction$status$fr extends Translations$transaction$status$en {
	_Translations$transaction$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Statut',
		other: 'Statuts',
	);
	@override String get display_long => 'Statut de la transaction';
	@override String tr_status({required Object status}) => 'Transaction ${status}';
	@override String get none => 'Sans statut';
	@override String get none_descr => 'Transaction sans état spécifique';
	@override String get reconciled => 'Rapprochée';
	@override String get reconciled_descr => 'Cette transaction a déjà été validée et correspond à une transaction réelle de votre banque';
	@override String get unreconciled => 'Non rapprochée';
	@override String get unreconciled_descr => 'Cette transaction n\'a pas encore été validée et n\'apparaît donc pas encore dans vos comptes bancaires réels. Cependant, elle est prise en compte pour le calcul des soldes et des statistiques dans NITIDO';
	@override String get pending => 'En attente';
	@override String get pending_descr => 'Cette transaction est en attente et ne sera donc pas prise en compte dans le calcul des soldes et des statistiques';
	@override String get voided => 'Annulée';
	@override String get voided_descr => 'Transaction annulée en raison d\'une erreur de paiement ou pour toute autre raison. Elle ne sera pas prise en compte dans le calcul des soldes et des statistiques';
}

// Path: transaction.types
class _Translations$transaction$types$fr extends Translations$transaction$types$en {
	_Translations$transaction$types$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Type de transaction',
		other: 'Types de transactions',
	);
	@override String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Recette',
		other: 'Recettes',
	);
	@override String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Dépense',
		other: 'Dépenses',
	);
	@override String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Virement',
		other: 'Virements',
	);
}

// Path: transfer.form
class _Translations$transfer$form$fr extends Translations$transfer$form$en {
	_Translations$transfer$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get from => 'Compte d\'origine';
	@override String get to => 'Compte de destination';
	@override late final _Translations$transfer$form$value_in_destiny$fr value_in_destiny = _Translations$transfer$form$value_in_destiny$fr._(_root);
}

// Path: recurrent_transactions.details
class _Translations$recurrent_transactions$details$fr extends Translations$recurrent_transactions$details$en {
	_Translations$recurrent_transactions$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transaction récurrente';
	@override String get descr => 'Les prochains mouvements pour cette transaction sont indiqués ci-dessous. Vous pouvez accepter le premier mouvement ou l\'ignorer';
	@override String get last_payment_info => 'Ce mouvement est le dernier de la règle récurrente, cette règle sera donc automatiquement supprimée lors de la confirmation de cette action';
	@override String get delete_header => 'Supprimer la transaction récurrente';
	@override String get delete_message => 'Cette action est irréversible et n\'affectera pas les transactions que vous avez déjà confirmées/payées';
}

// Path: recurrent_transactions.status
class _Translations$recurrent_transactions$status$fr extends Translations$recurrent_transactions$status$en {
	_Translations$recurrent_transactions$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String delayed_by({required Object x}) => 'Retard de ${x} j';
	@override String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Dans ${n} jour',
		other: 'Dans ${n} jours',
	);
}

// Path: account.types
class _Translations$account$types$fr extends Translations$account$types$en {
	_Translations$account$types$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Type de compte';
	@override String get warning => 'Une fois le type de compte choisi, il ne pourra plus être modifié dans le futur';
	@override String get normal => 'Compte normal';
	@override String get normal_descr => 'Utile pour enregistrer vos finances du quotidien. C\'est le type de compte le plus courant, il vous permet d\'ajouter des dépenses, des recettes...';
	@override String get saving => 'Compte d\'épargne';
	@override String get saving_descr => 'Vous ne pourrez y ajouter et y retirer de l\'argent qu\'à partir d\'autres comptes. Parfait pour commencer à économiser';
}

// Path: account.form
class _Translations$account$form$fr extends Translations$account$form$en {
	_Translations$account$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nom du compte';
	@override String get name_placeholder => 'Ex : Compte épargne';
	@override String get notes => 'Notes';
	@override String get notes_placeholder => 'Saisissez des notes/une description à propos de ce compte';
	@override String get initial_balance => 'Solde initial';
	@override String get current_balance => 'Solde actuel';
	@override String get create => 'Créer le compte';
	@override String get edit => 'Modifier le compte';
	@override String get currency_not_found_warn => 'Vous n\'avez pas d\'informations sur les taux de change pour cette devise. 1.0 sera utilisé comme taux de change par défaut. Vous pouvez modifier cela dans les paramètres';
	@override String get already_exists => 'Un autre compte avec le même nom existe déjà, veuillez en choisir un autre';
	@override String get tr_before_opening_date => 'Il existe des transactions sur ce compte avec une date antérieure à la date d\'ouverture';
	@override String get iban => 'IBAN';
	@override String get swift => 'SWIFT';
}

// Path: account.delete
class _Translations$account$delete$fr extends Translations$account$delete$en {
	_Translations$account$delete$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Supprimer le compte ?';
	@override String get warning_text => 'Cette action supprimera ce compte et toutes ses transactions';
	@override String get success => 'Compte supprimé avec succès';
}

// Path: account.close
class _Translations$account$close$fr extends Translations$account$close$en {
	_Translations$account$close$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Clôturer le compte';
	@override String get title_short => 'Clôturer';
	@override String get warn => 'Ce compte n\'apparaîtra plus dans certains listings et vous ne pourrez pas créer de transactions dessus avec une date postérieure à celle spécifiée ci-dessous. Cette action n\'affecte aucune transaction ni aucun solde, et vous pourrez rouvrir ce compte à tout moment.';
	@override String get should_have_zero_balance => 'Le solde actuel de ce compte doit être de 0 pour pouvoir le clôturer. Veuillez modifier le compte avant de continuer';
	@override String get should_have_no_transactions => 'Ce compte comporte des transactions après la date de clôture spécifiée. Supprimez-les ou modifiez la date de clôture du compte avant de continuer';
	@override String get success => 'Compte clôturé avec succès';
	@override String get unarchive_succes => 'Compte rouvert avec succès';
}

// Path: account.select
class _Translations$account$select$fr extends Translations$account$select$en {
	_Translations$account$select$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get one => 'Sélectionnez un compte';
	@override String get all => 'Tous les comptes';
	@override String get multiple => 'Sélectionnez des comptes';
}

// Path: currencies.exchange_rate_form
class _Translations$currencies$exchange_rate_form$fr extends Translations$currencies$exchange_rate_form$en {
	_Translations$currencies$exchange_rate_form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get equal_to_preferred_warn => 'La devise ne peut pas être identique à la devise de l\'utilisateur';
	@override String get override_existing_warn => 'Un taux de change pour cette devise à cette date existe déjà. Si vous continuez, le précédent sera écrasé';
	@override String get specify_a_currency => 'Veuillez spécifier une devise';
	@override String get add => 'Ajouter un taux de change';
	@override String get add_success => 'Taux de change ajouté avec succès';
	@override String get edit => 'Modifier le taux de change';
	@override String get edit_success => 'Taux de change modifié avec succès';
	@override String get remove_all => 'Supprimer tous les taux de change';
	@override String get remove_all_warning => 'Cette action est irréversible et supprimera tous les taux de change de cette devise';
}

// Path: currencies.types
class _Translations$currencies$types$fr extends Translations$currencies$types$en {
	_Translations$currencies$types$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Type de devise';
	@override String get fiat => 'DÉCRET';
	@override String get crypto => 'Crypto-monnaie';
	@override String get other => 'Autre';
}

// Path: currencies.currency_form
class _Translations$currencies$currency_form$fr extends Translations$currencies$currency_form$en {
	_Translations$currencies$currency_form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nom d\'affichage';
	@override String get code => 'Code de devise';
	@override String get symbol => 'Symbole';
	@override String get decimal_digits => 'Chiffres décimaux';
	@override String get create => 'Créer une devise';
	@override String get create_success => 'Devise créée avec succès';
	@override String get edit => 'Modifier la devise';
	@override String get edit_success => 'Devise modifiée avec succès';
	@override String get delete => 'Supprimer la devise';
	@override String get delete_success => 'Devise supprimée avec succès';
	@override String get already_exists => 'Une devise avec ce code existe déjà. Vous voudrez peut-être le modifier';
}

// Path: tags.form
class _Translations$tags$form$fr extends Translations$tags$form$en {
	_Translations$tags$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nom du tag';
	@override String get description => 'Description';
}

// Path: tags.select
class _Translations$tags$select$fr extends Translations$tags$select$en {
	_Translations$tags$select$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sélectionnez des tags';
	@override String get all => 'Tous les tags';
}

// Path: categories.select
class _Translations$categories$select$fr extends Translations$categories$select$en {
	_Translations$categories$select$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sélectionner des catégories';
	@override String get select_one => 'Sélectionner une catégorie';
	@override String get select_subcategory => 'Choisir une sous-catégorie';
	@override String get without_subcategory => 'Sans sous-catégorie';
	@override String get all => 'Toutes les catégories';
	@override String get all_short => 'Toutes';
}

// Path: budgets.form
class _Translations$budgets$form$fr extends Translations$budgets$form$en {
	_Translations$budgets$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajouter un budget';
	@override String get name => 'Nom du budget';
	@override String get value => 'Montant limite';
	@override String get create => 'Ajouter un budget';
	@override String get create_success => 'Budget créé avec succès';
	@override String get edit => 'Modifier le budget';
	@override String get edit_success => 'Budget modifié avec succès';
	@override String get negative_warn => 'Les budgets ne peuvent pas avoir un montant négatif';
}

// Path: budgets.details
class _Translations$budgets$details$fr extends Translations$budgets$details$en {
	_Translations$budgets$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Détails du budget';
	@override String get statistics => 'Statistiques';
	@override String get budget_value => 'Budgeté';
	@override String get expend_evolution => 'Évolution des dépenses';
	@override String get no_transactions => 'Il semble que vous n\'ayez pas encore fait de dépenses liées à ce budget';
}

// Path: budgets.target_timeline_statuses
class _Translations$budgets$target_timeline_statuses$fr extends Translations$budgets$target_timeline_statuses$en {
	_Translations$budgets$target_timeline_statuses$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Budget actif';
	@override String get past => 'Budget terminé';
	@override String get future => 'Budget futur';
}

// Path: budgets.progress
class _Translations$budgets$progress$fr extends Translations$budgets$progress$en {
	_Translations$budgets$progress$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$budgets$progress$labels$fr labels = _Translations$budgets$progress$labels$fr._(_root);
	@override late final _Translations$budgets$progress$description$fr description = _Translations$budgets$progress$description$fr._(_root);
}

// Path: goals.type
class _Translations$goals$type$fr extends Translations$goals$type$en {
	_Translations$goals$type$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Type d\'objectif';
	@override late final _Translations$goals$type$income$fr income = _Translations$goals$type$income$fr._(_root);
	@override late final _Translations$goals$type$expense$fr expense = _Translations$goals$type$expense$fr._(_root);
}

// Path: goals.form
class _Translations$goals$form$fr extends Translations$goals$form$en {
	_Translations$goals$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get new_title => 'Nouvel objectif';
	@override String get edit_title => 'Modifier l\'objectif';
	@override String get target_amount => 'Montant cible';
	@override String get initial_amount => 'Montant initial';
	@override String get name => 'Nom';
	@override String get name_hint => 'Mon objectif d\'épargne';
	@override String get create_success => 'Objectif créé avec succès';
	@override String get edit_success => 'Objectif modifié avec succès';
	@override String get negative_warn => 'Le montant de l\'objectif ne peut pas être négatif';
}

// Path: goals.details
class _Translations$goals$details$fr extends Translations$goals$details$en {
	_Translations$goals$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Détails de l\'objectif';
	@override String get statistics => 'Statistiques';
	@override String get goal_value => 'Valeur cible';
	@override String get evolution => 'Évolution';
	@override String get no_transactions => 'Il semble que vous n\'ayez effectué aucune transaction liée à cet objectif';
}

// Path: goals.target_timeline_statuses
class _Translations$goals$target_timeline_statuses$fr extends Translations$goals$target_timeline_statuses$en {
	_Translations$goals$target_timeline_statuses$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Objectif actif';
	@override String get past => 'Objectif terminé';
	@override String get future => 'Objectif futur';
}

// Path: goals.progress
class _Translations$goals$progress$fr extends Translations$goals$progress$en {
	_Translations$goals$progress$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$goals$progress$labels$fr labels = _Translations$goals$progress$labels$fr._(_root);
	@override late final _Translations$goals$progress$description$fr description = _Translations$goals$progress$description$fr._(_root);
}

// Path: debts.form
class _Translations$debts$form$fr extends Translations$debts$form$en {
	_Translations$debts$form$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Debt name';
	@override String get initial_amount => 'Initial amount';
	@override String get total_amount => 'Total amount';
	@override String get step_initial_value => 'Initial value';
	@override String get step_details => 'Details';
	@override late final _Translations$debts$form$from_transaction$fr from_transaction = _Translations$debts$form$from_transaction$fr._(_root);
	@override late final _Translations$debts$form$from_amount$fr from_amount = _Translations$debts$form$from_amount$fr._(_root);
}

// Path: debts.direction
class _Translations$debts$direction$fr extends Translations$debts$direction$en {
	_Translations$debts$direction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get lent => 'Lent';
	@override String get borrowed => 'Borrowed';
}

// Path: debts.status
class _Translations$debts$status$fr extends Translations$debts$status$en {
	_Translations$debts$status$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Active';
	@override String get close => 'Closed';
}

// Path: debts.details
class _Translations$debts$details$fr extends Translations$debts$details$en {
	_Translations$debts$details$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get collected_amount => 'Collected amount';
	@override String get remaining => 'Remaining';
	@override String get no_deadline => 'No deadline';
	@override String get due_today => 'Due today';
	@override String get per_day => '/ day';
	@override String get no_transactions => 'No transactions found';
}

// Path: debts.empty
class _Translations$debts$empty$fr extends Translations$debts$empty$en {
	_Translations$debts$empty$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get no_debts_active => 'No active debts found';
	@override String get no_debts_closed => 'No closed debts found';
}

// Path: debts.actions
class _Translations$debts$actions$fr extends Translations$debts$actions$en {
	_Translations$debts$actions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$debts$actions$edit$fr edit = _Translations$debts$actions$edit$fr._(_root);
	@override late final _Translations$debts$actions$delete$fr delete = _Translations$debts$actions$delete$fr._(_root);
	@override late final _Translations$debts$actions$add_register$fr add_register = _Translations$debts$actions$add_register$fr._(_root);
	@override late final _Translations$debts$actions$link_transaction$fr link_transaction = _Translations$debts$actions$link_transaction$fr._(_root);
	@override late final _Translations$debts$actions$unlink_transaction$fr unlink_transaction = _Translations$debts$actions$unlink_transaction$fr._(_root);
	@override late final _Translations$debts$actions$new_transaction$fr new_transaction = _Translations$debts$actions$new_transaction$fr._(_root);
	@override late final _Translations$debts$actions$create$fr create = _Translations$debts$actions$create$fr._(_root);
}

// Path: backup.export
class _Translations$backup$export$fr extends Translations$backup$export$en {
	_Translations$backup$export$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Exporter vos données';
	@override String get title_short => 'Exporter';
	@override String get type_of_export => 'Type d\'export';
	@override String get other_options => 'Options';
	@override String get all => 'Sauvegarde complète';
	@override String get all_descr => 'Exportez toutes vos données (comptes, transactions, budgets, paramètres...). Importez-les à nouveau à tout moment pour ne rien perdre.';
	@override String get transactions => 'Sauvegarde des transactions';
	@override String get transactions_descr => 'Exportez vos transactions en CSV pour pouvoir les analyser plus facilement dans d\'autres programmes ou applications.';
	@override String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '1 transaction à exporter',
		other: '${n} transactions à exporter',
	);
	@override String get description => 'Téléchargez vos données dans différents formats';
	@override String get send_file => 'Envoyer le fichier';
	@override String get see_folder => 'Voir le dossier';
	@override String success({required Object x}) => 'Fichier enregistré avec succès dans ${x}';
	@override String get error => 'Erreur lors du téléchargement du fichier. Veuillez contacter le développeur via ramsesdb.dev@gmail.com';
}

// Path: backup.import
class _Translations$backup$import$fr extends Translations$backup$import$en {
	_Translations$backup$import$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importer vos données';
	@override String get title_short => 'Importer';
	@override String get restore_backup => 'Restaurer une sauvegarde';
	@override String get restore_backup_descr => 'Importez une base de données NITIDO préalablement sauvegardée. Cette action remplacera toutes les données actuelles de l\'application par les nouvelles données';
	@override String get restore_backup_warn_description => 'Lors de l\'import d\'une nouvelle base de données, vous perdrez toutes les données actuellement enregistrées dans l\'application. Il est recommandé de réaliser une sauvegarde avant de continuer. N\'importez ici aucun fichier dont vous ne connaissez pas l\'origine ; importez uniquement des fichiers que vous avez préalablement téléchargés depuis NITIDO';
	@override String get restore_backup_warn_title => 'Écraser toutes les données';
	@override String get select_other_file => 'Sélectionner un autre fichier';
	@override String get tap_to_select_file => 'Touchez pour sélectionner un fichier';
	@override late final _Translations$backup$import$manual_import$fr manual_import = _Translations$backup$import$manual_import$fr._(_root);
	@override String get success => 'Import réalisé avec succès';
	@override String get error => 'Erreur lors de l\'import du fichier. Veuillez contacter le développeur via ramsesdb.dev@gmail.com';
}

// Path: backup.about
class _Translations$backup$about$fr extends Translations$backup$about$en {
	_Translations$backup$about$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Informations sur votre base de données';
	@override String get create_date => 'Date de création';
	@override String get modify_date => 'Dernière modification';
	@override String get last_backup => 'Dernière sauvegarde';
	@override String get size => 'Taille';
}

// Path: settings.general
class _Translations$settings$general$fr extends Translations$settings$general$en {
	_Translations$settings$general$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Paramètres généraux';
	@override String get menu_descr => 'Langue, confidentialité et plus';
	@override String get show_all_decimals => 'Afficher toutes les décimales';
	@override String get show_all_decimals_descr => 'Afficher toutes les décimales même s\'il y a des zéros à la fin';
	@override late final _Translations$settings$general$language$fr language = _Translations$settings$general$language$fr._(_root);
	@override late final _Translations$settings$general$locale$fr locale = _Translations$settings$general$locale$fr._(_root);
}

// Path: settings.security
class _Translations$settings$security$fr extends Translations$settings$security$en {
	_Translations$settings$security$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Sécurité';
	@override String get private_mode_at_launch => 'Mode privé au démarrage';
	@override String get private_mode_at_launch_descr => 'Lancer l\'application en mode privé par défaut';
	@override String get private_mode => 'Mode privé';
	@override String get private_mode_descr => 'Masquer toutes les valeurs monétaires';
	@override String get private_mode_activated => 'Mode privé activé';
	@override String get private_mode_deactivated => 'Mode privé désactivé';
	@override late final _Translations$settings$security$biometric$fr biometric = _Translations$settings$security$biometric$fr._(_root);
}

// Path: settings.transactions
class _Translations$settings$transactions$fr extends Translations$settings$transactions$en {
	_Translations$settings$transactions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Transactions';
	@override String get menu_descr => 'Configurer le comportement de vos transactions';
	@override String get title => 'Paramètres des transactions';
	@override late final _Translations$settings$transactions$style$fr style = _Translations$settings$transactions$style$fr._(_root);
	@override late final _Translations$settings$transactions$swipe_actions$fr swipe_actions = _Translations$settings$transactions$swipe_actions$fr._(_root);
	@override late final _Translations$settings$transactions$default_values$fr default_values = _Translations$settings$transactions$default_values$fr._(_root);
	@override late final _Translations$settings$transactions$default_type$fr default_type = _Translations$settings$transactions$default_type$fr._(_root);
}

// Path: settings.auto_import
class _Translations$settings$auto_import$fr extends Translations$settings$auto_import$en {
	_Translations$settings$auto_import$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Importation automatique bancaire';
}

// Path: settings.appearance
class _Translations$settings$appearance$fr extends Translations$settings$appearance$en {
	_Translations$settings$appearance$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Thème et style';
	@override String get menu_descr => 'Sélection du thème, couleurs et autres éléments liés à l\'apparence de l\'application';
	@override String get theme_and_colors => 'Thème et couleurs';
	@override late final _Translations$settings$appearance$theme$fr theme = _Translations$settings$appearance$theme$fr._(_root);
	@override String get amoled_mode => 'Mode AMOLED';
	@override String get amoled_mode_descr => 'Utiliser un fond noir pur lorsque c\'est possible. Cela aidera légèrement la batterie des appareils avec écran AMOLED';
	@override String get dynamic_colors => 'Couleurs dynamiques';
	@override String get dynamic_colors_descr => 'Utiliser la couleur d\'accent de votre système lorsque c\'est possible';
	@override String get accent_color => 'Couleur d\'accent';
	@override String get accent_color_descr => 'Choisissez la couleur que l\'application utilisera pour mettre en évidence certaines parties de l\'interface';
	@override String get text => 'Texte';
	@override String get font => 'Police';
	@override String get font_platform => 'Plateforme';
}

// Path: more.search
class _Translations$more$search$fr extends Translations$more$search$en {
	_Translations$more$search$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Search settings…';
}

// Path: more.sections
class _Translations$more$sections$fr extends Translations$more$sections$en {
	_Translations$more$sections$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get quick_access => 'Quick access';
	@override String get management => 'Management';
	@override String get configuration => 'Configuration';
	@override String get data => 'Data';
	@override String get tools => 'Tools';
	@override String get about => 'About';
}

// Path: more.account
class _Translations$more$account$fr extends Translations$more$account$en {
	_Translations$more$account$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get sign_out => 'Sign out';
	@override String get sync_active => 'Synced';
	@override String get sync_inactive => 'Sync disabled';
	@override String get no_account => 'No account linked';
	@override String get fallback_name => 'Your account';
	@override String get firebase_sync => 'Synchronisation Firebase';
}

// Path: more.theme
class _Translations$more$theme$fr extends Translations$more$theme$en {
	_Translations$more$theme$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Theme';
	@override String get system => 'System';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
	@override String get amoled => 'AMOLED mode';
	@override String get more_options => 'More appearance options';
}

// Path: more.ai
class _Translations$more$ai$fr extends Translations$more$ai$en {
	_Translations$more$ai$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Niti';
	@override String get configure => 'Set up your financial assistant';
	@override String get active_with => 'Active · {provider}';
}

// Path: more.data
class _Translations$more$data$fr extends Translations$more$data$en {
	_Translations$more$data$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Données';
	@override String get display_descr => 'Exportez et importez vos données pour ne rien perdre';
	@override String get delete_all => 'Supprimer mes données';
	@override String get delete_all_header1 => 'Stop là padawan ⚠️⚠️';
	@override String get delete_all_message1 => 'Êtes-vous sûr de vouloir continuer ? Toutes vos données seront définitivement supprimées et ne pourront pas être récupérées';
	@override String get delete_all_header2 => 'Une dernière étape ⚠️⚠️';
	@override String get delete_all_message2 => 'En supprimant un compte vous supprimerez toutes vos données personnelles enregistrées. Vos comptes, transactions, budgets et catégories seront supprimés et ne pourront pas être récupérés. Êtes-vous d\'accord ?';
}

// Path: more.about_us
class _Translations$more$about_us$fr extends Translations$more$about_us$en {
	_Translations$more$about_us$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Informations sur l\'application';
	@override String get description => 'Trouvez les conditions de NITIDO, des informations importantes, et connectez-vous en signalant des bugs ou en partageant des idées';
	@override late final _Translations$more$about_us$legal$fr legal = _Translations$more$about_us$legal$fr._(_root);
	@override late final _Translations$more$about_us$project$fr project = _Translations$more$about_us$project$fr._(_root);
}

// Path: more.help_us
class _Translations$more$help_us$fr extends Translations$more$help_us$en {
	_Translations$more$help_us$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Aidez-nous';
	@override String get description => 'Découvrez comment vous pouvez aider NITIDO à devenir toujours meilleur';
	@override String get rate_us => 'Notez-nous';
	@override String get rate_us_descr => 'Toutes les notes sont les bienvenues !';
	@override String get share => 'Partager NITIDO';
	@override String get share_descr => 'Partagez notre application avec vos amis et votre famille';
	@override String get share_text => 'NITIDO ! La meilleure application de finances personnelles. Téléchargez-la ici';
	@override String get thanks => 'Merci !';
	@override String get thanks_long => 'Vos contributions à NITIDO et aux autres projets open source, grandes ou petites, rendent possibles de super projets comme celui-ci. Merci de prendre le temps de contribuer.';
	@override String get report => 'Signaler des bugs, laisser des suggestions...';
}

// Path: general.time.ranges
class _Translations$general$time$ranges$fr extends Translations$general$time$ranges$en {
	_Translations$general$time$ranges$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Plage de temps';
	@override String get it_repeat => 'Répète';
	@override String get it_ends => 'Se termine';
	@override String get forever => 'Pour toujours';
	@override late final _Translations$general$time$ranges$types$fr types = _Translations$general$time$ranges$types$fr._(_root);
	@override String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Chaque ${range}',
		other: 'Tous les ${n} ${range}',
	);
	@override String each_range_until_date({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Chaque ${range} jusqu\'au ${day}',
		other: 'Tous les ${n} ${range} jusqu\'au ${day}',
	);
	@override String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Chaque ${range} ${limit} fois',
		other: 'Tous les ${n} ${range} ${limit} fois',
	);
	@override String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Chaque ${range} une fois',
		other: 'Tous les ${n} ${range} une fois',
	);
	@override String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Mois',
		other: 'Mois',
	);
	@override String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'An',
		other: 'Ans',
	);
	@override String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Jour',
		other: 'Jours',
	);
	@override String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Semaine',
		other: 'Semaines',
	);
}

// Path: general.time.periodicity
class _Translations$general$time$periodicity$fr extends Translations$general$time$periodicity$en {
	_Translations$general$time$periodicity$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Récurrence';
	@override String get no_repeat => 'Ne pas répéter';
	@override String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Répétition',
		other: 'Répétitions',
	);
	@override String get diary => 'Quotidienne';
	@override String get monthly => 'Mensuelle';
	@override String get annually => 'Annuelle';
	@override String get quaterly => 'Trimestrielle';
	@override String get weekly => 'Hebdomadaire';
	@override String get custom => 'Personnalisé';
	@override String get infinite => 'Toujours';
}

// Path: general.time.current
class _Translations$general$time$current$fr extends Translations$general$time$current$en {
	_Translations$general$time$current$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get monthly => 'Ce mois-ci';
	@override String get annually => 'Cette année';
	@override String get quaterly => 'Ce trimestre';
	@override String get weekly => 'Cette semaine';
	@override String get infinite => 'Pour toujours';
	@override String get custom => 'Plage personnalisée';
}

// Path: general.time.all
class _Translations$general$time$all$fr extends Translations$general$time$all$en {
	_Translations$general$time$all$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get diary => 'Chaque jour';
	@override String get monthly => 'Chaque mois';
	@override String get annually => 'Chaque année';
	@override String get quaterly => 'Chaque trimestre';
	@override String get weekly => 'Chaque semaine';
}

// Path: financial_health.review.descr
class _Translations$financial_health$review$descr$fr extends Translations$financial_health$review$descr$en {
	_Translations$financial_health$review$descr$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get insufficient_data => 'On dirait que nous n\'avons pas assez de dépenses pour calculer votre santé financière. Ajoutez quelques dépenses/recettes sur cette période pour que nous puissions vous aider !';
	@override String get very_good => 'Félicitations ! Votre santé financière est excellente. Nous espérons que vous continuerez sur cette lancée et à apprendre avec NITIDO.';
	@override String get good => 'Super ! Votre santé financière est bonne. Visitez l\'onglet d\'analyse pour voir comment économiser encore plus !';
	@override String get normal => 'Votre santé financière est plus ou moins dans la moyenne de la population pour cette période.';
	@override String get bad => 'Il semble que votre situation financière ne soit pas encore optimale. Explorez le reste des graphiques pour en savoir plus sur vos finances.';
	@override String get very_bad => 'Hmm, votre santé financière est bien en dessous de ce qu\'elle devrait être. Explorez le reste des graphiques pour en savoir plus sur vos finances.';
}

// Path: financial_health.savings_percentage.text
class _Translations$financial_health$savings_percentage$text$fr extends Translations$financial_health$savings_percentage$text$en {
	_Translations$financial_health$savings_percentage$text$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String good({required Object value}) => 'Félicitations ! Vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période. Il semble que vous soyez déjà un expert, continuez comme ça !';
	@override String normal({required Object value}) => 'Félicitations, vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période.';
	@override String bad({required Object value}) => 'Vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période. Cependant, nous pensons que vous pouvez encore faire beaucoup mieux !';
	@override String get very_bad => 'Oups, vous n\'avez réussi à rien épargner sur cette période.';
}

// Path: transaction.list.bulk_edit
class _Translations$transaction$list$bulk_edit$fr extends Translations$transaction$list$bulk_edit$en {
	_Translations$transaction$list$bulk_edit$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get dates => 'Modifier les dates';
	@override String get categories => 'Modifier les catégories';
	@override String get status => 'Modifier les statuts';
}

// Path: transaction.filters.saved
class _Translations$transaction$filters$saved$fr extends Translations$transaction$filters$saved$en {
	_Translations$transaction$filters$saved$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Filtres enregistrés';
	@override String get new_title => 'Nouveau filtre';
	@override String get edit_title => 'Modifier le filtre';
	@override String get name_label => 'Nom du filtre';
	@override String get name_hint => 'Mon filtre personnalisé';
	@override String get save_dialog_title => 'Enregistrer le filtre';
	@override String get save_tooltip => 'Enregistrer le filtre actuel';
	@override String get load_tooltip => 'Charger un filtre enregistré';
	@override String get empty_title => 'Aucun filtre enregistré trouvé';
	@override String get empty_description => 'Enregistrez des filtres ici pour y accéder rapidement plus tard.';
	@override String get save_success => 'Filtre enregistré avec succès';
	@override String get delete_success => 'Filtre supprimé avec succès';
}

// Path: transaction.form.validators
class _Translations$transaction$form$validators$fr extends Translations$transaction$form$validators$en {
	_Translations$transaction$form$validators$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get zero => 'La valeur d\'une transaction ne peut pas être égale à zéro';
	@override String get date_max => 'La date sélectionnée est postérieure à la date actuelle. La transaction sera ajoutée comme en attente';
	@override String get date_after_account_creation => 'Vous ne pouvez pas créer une transaction dont la date est antérieure à la date de création du compte auquel elle appartient';
	@override String get negative_transfer => 'Le montant d\'un virement ne peut pas être négatif';
	@override String get transfer_between_same_accounts => 'Le compte d\'origine et le compte de destination ne peuvent pas être identiques';
	@override String get category_required => 'Sélectionnez une catégorie avant d\'enregistrer';
}

// Path: transfer.form.value_in_destiny
class _Translations$transfer$form$value_in_destiny$fr extends Translations$transfer$form$value_in_destiny$en {
	_Translations$transfer$form$value_in_destiny$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Montant transféré au compte de destination';
	@override String amount_short({required Object amount}) => '${amount} vers le compte cible';
}

// Path: budgets.progress.labels
class _Translations$budgets$progress$labels$fr extends Translations$budgets$progress$labels$en {
	_Translations$budgets$progress$labels$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'En bonne voie';
	@override String get active_overspending => 'Dépenses excessives';
	@override String get active_indeterminate => 'Actif';
	@override String get success => 'Atteint';
	@override String get fail => 'Budget dépassé';
}

// Path: budgets.progress.description
class _Translations$budgets$progress$description$fr extends Translations$budgets$progress$description$en {
	_Translations$budgets$progress$description$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Vous pouvez dépenser ${dailyAmount} par jour pour les ${remainingDays} jours restants';
	@override String active_overspending({required Object dailyAmount, required Object remainingDays}) => 'Pour revenir sur la bonne voie, vous devriez limiter vos dépenses à ${dailyAmount} par jour pour les ${remainingDays} jours restants';
	@override String active_indeterminate({required Object amount}) => 'Il vous reste ${amount} à dépenser.';
	@override String active_exceeded({required Object amount}) => 'Vous avez déjà dépassé votre limite budgétaire de ${amount}. Si vous ne trouvez aucun revenu pour ce budget, vous devriez arrêter de dépenser pour le reste de sa période';
	@override String get success => 'Bon travail ! Ce budget est terminé avec succès. Continuez à créer des budgets pour gérer vos dépenses';
	@override String fail({required Object amount}) => 'Vous avez dépassé le budget de ${amount}. Essayez d\'être plus prudent la prochaine fois !';
}

// Path: goals.type.income
class _Translations$goals$type$income$fr extends Translations$goals$type$income$en {
	_Translations$goals$type$income$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objectif d\'épargne';
	@override String get descr => 'Idéal pour économiser de l\'argent. Vous réussissez lorsque le solde dépasse votre objectif.';
}

// Path: goals.type.expense
class _Translations$goals$type$expense$fr extends Translations$goals$type$expense$en {
	_Translations$goals$type$expense$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objectif de dépense';
	@override String get descr => 'Suivez combien vous dépensez et visez à atteindre un montant cible. Fonctionne bien pour les dons...';
}

// Path: goals.progress.labels
class _Translations$goals$progress$labels$fr extends Translations$goals$progress$labels$en {
	_Translations$goals$progress$labels$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'En bonne voie';
	@override String get active_behind_schedule => 'En retard';
	@override String get active_indeterminate => 'Actif';
	@override String get success => 'Objectif atteint';
	@override String get fail => 'Objectif raté';
}

// Path: goals.progress.description
class _Translations$goals$progress$description$fr extends Translations$goals$progress$description$en {
	_Translations$goals$progress$description$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Vous êtes en bonne voie pour atteindre votre objectif ! Vous devez économiser ${dailyAmount} par jour pendant les ${remainingDays} jours.';
	@override String active_behind_schedule({required Object dailyAmount, required Object remainingDays}) => 'Vous êtes en retard. Vous devez économiser ${dailyAmount} par jour pour atteindre votre objectif dans ${remainingDays} jours.';
	@override String active_indeterminate({required Object amount}) => 'Il vous en faut ${amount} supplémentaires pour atteindre votre objectif.';
	@override String get success => 'Félicitations! Vous avez atteint votre objectif.';
	@override String fail({required Object amount}) => 'Vous avez raté votre objectif de ${amount}.';
}

// Path: debts.form.from_transaction
class _Translations$debts$form$from_transaction$fr extends Translations$debts$form$from_transaction$en {
	_Translations$debts$form$from_transaction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'From a transaction';
	@override String get tap_to_select => 'Tap to select a transaction';
}

// Path: debts.form.from_amount
class _Translations$debts$form$from_amount$fr extends Translations$debts$form$from_amount$en {
	_Translations$debts$form$from_amount$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'From an initial amount';
	@override String get description => 'This amount will not be taken into account for statistics';
}

// Path: debts.actions.edit
class _Translations$debts$actions$edit$fr extends Translations$debts$actions$edit$en {
	_Translations$debts$actions$edit$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Edit debt';
	@override String get success => 'Debt edited successfully';
}

// Path: debts.actions.delete
class _Translations$debts$actions$delete$fr extends Translations$debts$actions$delete$en {
	_Translations$debts$actions$delete$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Delete this debt?';
	@override String get warning_text => 'This action cannot be undone.';
}

// Path: debts.actions.add_register
class _Translations$debts$actions$add_register$fr extends Translations$debts$actions$add_register$en {
	_Translations$debts$actions$add_register$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add movement';
	@override String get success => 'Movement added';
	@override String get fab_label => 'Add register';
	@override String get modal_title => 'Add register to this debt';
	@override String get modal_subtitle => 'Choose an option';
}

// Path: debts.actions.link_transaction
class _Translations$debts$actions$link_transaction$fr extends Translations$debts$actions$link_transaction$en {
	_Translations$debts$actions$link_transaction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Link existing transaction';
	@override String get description => 'Choose a record to link';
	@override String get success => 'Transaction linked';
	@override String creating({required Object name}) => 'Creating a transaction linked to ${name}';
}

// Path: debts.actions.unlink_transaction
class _Translations$debts$actions$unlink_transaction$fr extends Translations$debts$actions$unlink_transaction$en {
	_Translations$debts$actions$unlink_transaction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unlink from debt';
	@override String get warning_text => 'This transaction will no longer be associated.';
	@override String get success => 'Transaction unlinked';
}

// Path: debts.actions.new_transaction
class _Translations$debts$actions$new_transaction$fr extends Translations$debts$actions$new_transaction$en {
	_Translations$debts$actions$new_transaction$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add new transaction';
	@override String get description => 'Create a new transaction linked to this debt';
}

// Path: debts.actions.create
class _Translations$debts$actions$create$fr extends Translations$debts$actions$create$en {
	_Translations$debts$actions$create$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create debt';
	@override String get success => 'Debt created successfully';
}

// Path: backup.import.manual_import
class _Translations$backup$import$manual_import$fr extends Translations$backup$import$manual_import$en {
	_Translations$backup$import$manual_import$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Import manuel';
	@override String get descr => 'Importez des transactions depuis un fichier .csv manuellement';
	@override String get default_account => 'Compte par défaut';
	@override String get remove_default_account => 'Supprimer le compte par défaut';
	@override String get default_category => 'Catégorie par défaut';
	@override String get select_a_column => 'Sélectionnez une colonne du .csv';
	@override List<String> get steps => [
		'Sélectionnez votre fichier',
		'Colonne pour le montant',
		'Colonne pour le compte',
		'Colonne pour la catégorie',
		'Colonne pour la date',
		'autres colonnes',
	];
	@override List<String> get steps_descr => [
		'Sélectionnez un fichier .csv depuis votre appareil. Assurez-vous qu\'il possède une première ligne décrivant le nom de chaque colonne',
		'Sélectionnez la colonne où la valeur de chaque transaction est spécifiée. Utilisez des valeurs négatives pour les dépenses et positives pour les recettes. Utilisez un point comme séparateur décimal',
		'Sélectionnez la colonne où est spécifié le compte auquel appartient chaque transaction. Vous pouvez également sélectionner un compte par défaut au cas où nous ne pourrions pas trouver le compte souhaité. Si aucun compte par défaut n\'est spécifié, nous en créerons un avec le même nom',
		'Indiquez la colonne où se trouve le nom de la catégorie de la transaction. Vous devez spécifier une catégorie par défaut pour que nous l\'assignions aux transactions si la catégorie ne peut pas être trouvée',
		'Sélectionnez la colonne où la date de chaque transaction est spécifiée. Si elle n\'est pas indiquée, les transactions seront créées avec la date actuelle',
		'Indiquez les colonnes pour les autres attributs optionnels de la transaction',
	];
	@override String success({required Object x}) => '${x} transactions importées avec succès';
}

// Path: settings.general.language
class _Translations$settings$general$language$fr extends Translations$settings$general$language$en {
	_Translations$settings$general$language$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get section => 'Langue et textes';
	@override String get title => 'Langue de l\'application';
	@override String get descr => 'Langue dans laquelle les textes seront affichés dans l\'application';
	@override String get help => 'Si vous souhaitez contribuer aux traductions de cette application, vous pouvez consulter <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>notre guide</a>';
}

// Path: settings.general.locale
class _Translations$settings$general$locale$fr extends Translations$settings$general$locale$en {
	_Translations$settings$general$locale$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Région';
	@override String get auto => 'Système';
	@override String get descr => 'Définissez le format à utiliser pour les dates, les nombres...';
	@override String get warn => 'Lors du changement de région, l\'application va se mettre à jour';
	@override String get first_day_of_week => 'Premier jour de la semaine';
}

// Path: settings.security.biometric
class _Translations$settings$security$biometric$fr extends Translations$settings$security$biometric$en {
	_Translations$settings$security$biometric$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Use fingerprint/biometrics';
	@override String get descr => 'Require authentication when opening the app';
	@override String get section_title => 'Verrouillage biométrique';
}

// Path: settings.transactions.style
class _Translations$settings$transactions$style$fr extends Translations$settings$transactions$style$en {
	_Translations$settings$transactions$style$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Style de transaction';
	@override String get subtitle => 'Configurer l\'apparence des transactions dans les listes';
	@override String get show_tags => 'Afficher Étiquettes';
	@override String get show_time => 'Afficher Heure';
}

// Path: settings.transactions.swipe_actions
class _Translations$settings$transactions$swipe_actions$fr extends Translations$settings$transactions$swipe_actions$en {
	_Translations$settings$transactions$swipe_actions$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Actions de balayage';
	@override String get choose_description => 'Choisissez l\'action qui sera déclenchée lorsque vous balayez un élément de transaction dans la liste dans cette direction';
	@override String get swipe_left => 'Balayage vers la gauche';
	@override String get swipe_right => 'Balayage vers la droite';
	@override String get none => 'Aucune action';
	@override String get toggle_reconciled => 'Basculer rapprochée';
	@override String get toggle_pending => 'Basculer en attente';
	@override String get toggle_voided => 'Basculer annulée';
	@override String get toggle_unreconciled => 'Basculer non rapprochée';
	@override String get remove_status => 'Supprimer le statut';
}

// Path: settings.transactions.default_values
class _Translations$settings$transactions$default_values$fr extends Translations$settings$transactions$default_values$en {
	_Translations$settings$transactions$default_values$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Valeurs par défaut du formulaire';
	@override String get page_title => 'Nouvelle transaction : Valeurs par défaut';
	@override String get reuse_last_transaction => 'Réutiliser les valeurs de la dernière transaction';
	@override String get reuse_last_transaction_descr => 'Remplir automatiquement le formulaire avec certaines valeurs de la dernière transaction créée';
	@override String get fields_to_reuse => 'Champs à réutiliser';
	@override String get reuse_last_values_modal_descr => 'Sélectionnez les champs qui doivent être pré-remplis avec les valeurs de la dernière transaction créée.';
	@override String get default_values_separator => 'Valeurs par défaut';
	@override String get default_category => 'Catégorie par défaut';
	@override String get default_status => 'Statut par défaut';
	@override String get default_tags => 'Étiquettes par défaut';
	@override String get no_tags_selected => 'Aucune étiquette sélectionnée';
}

// Path: settings.transactions.default_type
class _Translations$settings$transactions$default_type$fr extends Translations$settings$transactions$default_type$en {
	_Translations$settings$transactions$default_type$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Type par défaut';
	@override String get modal_title => 'Sélectionner le type par défaut';
}

// Path: settings.appearance.theme
class _Translations$settings$appearance$theme$fr extends Translations$settings$appearance$theme$en {
	_Translations$settings$appearance$theme$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Thème';
	@override String get auto => 'Système';
	@override String get light => 'Clair';
	@override String get dark => 'Sombre';
}

// Path: more.about_us.legal
class _Translations$more$about_us$legal$fr extends Translations$more$about_us$legal$en {
	_Translations$more$about_us$legal$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Informations légales';
	@override String get privacy => 'Politique de confidentialité';
	@override String get terms => 'Conditions d\'utilisation';
	@override String get licenses => 'Licences';
}

// Path: more.about_us.project
class _Translations$more$about_us$project$fr extends Translations$more$about_us$project$en {
	_Translations$more$about_us$project$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Projet';
	@override String get contributors => 'Collaborateurs';
	@override String get contributors_descr => 'Tous les développeurs qui ont fait grandir NITIDO';
	@override String get contact => 'Contactez-nous';
}

// Path: general.time.ranges.types
class _Translations$general$time$ranges$types$fr extends Translations$general$time$ranges$types$en {
	_Translations$general$time$ranges$types$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get cycle => 'Cycles';
	@override String get last_days => 'Derniers jours';
	@override String last_days_form({required Object x}) => '${x} jours précédents';
	@override String get all => 'Toujours';
	@override String get date_range => 'Plage personnalisée';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'Annuler',
			'ui_actions.confirm' => 'Confirmer',
			'ui_actions.continue_text' => 'Continuer',
			'ui_actions.save' => 'Enregistrer',
			'ui_actions.save_changes' => 'Enregistrer les modifications',
			'ui_actions.close_and_save' => 'Enregistrer et fermer',
			'ui_actions.add' => 'Ajouter',
			'ui_actions.edit' => 'Modifier',
			'ui_actions.delete' => 'Supprimer',
			'ui_actions.see_more' => 'Voir plus',
			'ui_actions.select_all' => 'Tout sélectionner',
			'ui_actions.deselect_all' => 'Tout désélectionner',
			'ui_actions.select' => 'Sélectionner',
			'ui_actions.search' => 'Rechercher',
			'ui_actions.filter' => 'Filtrer',
			'ui_actions.reset' => 'Réinitialiser',
			'ui_actions.submit' => 'Valider',
			'ui_actions.next' => 'Suivant',
			'ui_actions.previous' => 'Précédent',
			'ui_actions.back' => 'Retour',
			'ui_actions.reload' => 'Recharger',
			'ui_actions.view' => 'Voir',
			'ui_actions.download' => 'Télécharger',
			'ui_actions.upload' => 'Téléverser',
			'ui_actions.retry' => 'Réessayer',
			'ui_actions.copy' => 'Copier',
			'ui_actions.paste' => 'Coller',
			'ui_actions.undo' => 'Annuler',
			'ui_actions.redo' => 'Rétablir',
			'ui_actions.open' => 'Ouvrir',
			'ui_actions.close' => 'Fermer',
			'ui_actions.apply' => 'Appliquer',
			'ui_actions.discard' => 'Abandonner',
			'ui_actions.refresh' => 'Actualiser',
			'ui_actions.share' => 'Partager',
			'general.or' => 'ou',
			'general.understood' => 'Compris',
			'general.unspecified' => 'Non spécifié',
			'general.quick_actions' => 'Actions rapides',
			'general.details' => 'Détails',
			'general.balance' => 'Solde',
			'general.account' => 'Compte',
			'general.accounts' => 'Comptes',
			'general.categories' => 'Catégories',
			'general.category' => 'Catégorie',
			'general.today' => 'Aujourd\'hui',
			'general.yesterday' => 'Hier',
			'general.filters' => 'Filtres',
			'general.empty_warn' => 'Oups ! C\'est très vide',
			'general.search_no_results' => 'Aucun élément ne correspond à vos critères de recherche',
			'general.insufficient_data' => 'Données insuffisantes',
			'general.show_more_fields' => 'Afficher plus de champs',
			'general.show_less_fields' => 'Afficher moins de champs',
			'general.tap_to_search' => 'Touchez pour rechercher',
			'general.delete_success' => 'Élément supprimé avec succès',
			'general.leave_without_saving.title' => 'Partir sans économiser ?',
			'general.leave_without_saving.message' => 'Vous avez des modifications non enregistrées, êtes-vous sûr de vouloir quitter sans les enregistrer ?',
			'general.clipboard.success' => ({required Object x}) => '${x} copié dans le presse-papiers',
			'general.clipboard.error' => 'Erreur lors de la copie',
			'general.time.start_date' => 'Date de début',
			'general.time.end_date' => 'Date de fin',
			'general.time.from_date' => 'À partir de la date',
			'general.time.until_date' => 'Jusqu\'à la date',
			'general.time.date' => 'Date',
			'general.time.datetime' => 'Date et heure',
			'general.time.time' => 'Heure',
			'general.time.each' => 'Chaque',
			'general.time.after' => 'Après',
			'general.time.ranges.display' => 'Plage de temps',
			'general.time.ranges.it_repeat' => 'Répète',
			'general.time.ranges.it_ends' => 'Se termine',
			'general.time.ranges.forever' => 'Pour toujours',
			'general.time.ranges.types.cycle' => 'Cycles',
			'general.time.ranges.types.last_days' => 'Derniers jours',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => '${x} jours précédents',
			'general.time.ranges.types.all' => 'Toujours',
			'general.time.ranges.types.date_range' => 'Plage personnalisée',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Chaque ${range}', other: 'Tous les ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Chaque ${range} jusqu\'au ${day}', other: 'Tous les ${n} ${range} jusqu\'au ${day}', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Chaque ${range} ${limit} fois', other: 'Tous les ${n} ${range} ${limit} fois', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Chaque ${range} une fois', other: 'Tous les ${n} ${range} une fois', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Mois', other: 'Mois', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'An', other: 'Ans', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Jour', other: 'Jours', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Semaine', other: 'Semaines', ), 
			'general.time.periodicity.display' => 'Récurrence',
			'general.time.periodicity.no_repeat' => 'Ne pas répéter',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Répétition', other: 'Répétitions', ), 
			'general.time.periodicity.diary' => 'Quotidienne',
			'general.time.periodicity.monthly' => 'Mensuelle',
			'general.time.periodicity.annually' => 'Annuelle',
			'general.time.periodicity.quaterly' => 'Trimestrielle',
			'general.time.periodicity.weekly' => 'Hebdomadaire',
			'general.time.periodicity.custom' => 'Personnalisé',
			'general.time.periodicity.infinite' => 'Toujours',
			'general.time.current.monthly' => 'Ce mois-ci',
			'general.time.current.annually' => 'Cette année',
			'general.time.current.quaterly' => 'Ce trimestre',
			'general.time.current.weekly' => 'Cette semaine',
			'general.time.current.infinite' => 'Pour toujours',
			'general.time.current.custom' => 'Plage personnalisée',
			'general.time.all.diary' => 'Chaque jour',
			'general.time.all.monthly' => 'Chaque mois',
			'general.time.all.annually' => 'Chaque année',
			'general.time.all.quaterly' => 'Chaque trimestre',
			'general.time.all.weekly' => 'Chaque semaine',
			'general.transaction_order.display' => 'Trier les transactions',
			'general.transaction_order.category' => 'Par catégorie',
			'general.transaction_order.quantity' => 'Par montant',
			'general.transaction_order.date' => 'Par date',
			'general.validations.form_error' => 'Corrigez les champs indiqués pour continuer',
			'general.validations.required' => 'Champ obligatoire',
			'general.validations.positive' => 'Doit être positif',
			'general.validations.min_number' => ({required Object x}) => 'Doit être supérieur à ${x}',
			'general.validations.max_number' => ({required Object x}) => 'Doit être inférieur à ${x}',
			'home.title' => 'Tableau de bord',
			'home.filter_transactions' => 'Filtrer les transactions',
			'home.hello_day' => 'Bonjour,',
			'home.hello_night' => 'Bonsoir,',
			'home.thanks_for_trusting' => 'Merci de votre confiance ❤️',
			'home.total_balance' => 'Solde total',
			'home.my_accounts' => 'Mes comptes',
			'home.active_accounts' => 'Comptes actifs',
			'home.no_accounts' => 'Aucun compte créé pour le moment',
			'home.no_accounts_descr' => 'Commencez à profiter de toute la magie de NITIDO. Créez au moins un compte pour commencer à ajouter des transactions.',
			'home.last_transactions' => 'Dernières transactions',
			'home.should_create_account_header' => 'Oups !',
			'home.should_create_account_message' => 'Vous devez avoir au moins un compte non archivé avant de pouvoir créer des transactions',
			'financial_health.display' => 'Santé financière',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Excellent !'; case GenderContext.female: return 'Excellent !'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Bon'; case GenderContext.female: return 'Bon'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Moyen'; case GenderContext.female: return 'Moyen'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Passable'; case GenderContext.female: return 'Passable'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Très mauvais'; case GenderContext.female: return 'Très mauvais'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Données insuffisantes'; case GenderContext.female: return 'Données insuffisantes'; } }, 
			'financial_health.review.descr.insufficient_data' => 'On dirait que nous n\'avons pas assez de dépenses pour calculer votre santé financière. Ajoutez quelques dépenses/recettes sur cette période pour que nous puissions vous aider !',
			'financial_health.review.descr.very_good' => 'Félicitations ! Votre santé financière est excellente. Nous espérons que vous continuerez sur cette lancée et à apprendre avec NITIDO.',
			'financial_health.review.descr.good' => 'Super ! Votre santé financière est bonne. Visitez l\'onglet d\'analyse pour voir comment économiser encore plus !',
			'financial_health.review.descr.normal' => 'Votre santé financière est plus ou moins dans la moyenne de la population pour cette période.',
			'financial_health.review.descr.bad' => 'Il semble que votre situation financière ne soit pas encore optimale. Explorez le reste des graphiques pour en savoir plus sur vos finances.',
			'financial_health.review.descr.very_bad' => 'Hmm, votre santé financière est bien en dessous de ce qu\'elle devrait être. Explorez le reste des graphiques pour en savoir plus sur vos finances.',
			'financial_health.months_without_income.title' => 'Taux de survie',
			'financial_health.months_without_income.subtitle' => 'Compte tenu de votre solde, durée pendant laquelle vous pourriez vivre sans revenus',
			'financial_health.months_without_income.text_zero' => 'Vous ne pourriez pas tenir un mois sans revenus avec ce niveau de dépenses !',
			'financial_health.months_without_income.text_one' => 'Vous pourriez difficilement tenir environ un mois sans revenus avec ce niveau de dépenses !',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'Vous pourriez survivre environ <b>${n} mois</b> sans revenus avec ce niveau de dépenses.',
			'financial_health.months_without_income.text_infinite' => 'Vous pourriez survivre <b>toute votre vie</b> sans revenus avec ce niveau de dépenses.',
			'financial_health.months_without_income.suggestion' => 'N\'oubliez pas qu\'il est recommandé de garder ce ratio au-dessus d\'au moins 5 mois. Si vous voyez que vous n\'avez pas un coussin d\'épargne suffisant, réduisez les dépenses inutiles.',
			'financial_health.months_without_income.insufficient_data' => 'On dirait que nous n\'avons pas assez de dépenses pour calculer combien de mois vous pourriez survivre sans revenus. Saisissez quelques transactions et revenez ici pour vérifier votre santé financière.',
			'financial_health.savings_percentage.title' => 'Pourcentage d\'épargne',
			'financial_health.savings_percentage.subtitle' => 'Quelle part de vos revenus n\'est pas dépensée sur cette période',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Félicitations ! Vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période. Il semble que vous soyez déjà un expert, continuez comme ça !',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Félicitations, vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période.',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'Vous avez réussi à épargner <b>${value} %</b> de vos revenus sur cette période. Cependant, nous pensons que vous pouvez encore faire beaucoup mieux !',
			'financial_health.savings_percentage.text.very_bad' => 'Oups, vous n\'avez réussi à rien épargner sur cette période.',
			'financial_health.savings_percentage.suggestion' => 'N\'oubliez pas qu\'il est conseillé d\'épargner au moins 15 à 20 % de ce que vous gagnez.',
			'stats.title' => 'Statistiques',
			'stats.balance' => 'Solde',
			'stats.final_balance' => 'Solde final',
			'stats.balance_by_account' => 'Solde par compte',
			'stats.balance_by_account_subtitle' => 'Où ai-je le plus d\'argent ?',
			'stats.balance_by_currency' => 'Solde par devise',
			'stats.balance_by_currency_subtitle' => 'Combien d\'argent ai-je en devise étrangère ?',
			'stats.balance_evolution' => 'Évolution du solde',
			'stats.balance_evolution_subtitle' => 'Ai-je plus d\'argent qu\'avant ?',
			'stats.compared_to_previous_period' => 'Par rapport à la période précédente',
			'stats.cash_flow' => 'Flux de trésorerie',
			'stats.cash_flow_subtitle' => 'Est-ce que je dépense moins que ce que je gagne ?',
			'stats.by_periods' => 'Par périodes',
			'stats.by_categories' => 'Par catégories',
			'stats.by_tags' => 'Par tags',
			'stats.distribution' => 'Répartition',
			'stats.finance_health_resume' => 'Résumé',
			'stats.finance_health_breakdown' => 'Détail',
			'icon_selector.name' => 'Nom :',
			'icon_selector.icon' => 'Icône',
			'icon_selector.color' => 'Couleur',
			'icon_selector.select_icon' => 'Sélectionner une icône',
			'icon_selector.select_color' => 'Sélectionner une couleur',
			'icon_selector.custom_color' => 'Couleur personnalisée',
			'icon_selector.current_color_selection' => 'Sélection actuelle',
			'icon_selector.select_account_icon' => 'Identifiez votre compte',
			'icon_selector.select_category_icon' => 'Identifiez votre catégorie',
			'icon_selector.scopes.transport' => 'Transport',
			'icon_selector.scopes.money' => 'Argent',
			'icon_selector.scopes.food' => 'Alimentation',
			'icon_selector.scopes.medical' => 'Santé',
			'icon_selector.scopes.entertainment' => 'Loisirs',
			'icon_selector.scopes.technology' => 'Technologie',
			'icon_selector.scopes.other' => 'Autres',
			'icon_selector.scopes.logos_financial_institutions' => 'Institutions financières',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Transaction', other: 'Transactions', ), 
			'transaction.select' => 'Select a transaction',
			'transaction.create' => 'Nouvelle transaction',
			'transaction.new_income' => 'Nouvelle recette',
			'transaction.new_expense' => 'Nouvelle dépense',
			'transaction.new_success' => 'Transaction créée avec succès',
			'transaction.edit' => 'Modifier la transaction',
			'transaction.edit_success' => 'Transaction modifiée avec succès',
			'transaction.edit_multiple' => 'Modifier des transactions',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} transactions modifiées avec succès',
			'transaction.duplicate' => 'Cloner la transaction',
			'transaction.duplicate_short' => 'Cloner',
			'transaction.duplicate_warning_message' => 'Une transaction identique à celle-ci sera créée avec la même date, voulez-vous continuer ?',
			'transaction.duplicate_success' => 'Transaction clonée avec succès',
			'transaction.delete' => 'Supprimer la transaction',
			'transaction.delete_warning_message' => 'Cette action est irréversible. Le solde actuel de vos comptes et toutes vos statistiques seront recalculés',
			'transaction.delete_success' => 'Transaction supprimée avec succès',
			'transaction.delete_multiple' => 'Supprimer des transactions',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'Cette action est irréversible et supprimera ${x} transactions. Le solde actuel de vos comptes et toutes vos statistiques seront recalculés',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} transactions supprimées avec succès',
			'transaction.details' => 'Détails du mouvement',
			'transaction.next_payments.accept' => 'Accepter',
			'transaction.next_payments.skip' => 'Ignorer',
			'transaction.next_payments.skip_success' => 'Transaction ignorée avec succès',
			'transaction.next_payments.skip_dialog_title' => 'Ignorer la transaction',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'Cette action est irréversible. Nous déplacerons la date du prochain mouvement au ${date}',
			'transaction.next_payments.accept_today' => 'Accepter aujourd\'hui',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Accepter à la date prévue (${date})',
			'transaction.next_payments.accept_dialog_title' => 'Accepter la transaction',
			'transaction.next_payments.accept_dialog_msg_single' => 'Le nouveau statut de la transaction sera nul. Vous pourrez rééditer le statut de cette transaction quand vous le souhaitez',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'Cette action créera une nouvelle transaction avec la date ${date}. Vous pourrez consulter les détails de cette transaction sur la page des transactions',
			'transaction.next_payments.recurrent_rule_finished' => 'La règle récurrente est terminée, il n\'y a plus de paiements à effectuer !',
			'transaction.list.all' => 'Toutes les transactions',
			'transaction.list.empty' => 'Aucune transaction trouvée à afficher ici. Ajoutez quelques transactions dans l\'application et vous aurez peut-être plus de chance la prochaine fois.',
			'transaction.list.searcher_placeholder' => 'Rechercher par catégorie, description...',
			'transaction.list.searcher_no_results' => 'Aucune transaction ne correspond aux critères de recherche',
			'transaction.list.loading' => 'Chargement de nouvelles transactions...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} sélectionnée', other: '${n} sélectionnées', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${n} transaction sélectionnée', other: '${n} transactions sélectionnées', ), 
			'transaction.list.bulk_edit.dates' => 'Modifier les dates',
			'transaction.list.bulk_edit.categories' => 'Modifier les catégories',
			'transaction.list.bulk_edit.status' => 'Modifier les statuts',
			'transaction.filters.title' => 'Filtres de transactions',
			'transaction.filters.from_value' => 'Montant minimum',
			'transaction.filters.to_value' => 'Montant maximum',
			'transaction.filters.from_value_def' => ({required Object x}) => 'À partir de ${x}',
			'transaction.filters.to_value_def' => ({required Object x}) => 'Jusqu\'à ${x}',
			'transaction.filters.from_date_def' => ({required Object date}) => 'À partir du ${date}',
			'transaction.filters.to_date_def' => ({required Object date}) => 'Jusqu\'au ${date}',
			'transaction.filters.reset' => 'Réinitialiser les filtres',
			'transaction.filters.saved.title' => 'Filtres enregistrés',
			'transaction.filters.saved.new_title' => 'Nouveau filtre',
			'transaction.filters.saved.edit_title' => 'Modifier le filtre',
			'transaction.filters.saved.name_label' => 'Nom du filtre',
			'transaction.filters.saved.name_hint' => 'Mon filtre personnalisé',
			'transaction.filters.saved.save_dialog_title' => 'Enregistrer le filtre',
			'transaction.filters.saved.save_tooltip' => 'Enregistrer le filtre actuel',
			'transaction.filters.saved.load_tooltip' => 'Charger un filtre enregistré',
			'transaction.filters.saved.empty_title' => 'Aucun filtre enregistré trouvé',
			'transaction.filters.saved.empty_description' => 'Enregistrez des filtres ici pour y accéder rapidement plus tard.',
			'transaction.filters.saved.save_success' => 'Filtre enregistré avec succès',
			'transaction.filters.saved.delete_success' => 'Filtre supprimé avec succès',
			'transaction.form.validators.zero' => 'La valeur d\'une transaction ne peut pas être égale à zéro',
			'transaction.form.validators.date_max' => 'La date sélectionnée est postérieure à la date actuelle. La transaction sera ajoutée comme en attente',
			'transaction.form.validators.date_after_account_creation' => 'Vous ne pouvez pas créer une transaction dont la date est antérieure à la date de création du compte auquel elle appartient',
			'transaction.form.validators.negative_transfer' => 'Le montant d\'un virement ne peut pas être négatif',
			'transaction.form.validators.transfer_between_same_accounts' => 'Le compte d\'origine et le compte de destination ne peuvent pas être identiques',
			'transaction.form.validators.category_required' => 'Sélectionnez une catégorie avant d\'enregistrer',
			'transaction.form.title' => 'Titre de la transaction',
			'transaction.form.title_short' => 'Titre',
			'transaction.form.value' => 'Montant de la transaction',
			'transaction.form.tap_to_see_more' => 'Touchez pour voir plus de détails',
			'transaction.form.no_tags' => '-- Aucun tag --',
			'transaction.form.description' => 'Description',
			'transaction.form.description_info' => 'Touchez ici pour saisir une description plus détaillée de cette transaction',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => 'Taux de change vers ${currency}',
			'transaction.form.exchange_to_preferred_in_date' => 'À la date de la transaction',
			'transaction.reversed.title' => 'Transaction inversée',
			'transaction.reversed.title_short' => 'Trans. inverse',
			'transaction.reversed.description_for_expenses' => 'Bien qu\'il s\'agisse d\'une dépense, elle a un montant positif. Ce type de transaction peut être utilisé pour représenter le retour d\'une dépense déjà enregistrée, comme un remboursement ou le paiement d\'une dette.',
			'transaction.reversed.description_for_incomes' => 'Bien qu\'il s\'agisse d\'une recette, elle a un montant négatif. Ce type de transaction peut être utilisé pour annuler ou corriger un revenu enregistré de manière incorrecte, pour refléter un retour ou un remboursement d\'argent ou pour enregistrer le paiement de dettes.',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Statut', other: 'Statuts', ), 
			'transaction.status.display_long' => 'Statut de la transaction',
			'transaction.status.tr_status' => ({required Object status}) => 'Transaction ${status}',
			'transaction.status.none' => 'Sans statut',
			'transaction.status.none_descr' => 'Transaction sans état spécifique',
			'transaction.status.reconciled' => 'Rapprochée',
			'transaction.status.reconciled_descr' => 'Cette transaction a déjà été validée et correspond à une transaction réelle de votre banque',
			'transaction.status.unreconciled' => 'Non rapprochée',
			'transaction.status.unreconciled_descr' => 'Cette transaction n\'a pas encore été validée et n\'apparaît donc pas encore dans vos comptes bancaires réels. Cependant, elle est prise en compte pour le calcul des soldes et des statistiques dans NITIDO',
			'transaction.status.pending' => 'En attente',
			'transaction.status.pending_descr' => 'Cette transaction est en attente et ne sera donc pas prise en compte dans le calcul des soldes et des statistiques',
			'transaction.status.voided' => 'Annulée',
			'transaction.status.voided_descr' => 'Transaction annulée en raison d\'une erreur de paiement ou pour toute autre raison. Elle ne sera pas prise en compte dans le calcul des soldes et des statistiques',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Type de transaction', other: 'Types de transactions', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Recette', other: 'Recettes', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Dépense', other: 'Dépenses', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Virement', other: 'Virements', ), 
			'transfer.display' => 'Virement',
			'transfer.transfers' => 'Virements',
			'transfer.transfer_to' => ({required Object account}) => 'Virement vers ${account}',
			'transfer.create' => 'Nouveau virement',
			'transfer.need_two_accounts_warning_header' => 'Oups !',
			'transfer.need_two_accounts_warning_message' => 'Au moins deux comptes sont nécessaires pour effectuer cette action. Si vous devez ajuster ou modifier le solde actuel de ce compte, cliquez sur le bouton de modification',
			'transfer.form.from' => 'Compte d\'origine',
			'transfer.form.to' => 'Compte de destination',
			'transfer.form.value_in_destiny.title' => 'Montant transféré au compte de destination',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => '${amount} vers le compte cible',
			'recurrent_transactions.title' => 'Transactions récurrentes',
			'recurrent_transactions.title_short' => 'Trans. récurrentes',
			'recurrent_transactions.empty' => 'Il semble que vous n\'ayez pas de transactions récurrentes. Créez une transaction récurrente mensuelle, annuelle ou hebdomadaire et elle apparaîtra ici',
			'recurrent_transactions.total_expense_title' => 'Dépense totale par période',
			'recurrent_transactions.total_expense_descr' => '* Sans tenir compte de la date de début et de fin de chaque récurrence',
			'recurrent_transactions.details.title' => 'Transaction récurrente',
			'recurrent_transactions.details.descr' => 'Les prochains mouvements pour cette transaction sont indiqués ci-dessous. Vous pouvez accepter le premier mouvement ou l\'ignorer',
			'recurrent_transactions.details.last_payment_info' => 'Ce mouvement est le dernier de la règle récurrente, cette règle sera donc automatiquement supprimée lors de la confirmation de cette action',
			'recurrent_transactions.details.delete_header' => 'Supprimer la transaction récurrente',
			'recurrent_transactions.details.delete_message' => 'Cette action est irréversible et n\'affectera pas les transactions que vous avez déjà confirmées/payées',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => 'Retard de ${x} j',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Dans ${n} jour', other: 'Dans ${n} jours', ), 
			'account.details' => 'Détails du compte',
			'account.date' => 'Date d\'ouverture',
			'account.close_date' => 'Date de clôture',
			'account.reopen' => 'Rouvrir le compte',
			'account.reopen_short' => 'Rouvrir',
			'account.reopen_descr' => 'Êtes-vous sûr de vouloir rouvrir ce compte ?',
			'account.balance' => 'Solde du compte',
			'account.n_transactions' => 'Nombre de transactions',
			'account.add_money' => 'Ajouter de l\'argent',
			'account.withdraw_money' => 'Retirer de l\'argent',
			'account.no_accounts' => 'Aucun compte trouvé à afficher ici. Ajoutez un compte en cliquant sur le bouton « + » en bas',
			'account.types.title' => 'Type de compte',
			'account.types.warning' => 'Une fois le type de compte choisi, il ne pourra plus être modifié dans le futur',
			'account.types.normal' => 'Compte normal',
			'account.types.normal_descr' => 'Utile pour enregistrer vos finances du quotidien. C\'est le type de compte le plus courant, il vous permet d\'ajouter des dépenses, des recettes...',
			'account.types.saving' => 'Compte d\'épargne',
			'account.types.saving_descr' => 'Vous ne pourrez y ajouter et y retirer de l\'argent qu\'à partir d\'autres comptes. Parfait pour commencer à économiser',
			'account.form.name' => 'Nom du compte',
			'account.form.name_placeholder' => 'Ex : Compte épargne',
			'account.form.notes' => 'Notes',
			'account.form.notes_placeholder' => 'Saisissez des notes/une description à propos de ce compte',
			'account.form.initial_balance' => 'Solde initial',
			'account.form.current_balance' => 'Solde actuel',
			'account.form.create' => 'Créer le compte',
			'account.form.edit' => 'Modifier le compte',
			'account.form.currency_not_found_warn' => 'Vous n\'avez pas d\'informations sur les taux de change pour cette devise. 1.0 sera utilisé comme taux de change par défaut. Vous pouvez modifier cela dans les paramètres',
			'account.form.already_exists' => 'Un autre compte avec le même nom existe déjà, veuillez en choisir un autre',
			'account.form.tr_before_opening_date' => 'Il existe des transactions sur ce compte avec une date antérieure à la date d\'ouverture',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.delete.warning_header' => 'Supprimer le compte ?',
			'account.delete.warning_text' => 'Cette action supprimera ce compte et toutes ses transactions',
			'account.delete.success' => 'Compte supprimé avec succès',
			'account.close.title' => 'Clôturer le compte',
			'account.close.title_short' => 'Clôturer',
			'account.close.warn' => 'Ce compte n\'apparaîtra plus dans certains listings et vous ne pourrez pas créer de transactions dessus avec une date postérieure à celle spécifiée ci-dessous. Cette action n\'affecte aucune transaction ni aucun solde, et vous pourrez rouvrir ce compte à tout moment.',
			'account.close.should_have_zero_balance' => 'Le solde actuel de ce compte doit être de 0 pour pouvoir le clôturer. Veuillez modifier le compte avant de continuer',
			'account.close.should_have_no_transactions' => 'Ce compte comporte des transactions après la date de clôture spécifiée. Supprimez-les ou modifiez la date de clôture du compte avant de continuer',
			'account.close.success' => 'Compte clôturé avec succès',
			'account.close.unarchive_succes' => 'Compte rouvert avec succès',
			'account.select.one' => 'Sélectionnez un compte',
			'account.select.all' => 'Tous les comptes',
			'account.select.multiple' => 'Sélectionnez des comptes',
			'currencies.currency_converter' => 'Convertisseur de devises',
			'currencies.currency' => 'Devise',
			'currencies.currency_settings' => 'Paramètres de devise',
			'currencies.currency_manager' => 'Gestionnaire de devises',
			'currencies.currency_manager_descr' => 'Configurez votre devise et ses taux de change avec les autres',
			'currencies.preferred_currency' => 'Devise de base/préférée',
			'currencies.tap_to_change_preferred_currency' => 'Appuyez pour modifier',
			'currencies.change_preferred_currency_title' => 'Changer la devise préférée',
			'currencies.change_preferred_currency_msg' => 'Toutes les statistiques et budgets seront affichés dans cette devise à partir de maintenant. Les comptes et transactions conserveront la devise qu\'ils avaient. Voulez-vous continuer ?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'La devise ne peut pas être identique à la devise de l\'utilisateur',
			'currencies.exchange_rate_form.override_existing_warn' => 'Un taux de change pour cette devise à cette date existe déjà. Si vous continuez, le précédent sera écrasé',
			'currencies.exchange_rate_form.specify_a_currency' => 'Veuillez spécifier une devise',
			'currencies.exchange_rate_form.add' => 'Ajouter un taux de change',
			'currencies.exchange_rate_form.add_success' => 'Taux de change ajouté avec succès',
			'currencies.exchange_rate_form.edit' => 'Modifier le taux de change',
			'currencies.exchange_rate_form.edit_success' => 'Taux de change modifié avec succès',
			'currencies.exchange_rate_form.remove_all' => 'Supprimer tous les taux de change',
			'currencies.exchange_rate_form.remove_all_warning' => 'Cette action est irréversible et supprimera tous les taux de change de cette devise',
			'currencies.types.display' => 'Type de devise',
			'currencies.types.fiat' => 'DÉCRET',
			'currencies.types.crypto' => 'Crypto-monnaie',
			'currencies.types.other' => 'Autre',
			'currencies.currency_form.name' => 'Nom d\'affichage',
			'currencies.currency_form.code' => 'Code de devise',
			'currencies.currency_form.symbol' => 'Symbole',
			'currencies.currency_form.decimal_digits' => 'Chiffres décimaux',
			'currencies.currency_form.create' => 'Créer une devise',
			'currencies.currency_form.create_success' => 'Devise créée avec succès',
			'currencies.currency_form.edit' => 'Modifier la devise',
			'currencies.currency_form.edit_success' => 'Devise modifiée avec succès',
			'currencies.currency_form.delete' => 'Supprimer la devise',
			'currencies.currency_form.delete_success' => 'Devise supprimée avec succès',
			'currencies.currency_form.already_exists' => 'Une devise avec ce code existe déjà. Vous voudrez peut-être le modifier',
			'currencies.delete_all_success' => 'Taux de change supprimés avec succès',
			'currencies.historical' => 'Taux historiques',
			'currencies.historical_empty' => 'Aucun taux de change historique trouvé pour cette devise',
			'currencies.exchange_rate' => 'Taux de change',
			'currencies.exchange_rates' => 'Taux de change',
			'currencies.min_exchange_rate' => 'Taux de change minimum',
			'currencies.max_exchange_rate' => 'Taux de change maximum',
			'currencies.empty' => 'Ajoutez ici des taux de change pour que, si vous avez des comptes dans d\'autres devises que votre devise de base, nos graphiques soient plus précis',
			'currencies.select_a_currency' => 'Sélectionnez une devise',
			'currencies.search' => 'Rechercher par nom ou par code de devise',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Tag', other: 'Tags', ), 
			'tags.form.name' => 'Nom du tag',
			'tags.form.description' => 'Description',
			'tags.select.title' => 'Sélectionnez des tags',
			'tags.select.all' => 'Tous les tags',
			'tags.empty_list' => 'Vous n\'avez encore créé aucun tag. Les tags et catégories sont un excellent moyen de catégoriser vos mouvements',
			'tags.without_tags' => 'Sans tag',
			'tags.add' => 'Ajouter un tag',
			'tags.create' => 'Créer une étiquette',
			'tags.create_success' => 'Étiquette créée avec succès',
			'tags.already_exists' => 'Ce nom de tag existe déjà. Vous voulez peut-être le modifier',
			'tags.edit' => 'Modifier le tag',
			'tags.edit_success' => 'Tag modifié avec succès',
			'tags.delete_success' => 'Tag supprimé avec succès',
			'tags.delete_warning_header' => 'Supprimer le tag ?',
			'tags.delete_warning_message' => 'Cette action ne supprimera pas les transactions qui ont ce tag.',
			'categories.unknown' => 'Catégorie inconnue',
			'categories.create' => 'Créer une catégorie',
			'categories.create_success' => 'Catégorie créée avec succès',
			'categories.new_category' => 'Nouvelle catégorie',
			'categories.already_exists' => 'Le nom de cette catégorie existe déjà. Vous voulez peut-être la modifier',
			'categories.edit' => 'Modifier la catégorie',
			'categories.edit_success' => 'Catégorie modifiée avec succès',
			'categories.name' => 'Nom de la catégorie',
			'categories.type' => 'Type de catégorie',
			'categories.both_types' => 'Les deux types',
			'categories.subcategories' => 'Sous-catégories',
			'categories.subcategories_add' => 'Ajouter une sous-catégorie',
			'categories.make_parent' => 'Transformer en catégorie',
			'categories.make_child' => 'Transformer en sous-catégorie',
			'categories.make_child_warning1' => ({required Object destiny}) => 'Cette catégorie et ses sous-catégories deviendront des sous-catégories de <b>${destiny}</b>.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'Leurs transactions <b>(${x})</b> seront déplacées vers les nouvelles sous-catégories créées dans la catégorie <b>${destiny}</b>.',
			'categories.make_child_success' => 'Sous-catégories créées avec succès',
			'categories.merge' => 'Fusionner avec une autre catégorie',
			'categories.merge_warning1' => ({required Object x, required Object from, required Object destiny}) => 'Toutes les transactions (${x}) associées à la catégorie <b>${from}</b> seront déplacées vers la catégorie <b>${destiny}</b>',
			'categories.merge_warning2' => ({required Object from}) => 'La catégorie <b>${from}</b> sera définitivement supprimée.',
			'categories.merge_success' => 'Catégorie fusionnée avec succès',
			'categories.delete_success' => 'Catégorie supprimée avec succès',
			'categories.delete_warning_header' => 'Supprimer la catégorie ?',
			'categories.delete_warning_message' => ({required Object x}) => 'Cette action supprimera définitivement toutes les transactions <b>(${x})</b> liées à cette catégorie.',
			'categories.select.title' => 'Sélectionner des catégories',
			'categories.select.select_one' => 'Sélectionner une catégorie',
			'categories.select.select_subcategory' => 'Choisir une sous-catégorie',
			'categories.select.without_subcategory' => 'Sans sous-catégorie',
			'categories.select.all' => 'Toutes les catégories',
			'categories.select.all_short' => 'Toutes',
			'budgets.title' => 'Budgets',
			'budgets.status' => 'Statut budgétaire',
			'budgets.repeated' => 'Récurrents',
			'budgets.one_time' => 'Une fois',
			'budgets.actives' => 'Actifs',
			'budgets.from_budgeted' => 'restant sur ',
			'budgets.days_left' => 'jours restants',
			'budgets.days_to_start' => 'jours avant le début',
			'budgets.since_expiration' => 'jours depuis l\'expiration',
			'budgets.no_budgets' => 'Il ne semble pas y avoir de budgets à afficher dans cette section. Commencez par créer un budget en cliquant sur le bouton ci-dessous',
			'budgets.delete' => 'Supprimer le budget',
			'budgets.delete_warning' => 'Cette action est irréversible. Les catégories et transactions faisant référence à ce budget ne seront pas supprimées',
			'budgets.form.title' => 'Ajouter un budget',
			'budgets.form.name' => 'Nom du budget',
			'budgets.form.value' => 'Montant limite',
			'budgets.form.create' => 'Ajouter un budget',
			'budgets.form.create_success' => 'Budget créé avec succès',
			'budgets.form.edit' => 'Modifier le budget',
			'budgets.form.edit_success' => 'Budget modifié avec succès',
			'budgets.form.negative_warn' => 'Les budgets ne peuvent pas avoir un montant négatif',
			'budgets.details.title' => 'Détails du budget',
			'budgets.details.statistics' => 'Statistiques',
			'budgets.details.budget_value' => 'Budgeté',
			'budgets.details.expend_evolution' => 'Évolution des dépenses',
			'budgets.details.no_transactions' => 'Il semble que vous n\'ayez pas encore fait de dépenses liées à ce budget',
			'budgets.target_timeline_statuses.active' => 'Budget actif',
			'budgets.target_timeline_statuses.past' => 'Budget terminé',
			'budgets.target_timeline_statuses.future' => 'Budget futur',
			'budgets.progress.labels.active_on_track' => 'En bonne voie',
			'budgets.progress.labels.active_overspending' => 'Dépenses excessives',
			'budgets.progress.labels.active_indeterminate' => 'Actif',
			'budgets.progress.labels.success' => 'Atteint',
			'budgets.progress.labels.fail' => 'Budget dépassé',
			'budgets.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Vous pouvez dépenser ${dailyAmount} par jour pour les ${remainingDays} jours restants',
			'budgets.progress.description.active_overspending' => ({required Object dailyAmount, required Object remainingDays}) => 'Pour revenir sur la bonne voie, vous devriez limiter vos dépenses à ${dailyAmount} par jour pour les ${remainingDays} jours restants',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'Il vous reste ${amount} à dépenser.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'Vous avez déjà dépassé votre limite budgétaire de ${amount}. Si vous ne trouvez aucun revenu pour ce budget, vous devriez arrêter de dépenser pour le reste de sa période',
			'budgets.progress.description.success' => 'Bon travail ! Ce budget est terminé avec succès. Continuez à créer des budgets pour gérer vos dépenses',
			'budgets.progress.description.fail' => ({required Object amount}) => 'Vous avez dépassé le budget de ${amount}. Essayez d\'être plus prudent la prochaine fois !',
			'goals.title' => 'Objectifs',
			'goals.status' => 'Statut de l\'objectif',
			'goals.type.display' => 'Type d\'objectif',
			'goals.type.income.title' => 'Objectif d\'épargne',
			'goals.type.income.descr' => 'Idéal pour économiser de l\'argent. Vous réussissez lorsque le solde dépasse votre objectif.',
			'goals.type.expense.title' => 'Objectif de dépense',
			'goals.type.expense.descr' => 'Suivez combien vous dépensez et visez à atteindre un montant cible. Fonctionne bien pour les dons...',
			'goals.empty_title' => 'Aucun objectif trouvé',
			'goals.empty_description' => 'Créez un nouvel objectif pour commencer à suivre vos économies !',
			'goals.delete' => 'Supprimer l\'objectif',
			'goals.delete_warning' => 'Cette action est irréversible. Les catégories et transactions liées à cet objectif ne seront pas supprimées',
			'goals.form.new_title' => 'Nouvel objectif',
			'goals.form.edit_title' => 'Modifier l\'objectif',
			'goals.form.target_amount' => 'Montant cible',
			'goals.form.initial_amount' => 'Montant initial',
			'goals.form.name' => 'Nom',
			'goals.form.name_hint' => 'Mon objectif d\'épargne',
			'goals.form.create_success' => 'Objectif créé avec succès',
			'goals.form.edit_success' => 'Objectif modifié avec succès',
			'goals.form.negative_warn' => 'Le montant de l\'objectif ne peut pas être négatif',
			'goals.details.title' => 'Détails de l\'objectif',
			'goals.details.statistics' => 'Statistiques',
			'goals.details.goal_value' => 'Valeur cible',
			'goals.details.evolution' => 'Évolution',
			'goals.details.no_transactions' => 'Il semble que vous n\'ayez effectué aucune transaction liée à cet objectif',
			'goals.target_timeline_statuses.active' => 'Objectif actif',
			'goals.target_timeline_statuses.past' => 'Objectif terminé',
			'goals.target_timeline_statuses.future' => 'Objectif futur',
			'goals.progress.labels.active_on_track' => 'En bonne voie',
			'goals.progress.labels.active_behind_schedule' => 'En retard',
			_ => null,
		} ?? switch (path) {
			'goals.progress.labels.active_indeterminate' => 'Actif',
			'goals.progress.labels.success' => 'Objectif atteint',
			'goals.progress.labels.fail' => 'Objectif raté',
			'goals.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Vous êtes en bonne voie pour atteindre votre objectif ! Vous devez économiser ${dailyAmount} par jour pendant les ${remainingDays} jours.',
			'goals.progress.description.active_behind_schedule' => ({required Object dailyAmount, required Object remainingDays}) => 'Vous êtes en retard. Vous devez économiser ${dailyAmount} par jour pour atteindre votre objectif dans ${remainingDays} jours.',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'Il vous en faut ${amount} supplémentaires pour atteindre votre objectif.',
			'goals.progress.description.success' => 'Félicitations! Vous avez atteint votre objectif.',
			'goals.progress.description.fail' => ({required Object amount}) => 'Vous avez raté votre objectif de ${amount}.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Debt', other: 'Debts', ), 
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
			'target_timeline_statuses.active' => 'Actif',
			'target_timeline_statuses.past' => 'Terminé',
			'target_timeline_statuses.future' => 'Futur',
			'backup.no_file_selected' => 'Aucun fichier sélectionné',
			'backup.no_directory_selected' => 'Aucun dossier sélectionné',
			'backup.export.title' => 'Exporter vos données',
			'backup.export.title_short' => 'Exporter',
			'backup.export.type_of_export' => 'Type d\'export',
			'backup.export.other_options' => 'Options',
			'backup.export.all' => 'Sauvegarde complète',
			'backup.export.all_descr' => 'Exportez toutes vos données (comptes, transactions, budgets, paramètres...). Importez-les à nouveau à tout moment pour ne rien perdre.',
			'backup.export.transactions' => 'Sauvegarde des transactions',
			'backup.export.transactions_descr' => 'Exportez vos transactions en CSV pour pouvoir les analyser plus facilement dans d\'autres programmes ou applications.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '1 transaction à exporter', other: '${n} transactions à exporter', ), 
			'backup.export.description' => 'Téléchargez vos données dans différents formats',
			'backup.export.send_file' => 'Envoyer le fichier',
			'backup.export.see_folder' => 'Voir le dossier',
			'backup.export.success' => ({required Object x}) => 'Fichier enregistré avec succès dans ${x}',
			'backup.export.error' => 'Erreur lors du téléchargement du fichier. Veuillez contacter le développeur via ramsesdb.dev@gmail.com',
			'backup.import.title' => 'Importer vos données',
			'backup.import.title_short' => 'Importer',
			'backup.import.restore_backup' => 'Restaurer une sauvegarde',
			'backup.import.restore_backup_descr' => 'Importez une base de données NITIDO préalablement sauvegardée. Cette action remplacera toutes les données actuelles de l\'application par les nouvelles données',
			'backup.import.restore_backup_warn_description' => 'Lors de l\'import d\'une nouvelle base de données, vous perdrez toutes les données actuellement enregistrées dans l\'application. Il est recommandé de réaliser une sauvegarde avant de continuer. N\'importez ici aucun fichier dont vous ne connaissez pas l\'origine ; importez uniquement des fichiers que vous avez préalablement téléchargés depuis NITIDO',
			'backup.import.restore_backup_warn_title' => 'Écraser toutes les données',
			'backup.import.select_other_file' => 'Sélectionner un autre fichier',
			'backup.import.tap_to_select_file' => 'Touchez pour sélectionner un fichier',
			'backup.import.manual_import.title' => 'Import manuel',
			'backup.import.manual_import.descr' => 'Importez des transactions depuis un fichier .csv manuellement',
			'backup.import.manual_import.default_account' => 'Compte par défaut',
			'backup.import.manual_import.remove_default_account' => 'Supprimer le compte par défaut',
			'backup.import.manual_import.default_category' => 'Catégorie par défaut',
			'backup.import.manual_import.select_a_column' => 'Sélectionnez une colonne du .csv',
			'backup.import.manual_import.steps.0' => 'Sélectionnez votre fichier',
			'backup.import.manual_import.steps.1' => 'Colonne pour le montant',
			'backup.import.manual_import.steps.2' => 'Colonne pour le compte',
			'backup.import.manual_import.steps.3' => 'Colonne pour la catégorie',
			'backup.import.manual_import.steps.4' => 'Colonne pour la date',
			'backup.import.manual_import.steps.5' => 'autres colonnes',
			'backup.import.manual_import.steps_descr.0' => 'Sélectionnez un fichier .csv depuis votre appareil. Assurez-vous qu\'il possède une première ligne décrivant le nom de chaque colonne',
			'backup.import.manual_import.steps_descr.1' => 'Sélectionnez la colonne où la valeur de chaque transaction est spécifiée. Utilisez des valeurs négatives pour les dépenses et positives pour les recettes. Utilisez un point comme séparateur décimal',
			'backup.import.manual_import.steps_descr.2' => 'Sélectionnez la colonne où est spécifié le compte auquel appartient chaque transaction. Vous pouvez également sélectionner un compte par défaut au cas où nous ne pourrions pas trouver le compte souhaité. Si aucun compte par défaut n\'est spécifié, nous en créerons un avec le même nom',
			'backup.import.manual_import.steps_descr.3' => 'Indiquez la colonne où se trouve le nom de la catégorie de la transaction. Vous devez spécifier une catégorie par défaut pour que nous l\'assignions aux transactions si la catégorie ne peut pas être trouvée',
			'backup.import.manual_import.steps_descr.4' => 'Sélectionnez la colonne où la date de chaque transaction est spécifiée. Si elle n\'est pas indiquée, les transactions seront créées avec la date actuelle',
			'backup.import.manual_import.steps_descr.5' => 'Indiquez les colonnes pour les autres attributs optionnels de la transaction',
			'backup.import.manual_import.success' => ({required Object x}) => '${x} transactions importées avec succès',
			'backup.import.success' => 'Import réalisé avec succès',
			'backup.import.error' => 'Erreur lors de l\'import du fichier. Veuillez contacter le développeur via ramsesdb.dev@gmail.com',
			'backup.about.title' => 'Informations sur votre base de données',
			'backup.about.create_date' => 'Date de création',
			'backup.about.modify_date' => 'Dernière modification',
			'backup.about.last_backup' => 'Dernière sauvegarde',
			'backup.about.size' => 'Taille',
			'settings.title_long' => 'Paramètres et Personnalisation',
			'settings.title_short' => 'Paramètres',
			'settings.description' => 'Thème, Langue, Données et plus',
			'settings.edit_profile' => 'Modifier le profil',
			'settings.general.menu_title' => 'Paramètres généraux',
			'settings.general.menu_descr' => 'Langue, confidentialité et plus',
			'settings.general.show_all_decimals' => 'Afficher toutes les décimales',
			'settings.general.show_all_decimals_descr' => 'Afficher toutes les décimales même s\'il y a des zéros à la fin',
			'settings.general.language.section' => 'Langue et textes',
			'settings.general.language.title' => 'Langue de l\'application',
			'settings.general.language.descr' => 'Langue dans laquelle les textes seront affichés dans l\'application',
			'settings.general.language.help' => 'Si vous souhaitez contribuer aux traductions de cette application, vous pouvez consulter <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>notre guide</a>',
			'settings.general.locale.title' => 'Région',
			'settings.general.locale.auto' => 'Système',
			'settings.general.locale.descr' => 'Définissez le format à utiliser pour les dates, les nombres...',
			'settings.general.locale.warn' => 'Lors du changement de région, l\'application va se mettre à jour',
			'settings.general.locale.first_day_of_week' => 'Premier jour de la semaine',
			'settings.security.title' => 'Sécurité',
			'settings.security.private_mode_at_launch' => 'Mode privé au démarrage',
			'settings.security.private_mode_at_launch_descr' => 'Lancer l\'application en mode privé par défaut',
			'settings.security.private_mode' => 'Mode privé',
			'settings.security.private_mode_descr' => 'Masquer toutes les valeurs monétaires',
			'settings.security.private_mode_activated' => 'Mode privé activé',
			'settings.security.private_mode_deactivated' => 'Mode privé désactivé',
			'settings.security.biometric.title' => 'Use fingerprint/biometrics',
			'settings.security.biometric.descr' => 'Require authentication when opening the app',
			'settings.security.biometric.section_title' => 'Verrouillage biométrique',
			'settings.transactions.menu_title' => 'Transactions',
			'settings.transactions.menu_descr' => 'Configurer le comportement de vos transactions',
			'settings.transactions.title' => 'Paramètres des transactions',
			'settings.transactions.style.title' => 'Style de transaction',
			'settings.transactions.style.subtitle' => 'Configurer l\'apparence des transactions dans les listes',
			'settings.transactions.style.show_tags' => 'Afficher Étiquettes',
			'settings.transactions.style.show_time' => 'Afficher Heure',
			'settings.transactions.swipe_actions.title' => 'Actions de balayage',
			'settings.transactions.swipe_actions.choose_description' => 'Choisissez l\'action qui sera déclenchée lorsque vous balayez un élément de transaction dans la liste dans cette direction',
			'settings.transactions.swipe_actions.swipe_left' => 'Balayage vers la gauche',
			'settings.transactions.swipe_actions.swipe_right' => 'Balayage vers la droite',
			'settings.transactions.swipe_actions.none' => 'Aucune action',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Basculer rapprochée',
			'settings.transactions.swipe_actions.toggle_pending' => 'Basculer en attente',
			'settings.transactions.swipe_actions.toggle_voided' => 'Basculer annulée',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Basculer non rapprochée',
			'settings.transactions.swipe_actions.remove_status' => 'Supprimer le statut',
			'settings.transactions.default_values.title' => 'Valeurs par défaut du formulaire',
			'settings.transactions.default_values.page_title' => 'Nouvelle transaction : Valeurs par défaut',
			'settings.transactions.default_values.reuse_last_transaction' => 'Réutiliser les valeurs de la dernière transaction',
			'settings.transactions.default_values.reuse_last_transaction_descr' => 'Remplir automatiquement le formulaire avec certaines valeurs de la dernière transaction créée',
			'settings.transactions.default_values.fields_to_reuse' => 'Champs à réutiliser',
			'settings.transactions.default_values.reuse_last_values_modal_descr' => 'Sélectionnez les champs qui doivent être pré-remplis avec les valeurs de la dernière transaction créée.',
			'settings.transactions.default_values.default_values_separator' => 'Valeurs par défaut',
			'settings.transactions.default_values.default_category' => 'Catégorie par défaut',
			'settings.transactions.default_values.default_status' => 'Statut par défaut',
			'settings.transactions.default_values.default_tags' => 'Étiquettes par défaut',
			'settings.transactions.default_values.no_tags_selected' => 'Aucune étiquette sélectionnée',
			'settings.transactions.default_type.title' => 'Type par défaut',
			'settings.transactions.default_type.modal_title' => 'Sélectionner le type par défaut',
			'settings.auto_import.menu_title' => 'Importation automatique bancaire',
			'settings.appearance.menu_title' => 'Thème et style',
			'settings.appearance.menu_descr' => 'Sélection du thème, couleurs et autres éléments liés à l\'apparence de l\'application',
			'settings.appearance.theme_and_colors' => 'Thème et couleurs',
			'settings.appearance.theme.title' => 'Thème',
			'settings.appearance.theme.auto' => 'Système',
			'settings.appearance.theme.light' => 'Clair',
			'settings.appearance.theme.dark' => 'Sombre',
			'settings.appearance.amoled_mode' => 'Mode AMOLED',
			'settings.appearance.amoled_mode_descr' => 'Utiliser un fond noir pur lorsque c\'est possible. Cela aidera légèrement la batterie des appareils avec écran AMOLED',
			'settings.appearance.dynamic_colors' => 'Couleurs dynamiques',
			'settings.appearance.dynamic_colors_descr' => 'Utiliser la couleur d\'accent de votre système lorsque c\'est possible',
			'settings.appearance.accent_color' => 'Couleur d\'accent',
			'settings.appearance.accent_color_descr' => 'Choisissez la couleur que l\'application utilisera pour mettre en évidence certaines parties de l\'interface',
			'settings.appearance.text' => 'Texte',
			'settings.appearance.font' => 'Police',
			'settings.appearance.font_platform' => 'Plateforme',
			'more.title' => 'Plus',
			'more.title_long' => 'Plus d\'actions',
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
			'more.account.firebase_sync' => 'Synchronisation Firebase',
			'more.theme.title' => 'Theme',
			'more.theme.system' => 'System',
			'more.theme.light' => 'Light',
			'more.theme.dark' => 'Dark',
			'more.theme.amoled' => 'AMOLED mode',
			'more.theme.more_options' => 'More appearance options',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Set up your financial assistant',
			'more.ai.active_with' => 'Active · {provider}',
			'more.data.display' => 'Données',
			'more.data.display_descr' => 'Exportez et importez vos données pour ne rien perdre',
			'more.data.delete_all' => 'Supprimer mes données',
			'more.data.delete_all_header1' => 'Stop là padawan ⚠️⚠️',
			'more.data.delete_all_message1' => 'Êtes-vous sûr de vouloir continuer ? Toutes vos données seront définitivement supprimées et ne pourront pas être récupérées',
			'more.data.delete_all_header2' => 'Une dernière étape ⚠️⚠️',
			'more.data.delete_all_message2' => 'En supprimant un compte vous supprimerez toutes vos données personnelles enregistrées. Vos comptes, transactions, budgets et catégories seront supprimés et ne pourront pas être récupérés. Êtes-vous d\'accord ?',
			'more.about_us.display' => 'Informations sur l\'application',
			'more.about_us.description' => 'Trouvez les conditions de NITIDO, des informations importantes, et connectez-vous en signalant des bugs ou en partageant des idées',
			'more.about_us.legal.display' => 'Informations légales',
			'more.about_us.legal.privacy' => 'Politique de confidentialité',
			'more.about_us.legal.terms' => 'Conditions d\'utilisation',
			'more.about_us.legal.licenses' => 'Licences',
			'more.about_us.project.display' => 'Projet',
			'more.about_us.project.contributors' => 'Collaborateurs',
			'more.about_us.project.contributors_descr' => 'Tous les développeurs qui ont fait grandir NITIDO',
			'more.about_us.project.contact' => 'Contactez-nous',
			'more.help_us.display' => 'Aidez-nous',
			'more.help_us.description' => 'Découvrez comment vous pouvez aider NITIDO à devenir toujours meilleur',
			'more.help_us.rate_us' => 'Notez-nous',
			'more.help_us.rate_us_descr' => 'Toutes les notes sont les bienvenues !',
			'more.help_us.share' => 'Partager NITIDO',
			'more.help_us.share_descr' => 'Partagez notre application avec vos amis et votre famille',
			'more.help_us.share_text' => 'NITIDO ! La meilleure application de finances personnelles. Téléchargez-la ici',
			'more.help_us.thanks' => 'Merci !',
			'more.help_us.thanks_long' => 'Vos contributions à NITIDO et aux autres projets open source, grandes ou petites, rendent possibles de super projets comme celui-ci. Merci de prendre le temps de contribuer.',
			'more.help_us.report' => 'Signaler des bugs, laisser des suggestions...',
			_ => null,
		};
	}
}
