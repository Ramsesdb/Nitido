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
class TranslationsTr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsTr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.tr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <tr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsTr _root = this; // ignore: unused_field

	@override 
	TranslationsTr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsTr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$ui_actions$tr ui_actions = _Translations$ui_actions$tr._(_root);
	@override late final _Translations$general$tr general = _Translations$general$tr._(_root);
	@override late final _Translations$home$tr home = _Translations$home$tr._(_root);
	@override late final _Translations$financial_health$tr financial_health = _Translations$financial_health$tr._(_root);
	@override late final _Translations$stats$tr stats = _Translations$stats$tr._(_root);
	@override late final _Translations$icon_selector$tr icon_selector = _Translations$icon_selector$tr._(_root);
	@override late final _Translations$transaction$tr transaction = _Translations$transaction$tr._(_root);
	@override late final _Translations$transfer$tr transfer = _Translations$transfer$tr._(_root);
	@override late final _Translations$recurrent_transactions$tr recurrent_transactions = _Translations$recurrent_transactions$tr._(_root);
	@override late final _Translations$account$tr account = _Translations$account$tr._(_root);
	@override late final _Translations$currencies$tr currencies = _Translations$currencies$tr._(_root);
	@override late final _Translations$tags$tr tags = _Translations$tags$tr._(_root);
	@override late final _Translations$categories$tr categories = _Translations$categories$tr._(_root);
	@override late final _Translations$budgets$tr budgets = _Translations$budgets$tr._(_root);
	@override late final _Translations$goals$tr goals = _Translations$goals$tr._(_root);
	@override late final _Translations$debts$tr debts = _Translations$debts$tr._(_root);
	@override late final _Translations$target_timeline_statuses$tr target_timeline_statuses = _Translations$target_timeline_statuses$tr._(_root);
	@override late final _Translations$backup$tr backup = _Translations$backup$tr._(_root);
	@override late final _Translations$settings$tr settings = _Translations$settings$tr._(_root);
	@override late final _Translations$more$tr more = _Translations$more$tr._(_root);
}

// Path: ui_actions
class _Translations$ui_actions$tr extends Translations$ui_actions$en {
	_Translations$ui_actions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'İptal';
	@override String get confirm => 'Onayla';
	@override String get continue_text => 'Devam Et';
	@override String get save => 'Kaydet';
	@override String get save_changes => 'Değişiklikleri Kaydet';
	@override String get close_and_save => 'Kaydet ve Kapat';
	@override String get add => 'Ekle';
	@override String get edit => 'Düzenle';
	@override String get delete => 'Sil';
	@override String get see_more => 'Daha Fazla Gör';
	@override String get select_all => 'Tümünü Seç';
	@override String get deselect_all => 'Tüm Seçimi Kaldır';
	@override String get select => 'Seç';
	@override String get search => 'Ara';
	@override String get filter => 'Filtrele';
	@override String get reset => 'Sıfırla';
	@override String get submit => 'Gönder';
	@override String get next => 'Sonraki';
	@override String get previous => 'Önceki';
	@override String get back => 'Geri';
	@override String get reload => 'Yenile';
	@override String get view => 'Görüntüle';
	@override String get download => 'İndir';
	@override String get upload => 'Yükle';
	@override String get retry => 'Tekrar Dene';
	@override String get copy => 'Kopyala';
	@override String get paste => 'Yapıştır';
	@override String get undo => 'Geri Al';
	@override String get redo => 'İleri Al';
	@override String get open => 'Aç';
	@override String get close => 'Kapat';
	@override String get apply => 'Uygula';
	@override String get discard => 'Vazgeç';
	@override String get refresh => 'Yenile';
	@override String get share => 'Paylaş';
}

// Path: general
class _Translations$general$tr extends Translations$general$en {
	_Translations$general$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get or => 'veya';
	@override String get understood => 'Anlaşıldı';
	@override String get unspecified => 'Belirtilmemiş';
	@override String get quick_actions => 'Hızlı İşlemler';
	@override String get details => 'Detaylar';
	@override String get balance => 'Bakiye';
	@override String get account => 'Hesap';
	@override String get accounts => 'Hesaplar';
	@override String get categories => 'Kategoriler';
	@override String get category => 'Kategori';
	@override String get today => 'Bugün';
	@override String get yesterday => 'Dün';
	@override String get filters => 'Filtreler';
	@override String get empty_warn => 'Ups! Burası çok boş';
	@override String get search_no_results => 'Arama kriterlerinizle eşleşen öğe yok';
	@override String get insufficient_data => 'Yetersiz veri';
	@override String get show_more_fields => 'Daha fazla alan göster';
	@override String get show_less_fields => 'Daha az alan göster';
	@override String get tap_to_search => 'Aramak için dokunun';
	@override String get delete_success => 'Öğe başarıyla silindi';
	@override late final _Translations$general$leave_without_saving$tr leave_without_saving = _Translations$general$leave_without_saving$tr._(_root);
	@override late final _Translations$general$clipboard$tr clipboard = _Translations$general$clipboard$tr._(_root);
	@override late final _Translations$general$time$tr time = _Translations$general$time$tr._(_root);
	@override late final _Translations$general$transaction_order$tr transaction_order = _Translations$general$transaction_order$tr._(_root);
	@override late final _Translations$general$validations$tr validations = _Translations$general$validations$tr._(_root);
}

// Path: home
class _Translations$home$tr extends Translations$home$en {
	_Translations$home$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Gösterge Paneli';
	@override String get filter_transactions => 'İşlemleri filtrele';
	@override String get hello_day => 'Günaydın,';
	@override String get hello_night => 'İyi geceler,';
	@override String get thanks_for_trusting => 'Bize güvendiğiniz için teşekkürler ❤️';
	@override String get total_balance => 'Toplam bakiye';
	@override String get my_accounts => 'Hesaplarım';
	@override String get active_accounts => 'Aktif hesaplar';
	@override String get no_accounts => 'Henüz hesap oluşturulmadı';
	@override String get no_accounts_descr => 'NITIDO\'in tüm sihrini kullanmaya başlayın. İşlem eklemeye başlamak için en az bir hesap oluşturun';
	@override String get last_transactions => 'Son işlemler';
	@override String get should_create_account_header => 'Ups!';
	@override String get should_create_account_message => 'İşlem oluşturmaya başlamadan önce en az bir arşivlenmemiş hesabınız olmalıdır';
}

// Path: financial_health
class _Translations$financial_health$tr extends Translations$financial_health$en {
	_Translations$financial_health$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Finansal sağlık';
	@override late final _Translations$financial_health$review$tr review = _Translations$financial_health$review$tr._(_root);
	@override late final _Translations$financial_health$months_without_income$tr months_without_income = _Translations$financial_health$months_without_income$tr._(_root);
	@override late final _Translations$financial_health$savings_percentage$tr savings_percentage = _Translations$financial_health$savings_percentage$tr._(_root);
}

// Path: stats
class _Translations$stats$tr extends Translations$stats$en {
	_Translations$stats$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'İstatistikler';
	@override String get balance => 'Bakiye';
	@override String get final_balance => 'Son bakiye';
	@override String get balance_by_account => 'Hesaplara göre bakiye';
	@override String get balance_by_account_subtitle => 'Paramın çoğunu nerede tutuyorum?';
	@override String get balance_by_currency => 'Para birimine göre bakiye';
	@override String get balance_by_currency_subtitle => 'Yabancı para biriminde ne kadar param var?';
	@override String get balance_evolution => 'Bakiye trendi';
	@override String get balance_evolution_subtitle => 'Eskisinden daha çok param var mı?';
	@override String get compared_to_previous_period => 'Önceki döneme göre';
	@override String get cash_flow => 'Nakit akışı';
	@override String get cash_flow_subtitle => 'Kazandığımdan daha az mı harcıyorum?';
	@override String get by_periods => 'Dönemlere göre';
	@override String get by_categories => 'Kategorilere göre';
	@override String get by_tags => 'Etiketlere göre';
	@override String get distribution => 'Dağıtım';
	@override String get finance_health_resume => 'Özet';
	@override String get finance_health_breakdown => 'Detaylı Analiz';
}

// Path: icon_selector
class _Translations$icon_selector$tr extends Translations$icon_selector$en {
	_Translations$icon_selector$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'İsim:';
	@override String get icon => 'İkon';
	@override String get color => 'Renk';
	@override String get select_icon => 'Bir ikon seçin';
	@override String get select_color => 'Bir renk seçin';
	@override String get custom_color => 'Özel renk';
	@override String get current_color_selection => 'Mevcut seçim';
	@override String get select_account_icon => 'Hesabınızı tanımlayın';
	@override String get select_category_icon => 'Kategorinizi tanımlayın';
	@override late final _Translations$icon_selector$scopes$tr scopes = _Translations$icon_selector$scopes$tr._(_root);
}

// Path: transaction
class _Translations$transaction$tr extends Translations$transaction$en {
	_Translations$transaction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'İşlem',
		other: 'İşlemler',
	);
	@override String get select => 'Select a transaction';
	@override String get create => 'Yeni işlem';
	@override String get new_income => 'Yeni gelir';
	@override String get new_expense => 'Yeni gider';
	@override String get new_success => 'İşlem başarıyla oluşturuldu';
	@override String get edit => 'İşlemi düzenle';
	@override String get edit_success => 'İşlem başarıyla düzenlendi';
	@override String get edit_multiple => 'İşlemleri düzenle';
	@override String edit_multiple_success({required Object x}) => '${x} işlem başarıyla düzenlendi';
	@override String get duplicate => 'İşlemi kopyala';
	@override String get duplicate_short => 'Kopyala';
	@override String get duplicate_warning_message => 'Aynısı olan bir işlem bu tarih ile oluşturulacaktır, devam etmek istiyor musunuz?';
	@override String get duplicate_success => 'İşlem başarıyla kopyalandı';
	@override String get delete => 'İşlemi sil';
	@override String get delete_warning_message => 'Bu eylem geri alınamaz. Hesaplarınızın mevcut bakiyesi ve tüm istatistikleriniz yeniden hesaplanacaktır';
	@override String get delete_success => 'İşlem başarıyla silindi';
	@override String get delete_multiple => 'İşlemleri sil';
	@override String delete_multiple_warning_message({required Object x}) => 'Bu eylem geri alınamaz ve ${x} işlem silinecektir. Hesaplarınızın mevcut bakiyesi ve tüm istatistikleriniz yeniden hesaplanacaktır';
	@override String delete_multiple_success({required Object x}) => '${x} işlem başarıyla silindi';
	@override String get details => 'Hareket detayları';
	@override late final _Translations$transaction$next_payments$tr next_payments = _Translations$transaction$next_payments$tr._(_root);
	@override late final _Translations$transaction$list$tr list = _Translations$transaction$list$tr._(_root);
	@override late final _Translations$transaction$filters$tr filters = _Translations$transaction$filters$tr._(_root);
	@override late final _Translations$transaction$form$tr form = _Translations$transaction$form$tr._(_root);
	@override late final _Translations$transaction$reversed$tr reversed = _Translations$transaction$reversed$tr._(_root);
	@override late final _Translations$transaction$status$tr status = _Translations$transaction$status$tr._(_root);
	@override late final _Translations$transaction$types$tr types = _Translations$transaction$types$tr._(_root);
}

// Path: transfer
class _Translations$transfer$tr extends Translations$transfer$en {
	_Translations$transfer$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Transfer';
	@override String get transfers => 'Transferler';
	@override String transfer_to({required Object account}) => '${account} hesabına transfer';
	@override String get create => 'Yeni Transfer';
	@override String get need_two_accounts_warning_header => 'Ups!';
	@override String get need_two_accounts_warning_message => 'Bu eylemi gerçekleştirmek için en az iki hesaba ihtiyaç vardır. Bu hesabın mevcut bakiyesini ayarlamanız veya düzenlemeniz gerekiyorsa, düzenle düğmesine tıklayın';
	@override late final _Translations$transfer$form$tr form = _Translations$transfer$form$tr._(_root);
}

// Path: recurrent_transactions
class _Translations$recurrent_transactions$tr extends Translations$recurrent_transactions$en {
	_Translations$recurrent_transactions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tekrarlayan işlemler';
	@override String get title_short => 'Tekr. işl.';
	@override String get empty => 'Görünüşe göre tekrarlayan herhangi bir işleminiz yok. Aylık, yıllık veya haftalık tekrarlayan bir işlem oluşturun, burada görünecektir';
	@override String get total_expense_title => 'Dönem başına toplam gider';
	@override String get total_expense_descr => '* Her tekrarın başlangıç ​​ve bitiş tarihi dikkate alınmadan';
	@override late final _Translations$recurrent_transactions$details$tr details = _Translations$recurrent_transactions$details$tr._(_root);
	@override late final _Translations$recurrent_transactions$status$tr status = _Translations$recurrent_transactions$status$tr._(_root);
}

// Path: account
class _Translations$account$tr extends Translations$account$en {
	_Translations$account$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get details => 'Hesap detayları';
	@override String get date => 'Açılış tarihi';
	@override String get close_date => 'Kapanış tarihi';
	@override String get reopen => 'Hesabı yeniden aç';
	@override String get reopen_short => 'Yeniden aç';
	@override String get reopen_descr => 'Bu hesabı yeniden açmak istediğinizden emin misiniz?';
	@override String get balance => 'Hesap bakiyesi';
	@override String get n_transactions => 'İşlem sayısı';
	@override String get add_money => 'Para ekle';
	@override String get withdraw_money => 'Para çek';
	@override String get no_accounts => 'Burada görüntülenecek işlem bulunamadı. Alttaki \'+\' düğmesine tıklayarak bir işlem ekleyin';
	@override late final _Translations$account$types$tr types = _Translations$account$types$tr._(_root);
	@override late final _Translations$account$form$tr form = _Translations$account$form$tr._(_root);
	@override late final _Translations$account$delete$tr delete = _Translations$account$delete$tr._(_root);
	@override late final _Translations$account$close$tr close = _Translations$account$close$tr._(_root);
	@override late final _Translations$account$select$tr select = _Translations$account$select$tr._(_root);
}

// Path: currencies
class _Translations$currencies$tr extends Translations$currencies$en {
	_Translations$currencies$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get currency_converter => 'Para birimi dönüştürücü';
	@override String get currency => 'Para birimi';
	@override String get currency_settings => 'Para birimi ayarları';
	@override String get currency_manager => 'Para birimi yöneticisi';
	@override String get currency_manager_descr => 'Para biriminizi ve diğerleriyle döviz kurlarını yapılandırın';
	@override String get preferred_currency => 'Tercih edilen/temel para birimi';
	@override String get tap_to_change_preferred_currency => 'Değiştirmek için dokunun';
	@override String get change_preferred_currency_title => 'Tercih edilen para birimini değiştir';
	@override String get change_preferred_currency_msg => 'Tüm istatistikler ve bütçeler bundan sonra bu para biriminde görüntülenecektir. Hesaplar ve işlemler sahip oldukları para birimini koruyacaktır. Devam etmek istiyor musunuz?';
	@override late final _Translations$currencies$exchange_rate_form$tr exchange_rate_form = _Translations$currencies$exchange_rate_form$tr._(_root);
	@override late final _Translations$currencies$types$tr types = _Translations$currencies$types$tr._(_root);
	@override late final _Translations$currencies$currency_form$tr currency_form = _Translations$currencies$currency_form$tr._(_root);
	@override String get delete_all_success => 'Döviz kurları başarıyla silindi';
	@override String get historical => 'Geçmiş oranlar';
	@override String get historical_empty => 'Bu para birimi için geçmiş döviz kuru bulunamadı';
	@override String get exchange_rate => 'Döviz kuru';
	@override String get exchange_rates => 'Döviz kurları';
	@override String get min_exchange_rate => 'Asgari döviz kuru';
	@override String get max_exchange_rate => 'Maksimum döviz kuru';
	@override String get empty => 'Buraya döviz kurları ekleyin, böylece temel para biriminizden farklı para birimlerinde hesaplarınız varsa grafiklerimiz daha doğru olur';
	@override String get select_a_currency => 'Bir para birimi seçin';
	@override String get search => 'Adına veya para birimi koduna göre arayın';
}

// Path: tags
class _Translations$tags$tr extends Translations$tags$en {
	_Translations$tags$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Etiket',
		other: 'Etiketler',
	);
	@override late final _Translations$tags$form$tr form = _Translations$tags$form$tr._(_root);
	@override late final _Translations$tags$select$tr select = _Translations$tags$select$tr._(_root);
	@override String get empty_list => 'Henüz etiket oluşturmadınız. Etiketler ve kategoriler, hareketlerinizi kategorize etmek için harika bir yoldur';
	@override String get without_tags => 'Etiketsiz';
	@override String get add => 'Etiket ekle';
	@override String get create => 'Etiket oluştur';
	@override String get create_success => 'Etiket başarıyla oluşturuldu';
	@override String get already_exists => 'Bu etiket adı zaten var. Düzenlemek isteyebilirsiniz';
	@override String get edit => 'Etiketi düzenle';
	@override String get edit_success => 'Etiket başarıyla düzenlendi';
	@override String get delete_success => 'Kategori başarıyla silindi';
	@override String get delete_warning_header => 'Etiket silinsin mi?';
	@override String get delete_warning_message => 'Bu eylem bu etikete sahip işlemleri silmez.';
}

// Path: categories
class _Translations$categories$tr extends Translations$categories$en {
	_Translations$categories$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get unknown => 'Bilinmeyen kategori';
	@override String get create => 'Kategori oluştur';
	@override String get create_success => 'Kategori başarıyla oluşturuldu';
	@override String get new_category => 'Yeni kategori';
	@override String get already_exists => 'Bu kategorinin adı zaten var. Belki düzenlemek istersiniz';
	@override String get edit => 'Kategoriyi düzenle';
	@override String get edit_success => 'Kategori başarıyla düzenlendi';
	@override String get name => 'Kategori adı';
	@override String get type => 'Kategori türü';
	@override String get both_types => 'Her iki tür';
	@override String get subcategories => 'Alt kategoriler';
	@override String get subcategories_add => 'Alt kategori ekle';
	@override String get make_parent => 'Kategoriye yap';
	@override String get make_child => 'Alt kategori yap';
	@override String make_child_warning1({required Object destiny}) => 'Bu kategori ve alt kategorileri <b>${destiny}</b>\'nin alt kategorileri olacaktır.';
	@override String make_child_warning2({required Object x, required Object destiny}) => 'İşlemleri <b>(${x})</b>, <b>${destiny}</b> kategorisi içinde oluşturulan yeni alt kategorilere taşınacaktır.';
	@override String get make_child_success => 'Alt kategoriler başarıyla oluşturuldu';
	@override String get merge => 'Başka bir kategoriyle birleştir';
	@override String merge_warning1({required Object from, required Object x, required Object destiny}) => '<b>${from}</b> kategorisiyle ilişkili tüm işlemler (${x}), <b>${destiny}</b> kategorisine taşınacaktır.';
	@override String merge_warning2({required Object from}) => '<b>${from}</b> kategorisi geri dönüşü olmayacak şekilde silinecektir.';
	@override String get merge_success => 'Kategori başarıyla birleştirildi';
	@override String get delete_success => 'Kategori başarıyla silindi';
	@override String get delete_warning_header => 'Kategori silinsin mi?';
	@override String delete_warning_message({required Object x}) => 'Bu eylem, bu kategoriyle ilgili tüm işlemleri <b>(${x})</b> geri dönüşü olmayacak şekilde silecektir.';
	@override late final _Translations$categories$select$tr select = _Translations$categories$select$tr._(_root);
}

// Path: budgets
class _Translations$budgets$tr extends Translations$budgets$en {
	_Translations$budgets$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bütçeler';
	@override String get status => 'Bütçe durumu';
	@override String get repeated => 'Tekrarlayan';
	@override String get one_time => 'Tek seferlik';
	@override String get actives => 'Aktifler';
	@override String get from_budgeted => 'kalan ';
	@override String get days_left => 'gün kaldı';
	@override String get days_to_start => 'başlangıca kalan gün';
	@override String get since_expiration => 'son kullanma tarihinden itibaren';
	@override String get no_budgets => 'Bu bölümde görüntülenecek bütçe yok gibi görünüyor. Aşağıdaki düğmeyi tıklayarak bir bütçe oluşturmaya başlayın';
	@override String get delete => 'Bütçeyi sil';
	@override String get delete_warning => 'Bu eylem geri alınamaz. Bu bütçeye atıfta bulunan kategoriler ve işlemler silinmez';
	@override late final _Translations$budgets$form$tr form = _Translations$budgets$form$tr._(_root);
	@override late final _Translations$budgets$details$tr details = _Translations$budgets$details$tr._(_root);
	@override late final _Translations$budgets$target_timeline_statuses$tr target_timeline_statuses = _Translations$budgets$target_timeline_statuses$tr._(_root);
	@override late final _Translations$budgets$progress$tr progress = _Translations$budgets$progress$tr._(_root);
}

// Path: goals
class _Translations$goals$tr extends Translations$goals$en {
	_Translations$goals$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hedefler';
	@override String get status => 'Hedef durumu';
	@override late final _Translations$goals$type$tr type = _Translations$goals$type$tr._(_root);
	@override String get empty_title => 'Hedef bulunamadı';
	@override String get empty_description => 'Tasarruflarınızı takip etmek için yeni bir hedef oluşturun!';
	@override String get delete => 'Hedefi sil';
	@override String get delete_warning => 'Bu işlem geri alınamaz. Bu hedefi referans alan kategoriler ve işlemler silinmeyecektir';
	@override late final _Translations$goals$form$tr form = _Translations$goals$form$tr._(_root);
	@override late final _Translations$goals$details$tr details = _Translations$goals$details$tr._(_root);
	@override late final _Translations$goals$target_timeline_statuses$tr target_timeline_statuses = _Translations$goals$target_timeline_statuses$tr._(_root);
	@override late final _Translations$goals$progress$tr progress = _Translations$goals$progress$tr._(_root);
}

// Path: debts
class _Translations$debts$tr extends Translations$debts$en {
	_Translations$debts$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Debt',
		other: 'Debts',
	);
	@override late final _Translations$debts$form$tr form = _Translations$debts$form$tr._(_root);
	@override late final _Translations$debts$direction$tr direction = _Translations$debts$direction$tr._(_root);
	@override late final _Translations$debts$status$tr status = _Translations$debts$status$tr._(_root);
	@override late final _Translations$debts$details$tr details = _Translations$debts$details$tr._(_root);
	@override late final _Translations$debts$empty$tr empty = _Translations$debts$empty$tr._(_root);
	@override late final _Translations$debts$actions$tr actions = _Translations$debts$actions$tr._(_root);
}

// Path: target_timeline_statuses
class _Translations$target_timeline_statuses$tr extends Translations$target_timeline_statuses$en {
	_Translations$target_timeline_statuses$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktif';
	@override String get past => 'Tamamlandı';
	@override String get future => 'Gelecek';
}

// Path: backup
class _Translations$backup$tr extends Translations$backup$en {
	_Translations$backup$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get no_file_selected => 'Hiçbir dosya seçilmedi';
	@override String get no_directory_selected => 'Hiçbir dizin seçilmedi';
	@override late final _Translations$backup$export$tr export = _Translations$backup$export$tr._(_root);
	@override late final _Translations$backup$import$tr import = _Translations$backup$import$tr._(_root);
	@override late final _Translations$backup$about$tr about = _Translations$backup$about$tr._(_root);
}

// Path: settings
class _Translations$settings$tr extends Translations$settings$en {
	_Translations$settings$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title_long => 'Ayarlar ve Özelleştirme';
	@override String get title_short => 'Ayarlar';
	@override String get description => 'Tema, Dil, Veriler ve daha fazlası';
	@override String get edit_profile => 'Profili düzenle';
	@override late final _Translations$settings$general$tr general = _Translations$settings$general$tr._(_root);
	@override late final _Translations$settings$security$tr security = _Translations$settings$security$tr._(_root);
	@override late final _Translations$settings$transactions$tr transactions = _Translations$settings$transactions$tr._(_root);
	@override late final _Translations$settings$auto_import$tr auto_import = _Translations$settings$auto_import$tr._(_root);
	@override late final _Translations$settings$appearance$tr appearance = _Translations$settings$appearance$tr._(_root);
}

// Path: more
class _Translations$more$tr extends Translations$more$en {
	_Translations$more$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Daha Fazla';
	@override String get title_long => 'Daha fazla eylem';
	@override late final _Translations$more$search$tr search = _Translations$more$search$tr._(_root);
	@override late final _Translations$more$sections$tr sections = _Translations$more$sections$tr._(_root);
	@override late final _Translations$more$account$tr account = _Translations$more$account$tr._(_root);
	@override late final _Translations$more$theme$tr theme = _Translations$more$theme$tr._(_root);
	@override late final _Translations$more$ai$tr ai = _Translations$more$ai$tr._(_root);
	@override late final _Translations$more$data$tr data = _Translations$more$data$tr._(_root);
	@override late final _Translations$more$about_us$tr about_us = _Translations$more$about_us$tr._(_root);
	@override late final _Translations$more$help_us$tr help_us = _Translations$more$help_us$tr._(_root);
}

// Path: general.leave_without_saving
class _Translations$general$leave_without_saving$tr extends Translations$general$leave_without_saving$en {
	_Translations$general$leave_without_saving$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kaydetmeden ayrılmak mı istiyorsunuz?';
	@override String get message => 'Kaydedilmemiş değişiklikleriniz var, bunları kaydetmeden ayrılmak istediğinizden emin misiniz?';
}

// Path: general.clipboard
class _Translations$general$clipboard$tr extends Translations$general$clipboard$en {
	_Translations$general$clipboard$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String success({required Object x}) => '${x} panoya kopyalandı';
	@override String get error => 'Kopyalama hatası';
}

// Path: general.time
class _Translations$general$time$tr extends Translations$general$time$en {
	_Translations$general$time$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get start_date => 'Başlangıç tarihi';
	@override String get end_date => 'Bitiş tarihi';
	@override String get from_date => 'Başlangıç tarihi';
	@override String get until_date => 'Bitiş tarihi';
	@override String get date => 'Tarih';
	@override String get datetime => 'Tarih ve saat';
	@override String get time => 'Saat';
	@override String get each => 'Her';
	@override String get after => 'Sonra';
	@override late final _Translations$general$time$ranges$tr ranges = _Translations$general$time$ranges$tr._(_root);
	@override late final _Translations$general$time$periodicity$tr periodicity = _Translations$general$time$periodicity$tr._(_root);
	@override late final _Translations$general$time$current$tr current = _Translations$general$time$current$tr._(_root);
	@override late final _Translations$general$time$all$tr all = _Translations$general$time$all$tr._(_root);
}

// Path: general.transaction_order
class _Translations$general$transaction_order$tr extends Translations$general$transaction_order$en {
	_Translations$general$transaction_order$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'İşlemleri sırala';
	@override String get category => 'Kategoriye göre';
	@override String get quantity => 'Miktara göre';
	@override String get date => 'Tarihe göre';
}

// Path: general.validations
class _Translations$general$validations$tr extends Translations$general$validations$en {
	_Translations$general$validations$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get form_error => 'Devam etmek için belirtilen alanları düzeltin';
	@override String get required => 'Gerekli alan';
	@override String get positive => 'Pozitif olmalı';
	@override String min_number({required Object x}) => '${x} değerinden büyük olmalı';
	@override String max_number({required Object x}) => '${x} değerinden küçük olmalı';
}

// Path: financial_health.review
class _Translations$financial_health$review$tr extends Translations$financial_health$review$en {
	_Translations$financial_health$review$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Çok iyi!';
			case GenderContext.female:
				return 'Çok iyi!';
		}
	}
	@override String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'İyi';
			case GenderContext.female:
				return 'İyi';
		}
	}
	@override String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Ortalama';
			case GenderContext.female:
				return 'Ortalama';
		}
	}
	@override String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Fena';
			case GenderContext.female:
				return 'Fena';
		}
	}
	@override String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Çok Kötü';
			case GenderContext.female:
				return 'Çok Kötü';
		}
	}
	@override String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Yetersiz veri';
			case GenderContext.female:
				return 'Yetersiz veri';
		}
	}
	@override late final _Translations$financial_health$review$descr$tr descr = _Translations$financial_health$review$descr$tr._(_root);
}

// Path: financial_health.months_without_income
class _Translations$financial_health$months_without_income$tr extends Translations$financial_health$months_without_income$en {
	_Translations$financial_health$months_without_income$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hayatta kalma oranı';
	@override String get subtitle => 'Bakiyeniz göz önüne alındığında, gelirsiz kalabileceğiniz süre';
	@override String get text_zero => 'Bu gider oranında gelirsiz bir ay bile dayanamazsınız!';
	@override String get text_one => 'Bu gider oranında yaklaşık bir ay gelirsiz yaşayabilirsiniz!';
	@override String text_other({required Object n}) => 'Bu harcama oranında yaklaşık <b>${n} ay</b> gelir olmadan yaşayabilirsiniz.';
	@override String get text_infinite => 'Bu harcama oranında yaklaşık <b>tüm hayatınız boyunca</b> gelir olmadan yaşayabilirsiniz.';
	@override String get suggestion => 'Bu oranın her zaman en az 5 ayın üzerinde tutulması gerektiğini unutmayın. Yeterli birikiminiz olmadığını görürseniz, gereksiz harcamaları azaltın.';
	@override String get insufficient_data => 'Gelirsiz kaç ay hayatta kalabileceğinizi hesaplamak için yeterli giderimiz yok gibi görünüyor. Birkaç işlem girin ve finansal sağlığınızı kontrol etmek için buraya geri gelin';
}

// Path: financial_health.savings_percentage
class _Translations$financial_health$savings_percentage$tr extends Translations$financial_health$savings_percentage$en {
	_Translations$financial_health$savings_percentage$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tasarruf yüzdesi';
	@override String get subtitle => 'Gelirinizin ne kadarı bu dönemde harcanmıyor';
	@override late final _Translations$financial_health$savings_percentage$text$tr text = _Translations$financial_health$savings_percentage$text$tr._(_root);
	@override String get suggestion => 'Kazandığınızın en az %15-20\'sini biriktirmenin tavsiye edildiğini unutmayın.';
}

// Path: icon_selector.scopes
class _Translations$icon_selector$scopes$tr extends Translations$icon_selector$scopes$en {
	_Translations$icon_selector$scopes$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get transport => 'Ulaşım';
	@override String get money => 'Para';
	@override String get food => 'Gıda';
	@override String get medical => 'Sağlık';
	@override String get entertainment => 'Eğlence';
	@override String get technology => 'Teknoloji';
	@override String get other => 'Diğerleri';
	@override String get logos_financial_institutions => 'Finans kuruluşları';
}

// Path: transaction.next_payments
class _Translations$transaction$next_payments$tr extends Translations$transaction$next_payments$en {
	_Translations$transaction$next_payments$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get accept => 'Kabul et';
	@override String get skip => 'Atla';
	@override String get skip_success => 'İşlem başarıyla atlandı';
	@override String get skip_dialog_title => 'İşlemi atla';
	@override String skip_dialog_msg({required Object date}) => 'Bu eylem geri alınamaz. Bir sonraki hareketin tarihini ${date} olarak değiştireceğiz';
	@override String get accept_today => 'Bugün kabul et';
	@override String accept_in_required_date({required Object date}) => 'Gerekli tarihte kabul et (${date})';
	@override String get accept_dialog_title => 'İşlemi kabul et';
	@override String get accept_dialog_msg_single => 'İşlemin yeni durumu boş olacaktır. İstediğiniz zaman bu işlemin durumunu yeniden düzenleyebilirsiniz';
	@override String accept_dialog_msg({required Object date}) => 'Bu eylem ${date} tarihli yeni bir işlem oluşturacaktır. İşlem sayfasında bu işlemin detaylarını kontrol edebileceksiniz';
	@override String get recurrent_rule_finished => 'Tekrarlama kuralı tamamlandı, yapılacak başka ödeme yok!';
}

// Path: transaction.list
class _Translations$transaction$list$tr extends Translations$transaction$list$en {
	_Translations$transaction$list$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get all => 'Tüm İşlemler';
	@override String get empty => 'Burada görüntülenecek işlem bulunamadı. Uygulamaya birkaç işlem ekleyin, belki bir dahaki sefere daha şanslı olursunuz.';
	@override String get searcher_placeholder => 'Kategoriye, açıklamaya göre ara...';
	@override String get searcher_no_results => 'Arama kriterlerine uyan işlem bulunamadı';
	@override String get loading => 'Daha fazla işlem yükleniyor...';
	@override String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} seçildi',
		other: '${n} seçildi',
	);
	@override String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} işlem seçildi',
		other: '${n} işlem seçildi',
	);
	@override late final _Translations$transaction$list$bulk_edit$tr bulk_edit = _Translations$transaction$list$bulk_edit$tr._(_root);
}

// Path: transaction.filters
class _Translations$transaction$filters$tr extends Translations$transaction$filters$en {
	_Translations$transaction$filters$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'İşlem filtreleri';
	@override String get from_value => 'Miktardan';
	@override String get to_value => 'Miktara kadar';
	@override String from_value_def({required Object x}) => '${x} dan';
	@override String to_value_def({required Object x}) => '${x} a kadar';
	@override String from_date_def({required Object date}) => '${date} tarihinden';
	@override String to_date_def({required Object date}) => '${date} tarihine kadar';
	@override String get reset => 'Filtreleri sıfırla';
	@override late final _Translations$transaction$filters$saved$tr saved = _Translations$transaction$filters$saved$tr._(_root);
}

// Path: transaction.form
class _Translations$transaction$form$tr extends Translations$transaction$form$en {
	_Translations$transaction$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$transaction$form$validators$tr validators = _Translations$transaction$form$validators$tr._(_root);
	@override String get title => 'İşlem başlığı';
	@override String get title_short => 'Başlık';
	@override String get value => 'İşlem değeri';
	@override String get tap_to_see_more => 'Daha fazla detay görmek için dokunun';
	@override String get no_tags => '-- Etiket yok --';
	@override String get description => 'Açıklama';
	@override String get description_info => 'Bu işlem hakkında daha detaylı bir açıklama girmek için buraya dokunun';
	@override String exchange_to_preferred_title({required Object currency}) => '${currency} için kur';
	@override String get exchange_to_preferred_in_date => 'İşlem tarihinde';
}

// Path: transaction.reversed
class _Translations$transaction$reversed$tr extends Translations$transaction$reversed$en {
	_Translations$transaction$reversed$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ters işlem';
	@override String get title_short => 'Ters. iş.';
	@override String get description_for_expenses => 'Bir gider işlemi olmasına rağmen, pozitif bir tutara sahiptir. Bu tür işlemler, bir geri ödeme veya bir borcun ödenmesi gibi daha önce kaydedilmiş bir giderin iadesini temsil etmek için kullanılabilir.';
	@override String get description_for_incomes => 'Bir gelir işlemi olmasına rağmen, negatif bir tutara sahiptir. Bu tür işlemler, hatalı kaydedilmiş bir geliri geçersiz kılmak veya düzeltmek, para iadesini veya geri ödemesini yansıtmak veya borç ödemesini kaydetmek için kullanılabilir.';
}

// Path: transaction.status
class _Translations$transaction$status$tr extends Translations$transaction$status$en {
	_Translations$transaction$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Durum',
		other: 'Durumlar',
	);
	@override String get display_long => 'İşlem durumu';
	@override String tr_status({required Object status}) => '${status} işlemi';
	@override String get none => 'Durumsuz';
	@override String get none_descr => 'Belirli bir durumu olmayan işlem';
	@override String get reconciled => 'Mutabık';
	@override String get reconciled_descr => 'Bu işlem zaten onaylandı ve bankanızdaki gerçek bir işleme karşılık geliyor';
	@override String get unreconciled => 'Mutabık değil';
	@override String get unreconciled_descr => 'Bu işlem henüz doğrulanmadı ve bu nedenle henüz gerçek banka hesaplarınızda görünmüyor. Ancak, NITIDO\'deki bakiyelerin ve istatistiklerin hesaplanması için sayılır';
	@override String get pending => 'Beklemede';
	@override String get pending_descr => 'Bu işlem bekliyor ve bu nedenle bakiyeler ve istatistikler hesaplanırken dikkate alınmayacaktır';
	@override String get voided => 'İptal Edildi';
	@override String get voided_descr => 'Ödeme hatası veya başka herhangi bir nedenden dolayı geçersiz kılınan/iptal edilen işlem. Bakiyeler ve istatistikler hesaplanırken dikkate alınmayacaktır';
}

// Path: transaction.types
class _Translations$transaction$types$tr extends Translations$transaction$types$en {
	_Translations$transaction$types$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'İşlem türü',
		other: 'İşlem türleri',
	);
	@override String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Gelir',
		other: 'Gelirler',
	);
	@override String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Gider',
		other: 'Giderler',
	);
	@override String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Transfer',
		other: 'Transferler',
	);
}

// Path: transfer.form
class _Translations$transfer$form$tr extends Translations$transfer$form$en {
	_Translations$transfer$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get from => 'Kaynak hesap';
	@override String get to => 'Hedef hesap';
	@override late final _Translations$transfer$form$value_in_destiny$tr value_in_destiny = _Translations$transfer$form$value_in_destiny$tr._(_root);
}

// Path: recurrent_transactions.details
class _Translations$recurrent_transactions$details$tr extends Translations$recurrent_transactions$details$en {
	_Translations$recurrent_transactions$details$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tekrarlayan işlem';
	@override String get descr => 'Bu işlem için sonraki hareketler aşağıda gösterilmektedir. İlk hareketi kabul edebilir veya bu hareketi atlayabilirsiniz';
	@override String get last_payment_info => 'Bu hareket, tekrar kuralının sonuncusudur, bu nedenle bu eylemi onaylarken bu kural otomatik olarak silinecektir';
	@override String get delete_header => 'Tekrarlayan işlemi sil';
	@override String get delete_message => 'Bu eylem geri alınamaz ve zaten onayladığınız/ödediğiniz işlemleri etkilemez';
}

// Path: recurrent_transactions.status
class _Translations$recurrent_transactions$status$tr extends Translations$recurrent_transactions$status$en {
	_Translations$recurrent_transactions$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String delayed_by({required Object x}) => '${x}g gecikti';
	@override String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${n} gün içinde',
		other: '${n} gün içinde',
	);
}

// Path: account.types
class _Translations$account$types$tr extends Translations$account$types$en {
	_Translations$account$types$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hesap türü';
	@override String get warning => 'Hesap türü seçildikten sonra gelecekte değiştirilemez';
	@override String get normal => 'Normal hesap';
	@override String get normal_descr => 'Günlük mali durumunuzu kaydetmek için kullanışlıdır. En yaygın hesaptır, giderler, gelirler eklemenize olanak tanır...';
	@override String get saving => 'Tasarruf hesabı';
	@override String get saving_descr => 'Yalnızca diğer hesaplardan para ekleyebilecek ve çekebileceksiniz. Para biriktirmeye başlamak için mükemmel';
}

// Path: account.form
class _Translations$account$form$tr extends Translations$account$form$en {
	_Translations$account$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Hesap adı';
	@override String get name_placeholder => 'Örn: Tasarruf hesabı';
	@override String get notes => 'Notlar';
	@override String get notes_placeholder => 'Bu hesap hakkında bazı notlar/açıklama yazın';
	@override String get initial_balance => 'Başlangıç ​​bakiyesi';
	@override String get current_balance => 'Mevcut bakiye';
	@override String get create => 'Hesap oluştur';
	@override String get edit => 'Hesabı düzenle';
	@override String get currency_not_found_warn => 'Bu para birimi için döviz kurları hakkında bilginiz yok. Varsayılan döviz kuru olarak 1.0 kullanılacaktır. Bunu ayarlardan değiştirebilirsiniz';
	@override String get already_exists => 'Aynı ada sahip başka bir hesap zaten var, lütfen başka bir tane yazın';
	@override String get tr_before_opening_date => 'Bu hesapta açılış tarihinden önce bir tarihe sahip işlemler var';
	@override String get iban => 'IBAN';
	@override String get swift => 'SWIFT';
}

// Path: account.delete
class _Translations$account$delete$tr extends Translations$account$delete$en {
	_Translations$account$delete$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Hesap silinsin mi?';
	@override String get warning_text => 'Bu eylem bu hesabı ve tüm işlemlerini silecektir';
	@override String get success => 'Hesap başarıyla silindi';
}

// Path: account.close
class _Translations$account$close$tr extends Translations$account$close$en {
	_Translations$account$close$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hesabı kapat';
	@override String get title_short => 'Kapat';
	@override String get warn => 'Bu hesap artık belirli listelerde görünmeyecek ve aşağıda belirtilen tarihten sonra bu hesapta işlem oluşturamayacaksınız. Bu eylem herhangi bir işlemi veya bakiyeyi etkilemez ve ayrıca bu hesabı istediğiniz zaman yeniden açabilirsiniz.';
	@override String get should_have_zero_balance => 'Kapatmak için bu hesabın mevcut bakiyesi 0 olmalıdır. Lütfen devam etmeden önce hesabı düzenleyin';
	@override String get should_have_no_transactions => 'Bu hesap, belirtilen kapanış tarihinden sonra işlemlere sahip. Devam etmeden önce bunları silin veya hesabın kapanış tarihini düzenleyin';
	@override String get success => 'Hesap başarıyla kapatıldı';
	@override String get unarchive_succes => 'Hesap başarıyla yeniden açıldı';
}

// Path: account.select
class _Translations$account$select$tr extends Translations$account$select$en {
	_Translations$account$select$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get one => 'Bir hesap seçin';
	@override String get all => 'Tüm hesaplar';
	@override String get multiple => 'Hesapları seçin';
}

// Path: currencies.exchange_rate_form
class _Translations$currencies$exchange_rate_form$tr extends Translations$currencies$exchange_rate_form$en {
	_Translations$currencies$exchange_rate_form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get equal_to_preferred_warn => 'Para birimi, kullanıcı para birimine eşit olamaz';
	@override String get override_existing_warn => 'Bu tarihte bu para birimi için bir döviz kuru zaten mevcut. Devam ederseniz öncekinin üzerine yazılacak';
	@override String get specify_a_currency => 'Lütfen bir para birimi belirtin';
	@override String get add => 'Döviz kuru ekle';
	@override String get add_success => 'Döviz kuru başarıyla eklendi';
	@override String get edit => 'Döviz kurunu düzenle';
	@override String get edit_success => 'Döviz kuru başarıyla düzenlendi';
	@override String get remove_all => 'Tüm döviz kurlarını sil';
	@override String get remove_all_warning => 'Bu işlem geri alınamaz ve bu para biriminin tüm döviz kurlarını silecektir';
}

// Path: currencies.types
class _Translations$currencies$types$tr extends Translations$currencies$types$en {
	_Translations$currencies$types$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Para birimi türü';
	@override String get fiat => 'FIAT';
	@override String get crypto => 'Kripto para birimi';
	@override String get other => 'Diğer';
}

// Path: currencies.currency_form
class _Translations$currencies$currency_form$tr extends Translations$currencies$currency_form$en {
	_Translations$currencies$currency_form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ekran adı';
	@override String get code => 'Para Birimi Kodu';
	@override String get symbol => 'Sembol';
	@override String get decimal_digits => 'Ondalık Basamaklar';
	@override String get create => 'Para birimi oluştur';
	@override String get create_success => 'Para birimi başarıyla oluşturuldu';
	@override String get edit => 'Para birimini düzenle';
	@override String get edit_success => 'Para birimi başarıyla düzenlendi';
	@override String get delete => 'Para birimini sil';
	@override String get delete_success => 'Para birimi başarıyla silindi';
	@override String get already_exists => 'Bu koda sahip bir para birimi zaten mevcut. Düzenlemek isteyebilirsiniz';
}

// Path: tags.form
class _Translations$tags$form$tr extends Translations$tags$form$en {
	_Translations$tags$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Etiket adı';
	@override String get description => 'Açıklama';
}

// Path: tags.select
class _Translations$tags$select$tr extends Translations$tags$select$en {
	_Translations$tags$select$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Etiketleri seçin';
	@override String get all => 'Tüm etiketler';
}

// Path: categories.select
class _Translations$categories$select$tr extends Translations$categories$select$en {
	_Translations$categories$select$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kategori seçin';
	@override String get select_one => 'Bir kategori seçin';
	@override String get select_subcategory => 'Bir alt kategori seçin';
	@override String get without_subcategory => 'Alt kategori olmadan';
	@override String get all => 'Tüm kategoriler';
	@override String get all_short => 'Tümü';
}

// Path: budgets.form
class _Translations$budgets$form$tr extends Translations$budgets$form$en {
	_Translations$budgets$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bütçe ekle';
	@override String get name => 'Bütçe adı';
	@override String get value => 'Limit miktarı';
	@override String get create => 'Bütçe ekle';
	@override String get create_success => 'Bütçe başarıyla oluşturuldu';
	@override String get edit => 'Bütçeyi düzenle';
	@override String get edit_success => 'Bütçe başarıyla düzenlendi';
	@override String get negative_warn => 'Bütçeler negatif miktara sahip olamaz';
}

// Path: budgets.details
class _Translations$budgets$details$tr extends Translations$budgets$details$en {
	_Translations$budgets$details$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bütçe Detayları';
	@override String get statistics => 'İstatistikler';
	@override String get budget_value => 'Bütçelenen';
	@override String get expend_evolution => 'Harcama gelişimi';
	@override String get no_transactions => 'Bu bütçeyle ilgili herhangi bir harcama yapmamışsınız gibi görünüyor';
}

// Path: budgets.target_timeline_statuses
class _Translations$budgets$target_timeline_statuses$tr extends Translations$budgets$target_timeline_statuses$en {
	_Translations$budgets$target_timeline_statuses$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktif bütçe';
	@override String get past => 'Tamamlanan bütçe';
	@override String get future => 'Gelecek bütçe';
}

// Path: budgets.progress
class _Translations$budgets$progress$tr extends Translations$budgets$progress$en {
	_Translations$budgets$progress$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$budgets$progress$labels$tr labels = _Translations$budgets$progress$labels$tr._(_root);
	@override late final _Translations$budgets$progress$description$tr description = _Translations$budgets$progress$description$tr._(_root);
}

// Path: goals.type
class _Translations$goals$type$tr extends Translations$goals$type$en {
	_Translations$goals$type$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Hedef Türü';
	@override late final _Translations$goals$type$income$tr income = _Translations$goals$type$income$tr._(_root);
	@override late final _Translations$goals$type$expense$tr expense = _Translations$goals$type$expense$tr._(_root);
}

// Path: goals.form
class _Translations$goals$form$tr extends Translations$goals$form$en {
	_Translations$goals$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get new_title => 'Yeni Hedef';
	@override String get edit_title => 'Hedefi Düzenle';
	@override String get target_amount => 'Hedef Tutar';
	@override String get initial_amount => 'Başlangıç Tutarı';
	@override String get name => 'İsim';
	@override String get name_hint => 'Tasarruf Hedefim';
	@override String get create_success => 'Hedef başarıyla oluşturuldu';
	@override String get edit_success => 'Hedef başarıyla düzenlendi';
	@override String get negative_warn => 'Hedef tutar negatif olamaz';
}

// Path: goals.details
class _Translations$goals$details$tr extends Translations$goals$details$en {
	_Translations$goals$details$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hedef Detayları';
	@override String get statistics => 'İstatistikler';
	@override String get goal_value => 'Hedef Değeri';
	@override String get evolution => 'Gelişim';
	@override String get no_transactions => 'Bu hedefle ilgili herhangi bir işlem yapmamışsınız gibi görünüyor';
}

// Path: goals.target_timeline_statuses
class _Translations$goals$target_timeline_statuses$tr extends Translations$goals$target_timeline_statuses$en {
	_Translations$goals$target_timeline_statuses$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Aktif hedef';
	@override String get past => 'Tamamlanmış hedef';
	@override String get future => 'Gelecek hedef';
}

// Path: goals.progress
class _Translations$goals$progress$tr extends Translations$goals$progress$en {
	_Translations$goals$progress$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$goals$progress$labels$tr labels = _Translations$goals$progress$labels$tr._(_root);
	@override late final _Translations$goals$progress$description$tr description = _Translations$goals$progress$description$tr._(_root);
}

// Path: debts.form
class _Translations$debts$form$tr extends Translations$debts$form$en {
	_Translations$debts$form$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get name => 'Debt name';
	@override String get initial_amount => 'Initial amount';
	@override String get total_amount => 'Total amount';
	@override String get step_initial_value => 'Initial value';
	@override String get step_details => 'Details';
	@override late final _Translations$debts$form$from_transaction$tr from_transaction = _Translations$debts$form$from_transaction$tr._(_root);
	@override late final _Translations$debts$form$from_amount$tr from_amount = _Translations$debts$form$from_amount$tr._(_root);
}

// Path: debts.direction
class _Translations$debts$direction$tr extends Translations$debts$direction$en {
	_Translations$debts$direction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get lent => 'Lent';
	@override String get borrowed => 'Borrowed';
}

// Path: debts.status
class _Translations$debts$status$tr extends Translations$debts$status$en {
	_Translations$debts$status$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active => 'Active';
	@override String get close => 'Closed';
}

// Path: debts.details
class _Translations$debts$details$tr extends Translations$debts$details$en {
	_Translations$debts$details$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get collected_amount => 'Collected amount';
	@override String get remaining => 'Remaining';
	@override String get no_deadline => 'No deadline';
	@override String get due_today => 'Due today';
	@override String get per_day => '/ day';
	@override String get no_transactions => 'No transactions found';
}

// Path: debts.empty
class _Translations$debts$empty$tr extends Translations$debts$empty$en {
	_Translations$debts$empty$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get no_debts_active => 'No active debts found';
	@override String get no_debts_closed => 'No closed debts found';
}

// Path: debts.actions
class _Translations$debts$actions$tr extends Translations$debts$actions$en {
	_Translations$debts$actions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$debts$actions$edit$tr edit = _Translations$debts$actions$edit$tr._(_root);
	@override late final _Translations$debts$actions$delete$tr delete = _Translations$debts$actions$delete$tr._(_root);
	@override late final _Translations$debts$actions$add_register$tr add_register = _Translations$debts$actions$add_register$tr._(_root);
	@override late final _Translations$debts$actions$link_transaction$tr link_transaction = _Translations$debts$actions$link_transaction$tr._(_root);
	@override late final _Translations$debts$actions$unlink_transaction$tr unlink_transaction = _Translations$debts$actions$unlink_transaction$tr._(_root);
	@override late final _Translations$debts$actions$new_transaction$tr new_transaction = _Translations$debts$actions$new_transaction$tr._(_root);
	@override late final _Translations$debts$actions$create$tr create = _Translations$debts$actions$create$tr._(_root);
}

// Path: backup.export
class _Translations$backup$export$tr extends Translations$backup$export$en {
	_Translations$backup$export$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Verilerinizi dışa aktarın';
	@override String get title_short => 'Dışa Aktar';
	@override String get type_of_export => 'İhracat türü';
	@override String get other_options => 'Seçenekler';
	@override String get all => 'Tam yedekleme';
	@override String get all_descr => 'Tüm verilerinizi (hesaplar, işlemler, bütçeler, ayarlar...) dışa aktarın. Herhangi bir şeyi kaybetmemek için bunları istediğiniz zaman tekrar içe aktarın.';
	@override String get transactions => 'İşlemlerin yedeği';
	@override String get transactions_descr => 'İşlemlerinizi CSV olarak dışa aktarın, böylece diğer programlarda veya uygulamalarda daha kolay analiz edebilirsiniz.';
	@override String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Dışa aktarılacak 1 işlem',
		other: 'Dışa aktarılacak ${n} işlem',
	);
	@override String get description => 'Verilerinizi farklı formatlarda indirin';
	@override String get send_file => 'Dosyayı gönder';
	@override String get see_folder => 'Klasöre bakın';
	@override String success({required Object x}) => 'Dosya ${x} olarak başarıyla kaydedildi/indirildi';
	@override String get error => 'Dosya indirilirken hata oluştu. Lütfen ramsesdb.dev@gmail.com adresinden geliştirici ile iletişime geçin';
	@override String get dialog_title => 'Dosyayı Kaydet/Gönder';
}

// Path: backup.import
class _Translations$backup$import$tr extends Translations$backup$import$en {
	_Translations$backup$import$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Verilerinizi içe aktarın';
	@override String get title_short => 'İçe Aktar';
	@override String get restore_backup => 'Yedeklemeyi Geri Yükle';
	@override String get restore_backup_descr => 'NITIDO\'den daha önce kaydedilmiş bir veritabanını içe aktarın. Bu eylem, mevcut uygulama verilerinin herhangi birini yeni verilerle değiştirecektir';
	@override String get restore_backup_warn_description => 'Yeni bir veritabanı içe aktarırken, uygulamada şu anda kayıtlı olan tüm verileri kaybedeceksiniz. Devam etmeden önce bir yedekleme yapmanız önerilir. Buraya, kaynağını bilmediğiniz herhangi bir dosyayı yüklemeyin, yalnızca daha önce NITIDO\'den indirdiğiniz dosyaları yükleyin';
	@override String get restore_backup_warn_title => 'Tüm verilerin üzerine yaz';
	@override String get select_other_file => 'Başka dosya seç';
	@override String get tap_to_select_file => 'Bir dosya seçmek için dokunun';
	@override late final _Translations$backup$import$manual_import$tr manual_import = _Translations$backup$import$manual_import$tr._(_root);
	@override String get success => 'İçe aktarma başarıyla gerçekleştirildi';
	@override String get error => 'Dosya içe aktarılırken hata oluştu. Lütfen ramsesdb.dev@gmail.com adresinden geliştirici ile iletişime geçin';
	@override String get cancelled => 'İçe aktarma kullanıcı tarafından iptal edildi';
}

// Path: backup.about
class _Translations$backup$about$tr extends Translations$backup$about$en {
	_Translations$backup$about$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Veritabanınız hakkında bilgiler';
	@override String get create_date => 'Oluşturulma tarihi';
	@override String get modify_date => 'Son değiştirilme';
	@override String get last_backup => 'Son yedekleme';
	@override String get size => 'Boyut';
}

// Path: settings.general
class _Translations$settings$general$tr extends Translations$settings$general$en {
	_Translations$settings$general$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Genel Ayarlar';
	@override String get menu_descr => 'Dil, gizlilik ve daha fazlası';
	@override String get show_all_decimals => 'Tüm ondalık basamakları göster';
	@override String get show_all_decimals_descr => 'Sondaki sıfırlar olsa bile tüm ondalık basamakları göster';
	@override late final _Translations$settings$general$language$tr language = _Translations$settings$general$language$tr._(_root);
	@override late final _Translations$settings$general$locale$tr locale = _Translations$settings$general$locale$tr._(_root);
}

// Path: settings.security
class _Translations$settings$security$tr extends Translations$settings$security$en {
	_Translations$settings$security$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Güvenlik';
	@override String get private_mode_at_launch => 'Başlangıçta özel mod';
	@override String get private_mode_at_launch_descr => 'Uygulamayı varsayılan olarak özel modda başlatın';
	@override String get private_mode => 'Özel mod';
	@override String get private_mode_descr => 'Tüm parasal değerleri gizle';
	@override String get private_mode_activated => 'Özel mod etkinleştirildi';
	@override String get private_mode_deactivated => 'Özel mod devre dışı bırakıldı';
	@override late final _Translations$settings$security$biometric$tr biometric = _Translations$settings$security$biometric$tr._(_root);
}

// Path: settings.transactions
class _Translations$settings$transactions$tr extends Translations$settings$transactions$en {
	_Translations$settings$transactions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'İşlemler';
	@override String get menu_descr => 'İşlemlerinizin davranışını yapılandırın';
	@override String get title => 'İşlem Ayarları';
	@override late final _Translations$settings$transactions$style$tr style = _Translations$settings$transactions$style$tr._(_root);
	@override late final _Translations$settings$transactions$swipe_actions$tr swipe_actions = _Translations$settings$transactions$swipe_actions$tr._(_root);
	@override late final _Translations$settings$transactions$default_values$tr default_values = _Translations$settings$transactions$default_values$tr._(_root);
	@override late final _Translations$settings$transactions$default_type$tr default_type = _Translations$settings$transactions$default_type$tr._(_root);
}

// Path: settings.auto_import
class _Translations$settings$auto_import$tr extends Translations$settings$auto_import$en {
	_Translations$settings$auto_import$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Banka otomatik içe aktarma';
}

// Path: settings.appearance
class _Translations$settings$appearance$tr extends Translations$settings$appearance$en {
	_Translations$settings$appearance$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Tema ve Stil';
	@override String get menu_descr => 'Tema seçimi, renkler ve uygulama görünümüyle ilgili diğer şeyler';
	@override String get theme_and_colors => 'Tema ve renkler';
	@override late final _Translations$settings$appearance$theme$tr theme = _Translations$settings$appearance$theme$tr._(_root);
	@override String get amoled_mode => 'AMOLED modu';
	@override String get amoled_mode_descr => 'Mümkün olduğunda saf siyah bir duvar kağıdı kullanın. Bu, AMOLED ekranlara sahip cihazların pili için biraz yardımcı olacaktır';
	@override String get dynamic_colors => 'Dinamik renkler';
	@override String get dynamic_colors_descr => 'Mümkün olduğunda sistem vurgu renginizi kullanın';
	@override String get accent_color => 'Vurgu rengi';
	@override String get accent_color_descr => 'Uygulamanın arayüzün belirli kısımlarını vurgulamak için kullanacağı rengi seçin';
	@override String get text => 'Metin';
	@override String get font => 'Yazı tipi';
	@override String get font_platform => 'platformu';
}

// Path: more.search
class _Translations$more$search$tr extends Translations$more$search$en {
	_Translations$more$search$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Search settings…';
}

// Path: more.sections
class _Translations$more$sections$tr extends Translations$more$sections$en {
	_Translations$more$sections$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get quick_access => 'Quick access';
	@override String get management => 'Management';
	@override String get configuration => 'Configuration';
	@override String get data => 'Data';
	@override String get tools => 'Tools';
	@override String get about => 'About';
}

// Path: more.account
class _Translations$more$account$tr extends Translations$more$account$en {
	_Translations$more$account$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get sign_out => 'Sign out';
	@override String get sync_active => 'Synced';
	@override String get sync_inactive => 'Sync disabled';
	@override String get no_account => 'No account linked';
	@override String get fallback_name => 'Your account';
	@override String get firebase_sync => 'Firebase senkronizasyonu';
}

// Path: more.theme
class _Translations$more$theme$tr extends Translations$more$theme$en {
	_Translations$more$theme$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Theme';
	@override String get system => 'System';
	@override String get light => 'Light';
	@override String get dark => 'Dark';
	@override String get amoled => 'AMOLED mode';
	@override String get more_options => 'More appearance options';
}

// Path: more.ai
class _Translations$more$ai$tr extends Translations$more$ai$en {
	_Translations$more$ai$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Niti';
	@override String get configure => 'Set up your financial assistant';
	@override String get active_with => 'Active · {provider}';
}

// Path: more.data
class _Translations$more$data$tr extends Translations$more$data$en {
	_Translations$more$data$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Veri';
	@override String get display_descr => 'Hiçbir şeyi kaybetmemek için verilerinizi dışa ve içe aktarın';
	@override String get delete_all => 'Verilerimi sil';
	@override String get delete_all_header1 => 'Orada dur padawan ⚠️⚠️';
	@override String get delete_all_message1 => 'Devam etmek istediğinizden emin misiniz? Tüm verileriniz kalıcı olarak silinecek ve kurtarılamayacaktır';
	@override String get delete_all_header2 => 'Son bir adım ⚠️⚠️';
	@override String get delete_all_message2 => 'Bir hesabı sildiğinizde, kayıtlı tüm kişisel verilerinizi silmiş olursunuz. Hesaplarınız, işlemleriniz, bütçeleriniz ve kategorileriniz silinecek ve kurtarılamayacaktır. Kabul ediyor musunuz?';
}

// Path: more.about_us
class _Translations$more$about_us$tr extends Translations$more$about_us$en {
	_Translations$more$about_us$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Uygulama bilgileri';
	@override String get description => 'NITIDO\'in şartlarını, önemli bilgilerini bulun ve hata bildirerek veya fikir paylaşımları ile iletişime geçin';
	@override late final _Translations$more$about_us$legal$tr legal = _Translations$more$about_us$legal$tr._(_root);
	@override late final _Translations$more$about_us$project$tr project = _Translations$more$about_us$project$tr._(_root);
}

// Path: more.help_us
class _Translations$more$help_us$tr extends Translations$more$help_us$en {
	_Translations$more$help_us$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Bize yardım edin';
	@override String get description => 'NITIDO\'in nasıl daha iyi olabileceğini öğrenin';
	@override String get rate_us => 'Bize oy verin';
	@override String get rate_us_descr => 'Herhangi bir puan memnuniyetle karşılanır!';
	@override String get share => 'NITIDO\'i paylaşın';
	@override String get share_descr => 'Uygulamamızı arkadaşlarınıza ve ailenize paylaşın';
	@override String get share_text => 'NITIDO! En iyi kişisel finans uygulaması. Buradan indirin';
	@override String get thanks => 'Teşekkürler!';
	@override String get thanks_long => 'NITIDO\'e ve diğer açık kaynaklı projelere yaptığınız katkılar, büyük ve küçük, bunun gibi harika projeleri mümkün kılıyor. Katkıda bulunmak için zaman ayırdığınız için teşekkür ederiz.';
	@override String get report => 'Hataları bildirin, önerilerde bulunun...';
}

// Path: general.time.ranges
class _Translations$general$time$ranges$tr extends Translations$general$time$ranges$en {
	_Translations$general$time$ranges$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Zaman aralığı';
	@override String get it_repeat => 'Tekrarlar';
	@override String get it_ends => 'Biter';
	@override String get forever => 'Sonsuza kadar';
	@override late final _Translations$general$time$ranges$types$tr types = _Translations$general$time$ranges$types$tr._(_root);
	@override String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Her ${range}',
		other: 'Her ${n} ${range}',
	);
	@override String each_range_until_date({required num n, required Object day, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: '${day} tarihine kadar her ${range}',
		other: '${day} tarihine kadar her ${n} ${range}',
	);
	@override String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Her ${range} ${limit} kez',
		other: 'Her ${n} ${range} ${limit} kez',
	);
	@override String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Her ${range} bir kez',
		other: 'Her ${n} ${range} bir kez',
	);
	@override String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Ay',
		other: 'Aylar',
	);
	@override String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Yıl',
		other: 'Yıllar',
	);
	@override String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Gün',
		other: 'Günler',
	);
	@override String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Hafta',
		other: 'Haftalar',
	);
}

// Path: general.time.periodicity
class _Translations$general$time$periodicity$tr extends Translations$general$time$periodicity$en {
	_Translations$general$time$periodicity$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Tekrarlama';
	@override String get no_repeat => 'Tekrarlama yok';
	@override String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n,
		one: 'Tekrar',
		other: 'Tekrarlar',
	);
	@override String get diary => 'Günlük';
	@override String get monthly => 'Aylık';
	@override String get annually => 'Yıllık';
	@override String get quaterly => 'Üç Aylık';
	@override String get weekly => 'Haftalık';
	@override String get custom => 'Özel';
	@override String get infinite => 'Her Zaman';
}

// Path: general.time.current
class _Translations$general$time$current$tr extends Translations$general$time$current$en {
	_Translations$general$time$current$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get monthly => 'Bu ay';
	@override String get annually => 'Bu yıl';
	@override String get quaterly => 'Bu çeyrek';
	@override String get weekly => 'Bu hafta';
	@override String get infinite => 'Sonsuza dek';
	@override String get custom => 'Özel Aralık';
}

// Path: general.time.all
class _Translations$general$time$all$tr extends Translations$general$time$all$en {
	_Translations$general$time$all$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get diary => 'Her gün';
	@override String get monthly => 'Her ay';
	@override String get annually => 'Her yıl';
	@override String get quaterly => 'Her çeyrek';
	@override String get weekly => 'Her hafta';
}

// Path: financial_health.review.descr
class _Translations$financial_health$review$descr$tr extends Translations$financial_health$review$descr$en {
	_Translations$financial_health$review$descr$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get insufficient_data => 'Finansal sağlığınızı hesaplamak için yeterli giderimiz yok gibi görünüyor. Size yardımcı olmamıza izin vermek için bu dönemde bazı giderler/gelirler ekleyin!';
	@override String get very_good => 'Tebrikler! Finansal sağlığınız muazzam. İyi gidişatınızı sürdürmenizi ve NITIDO ile öğrenmeye devam etmenizi umuyoruz';
	@override String get good => 'Harika! Finansal sağlığınız iyi. Daha da fazla nasıl tasarruf edebileceğinizi görmek için analiz sekmesini ziyaret edin!';
	@override String get normal => 'Finansal sağlığınız bu dönem için nüfusun geri kalanının ortalamasına az çok eşit';
	@override String get bad => 'Görünüşe göre mali durumunuz henüz en iyi seviyede değil. Finanslarınız hakkında daha fazla bilgi edinmek için grafiklerin geri kalanını inceleyin';
	@override String get very_bad => 'Hmm, finansal sağlığınız olması gerekenden çok düşük. Finanslarınız hakkında daha fazla bilgi edinmek için grafiklerin geri kalanını inceleyin';
}

// Path: financial_health.savings_percentage.text
class _Translations$financial_health$savings_percentage$text$tr extends Translations$financial_health$savings_percentage$text$en {
	_Translations$financial_health$savings_percentage$text$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String good({required Object value}) => 'Tebrikler! Bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız. Görünüşe göre zaten bir uzmansınız, iyi iş çıkarmaya devam edin!';
	@override String normal({required Object value}) => 'Tebrikler, bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız.';
	@override String bad({required Object value}) => 'Bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız. Ancak, hala çok daha fazlasını yapabileceğinizi düşünüyoruz!';
	@override String get very_bad => 'Vay canına, bu dönemde hiçbir şey biriktirmeyi başaramadınız.';
}

// Path: transaction.list.bulk_edit
class _Translations$transaction$list$bulk_edit$tr extends Translations$transaction$list$bulk_edit$en {
	_Translations$transaction$list$bulk_edit$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get dates => 'Tarihleri düzenle';
	@override String get categories => 'Kategorileri düzenle';
	@override String get status => 'Durumları düzenle';
}

// Path: transaction.filters.saved
class _Translations$transaction$filters$saved$tr extends Translations$transaction$filters$saved$en {
	_Translations$transaction$filters$saved$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kaydedilen filtreler';
	@override String get new_title => 'Yeni Filtre';
	@override String get edit_title => 'Filtreyi Düzenle';
	@override String get name_label => 'Filtre Adı';
	@override String get name_hint => 'Özel filtrem';
	@override String get save_dialog_title => 'Filtreyi Kaydet';
	@override String get save_tooltip => 'Mevcut filtreyi kaydet';
	@override String get load_tooltip => 'Kaydedilen filtreyi yükle';
	@override String get empty_title => 'Kaydedilen filtre bulunamadı';
	@override String get empty_description => 'Filtreleri daha sonra hızlıca erişmek için buraya kaydedin.';
	@override String get save_success => 'Filtre başarıyla kaydedildi';
	@override String get delete_success => 'Filtre başarıyla silindi';
}

// Path: transaction.form.validators
class _Translations$transaction$form$validators$tr extends Translations$transaction$form$validators$en {
	_Translations$transaction$form$validators$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get zero => 'Bir işlemin değeri sıfıra eşit olamaz';
	@override String get date_max => 'Seçilen tarih, güncel tarihten sonra. İşlem askıda olarak eklenecektir';
	@override String get date_after_account_creation => 'Bir işlemin tarihi, ait olduğu hesabın oluşturulma tarihinden önce olamaz';
	@override String get negative_transfer => 'Bir transferin parasal değeri negatif olamaz';
	@override String get transfer_between_same_accounts => 'Kaynak ve hedef hesap aynı olamaz';
	@override String get category_required => 'Kaydetmeden önce bir kategori seçin';
}

// Path: transfer.form.value_in_destiny
class _Translations$transfer$form$value_in_destiny$tr extends Translations$transfer$form$value_in_destiny$en {
	_Translations$transfer$form$value_in_destiny$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Hedefte aktarılan miktar';
	@override String amount_short({required Object amount}) => 'Hedef hesaba ${amount}';
}

// Path: budgets.progress.labels
class _Translations$budgets$progress$labels$tr extends Translations$budgets$progress$labels$en {
	_Translations$budgets$progress$labels$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Yolunda';
	@override String get active_overspending => 'Aşırı harcama';
	@override String get active_indeterminate => 'Aktif';
	@override String get success => 'Başarılı';
	@override String get fail => 'Bütçe aşıldı';
}

// Path: budgets.progress.description
class _Translations$budgets$progress$description$tr extends Translations$budgets$progress$description$en {
	_Translations$budgets$progress$description$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object remainingDays, required Object dailyAmount}) => 'Kalan ${remainingDays} gün için günde ${dailyAmount} harcayabilirsiniz';
	@override String active_overspending({required Object remainingDays, required Object dailyAmount}) => 'Tekrar rayına oturmak için, kalan ${remainingDays} gün boyunca harcamalarınızı günde ${dailyAmount} ile sınırlamalısınız';
	@override String active_indeterminate({required Object amount}) => 'Harcayabileceğiniz ${amount} kaldı.';
	@override String active_exceeded({required Object amount}) => 'Bütçe limitinizi ${amount} aştınız. Bu bütçe için herhangi bir gelir bulamazsanız, dönemin geri kalanında harcama yapmayı bırakmalısınız';
	@override String get success => 'Harika iş! Bu bütçe başarıyla tamamlandı. Harcamalarınızı yönetmek için bütçe oluşturmaya devam edin';
	@override String fail({required Object amount}) => 'Bütçeyi ${amount} aştınız. Bir dahaki sefere daha dikkatli olmaya çalışın!';
}

// Path: goals.type.income
class _Translations$goals$type$income$tr extends Translations$goals$type$income$en {
	_Translations$goals$type$income$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tasarruf Hedefi';
	@override String get descr => 'Para biriktirmek için ideal. Bakiye hedefinizi aştığında başarılı olursunuz.';
}

// Path: goals.type.expense
class _Translations$goals$type$expense$tr extends Translations$goals$type$expense$en {
	_Translations$goals$type$expense$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Harcama Hedefi';
	@override String get descr => 'Ne kadar harcadığınızı takip edin ve bir hedef tutara ulaşmayı amaçlayın. Bağışlar için ...';
}

// Path: goals.progress.labels
class _Translations$goals$progress$labels$tr extends Translations$goals$progress$labels$en {
	_Translations$goals$progress$labels$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Yolda';
	@override String get active_behind_schedule => 'Programın gerisinde';
	@override String get active_indeterminate => 'Aktif';
	@override String get success => 'Hedefe ulaşıldı';
	@override String get fail => 'Hedef başarısız oldu';
}

// Path: goals.progress.description
class _Translations$goals$progress$description$tr extends Translations$goals$progress$description$en {
	_Translations$goals$progress$description$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object remainingDays, required Object dailyAmount}) => 'Hedefinizi arama yolundasınız! Kalan ${remainingDays} gün boyunca günde ${dailyAmount} tasarruf etmelisiniz';
	@override String active_behind_schedule({required Object remainingDays, required Object dailyAmount}) => 'Programın gerisindesiniz. Hedefinize ${remainingDays} gün içinde ulaşmak için günde ${dailyAmount} tasarruf etmeniz gerekiyor';
	@override String active_indeterminate({required Object amount}) => 'Hedefinize ulaşmak için ${amount} daha fazlasına ihtiyacınız var.';
	@override String get success => 'Tebrikler! Hedefine ulaştın.';
	@override String fail({required Object amount}) => 'Hedefinizi ${amount} kadar kaçırdınız.';
}

// Path: debts.form.from_transaction
class _Translations$debts$form$from_transaction$tr extends Translations$debts$form$from_transaction$en {
	_Translations$debts$form$from_transaction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'From a transaction';
	@override String get tap_to_select => 'Tap to select a transaction';
}

// Path: debts.form.from_amount
class _Translations$debts$form$from_amount$tr extends Translations$debts$form$from_amount$en {
	_Translations$debts$form$from_amount$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'From an initial amount';
	@override String get description => 'This amount will not be taken into account for statistics';
}

// Path: debts.actions.edit
class _Translations$debts$actions$edit$tr extends Translations$debts$actions$edit$en {
	_Translations$debts$actions$edit$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Edit debt';
	@override String get success => 'Debt edited successfully';
}

// Path: debts.actions.delete
class _Translations$debts$actions$delete$tr extends Translations$debts$actions$delete$en {
	_Translations$debts$actions$delete$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get warning_header => 'Delete this debt?';
	@override String get warning_text => 'This action cannot be undone.';
}

// Path: debts.actions.add_register
class _Translations$debts$actions$add_register$tr extends Translations$debts$actions$add_register$en {
	_Translations$debts$actions$add_register$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add movement';
	@override String get success => 'Movement added';
	@override String get fab_label => 'Add register';
	@override String get modal_title => 'Add register to this debt';
	@override String get modal_subtitle => 'Choose an option';
}

// Path: debts.actions.link_transaction
class _Translations$debts$actions$link_transaction$tr extends Translations$debts$actions$link_transaction$en {
	_Translations$debts$actions$link_transaction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Link existing transaction';
	@override String get description => 'Choose a record to link';
	@override String get success => 'Transaction linked';
	@override String creating({required Object name}) => 'Creating a transaction linked to ${name}';
}

// Path: debts.actions.unlink_transaction
class _Translations$debts$actions$unlink_transaction$tr extends Translations$debts$actions$unlink_transaction$en {
	_Translations$debts$actions$unlink_transaction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Unlink from debt';
	@override String get warning_text => 'This transaction will no longer be associated.';
	@override String get success => 'Transaction unlinked';
}

// Path: debts.actions.new_transaction
class _Translations$debts$actions$new_transaction$tr extends Translations$debts$actions$new_transaction$en {
	_Translations$debts$actions$new_transaction$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Add new transaction';
	@override String get description => 'Create a new transaction linked to this debt';
}

// Path: debts.actions.create
class _Translations$debts$actions$create$tr extends Translations$debts$actions$create$en {
	_Translations$debts$actions$create$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Create debt';
	@override String get success => 'Debt created successfully';
}

// Path: backup.import.manual_import
class _Translations$backup$import$manual_import$tr extends Translations$backup$import$manual_import$en {
	_Translations$backup$import$manual_import$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Manuel içe aktarma';
	@override String get descr => 'İşlemleri manuel olarak .csv dosyasından içe aktarın';
	@override String get default_account => 'Varsayılan hesap';
	@override String get remove_default_account => 'Varsayılan hesabı kaldır';
	@override String get default_category => 'Varsayılan Kategori';
	@override String get select_a_column => '.csv\'den bir sütun seçin';
	@override List<String> get steps => [
		'Dosyanızı seçin',
		'Miktar için sütun',
		'Hesap için sütun',
		'Kategori için sütun',
		'Tarih için sütun',
		'diğer sütunlar',
	];
	@override List<String> get steps_descr => [
		'Cihazınızdan bir .csv dosyası seçin. Her sütunun adını açıklayan bir ilk satıra sahip olduğundan emin olun',
		'Her işlemin değerinin belirtildiği sütunu seçin. Giderler için negatif değerler ve gelirler için pozitif değerler kullanın. Ondalık ayırıcı olarak nokta kullanın',
		'Her işlemin ait olduğu hesabın belirtildiği sütunu seçin. İstediğiniz hesabı bulamamamız durumunda varsayılan bir hesap da seçebilirsiniz. Varsayılan bir hesap belirtilmezse, aynı adla bir tane oluşturacağız',
		'İşlem kategorisi adının bulunduğu sütunu belirtin. Kategoriyi bulamamamız durumunda işlemlere bu kategoriyi atayabilmemiz için varsayılan bir kategori belirtmeniz gerekir',
		'Her işlemin tarihinin belirtildiği sütunu seçin. Belirtilmezse, işlemler mevcut tarihle oluşturulacaktır',
		'Diğer isteğe bağlı işlem öznitelikleri için sütunları belirtir',
	];
	@override String success({required Object x}) => '${x} işlem başarıyla içe aktarıldı';
}

// Path: settings.general.language
class _Translations$settings$general$language$tr extends Translations$settings$general$language$en {
	_Translations$settings$general$language$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get section => 'Dil ve metinler';
	@override String get title => 'Uygulama dili';
	@override String get descr => 'Metinlerin uygulamada görüntüleneceği dil';
	@override String get help => 'Bu uygulamanın çevirilerine katkıda bulunmak isterseniz, <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>kılavuzumuza</a> başvurabilirsiniz';
}

// Path: settings.general.locale
class _Translations$settings$general$locale$tr extends Translations$settings$general$locale$en {
	_Translations$settings$general$locale$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Bölge';
	@override String get auto => 'Sistem';
	@override String get descr => 'Tarihler, sayılar için kullanılacak biçimi ayarlayın...';
	@override String get warn => 'Bölge değiştirildiğinde uygulama güncellenecektir';
	@override String get first_day_of_week => 'Haftanın ilk günü';
}

// Path: settings.security.biometric
class _Translations$settings$security$biometric$tr extends Translations$settings$security$biometric$en {
	_Translations$settings$security$biometric$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Use fingerprint/biometrics';
	@override String get descr => 'Require authentication when opening the app';
	@override String get section_title => 'Biyometrik kilit';
}

// Path: settings.transactions.style
class _Translations$settings$transactions$style$tr extends Translations$settings$transactions$style$en {
	_Translations$settings$transactions$style$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'İşlem stili';
	@override String get subtitle => 'İşlemlerin listelerde nasıl görüneceğini yapılandırın';
	@override String get show_tags => 'Etiketleri Göster';
	@override String get show_time => 'Saati Göster';
}

// Path: settings.transactions.swipe_actions
class _Translations$settings$transactions$swipe_actions$tr extends Translations$settings$transactions$swipe_actions$en {
	_Translations$settings$transactions$swipe_actions$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Kaydırma eylemleri';
	@override String get choose_description => 'Bu kaydırma yönünü kullanarak listedeki bir işlem öğesini kaydırdığınızda hangi eylemin tetikleneceğini seçin';
	@override String get swipe_left => 'Sola kaydırın';
	@override String get swipe_right => 'Sağa kaydırın';
	@override String get none => 'Eylem yok';
	@override String get toggle_reconciled => 'Mutabık kılınmayı aç/kapat';
	@override String get toggle_pending => 'Beklemede\'yi aç/kapat';
	@override String get toggle_voided => 'Geçiş iptal edildi';
	@override String get toggle_unreconciled => 'Mutabık kılınmayanları aç/kapat';
	@override String get remove_status => 'Durumu kaldır';
}

// Path: settings.transactions.default_values
class _Translations$settings$transactions$default_values$tr extends Translations$settings$transactions$default_values$en {
	_Translations$settings$transactions$default_values$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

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
class _Translations$settings$transactions$default_type$tr extends Translations$settings$transactions$default_type$en {
	_Translations$settings$transactions$default_type$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Default Type';
	@override String get modal_title => 'Select Default Type';
}

// Path: settings.appearance.theme
class _Translations$settings$appearance$theme$tr extends Translations$settings$appearance$theme$en {
	_Translations$settings$appearance$theme$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tema';
	@override String get auto => 'Sistem';
	@override String get light => 'Açık';
	@override String get dark => 'Koyu';
}

// Path: more.about_us.legal
class _Translations$more$about_us$legal$tr extends Translations$more$about_us$legal$en {
	_Translations$more$about_us$legal$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Yasal bilgiler';
	@override String get privacy => 'Gizlilik politikası';
	@override String get terms => 'Kullanım koşulları';
	@override String get licenses => 'Lisanslar';
}

// Path: more.about_us.project
class _Translations$more$about_us$project$tr extends Translations$more$about_us$project$en {
	_Translations$more$about_us$project$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get display => 'Proje';
	@override String get contributors => 'Katkıda bulunanlar';
	@override String get contributors_descr => 'NITIDO\'in büyümesini sağlayan tüm geliştiriciler';
	@override String get contact => 'Bize ulaşın';
}

// Path: general.time.ranges.types
class _Translations$general$time$ranges$types$tr extends Translations$general$time$ranges$types$en {
	_Translations$general$time$ranges$types$tr._(TranslationsTr root) : this._root = root, super.internal(root);

	final TranslationsTr _root; // ignore: unused_field

	// Translations
	@override String get cycle => 'Döngüler';
	@override String get last_days => 'Son günler';
	@override String last_days_form({required Object x}) => 'Önceki ${x} gün';
	@override String get all => 'Her Zaman';
	@override String get date_range => 'Özel aralık';
}

/// The flat map containing all translations for locale <tr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsTr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'İptal',
			'ui_actions.confirm' => 'Onayla',
			'ui_actions.continue_text' => 'Devam Et',
			'ui_actions.save' => 'Kaydet',
			'ui_actions.save_changes' => 'Değişiklikleri Kaydet',
			'ui_actions.close_and_save' => 'Kaydet ve Kapat',
			'ui_actions.add' => 'Ekle',
			'ui_actions.edit' => 'Düzenle',
			'ui_actions.delete' => 'Sil',
			'ui_actions.see_more' => 'Daha Fazla Gör',
			'ui_actions.select_all' => 'Tümünü Seç',
			'ui_actions.deselect_all' => 'Tüm Seçimi Kaldır',
			'ui_actions.select' => 'Seç',
			'ui_actions.search' => 'Ara',
			'ui_actions.filter' => 'Filtrele',
			'ui_actions.reset' => 'Sıfırla',
			'ui_actions.submit' => 'Gönder',
			'ui_actions.next' => 'Sonraki',
			'ui_actions.previous' => 'Önceki',
			'ui_actions.back' => 'Geri',
			'ui_actions.reload' => 'Yenile',
			'ui_actions.view' => 'Görüntüle',
			'ui_actions.download' => 'İndir',
			'ui_actions.upload' => 'Yükle',
			'ui_actions.retry' => 'Tekrar Dene',
			'ui_actions.copy' => 'Kopyala',
			'ui_actions.paste' => 'Yapıştır',
			'ui_actions.undo' => 'Geri Al',
			'ui_actions.redo' => 'İleri Al',
			'ui_actions.open' => 'Aç',
			'ui_actions.close' => 'Kapat',
			'ui_actions.apply' => 'Uygula',
			'ui_actions.discard' => 'Vazgeç',
			'ui_actions.refresh' => 'Yenile',
			'ui_actions.share' => 'Paylaş',
			'general.or' => 'veya',
			'general.understood' => 'Anlaşıldı',
			'general.unspecified' => 'Belirtilmemiş',
			'general.quick_actions' => 'Hızlı İşlemler',
			'general.details' => 'Detaylar',
			'general.balance' => 'Bakiye',
			'general.account' => 'Hesap',
			'general.accounts' => 'Hesaplar',
			'general.categories' => 'Kategoriler',
			'general.category' => 'Kategori',
			'general.today' => 'Bugün',
			'general.yesterday' => 'Dün',
			'general.filters' => 'Filtreler',
			'general.empty_warn' => 'Ups! Burası çok boş',
			'general.search_no_results' => 'Arama kriterlerinizle eşleşen öğe yok',
			'general.insufficient_data' => 'Yetersiz veri',
			'general.show_more_fields' => 'Daha fazla alan göster',
			'general.show_less_fields' => 'Daha az alan göster',
			'general.tap_to_search' => 'Aramak için dokunun',
			'general.delete_success' => 'Öğe başarıyla silindi',
			'general.leave_without_saving.title' => 'Kaydetmeden ayrılmak mı istiyorsunuz?',
			'general.leave_without_saving.message' => 'Kaydedilmemiş değişiklikleriniz var, bunları kaydetmeden ayrılmak istediğinizden emin misiniz?',
			'general.clipboard.success' => ({required Object x}) => '${x} panoya kopyalandı',
			'general.clipboard.error' => 'Kopyalama hatası',
			'general.time.start_date' => 'Başlangıç tarihi',
			'general.time.end_date' => 'Bitiş tarihi',
			'general.time.from_date' => 'Başlangıç tarihi',
			'general.time.until_date' => 'Bitiş tarihi',
			'general.time.date' => 'Tarih',
			'general.time.datetime' => 'Tarih ve saat',
			'general.time.time' => 'Saat',
			'general.time.each' => 'Her',
			'general.time.after' => 'Sonra',
			'general.time.ranges.display' => 'Zaman aralığı',
			'general.time.ranges.it_repeat' => 'Tekrarlar',
			'general.time.ranges.it_ends' => 'Biter',
			'general.time.ranges.forever' => 'Sonsuza kadar',
			'general.time.ranges.types.cycle' => 'Döngüler',
			'general.time.ranges.types.last_days' => 'Son günler',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => 'Önceki ${x} gün',
			'general.time.ranges.types.all' => 'Her Zaman',
			'general.time.ranges.types.date_range' => 'Özel aralık',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Her ${range}', other: 'Her ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object day, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${day} tarihine kadar her ${range}', other: '${day} tarihine kadar her ${n} ${range}', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Her ${range} ${limit} kez', other: 'Her ${n} ${range} ${limit} kez', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Her ${range} bir kez', other: 'Her ${n} ${range} bir kez', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Ay', other: 'Aylar', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Yıl', other: 'Yıllar', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Gün', other: 'Günler', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Hafta', other: 'Haftalar', ), 
			'general.time.periodicity.display' => 'Tekrarlama',
			'general.time.periodicity.no_repeat' => 'Tekrarlama yok',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Tekrar', other: 'Tekrarlar', ), 
			'general.time.periodicity.diary' => 'Günlük',
			'general.time.periodicity.monthly' => 'Aylık',
			'general.time.periodicity.annually' => 'Yıllık',
			'general.time.periodicity.quaterly' => 'Üç Aylık',
			'general.time.periodicity.weekly' => 'Haftalık',
			'general.time.periodicity.custom' => 'Özel',
			'general.time.periodicity.infinite' => 'Her Zaman',
			'general.time.current.monthly' => 'Bu ay',
			'general.time.current.annually' => 'Bu yıl',
			'general.time.current.quaterly' => 'Bu çeyrek',
			'general.time.current.weekly' => 'Bu hafta',
			'general.time.current.infinite' => 'Sonsuza dek',
			'general.time.current.custom' => 'Özel Aralık',
			'general.time.all.diary' => 'Her gün',
			'general.time.all.monthly' => 'Her ay',
			'general.time.all.annually' => 'Her yıl',
			'general.time.all.quaterly' => 'Her çeyrek',
			'general.time.all.weekly' => 'Her hafta',
			'general.transaction_order.display' => 'İşlemleri sırala',
			'general.transaction_order.category' => 'Kategoriye göre',
			'general.transaction_order.quantity' => 'Miktara göre',
			'general.transaction_order.date' => 'Tarihe göre',
			'general.validations.form_error' => 'Devam etmek için belirtilen alanları düzeltin',
			'general.validations.required' => 'Gerekli alan',
			'general.validations.positive' => 'Pozitif olmalı',
			'general.validations.min_number' => ({required Object x}) => '${x} değerinden büyük olmalı',
			'general.validations.max_number' => ({required Object x}) => '${x} değerinden küçük olmalı',
			'home.title' => 'Gösterge Paneli',
			'home.filter_transactions' => 'İşlemleri filtrele',
			'home.hello_day' => 'Günaydın,',
			'home.hello_night' => 'İyi geceler,',
			'home.thanks_for_trusting' => 'Bize güvendiğiniz için teşekkürler ❤️',
			'home.total_balance' => 'Toplam bakiye',
			'home.my_accounts' => 'Hesaplarım',
			'home.active_accounts' => 'Aktif hesaplar',
			'home.no_accounts' => 'Henüz hesap oluşturulmadı',
			'home.no_accounts_descr' => 'NITIDO\'in tüm sihrini kullanmaya başlayın. İşlem eklemeye başlamak için en az bir hesap oluşturun',
			'home.last_transactions' => 'Son işlemler',
			'home.should_create_account_header' => 'Ups!',
			'home.should_create_account_message' => 'İşlem oluşturmaya başlamadan önce en az bir arşivlenmemiş hesabınız olmalıdır',
			'financial_health.display' => 'Finansal sağlık',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Çok iyi!'; case GenderContext.female: return 'Çok iyi!'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'İyi'; case GenderContext.female: return 'İyi'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Ortalama'; case GenderContext.female: return 'Ortalama'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Fena'; case GenderContext.female: return 'Fena'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Çok Kötü'; case GenderContext.female: return 'Çok Kötü'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Yetersiz veri'; case GenderContext.female: return 'Yetersiz veri'; } }, 
			'financial_health.review.descr.insufficient_data' => 'Finansal sağlığınızı hesaplamak için yeterli giderimiz yok gibi görünüyor. Size yardımcı olmamıza izin vermek için bu dönemde bazı giderler/gelirler ekleyin!',
			'financial_health.review.descr.very_good' => 'Tebrikler! Finansal sağlığınız muazzam. İyi gidişatınızı sürdürmenizi ve NITIDO ile öğrenmeye devam etmenizi umuyoruz',
			'financial_health.review.descr.good' => 'Harika! Finansal sağlığınız iyi. Daha da fazla nasıl tasarruf edebileceğinizi görmek için analiz sekmesini ziyaret edin!',
			'financial_health.review.descr.normal' => 'Finansal sağlığınız bu dönem için nüfusun geri kalanının ortalamasına az çok eşit',
			'financial_health.review.descr.bad' => 'Görünüşe göre mali durumunuz henüz en iyi seviyede değil. Finanslarınız hakkında daha fazla bilgi edinmek için grafiklerin geri kalanını inceleyin',
			'financial_health.review.descr.very_bad' => 'Hmm, finansal sağlığınız olması gerekenden çok düşük. Finanslarınız hakkında daha fazla bilgi edinmek için grafiklerin geri kalanını inceleyin',
			'financial_health.months_without_income.title' => 'Hayatta kalma oranı',
			'financial_health.months_without_income.subtitle' => 'Bakiyeniz göz önüne alındığında, gelirsiz kalabileceğiniz süre',
			'financial_health.months_without_income.text_zero' => 'Bu gider oranında gelirsiz bir ay bile dayanamazsınız!',
			'financial_health.months_without_income.text_one' => 'Bu gider oranında yaklaşık bir ay gelirsiz yaşayabilirsiniz!',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'Bu harcama oranında yaklaşık <b>${n} ay</b> gelir olmadan yaşayabilirsiniz.',
			'financial_health.months_without_income.text_infinite' => 'Bu harcama oranında yaklaşık <b>tüm hayatınız boyunca</b> gelir olmadan yaşayabilirsiniz.',
			'financial_health.months_without_income.suggestion' => 'Bu oranın her zaman en az 5 ayın üzerinde tutulması gerektiğini unutmayın. Yeterli birikiminiz olmadığını görürseniz, gereksiz harcamaları azaltın.',
			'financial_health.months_without_income.insufficient_data' => 'Gelirsiz kaç ay hayatta kalabileceğinizi hesaplamak için yeterli giderimiz yok gibi görünüyor. Birkaç işlem girin ve finansal sağlığınızı kontrol etmek için buraya geri gelin',
			'financial_health.savings_percentage.title' => 'Tasarruf yüzdesi',
			'financial_health.savings_percentage.subtitle' => 'Gelirinizin ne kadarı bu dönemde harcanmıyor',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Tebrikler! Bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız. Görünüşe göre zaten bir uzmansınız, iyi iş çıkarmaya devam edin!',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Tebrikler, bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız.',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'Bu dönemde gelirinizin <b>${value}%</b>\'sini tasarruf etmeyi başardınız. Ancak, hala çok daha fazlasını yapabileceğinizi düşünüyoruz!',
			'financial_health.savings_percentage.text.very_bad' => 'Vay canına, bu dönemde hiçbir şey biriktirmeyi başaramadınız.',
			'financial_health.savings_percentage.suggestion' => 'Kazandığınızın en az %15-20\'sini biriktirmenin tavsiye edildiğini unutmayın.',
			'stats.title' => 'İstatistikler',
			'stats.balance' => 'Bakiye',
			'stats.final_balance' => 'Son bakiye',
			'stats.balance_by_account' => 'Hesaplara göre bakiye',
			'stats.balance_by_account_subtitle' => 'Paramın çoğunu nerede tutuyorum?',
			'stats.balance_by_currency' => 'Para birimine göre bakiye',
			'stats.balance_by_currency_subtitle' => 'Yabancı para biriminde ne kadar param var?',
			'stats.balance_evolution' => 'Bakiye trendi',
			'stats.balance_evolution_subtitle' => 'Eskisinden daha çok param var mı?',
			'stats.compared_to_previous_period' => 'Önceki döneme göre',
			'stats.cash_flow' => 'Nakit akışı',
			'stats.cash_flow_subtitle' => 'Kazandığımdan daha az mı harcıyorum?',
			'stats.by_periods' => 'Dönemlere göre',
			'stats.by_categories' => 'Kategorilere göre',
			'stats.by_tags' => 'Etiketlere göre',
			'stats.distribution' => 'Dağıtım',
			'stats.finance_health_resume' => 'Özet',
			'stats.finance_health_breakdown' => 'Detaylı Analiz',
			'icon_selector.name' => 'İsim:',
			'icon_selector.icon' => 'İkon',
			'icon_selector.color' => 'Renk',
			'icon_selector.select_icon' => 'Bir ikon seçin',
			'icon_selector.select_color' => 'Bir renk seçin',
			'icon_selector.custom_color' => 'Özel renk',
			'icon_selector.current_color_selection' => 'Mevcut seçim',
			'icon_selector.select_account_icon' => 'Hesabınızı tanımlayın',
			'icon_selector.select_category_icon' => 'Kategorinizi tanımlayın',
			'icon_selector.scopes.transport' => 'Ulaşım',
			'icon_selector.scopes.money' => 'Para',
			'icon_selector.scopes.food' => 'Gıda',
			'icon_selector.scopes.medical' => 'Sağlık',
			'icon_selector.scopes.entertainment' => 'Eğlence',
			'icon_selector.scopes.technology' => 'Teknoloji',
			'icon_selector.scopes.other' => 'Diğerleri',
			'icon_selector.scopes.logos_financial_institutions' => 'Finans kuruluşları',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'İşlem', other: 'İşlemler', ), 
			'transaction.select' => 'Select a transaction',
			'transaction.create' => 'Yeni işlem',
			'transaction.new_income' => 'Yeni gelir',
			'transaction.new_expense' => 'Yeni gider',
			'transaction.new_success' => 'İşlem başarıyla oluşturuldu',
			'transaction.edit' => 'İşlemi düzenle',
			'transaction.edit_success' => 'İşlem başarıyla düzenlendi',
			'transaction.edit_multiple' => 'İşlemleri düzenle',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} işlem başarıyla düzenlendi',
			'transaction.duplicate' => 'İşlemi kopyala',
			'transaction.duplicate_short' => 'Kopyala',
			'transaction.duplicate_warning_message' => 'Aynısı olan bir işlem bu tarih ile oluşturulacaktır, devam etmek istiyor musunuz?',
			'transaction.duplicate_success' => 'İşlem başarıyla kopyalandı',
			'transaction.delete' => 'İşlemi sil',
			'transaction.delete_warning_message' => 'Bu eylem geri alınamaz. Hesaplarınızın mevcut bakiyesi ve tüm istatistikleriniz yeniden hesaplanacaktır',
			'transaction.delete_success' => 'İşlem başarıyla silindi',
			'transaction.delete_multiple' => 'İşlemleri sil',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'Bu eylem geri alınamaz ve ${x} işlem silinecektir. Hesaplarınızın mevcut bakiyesi ve tüm istatistikleriniz yeniden hesaplanacaktır',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} işlem başarıyla silindi',
			'transaction.details' => 'Hareket detayları',
			'transaction.next_payments.accept' => 'Kabul et',
			'transaction.next_payments.skip' => 'Atla',
			'transaction.next_payments.skip_success' => 'İşlem başarıyla atlandı',
			'transaction.next_payments.skip_dialog_title' => 'İşlemi atla',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'Bu eylem geri alınamaz. Bir sonraki hareketin tarihini ${date} olarak değiştireceğiz',
			'transaction.next_payments.accept_today' => 'Bugün kabul et',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Gerekli tarihte kabul et (${date})',
			'transaction.next_payments.accept_dialog_title' => 'İşlemi kabul et',
			'transaction.next_payments.accept_dialog_msg_single' => 'İşlemin yeni durumu boş olacaktır. İstediğiniz zaman bu işlemin durumunu yeniden düzenleyebilirsiniz',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'Bu eylem ${date} tarihli yeni bir işlem oluşturacaktır. İşlem sayfasında bu işlemin detaylarını kontrol edebileceksiniz',
			'transaction.next_payments.recurrent_rule_finished' => 'Tekrarlama kuralı tamamlandı, yapılacak başka ödeme yok!',
			'transaction.list.all' => 'Tüm İşlemler',
			'transaction.list.empty' => 'Burada görüntülenecek işlem bulunamadı. Uygulamaya birkaç işlem ekleyin, belki bir dahaki sefere daha şanslı olursunuz.',
			'transaction.list.searcher_placeholder' => 'Kategoriye, açıklamaya göre ara...',
			'transaction.list.searcher_no_results' => 'Arama kriterlerine uyan işlem bulunamadı',
			'transaction.list.loading' => 'Daha fazla işlem yükleniyor...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} seçildi', other: '${n} seçildi', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} işlem seçildi', other: '${n} işlem seçildi', ), 
			'transaction.list.bulk_edit.dates' => 'Tarihleri düzenle',
			'transaction.list.bulk_edit.categories' => 'Kategorileri düzenle',
			'transaction.list.bulk_edit.status' => 'Durumları düzenle',
			'transaction.filters.title' => 'İşlem filtreleri',
			'transaction.filters.from_value' => 'Miktardan',
			'transaction.filters.to_value' => 'Miktara kadar',
			'transaction.filters.from_value_def' => ({required Object x}) => '${x} dan',
			'transaction.filters.to_value_def' => ({required Object x}) => '${x} a kadar',
			'transaction.filters.from_date_def' => ({required Object date}) => '${date} tarihinden',
			'transaction.filters.to_date_def' => ({required Object date}) => '${date} tarihine kadar',
			'transaction.filters.reset' => 'Filtreleri sıfırla',
			'transaction.filters.saved.title' => 'Kaydedilen filtreler',
			'transaction.filters.saved.new_title' => 'Yeni Filtre',
			'transaction.filters.saved.edit_title' => 'Filtreyi Düzenle',
			'transaction.filters.saved.name_label' => 'Filtre Adı',
			'transaction.filters.saved.name_hint' => 'Özel filtrem',
			'transaction.filters.saved.save_dialog_title' => 'Filtreyi Kaydet',
			'transaction.filters.saved.save_tooltip' => 'Mevcut filtreyi kaydet',
			'transaction.filters.saved.load_tooltip' => 'Kaydedilen filtreyi yükle',
			'transaction.filters.saved.empty_title' => 'Kaydedilen filtre bulunamadı',
			'transaction.filters.saved.empty_description' => 'Filtreleri daha sonra hızlıca erişmek için buraya kaydedin.',
			'transaction.filters.saved.save_success' => 'Filtre başarıyla kaydedildi',
			'transaction.filters.saved.delete_success' => 'Filtre başarıyla silindi',
			'transaction.form.validators.zero' => 'Bir işlemin değeri sıfıra eşit olamaz',
			'transaction.form.validators.date_max' => 'Seçilen tarih, güncel tarihten sonra. İşlem askıda olarak eklenecektir',
			'transaction.form.validators.date_after_account_creation' => 'Bir işlemin tarihi, ait olduğu hesabın oluşturulma tarihinden önce olamaz',
			'transaction.form.validators.negative_transfer' => 'Bir transferin parasal değeri negatif olamaz',
			'transaction.form.validators.transfer_between_same_accounts' => 'Kaynak ve hedef hesap aynı olamaz',
			'transaction.form.validators.category_required' => 'Kaydetmeden önce bir kategori seçin',
			'transaction.form.title' => 'İşlem başlığı',
			'transaction.form.title_short' => 'Başlık',
			'transaction.form.value' => 'İşlem değeri',
			'transaction.form.tap_to_see_more' => 'Daha fazla detay görmek için dokunun',
			'transaction.form.no_tags' => '-- Etiket yok --',
			'transaction.form.description' => 'Açıklama',
			'transaction.form.description_info' => 'Bu işlem hakkında daha detaylı bir açıklama girmek için buraya dokunun',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => '${currency} için kur',
			'transaction.form.exchange_to_preferred_in_date' => 'İşlem tarihinde',
			'transaction.reversed.title' => 'Ters işlem',
			'transaction.reversed.title_short' => 'Ters. iş.',
			'transaction.reversed.description_for_expenses' => 'Bir gider işlemi olmasına rağmen, pozitif bir tutara sahiptir. Bu tür işlemler, bir geri ödeme veya bir borcun ödenmesi gibi daha önce kaydedilmiş bir giderin iadesini temsil etmek için kullanılabilir.',
			'transaction.reversed.description_for_incomes' => 'Bir gelir işlemi olmasına rağmen, negatif bir tutara sahiptir. Bu tür işlemler, hatalı kaydedilmiş bir geliri geçersiz kılmak veya düzeltmek, para iadesini veya geri ödemesini yansıtmak veya borç ödemesini kaydetmek için kullanılabilir.',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Durum', other: 'Durumlar', ), 
			'transaction.status.display_long' => 'İşlem durumu',
			'transaction.status.tr_status' => ({required Object status}) => '${status} işlemi',
			'transaction.status.none' => 'Durumsuz',
			'transaction.status.none_descr' => 'Belirli bir durumu olmayan işlem',
			'transaction.status.reconciled' => 'Mutabık',
			'transaction.status.reconciled_descr' => 'Bu işlem zaten onaylandı ve bankanızdaki gerçek bir işleme karşılık geliyor',
			'transaction.status.unreconciled' => 'Mutabık değil',
			'transaction.status.unreconciled_descr' => 'Bu işlem henüz doğrulanmadı ve bu nedenle henüz gerçek banka hesaplarınızda görünmüyor. Ancak, NITIDO\'deki bakiyelerin ve istatistiklerin hesaplanması için sayılır',
			'transaction.status.pending' => 'Beklemede',
			'transaction.status.pending_descr' => 'Bu işlem bekliyor ve bu nedenle bakiyeler ve istatistikler hesaplanırken dikkate alınmayacaktır',
			'transaction.status.voided' => 'İptal Edildi',
			'transaction.status.voided_descr' => 'Ödeme hatası veya başka herhangi bir nedenden dolayı geçersiz kılınan/iptal edilen işlem. Bakiyeler ve istatistikler hesaplanırken dikkate alınmayacaktır',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'İşlem türü', other: 'İşlem türleri', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Gelir', other: 'Gelirler', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Gider', other: 'Giderler', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Transfer', other: 'Transferler', ), 
			'transfer.display' => 'Transfer',
			'transfer.transfers' => 'Transferler',
			'transfer.transfer_to' => ({required Object account}) => '${account} hesabına transfer',
			'transfer.create' => 'Yeni Transfer',
			'transfer.need_two_accounts_warning_header' => 'Ups!',
			'transfer.need_two_accounts_warning_message' => 'Bu eylemi gerçekleştirmek için en az iki hesaba ihtiyaç vardır. Bu hesabın mevcut bakiyesini ayarlamanız veya düzenlemeniz gerekiyorsa, düzenle düğmesine tıklayın',
			'transfer.form.from' => 'Kaynak hesap',
			'transfer.form.to' => 'Hedef hesap',
			'transfer.form.value_in_destiny.title' => 'Hedefte aktarılan miktar',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => 'Hedef hesaba ${amount}',
			'recurrent_transactions.title' => 'Tekrarlayan işlemler',
			'recurrent_transactions.title_short' => 'Tekr. işl.',
			'recurrent_transactions.empty' => 'Görünüşe göre tekrarlayan herhangi bir işleminiz yok. Aylık, yıllık veya haftalık tekrarlayan bir işlem oluşturun, burada görünecektir',
			'recurrent_transactions.total_expense_title' => 'Dönem başına toplam gider',
			'recurrent_transactions.total_expense_descr' => '* Her tekrarın başlangıç ​​ve bitiş tarihi dikkate alınmadan',
			'recurrent_transactions.details.title' => 'Tekrarlayan işlem',
			'recurrent_transactions.details.descr' => 'Bu işlem için sonraki hareketler aşağıda gösterilmektedir. İlk hareketi kabul edebilir veya bu hareketi atlayabilirsiniz',
			'recurrent_transactions.details.last_payment_info' => 'Bu hareket, tekrar kuralının sonuncusudur, bu nedenle bu eylemi onaylarken bu kural otomatik olarak silinecektir',
			'recurrent_transactions.details.delete_header' => 'Tekrarlayan işlemi sil',
			'recurrent_transactions.details.delete_message' => 'Bu eylem geri alınamaz ve zaten onayladığınız/ödediğiniz işlemleri etkilemez',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => '${x}g gecikti',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: '${n} gün içinde', other: '${n} gün içinde', ), 
			'account.details' => 'Hesap detayları',
			'account.date' => 'Açılış tarihi',
			'account.close_date' => 'Kapanış tarihi',
			'account.reopen' => 'Hesabı yeniden aç',
			'account.reopen_short' => 'Yeniden aç',
			'account.reopen_descr' => 'Bu hesabı yeniden açmak istediğinizden emin misiniz?',
			'account.balance' => 'Hesap bakiyesi',
			'account.n_transactions' => 'İşlem sayısı',
			'account.add_money' => 'Para ekle',
			'account.withdraw_money' => 'Para çek',
			'account.no_accounts' => 'Burada görüntülenecek işlem bulunamadı. Alttaki \'+\' düğmesine tıklayarak bir işlem ekleyin',
			'account.types.title' => 'Hesap türü',
			'account.types.warning' => 'Hesap türü seçildikten sonra gelecekte değiştirilemez',
			'account.types.normal' => 'Normal hesap',
			'account.types.normal_descr' => 'Günlük mali durumunuzu kaydetmek için kullanışlıdır. En yaygın hesaptır, giderler, gelirler eklemenize olanak tanır...',
			'account.types.saving' => 'Tasarruf hesabı',
			'account.types.saving_descr' => 'Yalnızca diğer hesaplardan para ekleyebilecek ve çekebileceksiniz. Para biriktirmeye başlamak için mükemmel',
			'account.form.name' => 'Hesap adı',
			'account.form.name_placeholder' => 'Örn: Tasarruf hesabı',
			'account.form.notes' => 'Notlar',
			'account.form.notes_placeholder' => 'Bu hesap hakkında bazı notlar/açıklama yazın',
			'account.form.initial_balance' => 'Başlangıç ​​bakiyesi',
			'account.form.current_balance' => 'Mevcut bakiye',
			'account.form.create' => 'Hesap oluştur',
			'account.form.edit' => 'Hesabı düzenle',
			'account.form.currency_not_found_warn' => 'Bu para birimi için döviz kurları hakkında bilginiz yok. Varsayılan döviz kuru olarak 1.0 kullanılacaktır. Bunu ayarlardan değiştirebilirsiniz',
			'account.form.already_exists' => 'Aynı ada sahip başka bir hesap zaten var, lütfen başka bir tane yazın',
			'account.form.tr_before_opening_date' => 'Bu hesapta açılış tarihinden önce bir tarihe sahip işlemler var',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.delete.warning_header' => 'Hesap silinsin mi?',
			'account.delete.warning_text' => 'Bu eylem bu hesabı ve tüm işlemlerini silecektir',
			'account.delete.success' => 'Hesap başarıyla silindi',
			'account.close.title' => 'Hesabı kapat',
			'account.close.title_short' => 'Kapat',
			'account.close.warn' => 'Bu hesap artık belirli listelerde görünmeyecek ve aşağıda belirtilen tarihten sonra bu hesapta işlem oluşturamayacaksınız. Bu eylem herhangi bir işlemi veya bakiyeyi etkilemez ve ayrıca bu hesabı istediğiniz zaman yeniden açabilirsiniz.',
			'account.close.should_have_zero_balance' => 'Kapatmak için bu hesabın mevcut bakiyesi 0 olmalıdır. Lütfen devam etmeden önce hesabı düzenleyin',
			'account.close.should_have_no_transactions' => 'Bu hesap, belirtilen kapanış tarihinden sonra işlemlere sahip. Devam etmeden önce bunları silin veya hesabın kapanış tarihini düzenleyin',
			'account.close.success' => 'Hesap başarıyla kapatıldı',
			'account.close.unarchive_succes' => 'Hesap başarıyla yeniden açıldı',
			'account.select.one' => 'Bir hesap seçin',
			'account.select.all' => 'Tüm hesaplar',
			'account.select.multiple' => 'Hesapları seçin',
			'currencies.currency_converter' => 'Para birimi dönüştürücü',
			'currencies.currency' => 'Para birimi',
			'currencies.currency_settings' => 'Para birimi ayarları',
			'currencies.currency_manager' => 'Para birimi yöneticisi',
			'currencies.currency_manager_descr' => 'Para biriminizi ve diğerleriyle döviz kurlarını yapılandırın',
			'currencies.preferred_currency' => 'Tercih edilen/temel para birimi',
			'currencies.tap_to_change_preferred_currency' => 'Değiştirmek için dokunun',
			'currencies.change_preferred_currency_title' => 'Tercih edilen para birimini değiştir',
			'currencies.change_preferred_currency_msg' => 'Tüm istatistikler ve bütçeler bundan sonra bu para biriminde görüntülenecektir. Hesaplar ve işlemler sahip oldukları para birimini koruyacaktır. Devam etmek istiyor musunuz?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'Para birimi, kullanıcı para birimine eşit olamaz',
			'currencies.exchange_rate_form.override_existing_warn' => 'Bu tarihte bu para birimi için bir döviz kuru zaten mevcut. Devam ederseniz öncekinin üzerine yazılacak',
			'currencies.exchange_rate_form.specify_a_currency' => 'Lütfen bir para birimi belirtin',
			'currencies.exchange_rate_form.add' => 'Döviz kuru ekle',
			'currencies.exchange_rate_form.add_success' => 'Döviz kuru başarıyla eklendi',
			'currencies.exchange_rate_form.edit' => 'Döviz kurunu düzenle',
			'currencies.exchange_rate_form.edit_success' => 'Döviz kuru başarıyla düzenlendi',
			'currencies.exchange_rate_form.remove_all' => 'Tüm döviz kurlarını sil',
			'currencies.exchange_rate_form.remove_all_warning' => 'Bu işlem geri alınamaz ve bu para biriminin tüm döviz kurlarını silecektir',
			'currencies.types.display' => 'Para birimi türü',
			'currencies.types.fiat' => 'FIAT',
			'currencies.types.crypto' => 'Kripto para birimi',
			'currencies.types.other' => 'Diğer',
			'currencies.currency_form.name' => 'Ekran adı',
			'currencies.currency_form.code' => 'Para Birimi Kodu',
			'currencies.currency_form.symbol' => 'Sembol',
			'currencies.currency_form.decimal_digits' => 'Ondalık Basamaklar',
			'currencies.currency_form.create' => 'Para birimi oluştur',
			'currencies.currency_form.create_success' => 'Para birimi başarıyla oluşturuldu',
			'currencies.currency_form.edit' => 'Para birimini düzenle',
			'currencies.currency_form.edit_success' => 'Para birimi başarıyla düzenlendi',
			'currencies.currency_form.delete' => 'Para birimini sil',
			'currencies.currency_form.delete_success' => 'Para birimi başarıyla silindi',
			'currencies.currency_form.already_exists' => 'Bu koda sahip bir para birimi zaten mevcut. Düzenlemek isteyebilirsiniz',
			'currencies.delete_all_success' => 'Döviz kurları başarıyla silindi',
			'currencies.historical' => 'Geçmiş oranlar',
			'currencies.historical_empty' => 'Bu para birimi için geçmiş döviz kuru bulunamadı',
			'currencies.exchange_rate' => 'Döviz kuru',
			'currencies.exchange_rates' => 'Döviz kurları',
			'currencies.min_exchange_rate' => 'Asgari döviz kuru',
			'currencies.max_exchange_rate' => 'Maksimum döviz kuru',
			'currencies.empty' => 'Buraya döviz kurları ekleyin, böylece temel para biriminizden farklı para birimlerinde hesaplarınız varsa grafiklerimiz daha doğru olur',
			'currencies.select_a_currency' => 'Bir para birimi seçin',
			'currencies.search' => 'Adına veya para birimi koduna göre arayın',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Etiket', other: 'Etiketler', ), 
			'tags.form.name' => 'Etiket adı',
			'tags.form.description' => 'Açıklama',
			'tags.select.title' => 'Etiketleri seçin',
			'tags.select.all' => 'Tüm etiketler',
			'tags.empty_list' => 'Henüz etiket oluşturmadınız. Etiketler ve kategoriler, hareketlerinizi kategorize etmek için harika bir yoldur',
			'tags.without_tags' => 'Etiketsiz',
			'tags.add' => 'Etiket ekle',
			'tags.create' => 'Etiket oluştur',
			'tags.create_success' => 'Etiket başarıyla oluşturuldu',
			'tags.already_exists' => 'Bu etiket adı zaten var. Düzenlemek isteyebilirsiniz',
			'tags.edit' => 'Etiketi düzenle',
			'tags.edit_success' => 'Etiket başarıyla düzenlendi',
			'tags.delete_success' => 'Kategori başarıyla silindi',
			'tags.delete_warning_header' => 'Etiket silinsin mi?',
			'tags.delete_warning_message' => 'Bu eylem bu etikete sahip işlemleri silmez.',
			'categories.unknown' => 'Bilinmeyen kategori',
			'categories.create' => 'Kategori oluştur',
			'categories.create_success' => 'Kategori başarıyla oluşturuldu',
			'categories.new_category' => 'Yeni kategori',
			'categories.already_exists' => 'Bu kategorinin adı zaten var. Belki düzenlemek istersiniz',
			'categories.edit' => 'Kategoriyi düzenle',
			'categories.edit_success' => 'Kategori başarıyla düzenlendi',
			'categories.name' => 'Kategori adı',
			'categories.type' => 'Kategori türü',
			'categories.both_types' => 'Her iki tür',
			'categories.subcategories' => 'Alt kategoriler',
			'categories.subcategories_add' => 'Alt kategori ekle',
			'categories.make_parent' => 'Kategoriye yap',
			'categories.make_child' => 'Alt kategori yap',
			'categories.make_child_warning1' => ({required Object destiny}) => 'Bu kategori ve alt kategorileri <b>${destiny}</b>\'nin alt kategorileri olacaktır.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'İşlemleri <b>(${x})</b>, <b>${destiny}</b> kategorisi içinde oluşturulan yeni alt kategorilere taşınacaktır.',
			'categories.make_child_success' => 'Alt kategoriler başarıyla oluşturuldu',
			'categories.merge' => 'Başka bir kategoriyle birleştir',
			'categories.merge_warning1' => ({required Object from, required Object x, required Object destiny}) => '<b>${from}</b> kategorisiyle ilişkili tüm işlemler (${x}), <b>${destiny}</b> kategorisine taşınacaktır.',
			'categories.merge_warning2' => ({required Object from}) => '<b>${from}</b> kategorisi geri dönüşü olmayacak şekilde silinecektir.',
			'categories.merge_success' => 'Kategori başarıyla birleştirildi',
			'categories.delete_success' => 'Kategori başarıyla silindi',
			'categories.delete_warning_header' => 'Kategori silinsin mi?',
			'categories.delete_warning_message' => ({required Object x}) => 'Bu eylem, bu kategoriyle ilgili tüm işlemleri <b>(${x})</b> geri dönüşü olmayacak şekilde silecektir.',
			'categories.select.title' => 'Kategori seçin',
			'categories.select.select_one' => 'Bir kategori seçin',
			'categories.select.select_subcategory' => 'Bir alt kategori seçin',
			'categories.select.without_subcategory' => 'Alt kategori olmadan',
			'categories.select.all' => 'Tüm kategoriler',
			'categories.select.all_short' => 'Tümü',
			'budgets.title' => 'Bütçeler',
			'budgets.status' => 'Bütçe durumu',
			'budgets.repeated' => 'Tekrarlayan',
			'budgets.one_time' => 'Tek seferlik',
			'budgets.actives' => 'Aktifler',
			'budgets.from_budgeted' => 'kalan ',
			'budgets.days_left' => 'gün kaldı',
			'budgets.days_to_start' => 'başlangıca kalan gün',
			'budgets.since_expiration' => 'son kullanma tarihinden itibaren',
			'budgets.no_budgets' => 'Bu bölümde görüntülenecek bütçe yok gibi görünüyor. Aşağıdaki düğmeyi tıklayarak bir bütçe oluşturmaya başlayın',
			'budgets.delete' => 'Bütçeyi sil',
			'budgets.delete_warning' => 'Bu eylem geri alınamaz. Bu bütçeye atıfta bulunan kategoriler ve işlemler silinmez',
			'budgets.form.title' => 'Bütçe ekle',
			'budgets.form.name' => 'Bütçe adı',
			'budgets.form.value' => 'Limit miktarı',
			'budgets.form.create' => 'Bütçe ekle',
			'budgets.form.create_success' => 'Bütçe başarıyla oluşturuldu',
			'budgets.form.edit' => 'Bütçeyi düzenle',
			'budgets.form.edit_success' => 'Bütçe başarıyla düzenlendi',
			'budgets.form.negative_warn' => 'Bütçeler negatif miktara sahip olamaz',
			'budgets.details.title' => 'Bütçe Detayları',
			'budgets.details.statistics' => 'İstatistikler',
			'budgets.details.budget_value' => 'Bütçelenen',
			'budgets.details.expend_evolution' => 'Harcama gelişimi',
			'budgets.details.no_transactions' => 'Bu bütçeyle ilgili herhangi bir harcama yapmamışsınız gibi görünüyor',
			'budgets.target_timeline_statuses.active' => 'Aktif bütçe',
			'budgets.target_timeline_statuses.past' => 'Tamamlanan bütçe',
			'budgets.target_timeline_statuses.future' => 'Gelecek bütçe',
			'budgets.progress.labels.active_on_track' => 'Yolunda',
			'budgets.progress.labels.active_overspending' => 'Aşırı harcama',
			'budgets.progress.labels.active_indeterminate' => 'Aktif',
			'budgets.progress.labels.success' => 'Başarılı',
			'budgets.progress.labels.fail' => 'Bütçe aşıldı',
			'budgets.progress.description.active_on_track' => ({required Object remainingDays, required Object dailyAmount}) => 'Kalan ${remainingDays} gün için günde ${dailyAmount} harcayabilirsiniz',
			'budgets.progress.description.active_overspending' => ({required Object remainingDays, required Object dailyAmount}) => 'Tekrar rayına oturmak için, kalan ${remainingDays} gün boyunca harcamalarınızı günde ${dailyAmount} ile sınırlamalısınız',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'Harcayabileceğiniz ${amount} kaldı.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'Bütçe limitinizi ${amount} aştınız. Bu bütçe için herhangi bir gelir bulamazsanız, dönemin geri kalanında harcama yapmayı bırakmalısınız',
			'budgets.progress.description.success' => 'Harika iş! Bu bütçe başarıyla tamamlandı. Harcamalarınızı yönetmek için bütçe oluşturmaya devam edin',
			'budgets.progress.description.fail' => ({required Object amount}) => 'Bütçeyi ${amount} aştınız. Bir dahaki sefere daha dikkatli olmaya çalışın!',
			'goals.title' => 'Hedefler',
			'goals.status' => 'Hedef durumu',
			'goals.type.display' => 'Hedef Türü',
			'goals.type.income.title' => 'Tasarruf Hedefi',
			'goals.type.income.descr' => 'Para biriktirmek için ideal. Bakiye hedefinizi aştığında başarılı olursunuz.',
			'goals.type.expense.title' => 'Harcama Hedefi',
			'goals.type.expense.descr' => 'Ne kadar harcadığınızı takip edin ve bir hedef tutara ulaşmayı amaçlayın. Bağışlar için ...',
			'goals.empty_title' => 'Hedef bulunamadı',
			'goals.empty_description' => 'Tasarruflarınızı takip etmek için yeni bir hedef oluşturun!',
			'goals.delete' => 'Hedefi sil',
			'goals.delete_warning' => 'Bu işlem geri alınamaz. Bu hedefi referans alan kategoriler ve işlemler silinmeyecektir',
			'goals.form.new_title' => 'Yeni Hedef',
			'goals.form.edit_title' => 'Hedefi Düzenle',
			'goals.form.target_amount' => 'Hedef Tutar',
			'goals.form.initial_amount' => 'Başlangıç Tutarı',
			'goals.form.name' => 'İsim',
			'goals.form.name_hint' => 'Tasarruf Hedefim',
			'goals.form.create_success' => 'Hedef başarıyla oluşturuldu',
			'goals.form.edit_success' => 'Hedef başarıyla düzenlendi',
			'goals.form.negative_warn' => 'Hedef tutar negatif olamaz',
			'goals.details.title' => 'Hedef Detayları',
			'goals.details.statistics' => 'İstatistikler',
			'goals.details.goal_value' => 'Hedef Değeri',
			'goals.details.evolution' => 'Gelişim',
			'goals.details.no_transactions' => 'Bu hedefle ilgili herhangi bir işlem yapmamışsınız gibi görünüyor',
			'goals.target_timeline_statuses.active' => 'Aktif hedef',
			'goals.target_timeline_statuses.past' => 'Tamamlanmış hedef',
			'goals.target_timeline_statuses.future' => 'Gelecek hedef',
			'goals.progress.labels.active_on_track' => 'Yolda',
			'goals.progress.labels.active_behind_schedule' => 'Programın gerisinde',
			_ => null,
		} ?? switch (path) {
			'goals.progress.labels.active_indeterminate' => 'Aktif',
			'goals.progress.labels.success' => 'Hedefe ulaşıldı',
			'goals.progress.labels.fail' => 'Hedef başarısız oldu',
			'goals.progress.description.active_on_track' => ({required Object remainingDays, required Object dailyAmount}) => 'Hedefinizi arama yolundasınız! Kalan ${remainingDays} gün boyunca günde ${dailyAmount} tasarruf etmelisiniz',
			'goals.progress.description.active_behind_schedule' => ({required Object remainingDays, required Object dailyAmount}) => 'Programın gerisindesiniz. Hedefinize ${remainingDays} gün içinde ulaşmak için günde ${dailyAmount} tasarruf etmeniz gerekiyor',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'Hedefinize ulaşmak için ${amount} daha fazlasına ihtiyacınız var.',
			'goals.progress.description.success' => 'Tebrikler! Hedefine ulaştın.',
			'goals.progress.description.fail' => ({required Object amount}) => 'Hedefinizi ${amount} kadar kaçırdınız.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Debt', other: 'Debts', ), 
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
			'target_timeline_statuses.active' => 'Aktif',
			'target_timeline_statuses.past' => 'Tamamlandı',
			'target_timeline_statuses.future' => 'Gelecek',
			'backup.no_file_selected' => 'Hiçbir dosya seçilmedi',
			'backup.no_directory_selected' => 'Hiçbir dizin seçilmedi',
			'backup.export.title' => 'Verilerinizi dışa aktarın',
			'backup.export.title_short' => 'Dışa Aktar',
			'backup.export.type_of_export' => 'İhracat türü',
			'backup.export.other_options' => 'Seçenekler',
			'backup.export.all' => 'Tam yedekleme',
			'backup.export.all_descr' => 'Tüm verilerinizi (hesaplar, işlemler, bütçeler, ayarlar...) dışa aktarın. Herhangi bir şeyi kaybetmemek için bunları istediğiniz zaman tekrar içe aktarın.',
			'backup.export.transactions' => 'İşlemlerin yedeği',
			'backup.export.transactions_descr' => 'İşlemlerinizi CSV olarak dışa aktarın, böylece diğer programlarda veya uygulamalarda daha kolay analiz edebilirsiniz.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('tr'))(n, one: 'Dışa aktarılacak 1 işlem', other: 'Dışa aktarılacak ${n} işlem', ), 
			'backup.export.description' => 'Verilerinizi farklı formatlarda indirin',
			'backup.export.send_file' => 'Dosyayı gönder',
			'backup.export.see_folder' => 'Klasöre bakın',
			'backup.export.success' => ({required Object x}) => 'Dosya ${x} olarak başarıyla kaydedildi/indirildi',
			'backup.export.error' => 'Dosya indirilirken hata oluştu. Lütfen ramsesdb.dev@gmail.com adresinden geliştirici ile iletişime geçin',
			'backup.export.dialog_title' => 'Dosyayı Kaydet/Gönder',
			'backup.import.title' => 'Verilerinizi içe aktarın',
			'backup.import.title_short' => 'İçe Aktar',
			'backup.import.restore_backup' => 'Yedeklemeyi Geri Yükle',
			'backup.import.restore_backup_descr' => 'NITIDO\'den daha önce kaydedilmiş bir veritabanını içe aktarın. Bu eylem, mevcut uygulama verilerinin herhangi birini yeni verilerle değiştirecektir',
			'backup.import.restore_backup_warn_description' => 'Yeni bir veritabanı içe aktarırken, uygulamada şu anda kayıtlı olan tüm verileri kaybedeceksiniz. Devam etmeden önce bir yedekleme yapmanız önerilir. Buraya, kaynağını bilmediğiniz herhangi bir dosyayı yüklemeyin, yalnızca daha önce NITIDO\'den indirdiğiniz dosyaları yükleyin',
			'backup.import.restore_backup_warn_title' => 'Tüm verilerin üzerine yaz',
			'backup.import.select_other_file' => 'Başka dosya seç',
			'backup.import.tap_to_select_file' => 'Bir dosya seçmek için dokunun',
			'backup.import.manual_import.title' => 'Manuel içe aktarma',
			'backup.import.manual_import.descr' => 'İşlemleri manuel olarak .csv dosyasından içe aktarın',
			'backup.import.manual_import.default_account' => 'Varsayılan hesap',
			'backup.import.manual_import.remove_default_account' => 'Varsayılan hesabı kaldır',
			'backup.import.manual_import.default_category' => 'Varsayılan Kategori',
			'backup.import.manual_import.select_a_column' => '.csv\'den bir sütun seçin',
			'backup.import.manual_import.steps.0' => 'Dosyanızı seçin',
			'backup.import.manual_import.steps.1' => 'Miktar için sütun',
			'backup.import.manual_import.steps.2' => 'Hesap için sütun',
			'backup.import.manual_import.steps.3' => 'Kategori için sütun',
			'backup.import.manual_import.steps.4' => 'Tarih için sütun',
			'backup.import.manual_import.steps.5' => 'diğer sütunlar',
			'backup.import.manual_import.steps_descr.0' => 'Cihazınızdan bir .csv dosyası seçin. Her sütunun adını açıklayan bir ilk satıra sahip olduğundan emin olun',
			'backup.import.manual_import.steps_descr.1' => 'Her işlemin değerinin belirtildiği sütunu seçin. Giderler için negatif değerler ve gelirler için pozitif değerler kullanın. Ondalık ayırıcı olarak nokta kullanın',
			'backup.import.manual_import.steps_descr.2' => 'Her işlemin ait olduğu hesabın belirtildiği sütunu seçin. İstediğiniz hesabı bulamamamız durumunda varsayılan bir hesap da seçebilirsiniz. Varsayılan bir hesap belirtilmezse, aynı adla bir tane oluşturacağız',
			'backup.import.manual_import.steps_descr.3' => 'İşlem kategorisi adının bulunduğu sütunu belirtin. Kategoriyi bulamamamız durumunda işlemlere bu kategoriyi atayabilmemiz için varsayılan bir kategori belirtmeniz gerekir',
			'backup.import.manual_import.steps_descr.4' => 'Her işlemin tarihinin belirtildiği sütunu seçin. Belirtilmezse, işlemler mevcut tarihle oluşturulacaktır',
			'backup.import.manual_import.steps_descr.5' => 'Diğer isteğe bağlı işlem öznitelikleri için sütunları belirtir',
			'backup.import.manual_import.success' => ({required Object x}) => '${x} işlem başarıyla içe aktarıldı',
			'backup.import.success' => 'İçe aktarma başarıyla gerçekleştirildi',
			'backup.import.error' => 'Dosya içe aktarılırken hata oluştu. Lütfen ramsesdb.dev@gmail.com adresinden geliştirici ile iletişime geçin',
			'backup.import.cancelled' => 'İçe aktarma kullanıcı tarafından iptal edildi',
			'backup.about.title' => 'Veritabanınız hakkında bilgiler',
			'backup.about.create_date' => 'Oluşturulma tarihi',
			'backup.about.modify_date' => 'Son değiştirilme',
			'backup.about.last_backup' => 'Son yedekleme',
			'backup.about.size' => 'Boyut',
			'settings.title_long' => 'Ayarlar ve Özelleştirme',
			'settings.title_short' => 'Ayarlar',
			'settings.description' => 'Tema, Dil, Veriler ve daha fazlası',
			'settings.edit_profile' => 'Profili düzenle',
			'settings.general.menu_title' => 'Genel Ayarlar',
			'settings.general.menu_descr' => 'Dil, gizlilik ve daha fazlası',
			'settings.general.show_all_decimals' => 'Tüm ondalık basamakları göster',
			'settings.general.show_all_decimals_descr' => 'Sondaki sıfırlar olsa bile tüm ondalık basamakları göster',
			'settings.general.language.section' => 'Dil ve metinler',
			'settings.general.language.title' => 'Uygulama dili',
			'settings.general.language.descr' => 'Metinlerin uygulamada görüntüleneceği dil',
			'settings.general.language.help' => 'Bu uygulamanın çevirilerine katkıda bulunmak isterseniz, <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>kılavuzumuza</a> başvurabilirsiniz',
			'settings.general.locale.title' => 'Bölge',
			'settings.general.locale.auto' => 'Sistem',
			'settings.general.locale.descr' => 'Tarihler, sayılar için kullanılacak biçimi ayarlayın...',
			'settings.general.locale.warn' => 'Bölge değiştirildiğinde uygulama güncellenecektir',
			'settings.general.locale.first_day_of_week' => 'Haftanın ilk günü',
			'settings.security.title' => 'Güvenlik',
			'settings.security.private_mode_at_launch' => 'Başlangıçta özel mod',
			'settings.security.private_mode_at_launch_descr' => 'Uygulamayı varsayılan olarak özel modda başlatın',
			'settings.security.private_mode' => 'Özel mod',
			'settings.security.private_mode_descr' => 'Tüm parasal değerleri gizle',
			'settings.security.private_mode_activated' => 'Özel mod etkinleştirildi',
			'settings.security.private_mode_deactivated' => 'Özel mod devre dışı bırakıldı',
			'settings.security.biometric.title' => 'Use fingerprint/biometrics',
			'settings.security.biometric.descr' => 'Require authentication when opening the app',
			'settings.security.biometric.section_title' => 'Biyometrik kilit',
			'settings.transactions.menu_title' => 'İşlemler',
			'settings.transactions.menu_descr' => 'İşlemlerinizin davranışını yapılandırın',
			'settings.transactions.title' => 'İşlem Ayarları',
			'settings.transactions.style.title' => 'İşlem stili',
			'settings.transactions.style.subtitle' => 'İşlemlerin listelerde nasıl görüneceğini yapılandırın',
			'settings.transactions.style.show_tags' => 'Etiketleri Göster',
			'settings.transactions.style.show_time' => 'Saati Göster',
			'settings.transactions.swipe_actions.title' => 'Kaydırma eylemleri',
			'settings.transactions.swipe_actions.choose_description' => 'Bu kaydırma yönünü kullanarak listedeki bir işlem öğesini kaydırdığınızda hangi eylemin tetikleneceğini seçin',
			'settings.transactions.swipe_actions.swipe_left' => 'Sola kaydırın',
			'settings.transactions.swipe_actions.swipe_right' => 'Sağa kaydırın',
			'settings.transactions.swipe_actions.none' => 'Eylem yok',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Mutabık kılınmayı aç/kapat',
			'settings.transactions.swipe_actions.toggle_pending' => 'Beklemede\'yi aç/kapat',
			'settings.transactions.swipe_actions.toggle_voided' => 'Geçiş iptal edildi',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Mutabık kılınmayanları aç/kapat',
			'settings.transactions.swipe_actions.remove_status' => 'Durumu kaldır',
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
			'settings.auto_import.menu_title' => 'Banka otomatik içe aktarma',
			'settings.appearance.menu_title' => 'Tema ve Stil',
			'settings.appearance.menu_descr' => 'Tema seçimi, renkler ve uygulama görünümüyle ilgili diğer şeyler',
			'settings.appearance.theme_and_colors' => 'Tema ve renkler',
			'settings.appearance.theme.title' => 'Tema',
			'settings.appearance.theme.auto' => 'Sistem',
			'settings.appearance.theme.light' => 'Açık',
			'settings.appearance.theme.dark' => 'Koyu',
			'settings.appearance.amoled_mode' => 'AMOLED modu',
			'settings.appearance.amoled_mode_descr' => 'Mümkün olduğunda saf siyah bir duvar kağıdı kullanın. Bu, AMOLED ekranlara sahip cihazların pili için biraz yardımcı olacaktır',
			'settings.appearance.dynamic_colors' => 'Dinamik renkler',
			'settings.appearance.dynamic_colors_descr' => 'Mümkün olduğunda sistem vurgu renginizi kullanın',
			'settings.appearance.accent_color' => 'Vurgu rengi',
			'settings.appearance.accent_color_descr' => 'Uygulamanın arayüzün belirli kısımlarını vurgulamak için kullanacağı rengi seçin',
			'settings.appearance.text' => 'Metin',
			'settings.appearance.font' => 'Yazı tipi',
			'settings.appearance.font_platform' => 'platformu',
			'more.title' => 'Daha Fazla',
			'more.title_long' => 'Daha fazla eylem',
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
			'more.account.firebase_sync' => 'Firebase senkronizasyonu',
			'more.theme.title' => 'Theme',
			'more.theme.system' => 'System',
			'more.theme.light' => 'Light',
			'more.theme.dark' => 'Dark',
			'more.theme.amoled' => 'AMOLED mode',
			'more.theme.more_options' => 'More appearance options',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Set up your financial assistant',
			'more.ai.active_with' => 'Active · {provider}',
			'more.data.display' => 'Veri',
			'more.data.display_descr' => 'Hiçbir şeyi kaybetmemek için verilerinizi dışa ve içe aktarın',
			'more.data.delete_all' => 'Verilerimi sil',
			'more.data.delete_all_header1' => 'Orada dur padawan ⚠️⚠️',
			'more.data.delete_all_message1' => 'Devam etmek istediğinizden emin misiniz? Tüm verileriniz kalıcı olarak silinecek ve kurtarılamayacaktır',
			'more.data.delete_all_header2' => 'Son bir adım ⚠️⚠️',
			'more.data.delete_all_message2' => 'Bir hesabı sildiğinizde, kayıtlı tüm kişisel verilerinizi silmiş olursunuz. Hesaplarınız, işlemleriniz, bütçeleriniz ve kategorileriniz silinecek ve kurtarılamayacaktır. Kabul ediyor musunuz?',
			'more.about_us.display' => 'Uygulama bilgileri',
			'more.about_us.description' => 'NITIDO\'in şartlarını, önemli bilgilerini bulun ve hata bildirerek veya fikir paylaşımları ile iletişime geçin',
			'more.about_us.legal.display' => 'Yasal bilgiler',
			'more.about_us.legal.privacy' => 'Gizlilik politikası',
			'more.about_us.legal.terms' => 'Kullanım koşulları',
			'more.about_us.legal.licenses' => 'Lisanslar',
			'more.about_us.project.display' => 'Proje',
			'more.about_us.project.contributors' => 'Katkıda bulunanlar',
			'more.about_us.project.contributors_descr' => 'NITIDO\'in büyümesini sağlayan tüm geliştiriciler',
			'more.about_us.project.contact' => 'Bize ulaşın',
			'more.help_us.display' => 'Bize yardım edin',
			'more.help_us.description' => 'NITIDO\'in nasıl daha iyi olabileceğini öğrenin',
			'more.help_us.rate_us' => 'Bize oy verin',
			'more.help_us.rate_us_descr' => 'Herhangi bir puan memnuniyetle karşılanır!',
			'more.help_us.share' => 'NITIDO\'i paylaşın',
			'more.help_us.share_descr' => 'Uygulamamızı arkadaşlarınıza ve ailenize paylaşın',
			'more.help_us.share_text' => 'NITIDO! En iyi kişisel finans uygulaması. Buradan indirin',
			'more.help_us.thanks' => 'Teşekkürler!',
			'more.help_us.thanks_long' => 'NITIDO\'e ve diğer açık kaynaklı projelere yaptığınız katkılar, büyük ve küçük, bunun gibi harika projeleri mümkün kılıyor. Katkıda bulunmak için zaman ayırdığınız için teşekkür ederiz.',
			'more.help_us.report' => 'Hataları bildirin, önerilerde bulunun...',
			_ => null,
		};
	}
}
