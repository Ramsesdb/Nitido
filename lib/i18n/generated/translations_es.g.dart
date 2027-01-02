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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$ui_actions$es ui_actions = _Translations$ui_actions$es._(_root);
	@override late final _Translations$general$es general = _Translations$general$es._(_root);
	@override late final _Translations$shared$es shared = _Translations$shared$es._(_root);
	@override late final _Translations$home$es home = _Translations$home$es._(_root);
	@override late final _Translations$calculator$es calculator = _Translations$calculator$es._(_root);
	@override late final _Translations$financial_health$es financial_health = _Translations$financial_health$es._(_root);
	@override late final _Translations$stats$es stats = _Translations$stats$es._(_root);
	@override late final _Translations$icon_selector$es icon_selector = _Translations$icon_selector$es._(_root);
	@override late final _Translations$transaction$es transaction = _Translations$transaction$es._(_root);
	@override late final _Translations$attachments$es attachments = _Translations$attachments$es._(_root);
	@override late final _Translations$nitido_ai$es nitido_ai = _Translations$nitido_ai$es._(_root);
	@override late final _Translations$transfer$es transfer = _Translations$transfer$es._(_root);
	@override late final _Translations$recurrent_transactions$es recurrent_transactions = _Translations$recurrent_transactions$es._(_root);
	@override late final _Translations$account$es account = _Translations$account$es._(_root);
	@override late final _Translations$currencies$es currencies = _Translations$currencies$es._(_root);
	@override late final _Translations$tags$es tags = _Translations$tags$es._(_root);
	@override late final _Translations$categories$es categories = _Translations$categories$es._(_root);
	@override late final _Translations$budgets$es budgets = _Translations$budgets$es._(_root);
	@override late final _Translations$goals$es goals = _Translations$goals$es._(_root);
	@override late final _Translations$debts$es debts = _Translations$debts$es._(_root);
	@override late final _Translations$target_timeline_statuses$es target_timeline_statuses = _Translations$target_timeline_statuses$es._(_root);
	@override late final _Translations$backup$es backup = _Translations$backup$es._(_root);
	@override late final _Translations$profile$es profile = _Translations$profile$es._(_root);
	@override late final _Translations$settings$es settings = _Translations$settings$es._(_root);
	@override late final _Translations$statement_import$es statement_import = _Translations$statement_import$es._(_root);
	@override late final _Translations$more$es more = _Translations$more$es._(_root);
	@override late final _Translations$onboarding$es onboarding = _Translations$onboarding$es._(_root);
	@override late final _Translations$startup_error$es startup_error = _Translations$startup_error$es._(_root);
	@override late final _Translations$pending_imports$es pending_imports = _Translations$pending_imports$es._(_root);
	@override late final _Translations$ai_paste$es ai_paste = _Translations$ai_paste$es._(_root);
	@override late final _Translations$ai_mailbox$es ai_mailbox = _Translations$ai_mailbox$es._(_root);
}

// Path: ui_actions
class _Translations$ui_actions$es extends Translations$ui_actions$en {
	_Translations$ui_actions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Cancelar';
	@override String get confirm => 'Confirmar';
	@override String get continue_text => 'Continuar';
	@override String get save => 'Guardar';
	@override String get save_changes => 'Guardar cambios';
	@override String get close_and_save => 'Guardar y cerrar';
	@override String get add => 'Añadir';
	@override String get edit => 'Editar';
	@override String get delete => 'Eliminar';
	@override String get see_more => 'Ver más';
	@override String get select_all => 'Seleccionar todo';
	@override String get deselect_all => 'Deseleccionar todo';
	@override String get select => 'Seleccionar';
	@override String get search => 'Buscar';
	@override String get filter => 'Filter';
	@override String get reset => 'Restablecer';
	@override String get submit => 'Enviar';
	@override String get next => 'Siguiente';
	@override String get previous => 'Anterior';
	@override String get back => 'Atrás';
	@override String get reload => 'Recargar';
	@override String get view => 'Ver';
	@override String get download => 'Descargar';
	@override String get upload => 'Subir';
	@override String get retry => 'Reintentar';
	@override String get copy => 'Copiar';
	@override String get paste => 'Pegar';
	@override String get undo => 'Deshacer';
	@override String get redo => 'Rehacer';
	@override String get open => 'Abrir';
	@override String get close => 'Cerrar';
	@override String get apply => 'Aplicar';
	@override String get discard => 'Descartar';
	@override String get refresh => 'Actualizar';
	@override String get share => 'Compartir';
	@override String get done => 'Listo';
}

// Path: general
class _Translations$general$es extends Translations$general$en {
	_Translations$general$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get or => 'o';
	@override String get understood => 'Entendido';
	@override String get unspecified => 'Sin especificar';
	@override String get quick_actions => 'Acciones rápidas';
	@override String get details => 'Detalles';
	@override String get balance => 'Balance';
	@override String get account => 'Cuenta';
	@override String get accounts => 'Cuentas';
	@override String get categories => 'Categorías';
	@override String get category => 'Categoría';
	@override String get today => 'Hoy';
	@override String get yesterday => 'Ayer';
	@override String get filters => 'Filtros';
	@override String get empty_warn => 'Ops! Esto esta muy vacio';
	@override String get search_no_results => 'No hay elementos que coincidan con tus criterios de búsqueda';
	@override String get insufficient_data => 'Datos insuficientes';
	@override String get show_more_fields => 'Mostrar más campos';
	@override String get show_less_fields => 'Show less fields';
	@override String get tap_to_search => 'Toca para buscar';
	@override String get delete_success => 'Elemento eliminado con éxito';
	@override late final _Translations$general$leave_without_saving$es leave_without_saving = _Translations$general$leave_without_saving$es._(_root);
	@override late final _Translations$general$clipboard$es clipboard = _Translations$general$clipboard$es._(_root);
	@override late final _Translations$general$time$es time = _Translations$general$time$es._(_root);
	@override late final _Translations$general$transaction_order$es transaction_order = _Translations$general$transaction_order$es._(_root);
	@override late final _Translations$general$validations$es validations = _Translations$general$validations$es._(_root);
	@override String get trend_up => 'Subió';
	@override String get trend_down => 'Bajó';
	@override String get trend_flat => 'Sin cambios';
	@override String get saving => 'Guardando...';
}

// Path: shared
class _Translations$shared$es extends Translations$shared$en {
	_Translations$shared$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get app_tagline => '100% libre, 100% gratis';
}

// Path: home
class _Translations$home$es extends Translations$home$en {
	_Translations$home$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Inicio';
	@override String get filter_transactions => 'Filtrar transacciones';
	@override String get hello_day => 'Buenos días,';
	@override String get hello_night => 'Buenas noches,';
	@override String get total_balance => 'Saldo total';
	@override String get my_accounts => 'Mis cuentas';
	@override String get active_accounts => 'Cuentas activas';
	@override String get no_accounts => 'Aún no hay cuentas creadas';
	@override String get no_accounts_descr => 'Empieza a usar toda la magia de NITIDO. Crea al menos una cuenta para empezar a añadir transacciones';
	@override String get last_transactions => 'Últimas transacciones';
	@override String get should_create_account_header => 'Ops!';
	@override String get should_create_account_message => 'Debes tener al menos una cuenta no archivada que no sea de ahorros antes de empezar a crear transacciones';
	@override late final _Translations$home$dashboard_widgets$es dashboard_widgets = _Translations$home$dashboard_widgets$es._(_root);
	@override late final _Translations$home$quick_actions$es quick_actions = _Translations$home$quick_actions$es._(_root);
	@override String get thanks_for_trusting => 'Gracias por confiar en nosotros ❤️';
	@override late final _Translations$home$periods$es periods = _Translations$home$periods$es._(_root);
	@override String get vs_previous => 'vs ant.';
	@override String get balance_history => 'Historial del saldo';
	@override String get hello_afternoon => 'Buenas tardes,';
}

// Path: calculator
class _Translations$calculator$es extends Translations$calculator$en {
	_Translations$calculator$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Calculadora';
	@override String get settings_subtitle => 'Conversor rápido USD/EUR/USDT a VES';
	@override late final _Translations$calculator$swap$es swap = _Translations$calculator$swap$es._(_root);
	@override late final _Translations$calculator$keypad$es keypad = _Translations$calculator$keypad$es._(_root);
	@override late final _Translations$calculator$source$es source = _Translations$calculator$source$es._(_root);
	@override late final _Translations$calculator$manual$es manual = _Translations$calculator$manual$es._(_root);
	@override late final _Translations$calculator$warn$es warn = _Translations$calculator$warn$es._(_root);
	@override late final _Translations$calculator$refresh$es refresh = _Translations$calculator$refresh$es._(_root);
	@override late final _Translations$calculator$share$es share = _Translations$calculator$share$es._(_root);
	@override late final _Translations$calculator$rate_explicit$es rate_explicit = _Translations$calculator$rate_explicit$es._(_root);
	@override late final _Translations$calculator$copy$es copy = _Translations$calculator$copy$es._(_root);
}

// Path: financial_health
class _Translations$financial_health$es extends Translations$financial_health$en {
	_Translations$financial_health$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Salud financiera';
	@override late final _Translations$financial_health$review$es review = _Translations$financial_health$review$es._(_root);
	@override late final _Translations$financial_health$months_without_income$es months_without_income = _Translations$financial_health$months_without_income$es._(_root);
	@override late final _Translations$financial_health$savings_percentage$es savings_percentage = _Translations$financial_health$savings_percentage$es._(_root);
}

// Path: stats
class _Translations$stats$es extends Translations$stats$en {
	_Translations$stats$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Estadísticas';
	@override String get balance => 'Saldo';
	@override String get final_balance => 'Saldo final';
	@override String get balance_by_account => 'Saldo por cuentas';
	@override String get balance_by_account_subtitle => '¿Dónde tengo la mayor parte de mi dinero?';
	@override String get balance_by_currency => 'Saldo por divisas';
	@override String get balance_by_currency_subtitle => '¿Cuánto dinero tengo en moneda extranjera?';
	@override String get balance_evolution => 'Tendencia de saldo';
	@override String get balance_evolution_subtitle => '¿Tengo más dinero que antes?';
	@override String get compared_to_previous_period => 'Frente al periodo anterior';
	@override String get cash_flow => 'Flujo de caja';
	@override String get cash_flow_subtitle => '¿Estoy gastando menos de lo que gano?';
	@override String get by_periods => 'Por periodos';
	@override String get by_categories => 'Por categorías';
	@override String get by_tags => 'Por etiquetas';
	@override String get distribution => 'Distribución';
	@override String get finance_health_resume => 'Resumen';
	@override String get finance_health_breakdown => 'Desglose';
	@override String get income => 'Ingresos';
	@override String get income_total => 'Total de ingresos del periodo';
	@override String get income_evolution => 'Evolución por periodo';
	@override String get income_breakdown => 'Desglose detallado';
}

// Path: icon_selector
class _Translations$icon_selector$es extends Translations$icon_selector$en {
	_Translations$icon_selector$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre:';
	@override String get icon => 'Icono';
	@override String get color => 'Color';
	@override String get select_icon => 'Selecciona un icono';
	@override String get select_color => 'Selecciona un color';
	@override String get custom_color => 'Color personalizado';
	@override String get current_color_selection => 'Selección actual';
	@override String get select_account_icon => 'Identifica tu cuenta';
	@override String get select_category_icon => 'Identifica tu categoría';
	@override late final _Translations$icon_selector$scopes$es scopes = _Translations$icon_selector$scopes$es._(_root);
}

// Path: transaction
class _Translations$transaction$es extends Translations$transaction$en {
	_Translations$transaction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Transacción',
		other: 'Transacciones',
	);
	@override String get select => 'Seleccionar transacción';
	@override String get create => 'Nueva transacción';
	@override String get new_income => 'Nuevo ingreso';
	@override String get new_expense => 'Nuevo gasto';
	@override String get new_success => 'Transacción creada correctamente';
	@override String get edit => 'Editar transacción';
	@override String get edit_success => 'Transacción editada correctamente';
	@override String get edit_multiple => 'Editar transacciones';
	@override String edit_multiple_success({required Object x}) => '${x} transacciones editadas correctamente';
	@override String get duplicate => 'Clonar transacción';
	@override String get duplicate_short => 'Clonar';
	@override String get duplicate_warning_message => 'Se creará una transacción identica a esta con su misma fecha, ¿deseas continuar?';
	@override String get duplicate_success => 'Transacción clonada con exito';
	@override String get delete => 'Eliminar transacción';
	@override String get delete_warning_message => 'Esta acción es irreversible. El balance actual de tus cuentas y todas tus estadisticas serán recalculadas';
	@override String get delete_success => 'Transacción eliminada correctamente';
	@override String get delete_multiple => 'Eliminar transacciones';
	@override String delete_multiple_warning_message({required Object x}) => 'Esta acción es irreversible y borrará definitivamente ${x} transacciones. El balance actual de tus cuentas y todas tus estadisticas serán recalculadas';
	@override String delete_multiple_success({required Object x}) => '${x} transacciones eliminadas correctamente';
	@override String get details => 'Detalles del movimiento';
	@override String get receipt_attached => 'Comprobante adjunto';
	@override String get view_receipt => 'Ver comprobante';
	@override late final _Translations$transaction$fixed_amount$es fixed_amount = _Translations$transaction$fixed_amount$es._(_root);
	@override late final _Translations$transaction$next_payments$es next_payments = _Translations$transaction$next_payments$es._(_root);
	@override late final _Translations$transaction$list$es list = _Translations$transaction$list$es._(_root);
	@override late final _Translations$transaction$filters$es filters = _Translations$transaction$filters$es._(_root);
	@override late final _Translations$transaction$form$es form = _Translations$transaction$form$es._(_root);
	@override late final _Translations$transaction$receipt_import$es receipt_import = _Translations$transaction$receipt_import$es._(_root);
	@override late final _Translations$transaction$reversed$es reversed = _Translations$transaction$reversed$es._(_root);
	@override late final _Translations$transaction$status$es status = _Translations$transaction$status$es._(_root);
	@override late final _Translations$transaction$types$es types = _Translations$transaction$types$es._(_root);
}

// Path: attachments
class _Translations$attachments$es extends Translations$attachments$en {
	_Translations$attachments$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get view => 'Ver adjunto';
	@override String get remove => 'Eliminar adjunto';
	@override String get replace => 'Reemplazar';
	@override String get upload_from_gallery => 'Subir desde galería';
	@override String get upload_from_camera => 'Tomar foto';
	@override String get empty_state => 'No hay adjuntos';
}

// Path: nitido_ai
class _Translations$nitido_ai$es extends Translations$nitido_ai$en {
	_Translations$nitido_ai$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get voice_settings_title => 'Entrada por voz';
	@override String get voice_settings_subtitle => 'Dicta gastos y haz preguntas al asistente';
	@override String get voice_permission_title => 'Acceso al micrófono';
	@override String get voice_permission_body => 'NITIDO necesita el micrófono para transcribir lo que dictas y convertirlo en transacciones o preguntas. El audio no se guarda.';
	@override String get voice_permission_cta => 'Entendido, seguir';
	@override String get voice_permission_denied_title => 'Permiso de micrófono denegado';
	@override String get voice_permission_denied_body => 'Para dictar o chatear con voz, habilita el permiso en los ajustes del sistema.';
	@override String get voice_permission_denied_snackbar => 'Permiso de micrófono denegado';
	@override String get voice_permission_open_settings => 'Abrir ajustes';
	@override String get voice_offline_hint => 'Revisa tu conexión a internet para usar el dictado.';
	@override String get voice_stt_unavailable => 'El reconocimiento de voz no está disponible en este dispositivo.';
	@override String get voice_empty_transcript => 'No escuché nada, inténtalo de nuevo.';
	@override String get voice_fab_tooltip => 'Dictar gasto';
	@override String get voice_listening_title => 'Escuchando...';
	@override String get voice_listening_subtitle => 'Dime el gasto en una frase.';
	@override String get voice_listening_hint => 'Ej: "gasté 20 dolares en almuerzo"';
	@override String get voice_error_title => 'Hubo un problema';
	@override String get voice_error_fallback => 'Error de reconocimiento';
	@override String get voice_cancel => 'Cancelar';
	@override String get voice_done => 'Listo';
	@override String get voice_retry => 'Reintentar';
	@override String get voice_processing => 'Procesando...';
	@override String get voice_review_title => 'Nueva transacción por voz';
	@override String get voice_review_tap_to_edit => 'Toca para editar';
	@override String get voice_review_account_label => 'Cuenta';
	@override String voice_review_auto_countdown({required Object seconds}) => 'Auto ${seconds}s';
	@override String get voice_review_save => 'Guardar';
	@override String get voice_review_edit_more => 'Editar más';
	@override String get voice_review_description_placeholder => 'Descripción';
	@override String get voice_review_amount_placeholder => 'Monto';
	@override String get voice_review_category_placeholder => 'Categoría';
	@override String get voice_review_category_none => 'Sin categoría';
	@override String get voice_review_date_placeholder => 'Fecha';
	@override String get voice_review_date_today => 'Hoy';
	@override String get voice_review_account_placeholder => 'Selecciona cuenta';
	@override String get voice_review_description_hint => '¿En qué fue...?';
	@override String get voice_save_success_auto => 'Gasto guardado';
	@override String get voice_save_success_manual => 'Listo, guardado.';
	@override String get voice_save_undo_label => 'Deshacer';
	@override String get voice_save_undo_success => 'Eliminado';
	@override String get voice_validation_amount_zero => 'Agrega un monto mayor a 0 para continuar.';
	@override String get voice_validation_account_missing => 'Selecciona una cuenta.';
	@override String get voice_validation_category_missing => 'Selecciona una categoría.';
	@override String get voice_flow_no_proposal => 'No pude extraer un gasto de lo que dijiste.';
	@override String get voice_flow_error_title => 'No pude interpretar eso';
	@override String get voice_flow_gateway_unavailable_title => 'Servicio de IA no disponible';
	@override String get voice_flow_gateway_unavailable => 'El servicio de IA no está disponible. Inténtalo de nuevo en un momento.';
	@override String get chat_input_hint_default => 'Pregunta sobre tus finanzas...';
	@override String get chat_input_hint_using_tools => 'Consultando tus datos...';
	@override String get chat_error_generic => 'No pude procesar tu pregunta, intenta de nuevo.';
	@override String get chat_error_loop_cap => 'No pude completar la consulta.';
	@override String get chat_tool_create_transaction_expense => 'Crear gasto';
	@override String get chat_tool_create_transaction_income => 'Registrar ingreso';
	@override String get chat_tool_create_transfer => 'Crear transferencia';
	@override String get chat_tool_review_subtitle => 'Revisa los datos antes de confirmar.';
	@override String get chat_tool_cta_approve => 'Aprobar y ejecutar';
	@override String get chat_tool_cta_cancel => 'Cancelar';
	@override String get chat_tool_field_amount => 'Monto';
	@override String get chat_tool_field_description => 'Descripción';
	@override String get chat_tool_field_category => 'Categoría';
	@override String get chat_tool_field_account => 'Cuenta';
	@override String get chat_tool_field_date => 'Fecha';
	@override String get chat_tool_field_from_account => 'Desde';
	@override String get chat_tool_field_to_account => 'Hacia';
	@override String get chat_tool_field_value_in_destiny => 'Monto destino';
	@override String get chat_header => 'Niti';
	@override String get chat_disabled => 'El chat de IA está deshabilitado en configuración.';
	@override String get chat_welcome_message => '¡Hola! Soy Niti 🎯, claridad total para tus finanzas. ¿En qué te ayudo hoy?';
	@override String get ai_error_missing_key => 'El proveedor de IA activo no tiene API key. Agrégala en Ajustes > IA.';
	@override String get ai_error_wrong_key => 'El proveedor de IA rechazó la API key: es inválida o no tiene permiso. Revísala en Ajustes > IA.';
	@override String get ai_error_quota => 'Se agotó la cuota de tu proveedor de IA, o hubo demasiadas peticiones. Inténtalo más tarde.';
	@override String get ai_error_timeout => 'El proveedor de IA tardó demasiado en responder. Inténtalo de nuevo.';
	@override String get ai_error_network => 'Sin conexión. Revisa tu internet e inténtalo de nuevo.';
	@override String ai_error_http({required Object status}) => 'El proveedor de IA devolvió un error (HTTP ${status}).';
	@override String get chat_saved => 'Lo que aprobaste ya está guardado.';
	@override String get chat_save_failed => 'Algo no se pudo guardar. Revisa tus últimas transacciones antes de intentarlo de nuevo.';
	@override String get chat_card_no_rate => 'Sin tasa: no está en el total';
	@override String get chat_tool_field_said_amount => 'Dijiste';
	@override String get chat_tool_field_notes => 'Notas';
	@override String voice_review_converted({required Object said, required Object currency, required Object amount}) => 'Dijiste ${said} y la cuenta es en ${currency}: se guardarán ${amount}.';
	@override String voice_review_no_rate({required Object said, required Object currency}) => 'Dijiste ${said} y no hay tasa para convertirlo a ${currency}. Agrega la tasa o elige una cuenta en la moneda que dijiste.';
	@override String budget_prediction_pace({required Object percent}) => 'A tu ritmo actual, usarás el ${percent}% del presupuesto.';
	@override String budget_prediction_history({required Object percent}) => 'Si sigues gastando como en los periodos anteriores, usarás el ${percent}% del presupuesto.';
	@override String get wizard_key_privacy => 'Tu API key se guarda cifrada en tu dispositivo, y solo se envía al proveedor que elijas.';
	@override String get wizard_choose_features => 'Elige qué activar. Puedes cambiarlo después en Ajustes.';
	@override String get wizard_feature_ai => 'Usar la IA';
	@override String wizard_feature_ai_hint({required Object provider}) => 'Las funciones que actives envían a ${provider} los datos que necesitan. Incluye la voz y los recibos, que se pueden apagar en Ajustes.';
	@override String get wizard_feature_categorization => 'Categorización automática';
	@override String get wizard_feature_categorization_hint => 'Sugiere la categoría de lo que importas';
	@override String get wizard_feature_chat => 'Chat de finanzas';
	@override String get wizard_feature_chat_hint => 'Responde preguntas sobre tus cuentas y gastos';
	@override String get chat_tool_field_status => 'Estado';
	@override String get chat_tool_pending => 'Pendiente: no cambiará tu saldo hasta que la confirmes.';
	@override String get ai_error_insecure_address => 'La dirección del servidor tiene que empezar por https://.';
}

// Path: transfer
class _Translations$transfer$es extends Translations$transfer$en {
	_Translations$transfer$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Transferencia';
	@override String get transfers => 'Transferencias';
	@override String transfer_to({required Object account}) => 'Transferencia hacia ${account}';
	@override String get create => 'Nueva transferencia';
	@override String get need_two_accounts_warning_header => 'Ops!';
	@override String get need_two_accounts_warning_message => 'Se necesitan al menos dos cuentas para realizar esta acción. Si lo que necesitas es ajustar o editar el balance actual de esta cuenta pulsa el botón de editar';
	@override late final _Translations$transfer$form$es form = _Translations$transfer$form$es._(_root);
}

// Path: recurrent_transactions
class _Translations$recurrent_transactions$es extends Translations$recurrent_transactions$en {
	_Translations$recurrent_transactions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Movimientos recurrentes';
	@override String get title_short => 'Mov. recurrentes';
	@override String get empty => 'Parece que no posees ninguna transacción recurrente. Crea una transacción que se repita mensual, anual o semanalmente y aparecerá aquí';
	@override String get total_expense_title => 'Gasto total por periodo';
	@override String get total_expense_descr => '* Sin las transferencias entre cuentas, y sin tener en cuenta la fecha de inicio y fin de cada recurrencia';
	@override late final _Translations$recurrent_transactions$details$es details = _Translations$recurrent_transactions$details$es._(_root);
	@override late final _Translations$recurrent_transactions$status$es status = _Translations$recurrent_transactions$status$es._(_root);
	@override String get all => 'Todos';
	@override String get total_income_title => 'Ingreso total por periodo';
	@override String get total_balance_title => 'Balance por periodo';
}

// Path: account
class _Translations$account$es extends Translations$account$en {
	_Translations$account$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get details => 'Detalles de la cuenta';
	@override String get date => 'Fecha de apertura';
	@override String get close_date => 'Fecha de cierre';
	@override String get reopen => 'Reabrir cuenta';
	@override String get reopen_short => 'Reabrir';
	@override String get reopen_descr => '¿Seguro que quieres volver a abrir esta cuenta?';
	@override String get balance => 'Saldo de la cuenta';
	@override String get n_transactions => 'Número de transacciones';
	@override String get add_money => 'Añadir dinero';
	@override String get withdraw_money => 'Retirar dinero';
	@override String get no_accounts => 'No se han encontrado cuentas que mostrar aquí. Añade una cuenta pulsando el botón \'+\' de la parte inferior';
	@override late final _Translations$account$types$es types = _Translations$account$types$es._(_root);
	@override late final _Translations$account$form$es form = _Translations$account$form$es._(_root);
	@override late final _Translations$account$badge$es badge = _Translations$account$badge$es._(_root);
	@override late final _Translations$account$retroactive$es retroactive = _Translations$account$retroactive$es._(_root);
	@override late final _Translations$account$delete$es delete = _Translations$account$delete$es._(_root);
	@override late final _Translations$account$close$es close = _Translations$account$close$es._(_root);
	@override late final _Translations$account$select$es select = _Translations$account$select$es._(_root);
	@override late final _Translations$account$balance_correction$es balance_correction = _Translations$account$balance_correction$es._(_root);
}

// Path: currencies
class _Translations$currencies$es extends Translations$currencies$en {
	_Translations$currencies$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get currency_converter => 'Conversor de divisas';
	@override String get currency => 'Divisa';
	@override String get currency_settings => 'Configuración de la divisa';
	@override String get currency_manager => 'Administrador de divisas';
	@override String get currency_manager_descr => 'Configura tu divisa y sus tipos de cambio con otras';
	@override String get preferred_currency => 'Divisa predeterminada/base';
	@override String get tap_to_change_preferred_currency => 'Toca para cambiar';
	@override String get change_preferred_currency_title => 'Cambiar divisa predeterminada';
	@override String get change_preferred_currency_msg => 'Todas las estadísticas y presupuestos se mostrarán en esta divisa a partir de ahora. Las cuentas y transacciones mantendrán la divisa que tenían. ¿Deseas continuar?';
	@override late final _Translations$currencies$exchange_rate_form$es exchange_rate_form = _Translations$currencies$exchange_rate_form$es._(_root);
	@override late final _Translations$currencies$exchange_rate_refresh$es exchange_rate_refresh = _Translations$currencies$exchange_rate_refresh$es._(_root);
	@override late final _Translations$currencies$types$es types = _Translations$currencies$types$es._(_root);
	@override late final _Translations$currencies$currency_form$es currency_form = _Translations$currencies$currency_form$es._(_root);
	@override String get delete_all_success => 'Tipos de cambio borrados con exito';
	@override String get historical => 'Histórico de tasas';
	@override String get historical_empty => 'No se encontraron tipos de cambio históricos para esta divisa';
	@override String get exchange_rate => 'Tipo de cambio';
	@override String get exchange_rates => 'Tipos de cambio';
	@override String get exchange_rate_not_available => 'Tasa no disponible';
	@override String get min_exchange_rate => 'Tipo de cambio mínimo';
	@override String get max_exchange_rate => 'Tipo de cambio máximo';
	@override String get empty => 'Añade tipos de cambio aqui para que en caso de tener cuentas en otras divisas distintas a tu divisa base nuestros gráficos sean mas exactos';
	@override String get select_a_currency => 'Selecciona una divisa';
	@override String get search => 'Busca por nombre o por código de la divisa';
	@override String missing_rates_hint({required Object currencies}) => 'Sin tasa de cambio para ${currencies}: ese dinero no está en el total. Toca para añadirla';
	@override String missing_rate({required Object currencies}) => 'No hay tasa de cambio para: ${currencies}';
	@override String get average_short => 'Prom.';
	@override late final _Translations$currencies$mode$es mode = _Translations$currencies$mode$es._(_root);
}

// Path: tags
class _Translations$tags$es extends Translations$tags$en {
	_Translations$tags$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Etiqueta',
		other: 'Etiquetas',
	);
	@override late final _Translations$tags$form$es form = _Translations$tags$form$es._(_root);
	@override late final _Translations$tags$select$es select = _Translations$tags$select$es._(_root);
	@override String get empty_list => 'No has creado ninguna etiqueta aun. Las etiquetas y las categorías son una gran forma de categorizar tus movimientos';
	@override String get without_tags => 'Sin etiquetas';
	@override String get add => 'Añadir etiqueta';
	@override String get create => 'Crear etiqueta';
	@override String get create_success => 'Etiqueta creada correctamente';
	@override String get already_exists => 'El nombre de esta etiqueta ya existe. Puede que quieras editarla';
	@override String get edit => 'Editar etiqueta';
	@override String get edit_success => 'Etiqueta editada correctamente';
	@override String get delete_success => 'Categoría eliminada correctamente';
	@override String get delete_warning_header => '¿Eliminar etiqueta?';
	@override String get delete_warning_message => 'Esta acción no borrará las transacciones que poseen esta etiqueta.';
}

// Path: categories
class _Translations$categories$es extends Translations$categories$en {
	_Translations$categories$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get unknown => 'Categoría desconocida';
	@override String get create => 'Crear categoría';
	@override String get create_success => 'Categoría creada correctamente';
	@override String get new_category => 'Nueva categoría';
	@override String get already_exists => 'El nombre de esta categoría ya existe. Puede que quieras editarla';
	@override String get edit => 'Editar categoría';
	@override String get edit_success => 'Categoría editada correctamente';
	@override String get name => 'Nombre de la categoría';
	@override String get type => 'Tipo de categoría';
	@override String get both_types => 'Ambos tipos';
	@override String get subcategories => 'Subcategorías';
	@override String get subcategories_add => 'Añadir subcategoría';
	@override String get make_parent => 'Convertir en categoría';
	@override String get make_child => 'Convertir en subcategoría';
	@override String make_child_warning1({required Object destiny}) => 'Esta categoría y sus subcategorías pasarán a ser subcategorías de <b>${destiny}</b>.';
	@override String make_child_warning2({required Object x, required Object destiny}) => 'Sus transacciones <b>(${x})</b> pasarán a las nuevas subcategorías creadas dentro de la categoría <b>${destiny}</b>.';
	@override String get make_child_success => 'Subcategorías creadas con exito';
	@override String get merge => 'Fusionar con otra categoría';
	@override String merge_warning1({required Object x, required Object from, required Object destiny}) => 'Todas las transacciones (${x}) asocidadas con la categoría <b>${from}</b> serán movidas a la categoría <b>${destiny}</b>.';
	@override String merge_warning2({required Object from}) => 'La categoría <b>${from}</b> será eliminada de forma irreversible.';
	@override String get merge_success => 'Categoría fusionada correctamente';
	@override String get delete_success => 'Categoría eliminada correctamente';
	@override String get delete_warning_header => '¿Eliminar categoría?';
	@override String delete_warning_message({required Object x}) => 'Esta acción borrará de forma irreversible todas las transacciones <b>(${x})</b> relativas a esta categoría.';
	@override late final _Translations$categories$select$es select = _Translations$categories$select$es._(_root);
	@override String merge_subcategories({required Object destiny}) => 'Sus subcategorías se conservarán, dentro de <b>${destiny}</b>.';
}

// Path: budgets
class _Translations$budgets$es extends Translations$budgets$en {
	_Translations$budgets$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Presupuestos';
	@override String get status => 'Estado del presupuesto';
	@override String get repeated => 'Periódicos';
	@override String get one_time => 'Una vez';
	@override String get actives => 'Activos';
	@override String get from_budgeted => 'De un total de ';
	@override String get days_left => 'días restantes';
	@override String get days_to_start => 'días para empezar';
	@override String get since_expiration => 'días desde su expiración';
	@override String get no_budgets => 'Parece que no hay presupuestos que mostrar en esta sección. Empieza creando un presupuesto pulsando el botón inferior';
	@override String get delete => 'Eliminar presupuesto';
	@override String get delete_warning => 'Esta acción es irreversible. Categorías y transacciones referentes a este presupuesto no serán eliminados';
	@override late final _Translations$budgets$form$es form = _Translations$budgets$form$es._(_root);
	@override late final _Translations$budgets$details$es details = _Translations$budgets$details$es._(_root);
	@override late final _Translations$budgets$target_timeline_statuses$es target_timeline_statuses = _Translations$budgets$target_timeline_statuses$es._(_root);
	@override late final _Translations$budgets$progress$es progress = _Translations$budgets$progress$es._(_root);
	@override String starts_in_days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} día para empezar',
		other: '${n} días para empezar',
	);
	@override String expired_days_ago({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} día desde su expiración',
		other: '${n} días desde su expiración',
	);
}

// Path: goals
class _Translations$goals$es extends Translations$goals$en {
	_Translations$goals$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objetivos';
	@override String get status => 'Estado del objetivo';
	@override late final _Translations$goals$type$es type = _Translations$goals$type$es._(_root);
	@override String get empty_title => 'No se encontraron objetivos';
	@override String get empty_description => '¡Crea un nuevo objetivo para empezar a seguir tus ahorros!';
	@override String get delete => 'Borrar objetivo';
	@override String get delete_warning => 'Esta acción es irreversible. Categorías y transacciones referentes a este objetivo no serán eliminados';
	@override late final _Translations$goals$form$es form = _Translations$goals$form$es._(_root);
	@override late final _Translations$goals$details$es details = _Translations$goals$details$es._(_root);
	@override late final _Translations$goals$target_timeline_statuses$es target_timeline_statuses = _Translations$goals$target_timeline_statuses$es._(_root);
	@override late final _Translations$goals$progress$es progress = _Translations$goals$progress$es._(_root);
}

// Path: debts
class _Translations$debts$es extends Translations$debts$en {
	_Translations$debts$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Deuda',
		other: 'Deudas',
	);
	@override late final _Translations$debts$form$es form = _Translations$debts$form$es._(_root);
	@override late final _Translations$debts$direction$es direction = _Translations$debts$direction$es._(_root);
	@override late final _Translations$debts$status$es status = _Translations$debts$status$es._(_root);
	@override late final _Translations$debts$details$es details = _Translations$debts$details$es._(_root);
	@override late final _Translations$debts$empty$es empty = _Translations$debts$empty$es._(_root);
	@override late final _Translations$debts$actions$es actions = _Translations$debts$actions$es._(_root);
}

// Path: target_timeline_statuses
class _Translations$target_timeline_statuses$es extends Translations$target_timeline_statuses$en {
	_Translations$target_timeline_statuses$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active => 'Activo';
	@override String get past => 'Finalizado';
	@override String get future => 'Futuro';
}

// Path: backup
class _Translations$backup$es extends Translations$backup$en {
	_Translations$backup$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get no_file_selected => 'Ningún archivo seleccionado';
	@override String get no_directory_selected => 'Ningún directorio seleccionado';
	@override late final _Translations$backup$export$es export = _Translations$backup$export$es._(_root);
	@override late final _Translations$backup$import$es import = _Translations$backup$import$es._(_root);
	@override late final _Translations$backup$about$es about = _Translations$backup$about$es._(_root);
	@override late final _Translations$backup$repair$es repair = _Translations$backup$repair$es._(_root);
	@override late final _Translations$backup$sync$es sync = _Translations$backup$sync$es._(_root);
	@override late final _Translations$backup$auto$es auto = _Translations$backup$auto$es._(_root);
	@override late final _Translations$backup$reminder$es reminder = _Translations$backup$reminder$es._(_root);
}

// Path: profile
class _Translations$profile$es extends Translations$profile$en {
	_Translations$profile$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get your_avatar => 'Tu avatar';
	@override String get upload_photo => 'Subir foto';
	@override String get replace_photo => 'Reemplazar';
	@override String get your_photo_badge => 'Tu foto';
	@override String get name_label => 'Tu nombre visible';
	@override String options_count({required Object count}) => '${count} opciones';
}

// Path: settings
class _Translations$settings$es extends Translations$settings$en {
	_Translations$settings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title_long => 'Ajustes y Personalización';
	@override String get title_short => 'Configuración';
	@override String get description => 'Tema, Idioma, Datos y más';
	@override String get edit_profile => 'Editar perfil';
	@override late final _Translations$settings$general$es general = _Translations$settings$general$es._(_root);
	@override late final _Translations$settings$security$es security = _Translations$settings$security$es._(_root);
	@override late final _Translations$settings$hidden_mode$es hidden_mode = _Translations$settings$hidden_mode$es._(_root);
	@override late final _Translations$settings$transactions$es transactions = _Translations$settings$transactions$es._(_root);
	@override late final _Translations$settings$auto_import$es auto_import = _Translations$settings$auto_import$es._(_root);
	@override late final _Translations$settings$appearance$es appearance = _Translations$settings$appearance$es._(_root);
	@override late final _Translations$settings$reminders$es reminders = _Translations$settings$reminders$es._(_root);
}

// Path: statement_import
class _Translations$statement_import$es extends Translations$statement_import$en {
	_Translations$statement_import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar estado de cuenta';
	@override String get subtitle => 'Procesaremos los movimientos con IA';
	@override String get ai_badge => 'La imagen se envía al proveedor de IA que elegiste para leerla';
	@override late final _Translations$statement_import$capture$es capture = _Translations$statement_import$capture$es._(_root);
	@override late final _Translations$statement_import$processing$es processing = _Translations$statement_import$processing$es._(_root);
	@override late final _Translations$statement_import$review$es review = _Translations$statement_import$review$es._(_root);
	@override late final _Translations$statement_import$modes$es modes = _Translations$statement_import$modes$es._(_root);
	@override late final _Translations$statement_import$confirm$es confirm = _Translations$statement_import$confirm$es._(_root);
	@override late final _Translations$statement_import$success$es success = _Translations$statement_import$success$es._(_root);
	@override late final _Translations$statement_import$undo$es undo = _Translations$statement_import$undo$es._(_root);
	@override late final _Translations$statement_import$pre_fresh$es pre_fresh = _Translations$statement_import$pre_fresh$es._(_root);
	@override String get entry_point => 'Importar estado de cuenta';
	@override String get ai_unavailable => 'Para leer estados de cuenta necesitas activar la IA y configurar la clave de tu proveedor. No se ha enviado nada.';
	@override String get ai_settings_cta => 'Abrir ajustes de IA';
}

// Path: more
class _Translations$more$es extends Translations$more$en {
	_Translations$more$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Más';
	@override String get title_long => 'Más acciones';
	@override late final _Translations$more$search$es search = _Translations$more$search$es._(_root);
	@override late final _Translations$more$sections$es sections = _Translations$more$sections$es._(_root);
	@override late final _Translations$more$account$es account = _Translations$more$account$es._(_root);
	@override late final _Translations$more$theme$es theme = _Translations$more$theme$es._(_root);
	@override late final _Translations$more$ai$es ai = _Translations$more$ai$es._(_root);
	@override late final _Translations$more$data$es data = _Translations$more$data$es._(_root);
	@override late final _Translations$more$about_us$es about_us = _Translations$more$about_us$es._(_root);
	@override late final _Translations$more$help_us$es help_us = _Translations$more$help_us$es._(_root);
}

// Path: onboarding
class _Translations$onboarding$es extends Translations$onboarding$en {
	_Translations$onboarding$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$onboarding$restricted_settings$es restricted_settings = _Translations$onboarding$restricted_settings$es._(_root);
	@override late final _Translations$onboarding$seeding_error$es seeding_error = _Translations$onboarding$seeding_error$es._(_root);
	@override late final _Translations$onboarding$auto_import$es auto_import = _Translations$onboarding$auto_import$es._(_root);
}

// Path: startup_error
class _Translations$startup_error$es extends Translations$startup_error$en {
	_Translations$startup_error$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Nitido no pudo abrir tus datos';
	@override String get description => 'Tus datos siguen en este dispositivo. No desinstales la aplicación: antes exporta una copia de la base de datos y guárdala en un lugar seguro.';
	@override String get export => 'Exportar base de datos';
	@override String get export_failed => 'No se pudo exportar la base de datos';
}

// Path: pending_imports
class _Translations$pending_imports$es extends Translations$pending_imports$en {
	_Translations$pending_imports$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get select_many => 'Seleccionar varios';
	@override String selected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} seleccionado',
		other: '${n} seleccionados',
	);
	@override String get discard_before => 'Descartar anteriores a una fecha';
	@override String discard_title({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '¿Descartar ${n} propuesta?',
		other: '¿Descartar ${n} propuestas?',
	);
	@override String get discard_body => 'No se registra nada, y no vuelven a aparecer en las próximas capturas.';
	@override String discard_before_body({required Object date}) => 'Son las que tienen fecha anterior al ${date}.';
	@override String get nothing_before => 'No hay propuestas anteriores a esa fecha';
	@override String discarded({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} propuesta descartada',
		other: '${n} propuestas descartadas',
	);
	@override String get batch_title => 'Confirmar varios';
	@override String batch_ready({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Se va a guardar ${n} movimiento:',
		other: 'Se van a guardar ${n} movimientos:',
	);
	@override String get batch_nothing => 'Nada de esto se puede confirmar sin revisarlo.';
	@override String converted({required Object original, required Object converted}) => '${original} se guarda como ${converted}';
	@override String batch_left({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} queda por revisar:',
		other: '${n} quedan por revisar:',
	);
	@override String save_n({required Object n}) => 'Guardar ${n}';
	@override String saved({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} movimiento guardado',
		other: '${n} movimientos guardados',
	);
	@override String get undone => 'Deshecho';
	@override String get failed => 'No se pudo completar. No se cambió nada.';
	@override late final _Translations$pending_imports$reasons$es reasons = _Translations$pending_imports$reasons$es._(_root);
	@override String get learned => 'Como la última vez con esta contraparte';
	@override String get forget => 'Olvidar';
	@override String get forgotten => 'Ya no se propondrá para esta contraparte';
	@override late final _Translations$pending_imports$union$es union = _Translations$pending_imports$union$es._(_root);
	@override String transfer_tile({required Object sent, required Object received}) => 'Transferencia ${sent} → ${received}';
	@override String transfer_tile_unknown({required Object sent}) => 'Transferencia ${sent}';
	@override String batch_categories({required Object list}) => 'Categorías: ${list}';
	@override String before_opening({required Object account, required Object date}) => '${account} se abrió el ${date}. Si su saldo ya incluye este movimiento, recházalo. Si no, pon la fecha de apertura de la cuenta antes del movimiento.';
}

// Path: ai_paste
class _Translations$ai_paste$es extends Translations$ai_paste$en {
	_Translations$ai_paste$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get added_by_ai => 'Añadido por IA';
	@override String get unknown_origin => 'Otro origen';
	@override String currency_mismatch({required Object account, required Object currency, required Object amountCurrency}) => 'La IA nombró ${account}, que está en ${currency}, pero el monto está en ${amountCurrency}. Revisa la moneda y el monto.';
	@override String get paste => 'Pegar de la IA';
	@override String get instructions => 'Instrucciones para mi IA';
	@override String get summary => 'Copiar resumen para mi IA';
	@override String get instructions_help => 'Cópialas una vez en un proyecto de Claude o en un Gem de Gemini. Cuando la IA te dé el bloque, usa «Copiar» (nunca «Compartir», que crea un enlace público) y toca «Pegar de la IA».';
	@override String get summary_help => 'Pégalo en el chat para preguntar por tus cuentas. Lleva totales y saldos, sin comercios, notas ni referencias.';
	@override String get accounts => 'Cuentas';
	@override String get accounts_help => 'Solo se incluyen las marcadas, con el nombre que escribas aquí.';
	@override String get categories => 'Categorías';
	@override String categories_selected({required Object n, required Object total}) => '${n} de ${total} marcadas';
	@override String get name_taken => 'Otra cuenta ya usa este nombre';
	@override String get preview => 'Vista previa';
	@override String get copy => 'Copiar';
	@override String get copied => 'Copiado. Pégalo en tu IA.';
	@override late final _Translations$ai_paste$period$es period = _Translations$ai_paste$period$es._(_root);
	@override String get result_title => 'Pegado de la IA';
	@override String found({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} movimiento encontrado.',
		other: '${n} movimientos encontrados.',
	);
	@override String already({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} ya se había pegado antes.',
		other: '${n} ya se habían pegado antes.',
	);
	@override String rejected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} no se puede añadir:',
		other: '${n} no se pueden añadir:',
	);
	@override String get review_later => 'Revisar luego';
	@override String get unnamed => 'Sin concepto';
	@override String get error_title => 'No se pudo pegar';
	@override late final _Translations$ai_paste$errors$es errors = _Translations$ai_paste$errors$es._(_root);
	@override late final _Translations$ai_paste$rejection$es rejection = _Translations$ai_paste$rejection$es._(_root);
	@override late final _Translations$ai_paste$prompt$es prompt = _Translations$ai_paste$prompt$es._(_root);
	@override late final _Translations$ai_paste$summary_text$es summary_text = _Translations$ai_paste$summary_text$es._(_root);
	@override String get unnamed_account => 'Cuenta';
	@override String get closed_account => 'Cuenta cerrada';
	@override String get add_again => 'Son otros movimientos: añadirlos';
	@override String added_again({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} queda en «Por revisar», como posible duplicado.',
		other: '${n} quedan en «Por revisar», como posibles duplicados.',
	);
}

// Path: ai_mailbox
class _Translations$ai_mailbox$es extends Translations$ai_mailbox$en {
	_Translations$ai_mailbox$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Conectar con Claude';
	@override String get intro => 'Claude puede proponer movimientos desde su app, su web o Claude Code. Quedan en «Por revisar», con la etiqueta «Añadido por IA», hasta que tú los confirmes. Claude no puede borrar, editar ni confirmar nada.';
	@override String get intro_server => 'Necesita un buzón en tu cuenta de Cloudflare (el plan gratis alcanza). Allí solo van los nombres que elijas compartir y lo que Claude propone, hasta que la app lo recoja.';
	@override String get start => 'Empezar';
	@override late final _Translations$ai_mailbox$steps$es steps = _Translations$ai_mailbox$steps$es._(_root);
	@override String get address => 'Dirección del buzón';
	@override String get test => 'Probar y conectar';
	@override String get connected => 'Conectado';
	@override String last_ai_use({required Object date}) => 'Claude lo usó por última vez: ${date}';
	@override String get no_ai_use => 'Claude todavía no lo ha usado';
	@override String last_collect({required Object date}) => 'Última recogida: ${date}';
	@override String get collect_now => 'Recoger ahora';
	@override String collected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} propuesta nueva en «Por revisar»',
		other: '${n} propuestas nuevas en «Por revisar»',
	);
	@override String get nothing_new => 'No hay propuestas nuevas';
	@override String expired({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} propuesta caducó en el buzón sin que la app la recogiera.',
		other: '${n} propuestas caducaron en el buzón sin que la app las recogiera.',
	);
	@override String get understood => 'Entendido';
	@override String rejected({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} propuesta de Claude no se puede añadir:',
		other: '${n} propuestas de Claude no se pueden añadir:',
	);
	@override String get discard_rejected => 'Descartarlas';
	@override late final _Translations$ai_mailbox$sharing$es sharing = _Translations$ai_mailbox$sharing$es._(_root);
	@override late final _Translations$ai_mailbox$claude$es claude = _Translations$ai_mailbox$claude$es._(_root);
	@override String get keys_title => 'Claves del buzón';
	@override String get show => 'Mostrar';
	@override String get hide => 'Ocultar';
	@override String get copied => 'Copiado';
	@override String get disconnect => 'Desconectar';
	@override String get disconnect_message => 'Se borra lo que haya en el buzón y las claves de este teléfono; al volver a conectar se crean claves nuevas. En claude.ai, quita también el conector. Para quitar el buzón del todo, borra el Worker en Cloudflare.';
	@override String get disconnect_offline => 'No se pudo vaciar el buzón. Si desconectas igual, lo que haya en él caduca en 30 días; también puedes borrar el Worker en Cloudflare.';
	@override String get disconnect_anyway => 'Desconectar igual';
	@override String get delete_keys => 'Borrar las claves';
	@override String get delete_keys_message => 'Se borran las claves de este teléfono y al empezar otra vez serán otras. Si ya las pusiste en Cloudflare o en Claude, habrá que cambiarlas allí.';
	@override String get review => 'Revisar';
	@override late final _Translations$ai_mailbox$errors$es errors = _Translations$ai_mailbox$errors$es._(_root);
	@override String collect_failed({required Object reason}) => 'No se pudo recoger lo de Claude. ${reason}';
	@override String get result_title => 'Propuestas de Claude';
	@override String proposed({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Claude propuso ${n} movimiento.',
		other: 'Claude propuso ${n} movimientos.',
	);
}

// Path: general.leave_without_saving
class _Translations$general$leave_without_saving$es extends Translations$general$leave_without_saving$en {
	_Translations$general$leave_without_saving$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Salir sin guardar?';
	@override String get message => 'Tienes cambios sin guardar, ¿estás seguro de que quieres continuar y salir sin guardarlos?';
}

// Path: general.clipboard
class _Translations$general$clipboard$es extends Translations$general$clipboard$en {
	_Translations$general$clipboard$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String success({required Object x}) => '${x} copiado al portapapeles';
	@override String get error => 'Error al copiar';
}

// Path: general.time
class _Translations$general$time$es extends Translations$general$time$en {
	_Translations$general$time$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get start_date => 'Fecha de inicio';
	@override String get end_date => 'Fecha de fin';
	@override String get from_date => 'Desde fecha';
	@override String get until_date => 'Hasta fecha';
	@override String get date => 'Fecha';
	@override String get datetime => 'Fecha y hora';
	@override String get time => 'Hora';
	@override String get each => 'Cada';
	@override String get after => 'Tras';
	@override late final _Translations$general$time$ranges$es ranges = _Translations$general$time$ranges$es._(_root);
	@override late final _Translations$general$time$periodicity$es periodicity = _Translations$general$time$periodicity$es._(_root);
	@override late final _Translations$general$time$current$es current = _Translations$general$time$current$es._(_root);
	@override late final _Translations$general$time$all$es all = _Translations$general$time$all$es._(_root);
}

// Path: general.transaction_order
class _Translations$general$transaction_order$es extends Translations$general$transaction_order$en {
	_Translations$general$transaction_order$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Ordenar transacciones';
	@override String get category => 'Por categoría';
	@override String get quantity => 'Por cantidad';
	@override String get date => 'Por fecha';
}

// Path: general.validations
class _Translations$general$validations$es extends Translations$general$validations$en {
	_Translations$general$validations$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get form_error => 'Corrije los campos indicados en el formulario para continuar';
	@override String get required => 'Campo obligatorio';
	@override String get positive => 'Debe ser positivo';
	@override String min_number({required Object x}) => 'Debe ser mayor que ${x}';
	@override String max_number({required Object x}) => 'Debe ser menor que ${x}';
	@override String get invalid_number => 'Escribe un número válido';
	@override String max_decimals({required Object x}) => 'Máximo ${x} decimales';
}

// Path: home.dashboard_widgets
class _Translations$home$dashboard_widgets$es extends Translations$home$dashboard_widgets$en {
	_Translations$home$dashboard_widgets$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get edit_banner => 'Mantén presionado para reordenar · X para quitar · + para agregar';
	@override String get exit_edit_mode => 'Salir de edición';
	@override String get edit_dashboard => 'Editar dashboard';
	@override String get remove_widget_title => 'Quitar widget';
	@override String get remove_widget_message => '¿Quitar "{name}" del dashboard?';
	@override String get add_widget => 'Agregar widget';
	@override String get recommended_badge => 'Recomendado';
	@override String get reset_to_goals_action => 'Restablecer diseño';
	@override String get reset_to_goals_confirm_title => '¿Restablecer dashboard?';
	@override String get reset_to_goals_confirm_message => 'Se reemplazará el diseño actual de Inicio por el predeterminado.';
	@override String get drag_handle_tooltip => 'Mantén presionado para reordenar';
	@override String get configure_tooltip => 'Configurar';
	@override String get remove_tooltip => 'Quitar';
	@override late final _Translations$home$dashboard_widgets$total_balance_summary$es total_balance_summary = _Translations$home$dashboard_widgets$total_balance_summary$es._(_root);
	@override late final _Translations$home$dashboard_widgets$account_carousel$es account_carousel = _Translations$home$dashboard_widgets$account_carousel$es._(_root);
	@override late final _Translations$home$dashboard_widgets$income_expense_period$es income_expense_period = _Translations$home$dashboard_widgets$income_expense_period$es._(_root);
	@override late final _Translations$home$dashboard_widgets$recent_transactions$es recent_transactions = _Translations$home$dashboard_widgets$recent_transactions$es._(_root);
	@override late final _Translations$home$dashboard_widgets$exchange_rate_card$es exchange_rate_card = _Translations$home$dashboard_widgets$exchange_rate_card$es._(_root);
	@override late final _Translations$home$dashboard_widgets$quick_use$es quick_use = _Translations$home$dashboard_widgets$quick_use$es._(_root);
	@override late final _Translations$home$dashboard_widgets$pending_imports_alert$es pending_imports_alert = _Translations$home$dashboard_widgets$pending_imports_alert$es._(_root);
	@override String get empty_placeholder => 'Este widget aparecerá cuando tenga datos';
	@override late final _Translations$home$dashboard_widgets$look$es look = _Translations$home$dashboard_widgets$look$es._(_root);
	@override late final _Translations$home$dashboard_widgets$options$es options = _Translations$home$dashboard_widgets$options$es._(_root);
	@override late final _Translations$home$dashboard_widgets$period_selector$es period_selector = _Translations$home$dashboard_widgets$period_selector$es._(_root);
	@override late final _Translations$home$dashboard_widgets$currency_balances$es currency_balances = _Translations$home$dashboard_widgets$currency_balances$es._(_root);
}

// Path: home.quick_actions
class _Translations$home$quick_actions$es extends Translations$home$quick_actions$en {
	_Translations$home$quick_actions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get toggle_private_mode => 'Modo privado';
	@override String get toggle_hidden_mode => 'Modo oculto';
	@override String get toggle_preferred_currency => 'Moneda';
	@override String get go_to_settings => 'Ajustes';
	@override String get new_expense_transaction => 'Nuevo gasto';
	@override String get new_income_transaction => 'Nuevo ingreso';
	@override String get new_transfer_transaction => 'Transferir';
	@override String get go_to_budgets => 'Presupuestos';
	@override String get go_to_reports => 'Reportes';
	@override String get open_transactions => 'Transacciones';
	@override String get open_exchange_rates => 'Tasas de cambio';
	@override String get go_to_calculator => 'Calculadora';
}

// Path: home.periods
class _Translations$home$periods$es extends Translations$home$periods$en {
	_Translations$home$periods$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get week => '1S';
	@override String get month => '1M';
	@override String get half_year => '6M';
	@override String get year => '1A';
	@override String get max => 'MAX';
	@override String get other => 'Otro periodo';
}

// Path: calculator.swap
class _Translations$calculator$swap$es extends Translations$calculator$swap$en {
	_Translations$calculator$swap$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get a11y => 'Invertir conversión';
}

// Path: calculator.keypad
class _Translations$calculator$keypad$es extends Translations$calculator$keypad$en {
	_Translations$calculator$keypad$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$calculator$keypad$a11y$es a11y = _Translations$calculator$keypad$a11y$es._(_root);
}

// Path: calculator.source
class _Translations$calculator$source$es extends Translations$calculator$source$en {
	_Translations$calculator$source$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get bcv => 'BCV';
	@override String get paralelo => 'Paralelo';
	@override String get promedio => 'Promedio';
	@override String get manual => 'Manual';
	@override String get usdt_label => 'Paralelo (USDT)';
	@override String updated_ago({required Object minutes}) => 'hace ${minutes} min';
	@override String get updated_just_now => 'ahora';
	@override String get updated_unknown => '—';
	@override String a11y_label({required Object source, required Object age}) => 'Fuente de tasa: ${source}, actualizada ${age}';
}

// Path: calculator.manual
class _Translations$calculator$manual$es extends Translations$calculator$manual$en {
	_Translations$calculator$manual$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String field_hint({required Object currency}) => 'Tasa por 1 ${currency}';
	@override String get field_label => 'Tasa manual';
	@override String get field_invalid => 'Ingresá un valor mayor a 0';
	@override String get save_link => 'Guardar como tasa manual';
}

// Path: calculator.warn
class _Translations$calculator$warn$es extends Translations$calculator$warn$en {
	_Translations$calculator$warn$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get no_rate => 'Sin tasa en caché. Usá el modo Manual o conectate a internet.';
	@override String no_pair_rate({required Object from, required Object to}) => 'No hay una tasa entre ${from} y ${to}. El modo Manual solo sirve para convertir bolívares.';
}

// Path: calculator.refresh
class _Translations$calculator$refresh$es extends Translations$calculator$refresh$en {
	_Translations$calculator$refresh$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get a11y => 'Actualizar tasas';
	@override String get error => 'No se pudieron actualizar las tasas. Mostrando valores en caché.';
}

// Path: calculator.share
class _Translations$calculator$share$es extends Translations$calculator$share$en {
	_Translations$calculator$share$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get action_a11y => 'Compartir conversión';
	@override String get footer => 'Generado con NITIDO';
	@override String get subject => 'Conversión cambiaria';
	@override String get equals_separator => '=';
}

// Path: calculator.rate_explicit
class _Translations$calculator$rate_explicit$es extends Translations$calculator$rate_explicit$en {
	_Translations$calculator$rate_explicit$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String format({required Object from, required Object to, required Object amount}) => '${from} 1 = ${to} ${amount}';
	@override String timestamp_long({required Object date}) => 'Actualizado ${date}';
	@override String get timestamp_unknown => 'Sin tasa';
	@override String get timestamp_manual => 'Tasa manual';
}

// Path: calculator.copy
class _Translations$calculator$copy$es extends Translations$calculator$copy$en {
	_Translations$calculator$copy$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tooltip => 'Copiar';
	@override String get a11y => 'Copiar monto';
	@override String snackbar({required Object value}) => '${value} copiado';
}

// Path: financial_health.review
class _Translations$financial_health$review$es extends Translations$financial_health$review$en {
	_Translations$financial_health$review$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String very_good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Excelente!';
			case GenderContext.female:
				return 'Excelente!';
		}
	}
	@override String good({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Bueno';
			case GenderContext.female:
				return 'Buena';
		}
	}
	@override String normal({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'En la media';
			case GenderContext.female:
				return 'En la media';
		}
	}
	@override String bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Regular';
			case GenderContext.female:
				return 'Regular';
		}
	}
	@override String very_bad({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Muy malo';
			case GenderContext.female:
				return 'Muy mala';
		}
	}
	@override String insufficient_data({required GenderContext context}) {
		switch (context) {
			case GenderContext.male:
				return 'Datos insuficientes';
			case GenderContext.female:
				return 'Datos insuficientes';
		}
	}
	@override late final _Translations$financial_health$review$descr$es descr = _Translations$financial_health$review$descr$es._(_root);
}

// Path: financial_health.months_without_income
class _Translations$financial_health$months_without_income$es extends Translations$financial_health$months_without_income$en {
	_Translations$financial_health$months_without_income$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ratio de supervivencia';
	@override String get subtitle => 'Dado tu saldo, cantidad de tiempo que podrías pasar sin ingresos';
	@override String get text_zero => '¡No podrías sobrevivir un mes sin ingresos con este ritmo de gastos!';
	@override String get text_one => '¡Apenas podrías sobrevivir aproximadamente un mes sin ingresos con este ritmo de gastos!';
	@override String text_other({required Object n}) => 'Podrías sobrevivir aproximadamente <b>${n} meses</b> sin ingresos a este ritmo de gasto.';
	@override String get text_infinite => 'Podrías sobrevivir aproximadamente <b>casi toda tu vida</b> sin ingresos a este ritmo de gasto.';
	@override String get suggestion => 'Recuerda que es recomendable mantener este ratio siempre por encima de 5 meses como mínimo. Si ves que no tienes un colchon de ahorro suficiente, reduce los gastos no necesarios.';
	@override String get insufficient_data => 'Parece que no tenemos gastos suficientes para calcular cuantos meses podrías sobrevivir sin ingresos. Introduce unas pocas transacciones y regresa aquí para consultar tu salud financiera';
}

// Path: financial_health.savings_percentage
class _Translations$financial_health$savings_percentage$es extends Translations$financial_health$savings_percentage$en {
	_Translations$financial_health$savings_percentage$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Porcentaje de ahorro';
	@override String get subtitle => 'Que parte de tus ingresos no son gastados en este periodo';
	@override late final _Translations$financial_health$savings_percentage$text$es text = _Translations$financial_health$savings_percentage$text$es._(_root);
	@override String get suggestion => 'Recuerda que es recomendable ahorrar al menos un 15-20% de lo que ingresas.';
}

// Path: icon_selector.scopes
class _Translations$icon_selector$scopes$es extends Translations$icon_selector$scopes$en {
	_Translations$icon_selector$scopes$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get transport => 'Transporte';
	@override String get money => 'Dinero';
	@override String get food => 'Comida';
	@override String get medical => 'Salud';
	@override String get entertainment => 'Entretenimiento';
	@override String get technology => 'Technología';
	@override String get other => 'Otros';
	@override String get logos_financial_institutions => 'Financial institutions';
}

// Path: transaction.fixed_amount
class _Translations$transaction$fixed_amount$es extends Translations$transaction$fixed_amount$en {
	_Translations$transaction$fixed_amount$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'El monto está fijado en';
	@override String get dollars => 'Dólares';
	@override String get euros => 'Euros';
	@override String get bolivars => 'Bolívares';
	@override String rate({required Object currency}) => 'Tasa para pasarlo a ${currency}';
	@override String get today => 'Hoy serían';
	@override String get agreed => 'Monto fijado';
	@override String get resulting_rate => 'Tasa que resulta';
	@override String get received => 'Recibiste';
	@override String get paid => 'Pagaste';
	@override String get hint => 'Si fue otro monto, cámbialo y la tasa se ajusta sola.';
}

// Path: transaction.next_payments
class _Translations$transaction$next_payments$es extends Translations$transaction$next_payments$en {
	_Translations$transaction$next_payments$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get accept => 'Aceptar';
	@override String get skip => 'Saltar';
	@override String get skip_success => 'Transacción saltada con exito';
	@override String get skip_dialog_title => 'Saltar transacción';
	@override String skip_dialog_msg({required Object date}) => 'Esta acción es irreversible. Desplazaremos la fecha del proximo movimiento al día ${date}';
	@override String get accept_today => 'Aceptar hoy';
	@override String accept_in_required_date({required Object date}) => 'Aceptar en la fecha requerida (${date})';
	@override String get accept_dialog_title => 'Aceptar transacción';
	@override String get accept_dialog_msg_single => 'El estado de la transacción pasará a ser nulo. Puedes volver a editar el estado de esta transacción cuando lo desees';
	@override String accept_dialog_msg({required Object date}) => 'Esta acción creará una transacción nueva con fecha ${date}. Podrás consultar los detalles de esta transacción en la página de transacciones';
	@override String get recurrent_rule_finished => 'La regla recurrente se ha completado, ya no hay más pagos a realizar!';
}

// Path: transaction.list
class _Translations$transaction$list$es extends Translations$transaction$list$en {
	_Translations$transaction$list$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get all => 'Todas las transacciones';
	@override String get empty => 'No se han encontrado transacciones que mostrar aquí. Añade unas cuantas transacciones en la app y quizas tengas más suerte la proxima vez';
	@override String get searcher_placeholder => 'Busca por categoría, descripción...';
	@override String get searcher_no_results => 'No se han encontrado transacciones que coincidan con los criterios de busqueda';
	@override String get loading => 'Cargando más transacciones...';
	@override String selected_short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} seleccionada',
		other: '${n} seleccionadas',
	);
	@override String selected_long({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} transacción seleccionada',
		other: '${n} transacciones seleccionadas',
	);
	@override late final _Translations$transaction$list$bulk_edit$es bulk_edit = _Translations$transaction$list$bulk_edit$es._(_root);
	@override String upcoming({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} transacción próxima',
		other: '${n} transacciones próximas',
	);
}

// Path: transaction.filters
class _Translations$transaction$filters$es extends Translations$transaction$filters$en {
	_Translations$transaction$filters$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Filtros de transacciones';
	@override String get from_value => 'Desde monto';
	@override String get to_value => 'Hasta monto';
	@override String from_value_def({required Object x}) => 'Desde ${x}';
	@override String to_value_def({required Object x}) => 'Hasta ${x}';
	@override String from_date_def({required Object date}) => 'Desde el ${date}';
	@override String to_date_def({required Object date}) => 'Hasta el ${date}';
	@override String get reset => 'Restablecer filtros';
	@override late final _Translations$transaction$filters$saved$es saved = _Translations$transaction$filters$saved$es._(_root);
}

// Path: transaction.form
class _Translations$transaction$form$es extends Translations$transaction$form$en {
	_Translations$transaction$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$transaction$form$validators$es validators = _Translations$transaction$form$validators$es._(_root);
	@override String get title => 'Título de la transacción';
	@override String get title_short => 'Título';
	@override String get value => 'Valor de la transacción';
	@override String get tap_to_see_more => 'Toca para ver más detalles';
	@override String get no_tags => '-- Sin etiquetas --';
	@override String get description => 'Descripción';
	@override String get description_info => 'Toca aquí para escribir una descripción más detallada sobre esta transacción';
	@override String exchange_to_preferred_title({required Object currency}) => 'Cambio a ${currency}';
	@override String get exchange_to_preferred_in_date => 'El día de la transacción';
	@override String get rate_applied => 'Tasa aplicada';
}

// Path: transaction.receipt_import
class _Translations$transaction$receipt_import$es extends Translations$transaction$receipt_import$en {
	_Translations$transaction$receipt_import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get entry_gallery => 'Desde comprobante (galería)';
	@override String get entry_camera => 'Desde comprobante (cámara)';
	@override String get processing_ocr => 'Procesando OCR...';
	@override String get processing_ai => 'Procesando IA...';
	@override String get processing_done => 'Listo';
	@override String get review_title => 'Revisar comprobante';
	@override String get review_subtitle => 'Valida y corrige los datos antes de crear la transacción';
	@override String get review_cta_continue => 'Continuar';
	@override String get review_cta_retry => 'Reintentar';
	@override late final _Translations$transaction$receipt_import$error$es error = _Translations$transaction$receipt_import$error$es._(_root);
	@override late final _Translations$transaction$receipt_import$field$es field = _Translations$transaction$receipt_import$field$es._(_root);
	@override String original_amount({required Object amount}) => 'Monto original: ${amount}';
}

// Path: transaction.reversed
class _Translations$transaction$reversed$es extends Translations$transaction$reversed$en {
	_Translations$transaction$reversed$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transacción invertida';
	@override String get title_short => 'Tr. invertida';
	@override String get description_for_expenses => 'A pesar de ser una transacción de tipo gasto, esta transacción tiene un monto positivo. Este tipo de transacciones pueden usarse para representar la devolución de un gasto previamente registrado, como un reembolso o que te realicen el pago de una deuda.';
	@override String get description_for_incomes => 'A pesar de ser una transacción de tipo ingreso, esta transacción tiene un monto negativo. Este tipo de transacciones pueden usarse para anular o corregir un ingreso que fue registrado incorrectamente, para reflejar una devolución o reembolso de dinero o para registrar el pago de deudas.';
}

// Path: transaction.status
class _Translations$transaction$status$es extends Translations$transaction$status$en {
	_Translations$transaction$status$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Estado',
		other: 'Estados',
	);
	@override String get display_long => 'Estado de la transacción';
	@override String tr_status({required Object status}) => 'Transacción ${status}';
	@override String get none => 'Sin estado';
	@override String get none_descr => 'Transacción sin un estado concreto';
	@override String get reconciled => 'Reconciliada';
	@override String get reconciled_descr => 'Esta transacción ha sido validada ya y se corresponde con una transacción real de su banco';
	@override String get unreconciled => 'No reconciliada';
	@override String get unreconciled_descr => 'Esta transacción aun no ha sido validada y por tanto aun no figura en sus cuentas bancarias reales. Sin embargo, es tenida en cuenta para el calculo de balances y estadisticas en NITIDO';
	@override String get pending => 'Pendiente';
	@override String get pending_descr => 'Esta transacción esta pendiente y por tanto no será tenida en cuenta a la hora de calcular balances y estadísticas';
	@override String get voided => 'Nula';
	@override String get voided_descr => 'Transacción nula/cancelada debido a un error en el pago o cualquier otro motivo. No será tenida en cuenta a la hora de calcular balances y estadísticas';
}

// Path: transaction.types
class _Translations$transaction$types$es extends Translations$transaction$types$en {
	_Translations$transaction$types$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String display({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Tipo de transacción',
		other: 'Tipos de transacción',
	);
	@override String income({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Ingreso',
		other: 'Ingresos',
	);
	@override String expense({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Gasto',
		other: 'Gastos',
	);
	@override String transfer({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Transferencia',
		other: 'Transferencias',
	);
}

// Path: transfer.form
class _Translations$transfer$form$es extends Translations$transfer$form$en {
	_Translations$transfer$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get from => 'Cuenta origen';
	@override String get to => 'Cuenta destino';
	@override String get received_amount => 'Recibido';
	@override late final _Translations$transfer$form$value_in_destiny$es value_in_destiny = _Translations$transfer$form$value_in_destiny$es._(_root);
}

// Path: recurrent_transactions.details
class _Translations$recurrent_transactions$details$es extends Translations$recurrent_transactions$details$en {
	_Translations$recurrent_transactions$details$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Transacción recurrente';
	@override String get descr => 'A continuación se muestran próximos movimientos de esta transacción. Podrás aceptar el primero de ellos o saltar este movimiento';
	@override String get last_payment_info => 'Este movimiento es el último de la regla recurrente, por lo que se eliminará esta regla de forma automática al confirmar esta acción';
	@override String get delete_header => 'Eliminar transacción recurrente';
	@override String get delete_message => 'Esta acción es irreversible y no afectará a transacciones que ya hayas confirmado/pagado';
}

// Path: recurrent_transactions.status
class _Translations$recurrent_transactions$status$es extends Translations$recurrent_transactions$status$en {
	_Translations$recurrent_transactions$status$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String delayed_by({required Object x}) => 'Atrasado por ${x}d';
	@override String coming_in({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'En ${n} día',
		other: 'En ${n} días',
	);
}

// Path: account.types
class _Translations$account$types$es extends Translations$account$types$en {
	_Translations$account$types$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tipo de cuenta';
	@override String get warning => 'Una vez elegido el tipo de cuenta este no podrá cambiarse en un futuro';
	@override String get normal => 'Cuenta corriente';
	@override String get normal_descr => 'Útil para registrar tus finanzas del día a día. Es la cuenta más común, permite añadir gastos, ingresos...';
	@override String get saving => 'Cuenta de ahorros';
	@override String get saving_descr => 'Solo podrás añadir y retirar dinero de ella desde otras cuentas. Perfecta para empezar a ahorrar';
	@override String get to_saving => '¿Cambiarla a cuenta de ahorros?';
	@override String get to_saving_descr => 'Los movimientos que ya tiene se conservan. Ya no podrás elegirla al añadir un ingreso o un gasto a mano, y el Modo Oculto la esconderá.';
}

// Path: account.form
class _Translations$account$form$es extends Translations$account$form$en {
	_Translations$account$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre de la cuenta';
	@override String get name_placeholder => 'Ej: Cuenta de ahorros';
	@override String get notes => 'Notas';
	@override String get notes_placeholder => 'Escribe algunas notas/descripciones sobre esta cuenta';
	@override String get initial_balance => 'Balance inicial';
	@override String get current_balance => 'Balance actual';
	@override String get create => 'Crear cuenta';
	@override String get edit => 'Editar cuenta';
	@override String get currency_not_found_warn => 'No posees información sobre tipos de cambio para esta divisa. Se usará 1.0 como tipo de cambio por defecto. Puedes modificar esto en los ajustes';
	@override String get already_exists => 'Ya existe otra cuenta con el mismo nombre. Por favor, escriba otro';
	@override String get tr_before_opening_date => 'Existen transacciones en esta cuenta con fecha anterior a la fecha de apertura';
	@override String get iban => 'IBAN';
	@override String get swift => 'SWIFT';
	@override String get tracked_since => 'Rastrear desde';
	@override String get tracked_since_hint => 'Opcional';
	@override String get tracked_since_info => 'Las transacciones anteriores a esta fecha aparecerán en el historial pero no afectarán el balance.';
	@override String get tracked_since_validation_after_closing => 'La fecha de seguimiento no puede ser posterior a la fecha de cierre de la cuenta.';
	@override String get gone => 'Esta cuenta ya no existe';
}

// Path: account.badge
class _Translations$account$badge$es extends Translations$account$badge$en {
	_Translations$account$badge$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get pre_tracking => 'Histórico';
	@override String get pre_tracking_tooltip => 'No afecta el balance actual';
}

// Path: account.retroactive
class _Translations$account$retroactive$es extends Translations$account$retroactive$en {
	_Translations$account$retroactive$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get preview_title => 'Impacto en el balance';
	@override String preview_message({required Object current, required Object simulated}) => 'Balance actual: ${current} → Balance nuevo: ${simulated}';
	@override String get strong_confirm_hint => 'Escribe CONFIRMAR para continuar';
	@override String get strong_confirm_mismatch => 'El texto no coincide. Se canceló el cambio.';
	@override String get accept => 'Aceptar';
	@override String get cancel => 'Cancelar';
	@override String new_visible_rows({required Object n}) => '${n} movimientos empezarán a contar para el balance.';
}

// Path: account.delete
class _Translations$account$delete$es extends Translations$account$delete$en {
	_Translations$account$delete$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get warning_header => '¿Eliminar cuenta?';
	@override String get warning_text => 'Esta acción borrara esta cuenta y todas sus transacciones. No podrás volver a recuperar esta información tras el borrado.';
	@override String get success => 'Cuenta eliminada correctamente';
}

// Path: account.close
class _Translations$account$close$es extends Translations$account$close$en {
	_Translations$account$close$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cerrar cuenta';
	@override String get title_short => 'Cerrar';
	@override String get warn => 'Esta cuenta ya no aparecerá en ciertos listados y no podrá crear transacciones en ella con fecha posterior a la especificada debajo. Esta acción no afecta a ninguna transacción ni balance, y además, podrás volver a abrir esta cuenta cuando quieras';
	@override String get should_have_zero_balance => 'Debes tener un saldo actual en la cuenta de 0 para poder cerrarla. Edita esta cuenta antes de continuar';
	@override String get should_have_no_transactions => 'Esta cuenta posee transacciones posteriores a la fecha de cierre especificada. Borralas o edita la fecha de cierre de la cuenta antes de continuar';
	@override String get success => 'Cuenta cerrada exitosamente';
	@override String get unarchive_succes => 'Cuenta re-abierta exitosamente';
}

// Path: account.select
class _Translations$account$select$es extends Translations$account$select$en {
	_Translations$account$select$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get one => 'Selecciona una cuenta';
	@override String get all => 'Todas las cuentas';
	@override String get multiple => 'Selecciona cuentas';
}

// Path: account.balance_correction
class _Translations$account$balance_correction$es extends Translations$account$balance_correction$en {
	_Translations$account$balance_correction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get binance_title => 'Ajustar al saldo de Binance';
	@override String get binance_body => 'El saldo de hoy de tu cuenta Binance será el que dice Binance, guardado como una corrección de saldo. Los saldos anteriores y tus movimientos no cambian.';
	@override String get binance_confirm => 'Ajustar';
	@override String get binance_done => 'Saldo de Binance ajustado';
	@override String get binance_failed => 'No se pudo ajustar. Revisa la conexión y que tengas una cuenta llamada Binance en USD.';
	@override String get title => 'Corregir saldo';
	@override String get app_balance => 'Saldo en la app';
	@override String get real_balance => 'Saldo real ahora';
	@override String get difference => 'Diferencia';
	@override String get info => 'Todo lo anterior a este momento queda incluido: confirmarlo después no cambiará el saldo.';
	@override String pending({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Esta cuenta tiene ${n} movimiento por confirmar.',
		other: 'Esta cuenta tiene ${n} movimientos por confirmar.',
	);
	@override String get saved => 'Saldo corregido';
	@override String get followed => 'El saldo de esta cuenta lo sigue Binance.';
	@override String get update_from_binance => 'Actualizar desde Binance';
	@override String get last => 'Última corrección de saldo';
	@override String get remove => 'Quitar la corrección';
	@override String get remove_descr => 'El saldo volverá a calcularse sin ella, con lo que hay anotado en la app.';
	@override String get currency_locked => 'Una cuenta con saldos corregidos no puede cambiar de moneda. Quita antes las correcciones.';
	@override String get opening_after => 'La fecha de apertura no puede ser posterior a una corrección de saldo.';
	@override String get closing_before => 'La fecha de cierre no puede ser anterior a la última corrección de saldo.';
	@override String included({required Object accounts}) => 'Ya está incluido en el saldo corregido de ${accounts}: no lo cambiará.';
	@override String batch_included({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} no cambia el saldo: ya está incluido en el que corregiste.',
		other: '${n} no cambian el saldo: ya están incluidos en el que corregiste.',
	);
	@override String get accept_today => 'Este pago vencía antes de que corrigieras el saldo. Si ya lo habías pagado, está incluido: acéptalo con su fecha prevista, porque con la de hoy se contaría dos veces.';
}

// Path: currencies.exchange_rate_form
class _Translations$currencies$exchange_rate_form$es extends Translations$currencies$exchange_rate_form$en {
	_Translations$currencies$exchange_rate_form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get equal_to_preferred_warn => 'La divisa seleccionada no puede ser la misma que la divisa predeterminada';
	@override String get override_existing_warn => 'Ya existe un tipo de cambio para esta moneda en esta fecha. Si continúas se sobrescribirá el anterior.';
	@override String get specify_a_currency => 'Por favor, especifica una divisa';
	@override String last_known({required Object rate}) => 'Última tasa: ${rate}';
	@override String unusual_rate_warn({required Object rate}) => 'Es muy distinta de la última tasa (${rate}). Comprueba que no esté al revés';
	@override String get swap_currencies => 'Escribirla al revés';
	@override String missing_base_rate({required Object currency}) => 'Añade primero cuánto vale 1 USD en ${currency}';
	@override String get add => 'Añadir tipo de cambio';
	@override String get add_success => 'Tipo de cambio añadido correctamente';
	@override String get edit => 'Editar tipo de cambio';
	@override String get edit_success => 'Tipo de cambio editado correctamente';
	@override String get remove_all => 'Eliminar todos los tipos de cambio';
	@override String get remove_all_warning => 'Esta acción es irreversible y eliminará todos los tipos de cambio de esta moneda.';
}

// Path: currencies.exchange_rate_refresh
class _Translations$currencies$exchange_rate_refresh$es extends Translations$currencies$exchange_rate_refresh$en {
	_Translations$currencies$exchange_rate_refresh$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Actualizar tasas';
	@override String get descr => 'Oficial y paralela del bolívar, y las de tus otras divisas';
	@override String get updating => 'Actualizando tasas…';
	@override String get success => 'Tasas actualizadas';
	@override String partial({required Object currencies}) => 'No se pudieron actualizar todas las tasas de ${currencies}';
	@override String get error => 'No se pudieron actualizar las tasas. Revisa tu conexión';
	@override String unavailable({required Object currencies}) => 'No hay tasa automática para ${currencies}. Añádela a mano';
}

// Path: currencies.types
class _Translations$currencies$types$es extends Translations$currencies$types$en {
	_Translations$currencies$types$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Tipo de moneda';
	@override String get fiat => 'FIAT';
	@override String get crypto => 'Criptomoneda';
	@override String get other => 'Otro';
}

// Path: currencies.currency_form
class _Translations$currencies$currency_form$es extends Translations$currencies$currency_form$en {
	_Translations$currencies$currency_form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre a mostrar';
	@override String get code => 'Código de la divisa';
	@override String get symbol => 'Símbolo';
	@override String get decimal_digits => 'Dígitos decimales';
	@override String get create => 'Crear divisa';
	@override String get create_success => 'Divisa creada exitosamente';
	@override String get edit => 'Editar divisa';
	@override String get edit_success => 'Divisa editada correctamente';
	@override String get delete => 'Eliminar moneda';
	@override String get delete_success => 'Moneda eliminada exitosamente';
	@override String get already_exists => 'Ya existe una divisa con este código. Quizás quieras editarlo';
	@override String get delete_warning => 'También se borrarán sus tasas de cambio. Esta acción es irreversible.';
	@override String get in_use => 'Esta moneda está en uso';
	@override String get in_use_descr => 'Si se eliminara, también se perdería todo lo que la usa. Cambia antes la moneda de tus cuentas y deudas, o elimínalas.';
	@override String in_use_accounts({required Object names}) => 'Cuentas: ${names}';
	@override String in_use_debts({required Object names}) => 'Deudas: ${names}';
	@override String get in_use_display => 'Además, es una de las monedas en las que la app muestra tus totales.';
}

// Path: currencies.mode
class _Translations$currencies$mode$es extends Translations$currencies$mode$en {
	_Translations$currencies$mode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Modo de moneda';
	@override String get descr => 'Cambia cómo se muestran los totales en el dashboard. Tus cuentas y transacciones no se modifican.';
	@override String get single_usd => 'Solo USD';
	@override String get single_usd_descr => 'Totales en USD.';
	@override String get single_bs => 'Solo Bs';
	@override String get single_bs_descr => 'Totales en Bs.';
	@override String single_currency({required Object currency}) => 'Solo ${currency}';
	@override String get single_other => 'Solo otra moneda';
	@override String single_other_current({required Object currency}) => 'Moneda actual: ${currency}. Toca para cambiar.';
	@override String get single_other_descr => 'Elige cualquier moneda del catálogo.';
	@override String get dual => 'Dual';
	@override String get dual_descr => 'Dos monedas a la vez. Por defecto USD/Bs.';
	@override String dual_pair({required Object primary, required Object secondary}) => 'Dual (${primary} / ${secondary})';
	@override String get pair => 'Monedas del par';
	@override String get primary => 'Principal';
	@override String get secondary => 'Secundaria';
	@override String get updated_usd => 'Modo actualizado: Solo USD.';
	@override String get updated_bs => 'Modo actualizado: Solo Bs.';
	@override String get updated_other => 'Modo actualizado: una sola moneda.';
	@override String get updated_dual => 'Modo actualizado: Dual.';
}

// Path: tags.form
class _Translations$tags$form$es extends Translations$tags$form$en {
	_Translations$tags$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre de la etiqueta';
	@override String get description => 'Descripción';
}

// Path: tags.select
class _Translations$tags$select$es extends Translations$tags$select$en {
	_Translations$tags$select$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Selecciona etiquetas';
	@override String get all => 'Todas las etiquetas';
}

// Path: categories.select
class _Translations$categories$select$es extends Translations$categories$select$en {
	_Translations$categories$select$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Selecciona categorías';
	@override String get select_one => 'Selecciona una categoría';
	@override String get select_subcategory => 'Elige una subcategoría';
	@override String get without_subcategory => 'Sin subcategoría';
	@override String get all => 'Todas las categorías';
	@override String get all_short => 'Todas';
}

// Path: budgets.form
class _Translations$budgets$form$es extends Translations$budgets$form$en {
	_Translations$budgets$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Nuevo presupuesto';
	@override String get name => 'Nombre';
	@override String get value => 'Límite';
	@override String get create => 'Crear presupuesto';
	@override String get create_success => 'Presupuesto creado correctamente';
	@override String get edit => 'Editar presupuesto';
	@override String get edit_success => 'Presupuesto editado correctamente';
	@override String get negative_warn => 'El límite de un presupuesto no puede ser negativo';
}

// Path: budgets.details
class _Translations$budgets$details$es extends Translations$budgets$details$en {
	_Translations$budgets$details$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Detalles del presupuesto';
	@override String get statistics => 'Estadísticas';
	@override String get budget_value => 'Presupuestado';
	@override String get expend_evolution => 'Evolución del gasto';
	@override String get no_transactions => 'Parece que no has realizado ningún gasto relativo a este presupuesto';
}

// Path: budgets.target_timeline_statuses
class _Translations$budgets$target_timeline_statuses$es extends Translations$budgets$target_timeline_statuses$en {
	_Translations$budgets$target_timeline_statuses$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active => 'Presupuesto activo';
	@override String get past => 'Presupuesto finalizado';
	@override String get future => 'Presupuesto futuro';
}

// Path: budgets.progress
class _Translations$budgets$progress$es extends Translations$budgets$progress$en {
	_Translations$budgets$progress$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$budgets$progress$labels$es labels = _Translations$budgets$progress$labels$es._(_root);
	@override late final _Translations$budgets$progress$description$es description = _Translations$budgets$progress$description$es._(_root);
}

// Path: goals.type
class _Translations$goals$type$es extends Translations$goals$type$en {
	_Translations$goals$type$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Tipo de objetivo';
	@override late final _Translations$goals$type$income$es income = _Translations$goals$type$income$es._(_root);
	@override late final _Translations$goals$type$expense$es expense = _Translations$goals$type$expense$es._(_root);
}

// Path: goals.form
class _Translations$goals$form$es extends Translations$goals$form$en {
	_Translations$goals$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get new_title => 'Nuevo objetivo';
	@override String get edit_title => 'Editar objetivo';
	@override String get target_amount => 'Cantidad objetivo';
	@override String get initial_amount => 'Cantidad inicial';
	@override String get name => 'Nombre';
	@override String get name_hint => 'Mi objetivo de ahorro';
	@override String get create_success => 'Objetivo creado correctamente';
	@override String get edit_success => 'Objetivo editado correctamente';
	@override String get negative_warn => 'La cantidad del objetivo no puede ser negativa';
}

// Path: goals.details
class _Translations$goals$details$es extends Translations$goals$details$en {
	_Translations$goals$details$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Detalles del objetivo';
	@override String get statistics => 'Estadísticas';
	@override String get goal_value => 'Objetivo';
	@override String get evolution => 'Evolución';
	@override String get no_transactions => 'Parece que no has realizado movimientos relacionados con este objetivo';
}

// Path: goals.target_timeline_statuses
class _Translations$goals$target_timeline_statuses$es extends Translations$goals$target_timeline_statuses$en {
	_Translations$goals$target_timeline_statuses$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active => 'Objetivo activo';
	@override String get past => 'Objetivo finalizado';
	@override String get future => 'Objetivo futuro';
}

// Path: goals.progress
class _Translations$goals$progress$es extends Translations$goals$progress$en {
	_Translations$goals$progress$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$goals$progress$labels$es labels = _Translations$goals$progress$labels$es._(_root);
	@override late final _Translations$goals$progress$description$es description = _Translations$goals$progress$description$es._(_root);
}

// Path: debts.form
class _Translations$debts$form$es extends Translations$debts$form$en {
	_Translations$debts$form$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Nombre de la deuda';
	@override String get initial_amount => 'Monto inicial';
	@override String get total_amount => 'Monto total';
	@override String get step_initial_value => 'Valor inicial';
	@override String get step_details => 'Detalles';
	@override late final _Translations$debts$form$from_transaction$es from_transaction = _Translations$debts$form$from_transaction$es._(_root);
	@override late final _Translations$debts$form$from_amount$es from_amount = _Translations$debts$form$from_amount$es._(_root);
}

// Path: debts.direction
class _Translations$debts$direction$es extends Translations$debts$direction$en {
	_Translations$debts$direction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get lent => 'Presté';
	@override String get borrowed => 'Me prestaron';
}

// Path: debts.status
class _Translations$debts$status$es extends Translations$debts$status$en {
	_Translations$debts$status$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active => 'Activas';
	@override String get close => 'Cerradas';
}

// Path: debts.details
class _Translations$debts$details$es extends Translations$debts$details$en {
	_Translations$debts$details$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get collected_amount => 'Monto cobrado';
	@override String get remaining => 'Restante';
	@override String get no_deadline => 'Sin fecha límite';
	@override String in_days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'En ${n} día',
		other: 'En ${n} días',
	);
	@override String get due_today => 'Vencimiento hoy';
	@override String days_ago({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Hace ${n} día',
		other: 'Hace ${n} días',
	);
	@override String overdue_by({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Vencido por ${n} día',
		other: 'Vencido por ${n} días',
	);
	@override String get per_day => '/ día';
	@override String get no_transactions => 'No se encontraron transacciones para esta deuda';
}

// Path: debts.empty
class _Translations$debts$empty$es extends Translations$debts$empty$en {
	_Translations$debts$empty$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get no_debts_active => 'No se encontraron deudas activas. Comience creando una nueva deuda haciendo clic en el botón de abajo';
	@override String get no_debts_closed => 'No se encontraron deudas cerradas. Una deuda se cierra cuando has cobrado todo el dinero de ella o has pagado todo el dinero que debías.';
}

// Path: debts.actions
class _Translations$debts$actions$es extends Translations$debts$actions$en {
	_Translations$debts$actions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$debts$actions$edit$es edit = _Translations$debts$actions$edit$es._(_root);
	@override late final _Translations$debts$actions$delete$es delete = _Translations$debts$actions$delete$es._(_root);
	@override late final _Translations$debts$actions$add_register$es add_register = _Translations$debts$actions$add_register$es._(_root);
	@override late final _Translations$debts$actions$link_transaction$es link_transaction = _Translations$debts$actions$link_transaction$es._(_root);
	@override late final _Translations$debts$actions$unlink_transaction$es unlink_transaction = _Translations$debts$actions$unlink_transaction$es._(_root);
	@override late final _Translations$debts$actions$new_transaction$es new_transaction = _Translations$debts$actions$new_transaction$es._(_root);
	@override late final _Translations$debts$actions$create$es create = _Translations$debts$actions$create$es._(_root);
}

// Path: backup.export
class _Translations$backup$export$es extends Translations$backup$export$en {
	_Translations$backup$export$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Exportar datos';
	@override String get title_short => 'Exportar';
	@override String get type_of_export => 'Tipo de exportación';
	@override String get other_options => 'Opciones';
	@override String get all => 'Respaldo total';
	@override String get all_descr => 'Exporta todos tus datos (cuentas, transacciones, presupuestos, ajustes, fotos de recibos...). Impórtalos de nuevo en cualquier momento para no perder nada.';
	@override String get transactions => 'Respaldo de transacciones';
	@override String get transactions_descr => 'Exporta tus transacciones en CSV para que puedas analizarlas mas facilmente en otros programas o aplicaciones.';
	@override String transactions_to_export({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '1 transacción para exportar',
		other: '${n} transacciones para exportar',
	);
	@override String get description => 'Exporta tus datos en diferentes formatos';
	@override String get send_file => 'Enviar archivo';
	@override String get see_folder => 'Ver carpeta';
	@override String success({required Object x}) => 'Archivo guardado correctamente en ${x}';
	@override String get save_failed => 'No se pudo guardar en esa carpeta. Puedes compartirlo para guardarlo en otro sitio.';
	@override String get error => 'Error al descargar el archivo. Por favor contacte con el desarrollador via ramsesdb.dev@gmail.com';
	@override String get dialog_title => 'Guardar/Enviar archivo';
}

// Path: backup.import
class _Translations$backup$import$es extends Translations$backup$import$en {
	_Translations$backup$import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importar tus datos';
	@override String get title_short => 'Importar';
	@override String get restore_backup => 'Restaurar copia de seguridad';
	@override String get restore_backup_descr => 'Importa una base de datos anteriormente guardada desde NITIDO. Esta acción remplazará cualquier dato actual de la aplicación por los nuevos datos';
	@override String get restore_backup_warn_description => 'Al importar una nueva base de datos, perderas toda la información actualmente guardada en la app. Se recomienda hacer una copia de seguridad antes de continuar. No subas aquí ningún fichero cuyo origen no conozcas, sube solo ficheros que hayas descargado previamente desde NITIDO';
	@override String get restore_backup_warn_title => 'Sobreescribir todos los datos';
	@override String get select_other_file => 'Selecciona otro fichero';
	@override String get tap_to_select_file => 'Pulsa para seleccionar un archivo';
	@override late final _Translations$backup$import$manual_import$es manual_import = _Translations$backup$import$manual_import$es._(_root);
	@override String get success => 'Importación realizada con exito';
	@override String get error => 'Error al importar el archivo. Por favor contacte con el desarrollador via ramsesdb.dev@gmail.com';
	@override String get cancelled => 'La importación fue cancelada por el usuario';
	@override String get invalid_file => 'Este archivo no es una copia de Nitido o está dañado. Tus datos no han cambiado.';
	@override String get newer_version => 'Esta copia se hizo con una versión más nueva de Nitido. Actualiza la app e inténtalo de nuevo. Tus datos no han cambiado.';
	@override String get undo_restore => 'Deshacer la última restauración';
	@override String get undo_restore_descr => 'Vuelve a los datos que tenías antes de restaurar una copia';
	@override String get undo_restore_warn => 'Los datos actuales se reemplazarán por los que tenías antes de la última restauración. Esto también se puede deshacer.';
	@override String get recover_failed_restore => 'Recuperar los datos de una restauración fallida';
	@override String get recover_failed_restore_descr => 'Vuelve a lo que tenías antes de una restauración que falló';
	@override String get recover_failed_restore_warn => 'Los datos actuales se reemplazarán por los que tenías antes de la restauración que falló. Esto también se puede deshacer.';
	@override String get incomplete_title => 'Puede faltar lo último';
	@override String get incomplete_message => 'Este archivo puede venir de una versión anterior de Nitido, que a veces dejaba fuera lo último que habías anotado. Si todavía tienes esos datos en otro teléfono, actualiza la app allí y haz una copia nueva. Si restauras este, revisa tus movimientos: puedes volver atrás con "Deshacer la última restauración".';
	@override String get copy_failed => 'No pudimos guardar una copia de tus datos actuales, así que no se restauró nada. Revisa el espacio libre del teléfono e inténtalo de nuevo.';
	@override String get hidden_mode_lost => 'Esta copia tenía activado el modo oculto, pero su PIN no se guarda en ella. Ahora está desactivado, así que las cuentas ocultas se pueden ver.';
	@override String get rollback_failed => 'No se pudo restaurar la copia ni dejar tus datos como estaban. Se guardó una copia de ellos: usa "Deshacer la última restauración" para recuperarlos.';
	@override String get storage_failed => 'Nitido no pudo leer o escribir en tu teléfono, así que no se restauró nada. Revisa el espacio libre y vuelve a intentarlo.';
	@override String get sync_on_again => 'La sincronización con la nube se volvió a encender, como estaba antes de restaurar.';
}

// Path: backup.about
class _Translations$backup$about$es extends Translations$backup$about$en {
	_Translations$backup$about$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Información sobre tu base de datos';
	@override String get create_date => 'Fecha de creación';
	@override String get modify_date => 'Última modificación';
	@override String get last_backup => 'Última copia de seguridad';
	@override String get size => 'Tamaño';
}

// Path: backup.repair
class _Translations$backup$repair$es extends Translations$backup$repair$en {
	_Translations$backup$repair$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$backup$repair$orphans$es orphans = _Translations$backup$repair$orphans$es._(_root);
	@override String restored({required Object x}) => '${x} categorías creadas de nuevo';
	@override String get nothing_missing => 'No faltaba ninguna categoría';
}

// Path: backup.sync
class _Translations$backup$sync$es extends Translations$backup$sync$en {
	_Translations$backup$sync$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String done({required Object uploaded, required Object downloaded}) => 'Sincronizado: ${uploaded} subidos, ${downloaded} descargados.';
	@override String skipped({required Object n}) => '${n} elementos de la nube todavía no se pueden guardar en este dispositivo.';
	@override String rejected({required Object n}) => '${n} elementos no se pudieron subir.';
	@override String get offline => 'No hay conexión. Tus cambios se subirán más tarde.';
	@override String get signed_out => 'Inicia sesión para sincronizar tus datos.';
	@override String get disabled => 'La sincronización está desactivada.';
	@override String get not_owner => 'Los datos de este dispositivo son de otra cuenta, así que no se sincronizaron.';
	@override String get restored_backup => 'Has restaurado una copia. Elige si quieres subirla a la nube o descargar lo que hay en ella.';
	@override String get failed => 'La sincronización falló. Inténtalo más tarde.';
	@override String get title => 'Copia en la nube';
	@override String get upload => 'Subir a la nube';
	@override String get upload_descr => 'Compara todo y sube lo que falte allí';
	@override String get upload_confirm => 'Se subirá lo que hay en este teléfono y no está en la nube. Si algo cambió en los dos, queda el cambio más reciente.';
	@override String get download => 'Descargar de la nube';
	@override String get download_descr => 'Trae aquí lo que hay en la nube';
	@override String get download_confirm => 'Lo que hay en la nube reemplazará lo que sea distinto en este teléfono, y lo que se borró allí se borrará también aquí. Los cambios que aún no has subido se conservan.';
	@override String last({required Object date}) => 'Última sincronización: ${date}';
	@override String get never => 'Todavía no se ha sincronizado';
	@override String pending({required Object n}) => '${n} cambios por subir';
	@override String get running => 'Sincronizando...';
	@override String get sign_in => 'Iniciar sesión';
	@override String get sign_in_descr => 'Sin una cuenta, tus datos solo están en este teléfono. Inicia sesión para tener una copia en la nube.';
	@override String get turn_on => 'Activar la sincronización';
	@override String get turn_on_descr => 'Está desactivada: tus cambios no se están subiendo';
	@override String get restored_title => '¿Qué hacemos con la nube?';
	@override String get restored_message => 'Has restaurado una copia, y en la nube hay otros datos. Si te quedas con la copia, lo que no esté en ella se borrará también de la nube y de tus otros dispositivos. Si usas la nube, lo que se borró allí volverá a borrarse de este teléfono, y lo que allí sea distinto reemplazará a lo de la copia. Lo que hayas cambiado después de restaurar se conserva.';
	@override String restored_other_owner({required Object email}) => 'La copia no era de esta cuenta. Si te quedas con ella, la nube de ${email} quedará igual que este teléfono, y lo que no esté aquí se borrará. Si usas la nube, la copia se quitará de este teléfono.';
	@override String get keep_backup => 'Quedarme con la copia';
	@override String get keep_confirm_title => '¿Borrar de la nube lo que no está en la copia?';
	@override String get keep_confirm_message => 'La nube quedará igual que este teléfono: lo que no esté en la copia se borrará de ella y de tus otros dispositivos. No se puede deshacer.';
	@override String get keep_confirm => 'Borrar de la nube';
	@override String get use_cloud => 'Usar la nube';
	@override String get not_now => 'Ahora no';
	@override String restored_unknown_owner({required Object email}) => 'No sabemos de qué cuenta es esta copia. Si te quedas con ella, la nube de ${email} quedará igual que este teléfono, y lo que no esté aquí se borrará. Si usas la nube, la copia se quitará de este teléfono.';
}

// Path: backup.auto
class _Translations$backup$auto$es extends Translations$backup$auto$en {
	_Translations$backup$auto$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Copias automáticas';
	@override String get enabled => 'Activadas';
	@override String get disabled => 'Desactivadas';
	@override String get descr => 'Nitido guarda copias solo en una carpeta del teléfono y conserva las últimas. Lo revisa al abrir y al salir de la app.';
	@override String get warning => 'Las copias no están cifradas e incluyen las cuentas del modo oculto y las fotos de recibos. Quien pueda abrir la carpeta, también otras apps, puede leerlas.';
	@override String get folder => 'Carpeta';
	@override String get no_folder => 'Ninguna';
	@override String get frequency => 'Cada cuánto';
	@override String get weekly => 'Semanal';
	@override String get monthly => 'Mensual';
	@override String get keep => 'Copias a conservar';
	@override String get keep_descr => 'Se borran las más antiguas. Nunca las de otro teléfono ni las de antes de restaurar o borrar los datos.';
	@override String get last => 'Última copia';
	@override String get never => 'Todavía ninguna';
	@override String get back_up_now => 'Hacer copia ahora';
	@override String get done => 'Copia guardada';
	@override String get channel => 'Copias de seguridad';
	@override String get notification_title => 'No se hizo la copia automática';
	@override String get notification_body => 'Abre Nitido para revisar la carpeta';
	@override String get deletion_notice => 'Al borrar los datos del teléfono se apagan las copias automáticas. Las que ya están en tu carpeta no se borran.';
	@override String get off_after_restore => 'Las copias automáticas quedaron apagadas. Puedes activarlas de nuevo en Datos > Copias automáticas.';
	@override late final _Translations$backup$auto$errors$es errors = _Translations$backup$auto$errors$es._(_root);
}

// Path: backup.reminder
class _Translations$backup$reminder$es extends Translations$backup$reminder$en {
	_Translations$backup$reminder$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Haz una copia de seguridad';
	@override String descr({required Object x}) => 'Tienes ${x} cambios o más sin copia de seguridad.';
	@override String get action => 'Hacer copia';
	@override String get later => 'Más tarde';
	@override String get failing_title => 'Revisa las copias automáticas';
	@override String get review => 'Revisar';
}

// Path: settings.general
class _Translations$settings$general$es extends Translations$settings$general$en {
	_Translations$settings$general$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Ajustes generales';
	@override String get menu_descr => 'Idioma, privacidad y más';
	@override String get show_all_decimals => 'Mostrar todos los decimales';
	@override String get show_all_decimals_descr => 'Mostrar todos los decimales incluso si hay ceros finales';
	@override late final _Translations$settings$general$language$es language = _Translations$settings$general$language$es._(_root);
	@override late final _Translations$settings$general$locale$es locale = _Translations$settings$general$locale$es._(_root);
}

// Path: settings.security
class _Translations$settings$security$es extends Translations$settings$security$en {
	_Translations$settings$security$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Seguridad';
	@override String get private_mode_at_launch => 'Modo privado al arrancar';
	@override String get private_mode_at_launch_descr => 'Arranca la app en modo privado por defecto';
	@override String get private_mode => 'Modo privado';
	@override String get private_mode_descr => 'Oculta todos los valores monetarios';
	@override String get private_mode_activated => 'Modo privado activado';
	@override String get private_mode_deactivated => 'Modo privado desactivado';
	@override late final _Translations$settings$security$biometric$es biometric = _Translations$settings$security$biometric$es._(_root);
	@override String get crash_reports => 'Enviar informes de fallos';
	@override String get crash_reports_descr => 'Envía a Google (Firebase Crashlytics) el error y datos de tu teléfono. Antes la app intenta quitar tus datos.';
}

// Path: settings.hidden_mode
class _Translations$settings$hidden_mode$es extends Translations$settings$hidden_mode$en {
	_Translations$settings$hidden_mode$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Modo Oculto';
	@override String get menu_descr => 'Oculta tus cuentas de ahorro detrás de un PIN';
	@override String get enable => 'Activar Modo Oculto';
	@override String get description => 'Cuando está activo, las cuentas de ahorro y sus transacciones se ocultan del saldo, gráficos y listas. Para ver el saldo real: mantén pulsada tu foto de perfil en Inicio e ingresa el PIN.';
	@override String get change_pin => 'Cambiar PIN';
	@override String get change_pin_descr => 'Reemplaza tu PIN actual por uno nuevo';
	@override String get enabled_badge => 'Activo';
	@override late final _Translations$settings$hidden_mode$pin$es pin = _Translations$settings$hidden_mode$pin$es._(_root);
	@override String get hidden_account => 'Esta cuenta está oculta';
	@override String hidden_accounts({required Object n}) => 'Cuentas ocultas: ${n}';
}

// Path: settings.transactions
class _Translations$settings$transactions$es extends Translations$settings$transactions$en {
	_Translations$settings$transactions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Transacciones';
	@override String get menu_descr => 'Configura el comportamiento de tus transacciones';
	@override String get title => 'Ajustes de transacciones';
	@override late final _Translations$settings$transactions$style$es style = _Translations$settings$transactions$style$es._(_root);
	@override late final _Translations$settings$transactions$swipe_actions$es swipe_actions = _Translations$settings$transactions$swipe_actions$es._(_root);
	@override late final _Translations$settings$transactions$default_values$es default_values = _Translations$settings$transactions$default_values$es._(_root);
	@override late final _Translations$settings$transactions$default_type$es default_type = _Translations$settings$transactions$default_type$es._(_root);
}

// Path: settings.auto_import
class _Translations$settings$auto_import$es extends Translations$settings$auto_import$en {
	_Translations$settings$auto_import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Auto-import bancario';
	@override late final _Translations$settings$auto_import$listener$es listener = _Translations$settings$auto_import$listener$es._(_root);
	@override String get sms => 'SMS del banco';
	@override String get sms_descr => 'Se leen del aviso de tu app de mensajes, sin permiso de SMS';
	@override String get binance_descr => 'Se consulta al abrir la app y cada 15 minutos mientras la usas';
	@override late final _Translations$settings$auto_import$ai$es ai = _Translations$settings$auto_import$ai$es._(_root);
}

// Path: settings.appearance
class _Translations$settings$appearance$es extends Translations$settings$appearance$en {
	_Translations$settings$appearance$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get menu_title => 'Tema y estilo';
	@override String get menu_descr => 'Selección de tema, colores y otras cosas relacionadas con la apariencia de la aplicación';
	@override String get theme_and_colors => 'Tema y colores';
	@override late final _Translations$settings$appearance$theme$es theme = _Translations$settings$appearance$theme$es._(_root);
	@override String get dynamic_colors => 'Colores dinámicos';
	@override String get dynamic_colors_descr => 'Usar el color de acento de su sistema siempre que sea posible';
	@override String get accent_color => 'Color de acento';
	@override String get accent_color_descr => 'Elegir el color que la aplicación usará para enfatizar ciertas partes de la interfaz';
	@override String get text => 'Texto';
	@override String get font => 'Fuente';
	@override String get font_platform => 'Plataforma';
	@override String get background_dark => 'Fondo del tema oscuro';
	@override String get background_light => 'Fondo del tema claro';
	@override String get background_descr => 'Las tarjetas, los campos y la barra toman su tono. Se ajusta para que los textos se lean.';
	@override String get bluish => 'Azulado';
	@override String get neutral => 'Neutro';
	@override String get black => 'Negro';
	@override String get white => 'Blanco';
	@override String get from_accent => 'Del acento';
	@override String get other => 'Otro';
	@override String get reset_colors => 'Restablecer colores';
}

// Path: settings.reminders
class _Translations$settings$reminders$es extends Translations$settings$reminders$en {
	_Translations$settings$reminders$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get channel => 'Recordatorios';
	@override String get channel_descr => 'Pagos que vencen y movimientos por revisar';
	@override String to_review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} movimiento por revisar',
		other: '${n} movimientos por revisar',
	);
	@override String get title => 'Recordatorios';
	@override String get payments => 'Pagos que vencen';
	@override String get payments_descr => 'El día en que vence un pago recurrente o programado';
	@override String get review => 'Movimientos por revisar';
	@override String get review_descr => 'Al día siguiente, si quedan movimientos importados sin revisar';
	@override String get time => 'Hora del aviso';
	@override String get privacy => 'Los avisos no dicen nombres ni importes. El teléfono puede retrasarlos unos minutos.';
	@override String get blocked => 'Las notificaciones están desactivadas';
	@override String get blocked_descr => 'Toca para permitirlas en los ajustes del sistema';
	@override String due_on({required num n, required Object date}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} pago vence el ${date}',
		other: '${n} pagos vencen el ${date}',
	);
}

// Path: statement_import.capture
class _Translations$statement_import$capture$es extends Translations$statement_import$capture$en {
	_Translations$statement_import$capture$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get cta_camera => 'Tomar foto';
	@override String get cta_file => 'Subir PDF o imagen';
	@override String get pdf_warning_title => 'PDF de varias páginas';
	@override String pdf_warning_body({required Object pages}) => 'Este PDF tiene ${pages} páginas. Solo procesaremos la página 1.';
	@override String get pdf_warning_continue => 'Continuar';
	@override String get date_picker_title => '¿Cuándo tomaste la captura?';
	@override String get error_read => 'No se pudo leer la imagen';
	@override String multi_count({required Object n}) => '${n} imágenes';
	@override String cap_reached({required Object max}) => 'Máximo ${max} imágenes por sesión';
	@override String continue_cta({required Object n}) => 'Continuar · ${n} imágenes';
	@override String get missing_pivot_title => 'Fechas pendientes';
	@override String get missing_pivot_body => 'Algunas imágenes no tienen fecha en sus metadatos. Asigna una para cada una.';
	@override String get missing_pivot_all_today => 'Usar hoy para todas';
	@override String get missing_pivot_continue => 'Continuar';
	@override String get missing_pivot_select => 'Selecciona una fecha';
	@override String missing_pivot_image_label({required Object n}) => 'Imagen ${n}';
}

// Path: statement_import.processing
class _Translations$statement_import$processing$es extends Translations$statement_import$processing$en {
	_Translations$statement_import$processing$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Leyendo estado de cuenta…';
	@override String get analyzing => 'Analizando…';
	@override String found({required Object n}) => '${n} encontrados';
	@override String get cancel => 'Cancelar';
	@override String get error_timeout => 'No pudimos leer en tiempo. Reintenta';
	@override String get error_generic => 'No pudimos leer. Reintenta';
	@override String get retry => 'Reintentar';
	@override String get back => 'Volver';
	@override String progress({required Object current, required Object total}) => 'Procesando ${current} de ${total}';
	@override String get all_failed => 'No se pudo extraer nada de las imágenes';
}

// Path: statement_import.review
class _Translations$statement_import$review$es extends Translations$statement_import$review$en {
	_Translations$statement_import$review$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Revisar movimientos';
	@override String get empty => 'No se detectaron movimientos';
	@override String get toggle_all => 'Todos';
	@override String get toggle_none => 'Ninguno';
	@override String continue_cta({required Object n}) => 'Continuar · ${n} movimientos';
	@override String and_label({required Object n}) => 'AND · solo filas que cumplen ${n} criterios';
	@override String get clear => 'Limpiar';
	@override String get informative_warning => 'Algunas filas tienen fecha posterior al Fresh Start. Se incluirán en el historial pero no moverán el balance.';
	@override String get fresh_start_dialog_title => 'Configura Fresh Start primero';
	@override String get fresh_start_dialog_body => 'Para importar movimientos informativos (histórico) necesitas configurar la fecha desde la que rastreas esta cuenta.';
	@override String get fresh_start_configure => 'Configurar ahora';
	@override String get tag_exists => 'Ya existe';
	@override String get tag_fee => 'Comisión';
	@override String get tag_prefresh => 'Pre-Fresh';
	@override String image_failed({required Object index}) => 'Imagen ${index}: no se extrajeron movimientos';
	@override String get incomplete => 'No se pudo leer el documento completo. Pueden faltar movimientos.';
	@override String existing_skipped({required Object n}) => '${n} movimientos parecen estar ya en la app y quedaron sin marcar.';
	@override String unknown_dates({required Object n}) => '${n} movimientos no tienen una fecha legible y quedaron sin marcar. Toca la fecha para corregirla.';
	@override String repeated_hidden({required Object n}) => '${n} movimientos parecían repetidos y se ocultaron. Comprueba que no falte ninguno.';
	@override String get tag_unknown_date => 'Fecha dudosa';
	@override String get tag_maybe_exists => 'Puede que ya exista';
}

// Path: statement_import.modes
class _Translations$statement_import$modes$es extends Translations$statement_import$modes$en {
	_Translations$statement_import$modes$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get missing => 'Faltantes';
	@override String get income => 'Ingresos';
	@override String get expense => 'Gastos';
	@override String get fees => 'Comisiones';
	@override String get informative => 'Informativas';
}

// Path: statement_import.confirm
class _Translations$statement_import$confirm$es extends Translations$statement_import$confirm$en {
	_Translations$statement_import$confirm$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Confirmar importación';
	@override String movements({required Object n}) => '${n} movimientos';
	@override String get informative_chip => 'Historial · no afecta balance';
	@override String get breakdown_title => 'Desglose';
	@override String get breakdown_income => 'Ingresos';
	@override String get breakdown_expense => 'Gastos';
	@override String get breakdown_fees => 'Comisiones';
	@override String get breakdown_total => 'Total neto';
	@override String get undo_hint => 'Si algo se importa mal puedes deshacer desde el historial de la cuenta en los próximos 7 días.';
	@override String get back => 'Volver';
	@override String get import_cta => 'Importar';
	@override String get error => 'No se pudo guardar. Reintenta.';
	@override String existing_warning({required Object n}) => '${n} de estos movimientos parecen estar ya en la app. Si los importas, quedarán duplicados.';
	@override String get before_opening_title => 'Movimientos anteriores a la cuenta';
	@override String before_opening_body({required Object n, required Object date, required Object balance}) => '${n} movimientos son anteriores a la apertura de la cuenta (${date}). ¿El saldo actual (${balance}) ya los incluye?';
	@override String before_opening_new_balance({required Object balance}) => 'Si no los incluye, el saldo pasará a ser ${balance}.';
	@override String get before_opening_yes => 'Sí, ya los incluye';
	@override String get before_opening_no => 'No, cambiar el saldo';
}

// Path: statement_import.success
class _Translations$statement_import$success$es extends Translations$statement_import$success$en {
	_Translations$statement_import$success$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String title({required Object n}) => '${n} movimientos importados';
	@override String get view_history => 'Ver en el historial';
	@override String get done => 'Listo';
}

// Path: statement_import.undo
class _Translations$statement_import$undo$es extends Translations$statement_import$undo$en {
	_Translations$statement_import$undo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get banner_title => 'Importación reciente';
	@override String banner_body({required Object n, required Object date}) => '${n} movimientos · ${date}';
	@override String get undo_cta => 'Deshacer';
	@override String get dialog_title => '¿Deshacer importación?';
	@override String dialog_body({required Object n}) => 'Se eliminarán ${n} movimientos importados.';
	@override String get dialog_confirm => 'Deshacer';
	@override String get dialog_cancel => 'Cancelar';
	@override String get success => 'Importación deshecha';
}

// Path: statement_import.pre_fresh
class _Translations$statement_import$pre_fresh$es extends Translations$statement_import$pre_fresh$en {
	_Translations$statement_import$pre_fresh$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get auto_adjust_title => 'Ajustar fecha de seguimiento';
	@override String auto_adjust_body({required Object date}) => 'Estos movimientos son anteriores a tu fecha de seguimiento. ¿Mover el inicio de tracking a ${date}?';
}

// Path: more.search
class _Translations$more$search$es extends Translations$more$search$en {
	_Translations$more$search$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get hint => 'Buscar en ajustes…';
}

// Path: more.sections
class _Translations$more$sections$es extends Translations$more$sections$en {
	_Translations$more$sections$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get quick_access => 'Accesos rápidos';
	@override String get management => 'Gestión';
	@override String get configuration => 'Configuración';
	@override String get data => 'Datos';
	@override String get tools => 'Herramientas';
	@override String get about => 'Acerca de';
}

// Path: more.account
class _Translations$more$account$es extends Translations$more$account$en {
	_Translations$more$account$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sign_out => 'Cerrar sesión';
	@override String get sync_active => 'Sincronizado';
	@override String get sync_inactive => 'Sincronización desactivada';
	@override String get no_account => 'Sin cuenta vinculada';
	@override String get fallback_name => 'Tu cuenta';
	@override String get firebase_sync => 'Sincronización Firebase';
	@override String get sign_in => 'Iniciar sesión';
	@override String get sign_in_failed => 'No se pudo iniciar sesión. Vuelve a intentarlo.';
	@override String get sign_in_offline => 'No hay conexión, y no sabemos si ya tienes datos guardados. Vuelve a intentarlo.';
	@override String get other_owner_title => 'Aquí hay datos de otra cuenta';
	@override String get other_owner_message => 'Para entrar con esta cuenta hay que borrar lo que hay en este teléfono. Lo que no se haya subido a la otra cuenta se perderá.';
	@override String get other_owner_confirm => 'Borrar y continuar';
	@override String get both_title => 'Tienes datos en dos sitios';
	@override String get both_message => 'En este teléfono hay datos sin cuenta, y tu cuenta ya tiene otros en la nube. Si los juntas, algo podría quedar repetido. Si usas los de la nube, se borrará lo que hay en este teléfono.';
	@override String get both_merge => 'Juntarlos';
	@override String get both_cloud => 'Usar los de la nube';
	@override String get continue_failed => 'No pudimos continuar. Vuelve a intentarlo.';
	@override String get sign_out_message => 'Puedes dejar tus datos en este teléfono o borrarlos. Si los dejas, quien abra la app podrá verlos.';
	@override String get sign_out_keep => 'Dejarlos aquí';
	@override String get sign_out_delete => 'Borrarlos';
	@override String get sign_out_delete_message => 'Tus datos se borrarán de este teléfono, pero no de la nube. Hay cosas que solo están aquí y se perderán: las fotos de los recibos, las claves de Binance y de la IA, la conexión con Claude y el PIN.';
	@override String get sign_out_unsynced => 'Atención: hay cambios que no se pudieron subir a la nube. Si continúas, los perderás para siempre.';
	@override String get sign_out_failed => 'No se pudo cerrar la sesión. Vuelve a intentarlo.';
	@override String get delete => 'Eliminar cuenta';
	@override String delete_message({required Object email}) => 'Tu cuenta ${email} y todo lo que tiene en la nube se borrarán para siempre. Lo que hay en este teléfono se queda aquí. Antes tendrás que elegir tu cuenta otra vez, para confirmar que eres tú.';
	@override String get delete_done => 'Se borraron tu cuenta y tus datos de la nube';
	@override String get delete_not_verified => 'No pudimos confirmar que la cuenta es tuya. No se ha borrado nada.';
	@override String get delete_cloud_failed => 'No se pudo borrar todo lo de la nube, así que tu cuenta sigue ahí. Revisa tu conexión y vuelve a intentarlo.';
	@override String get delete_account_failed => 'Se borraron tus datos de la nube, pero no la cuenta. La sincronización está desactivada. Vuelve a intentarlo.';
	@override String get unowned_title => 'En este teléfono ya hay datos';
	@override String unowned_message({required Object email}) => 'No son de ninguna cuenta. Si son tuyos, puedes subirlos a ${email}. Si empiezas limpio, se borrarán de este teléfono para siempre.';
	@override String get unowned_keep => 'Son míos, subirlos';
	@override String get unowned_discard => 'Empezar limpio';
	@override String sign_out_pending_imports({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Atención: tienes ${n} movimiento por revisar que solo está aquí. Si continúas, lo perderás.',
		other: 'Atención: tienes ${n} movimientos por revisar que solo están aquí. Si continúas, los perderás.',
	);
	@override String get discard_confirm_title => '¿Borrar lo de este teléfono?';
	@override String get discard_confirm_message => 'Se borrarán las cuentas, los movimientos y todo lo demás que hay en este teléfono. Sin una copia de seguridad no podrás recuperarlo.';
	@override String get discard_confirm => 'Borrar todo';
}

// Path: more.theme
class _Translations$more$theme$es extends Translations$more$theme$en {
	_Translations$more$theme$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tema';
	@override String get system => 'Sistema';
	@override String get light => 'Claro';
	@override String get dark => 'Oscuro';
	@override String get amoled => 'Modo AMOLED';
	@override String get more_options => 'Más opciones de apariencia';
}

// Path: more.ai
class _Translations$more$ai$es extends Translations$more$ai$en {
	_Translations$more$ai$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Niti';
	@override String get configure => 'Configura tu asistente financiero';
	@override String get active_with => 'Activado · {provider}';
}

// Path: more.data
class _Translations$more$data$es extends Translations$more$data$en {
	_Translations$more$data$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Datos';
	@override String get display_descr => 'Exporta y importa tus datos para no perder nada';
	@override String get delete_all => 'Eliminar mis datos';
	@override String get delete_all_header1 => 'Alto ahí padawan ⚠️⚠️';
	@override String get delete_all_message1 => 'Se borrarán todos los datos de este teléfono: cuentas, transacciones, presupuestos, recibos, ajustes y claves. No se podrán recuperar.';
	@override String get delete_all_header2 => 'Un último paso ⚠️⚠️';
	@override String get delete_all_message2 => 'Esto no se puede deshacer. Si quieres guardar algo, exporta antes una copia. ¿Quieres borrar todo?';
	@override String delete_all_where({required Object email}) => 'Has iniciado sesión con ${email}. Si solo borras este teléfono, la copia de la nube volverá cuando inicies sesión de nuevo.';
	@override String get delete_all_device => 'Solo este teléfono';
	@override String get delete_all_cloud => 'También la nube';
	@override String get delete_all_cloud_failed => 'No se pudo borrar todo lo de la nube, así que no hemos borrado nada de este teléfono. Revisa tu conexión y vuelve a intentarlo.';
	@override String get delete_all_device_failed => 'No se pudieron borrar los datos de este teléfono. Cierra la app y vuelve a intentarlo.';
	@override String get delete_all_incomplete_title => 'Algo no se pudo borrar';
	@override String get delete_all_incomplete => 'Tus cuentas y transacciones ya no están aquí, pero podría quedar algún archivo o clave. Para borrarlo, elimina los datos de NITIDO en los ajustes de Android, o desinstálala.';
}

// Path: more.about_us
class _Translations$more$about_us$es extends Translations$more$about_us$en {
	_Translations$more$about_us$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Información de la app';
	@override String get description => 'Consulta información relevante sobre NITIDO. Conecta reportando errores o compartiendo ideas';
	@override late final _Translations$more$about_us$legal$es legal = _Translations$more$about_us$legal$es._(_root);
	@override late final _Translations$more$about_us$project$es project = _Translations$more$about_us$project$es._(_root);
}

// Path: more.help_us
class _Translations$more$help_us$es extends Translations$more$help_us$en {
	_Translations$more$help_us$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Ayúdanos';
	@override String get description => 'Descubre de que formas puedes ayudar a que NITIDO sea cada vez mejor';
	@override String get rate_us => 'Califícanos';
	@override String get rate_us_descr => '¡Cualquier valoración es bienvenida!';
	@override String get share => 'Comparte NITIDO';
	@override String get share_descr => 'Comparte nuestra app a amigos y familiares';
	@override String get share_text => 'NITIDO! La mejor app de finanzas personales. Descargala aquí';
	@override String get thanks => '¡Gracias!';
	@override String get report => 'Reporta errores, deja sugerencias...';
	@override String get thanks_long => 'Tus contribuciones a NITIDO y otros proyectos de código abierto, grandes o pequeños, hacen posibles grandes proyectos como este. Gracias por tomarse el tiempo para contribuir.';
}

// Path: onboarding.restricted_settings
class _Translations$onboarding$restricted_settings$es extends Translations$onboarding$restricted_settings$en {
	_Translations$onboarding$restricted_settings$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Permite la configuración restringida';
	@override String get subtitle => 'Android bloquea ciertos permisos en apps instaladas fuera de Play Store. Lo arreglamos en 3 toques.';
	@override String get step1 => 'Toca el menú ⋮ arriba a la derecha.';
	@override String get step2 => 'Selecciona "Permitir configuración restringida".';
	@override String get step3 => 'Activa el toggle y vuelve a NITIDO.';
	@override String get step1_xiaomi => 'Desliza hasta el final de la pantalla.';
	@override String get step2_xiaomi => 'Activa el toggle "Permitir ajustes restringidos".';
	@override String get cta_primary => 'Abrir información de la app';
	@override String get cta_skip => 'Hacer esto más tarde';
	@override String get cta_done => 'Listo, continuar';
	@override String get still_blocked_hint => 'Si ya lo activaste, vuelve a abrir la información de la app.';
	@override String get success_toast => 'Listo, configuración desbloqueada';
}

// Path: onboarding.seeding_error
class _Translations$onboarding$seeding_error$es extends Translations$onboarding$seeding_error$en {
	_Translations$onboarding$seeding_error$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'No pudimos preparar tus cuentas';
	@override String get message => 'No se guardó nada. Puedes intentarlo de nuevo, o continuar y crear tus cuentas después.';
	@override String get retry => 'Reintentar';
}

// Path: onboarding.auto_import
class _Translations$onboarding$auto_import$es extends Translations$onboarding$auto_import$en {
	_Translations$onboarding$auto_import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sell_title => 'Anota tus movimientos casi solo.';
	@override String get sell_descr => 'Nitido lee los avisos de tu banco y prepara cada movimiento. Tú solo lo confirmas.';
	@override String get sell_bank_title => 'Pago móvil enviado';
	@override String get sell_bank_body => 'Enviaste un Pago Móvil por Bs. 1.250,00';
	@override String get sell_nitido_title => '1 movimiento por revisar';
	@override String get sell_nitido_body => 'Tócalo para confirmarlo';
	@override String get listener_descr => 'Con el acceso a notificaciones, Nitido lee solo los avisos de los bancos que elijas, y los SMS de tu banco desde tu app de mensajes. Ignora todo lo demás.';
	@override String get open_extra_steps => 'Abrir estos ajustes';
	@override String get ai_banks_note => 'Los bancos marcados con «Requiere IA» funcionan cuando actives la IA en Ajustes. El texto de sus avisos, y el de los avisos del Banco de Venezuela que la app no entienda, se envía a tu proveedor de IA.';
	@override String get binance_badge => 'Con tu clave API';
	@override String get ready_on => 'Tus movimientos del banco, listos para confirmar';
	@override String get ready_off => 'La lectura de avisos del banco está apagada. Puedes activarla en Ajustes.';
}

// Path: pending_imports.reasons
class _Translations$pending_imports$reasons$es extends Translations$pending_imports$reasons$en {
	_Translations$pending_imports$reasons$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get already_reviewed => 'Ya revisada';
	@override String get possible_duplicate => 'Posible duplicado';
	@override String get p2p => 'Orden P2P, o movimiento que puede ser su otra parte';
	@override String get no_amount => 'Sin un monto válido';
	@override String get no_account => 'Sin cuenta';
	@override String get no_category => 'Sin categoría';
	@override String get no_rate => 'En otra moneda, sin tasa para convertirla';
	@override String get no_destination => 'Transferencia sin cuenta destino o sin monto recibido';
	@override String get low_confidence => 'Lectura dudosa';
	@override String get other_currency => 'En otra moneda que la de la cuenta';
	@override String get before_opening => 'Con fecha anterior a la apertura de la cuenta';
}

// Path: pending_imports.union
class _Translations$pending_imports$union$es extends Translations$pending_imports$union$en {
	_Translations$pending_imports$union$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Es el mismo dinero?';
	@override String get help => 'Si lo es, únelos en una sola transferencia para no contarlo dos veces.';
	@override String get bank => 'Movimiento del banco';
	@override String get sale => 'Venta P2P';
	@override String get purchase => 'Compra P2P';
	@override String get written => 'Transferencia ya registrada';
	@override String get saved => 'ya guardado';
	@override String get to_review => 'por revisar';
	@override String get unite => 'Unir';
	@override String get confirm_title => 'Unir en una transferencia';
	@override String confirm_result({required Object from, required Object to, required Object sent, required Object received}) => 'De ${from} a ${to}: ${sent} → ${received}';
	@override String get confirm_saved => 'Lo que ya estaba guardado se convierte en esta transferencia, sin repetirse.';
	@override String get coins_account => 'Cuenta de la cripto';
	@override String get bank_account => 'Cuenta del banco';
	@override String get united => 'Unidos en una transferencia';
	@override String get changed => 'Algo cambió mientras tanto. Vuelve a abrirla.';
	@override String get undo_failed => 'No se pudo deshacer: la transferencia cambió.';
	@override String get separate_title => '¿Guardar por separado?';
	@override String get separate_body => 'Puede ser el mismo dinero que el movimiento de arriba. Si lo guardas aparte, se contará dos veces.';
	@override String get separate => 'Guardar aparte';
	@override String get duplicate => 'posible duplicado';
}

// Path: ai_paste.period
class _Translations$ai_paste$period$es extends Translations$ai_paste$period$en {
	_Translations$ai_paste$period$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get this_month => 'Este mes';
	@override String get last_month => 'Mes pasado';
	@override String get last_30_days => 'Últimos 30 días';
	@override String get custom => 'Otras fechas';
}

// Path: ai_paste.errors
class _Translations$ai_paste$errors$es extends Translations$ai_paste$errors$en {
	_Translations$ai_paste$errors$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get empty => 'El portapapeles está vacío. Copia primero el bloque en el chat de la IA.';
	@override String get too_big => 'El texto es demasiado largo. Copia solo el bloque de la IA.';
	@override String get not_found => 'No hay ningún bloque de movimientos en lo que copiaste. Con «Instrucciones para mi IA», la IA sabrá cómo escribirlo.';
	@override String get cut_off => 'El bloque está cortado: falta una parte. Cópialo entero o pide a la IA bloques más cortos.';
	@override String get invalid => 'El bloque tiene un error de formato. Pide a la IA que lo escriba otra vez.';
	@override String get several_blocks => 'Hay varios bloques. Copia y pega uno a la vez.';
	@override String get unknown_version => 'El bloque tiene un formato que esta versión no conoce. Copia de nuevo las instrucciones para tu IA.';
	@override String get no_rows => 'El bloque no tiene movimientos.';
	@override String get too_many_rows => 'El bloque tiene más de 100 movimientos. Pide a la IA que los reparta en varios.';
}

// Path: ai_paste.rejection
class _Translations$ai_paste$rejection$es extends Translations$ai_paste$rejection$en {
	_Translations$ai_paste$rejection$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get type => 'no dice si es gasto, ingreso o transferencia';
	@override String get amount => 'monto inválido';
	@override String get currency => 'moneda desconocida';
	@override String get date => 'fecha inválida';
	@override String get future_date => 'fecha futura';
	@override String get closed_account => 'la cuenta está cerrada';
}

// Path: ai_paste.prompt
class _Translations$ai_paste$prompt$es extends Translations$ai_paste$prompt$en {
	_Translations$ai_paste$prompt$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Vas a anotar mis movimientos de dinero para la app Nitido. Cuando te cuente lo que gasté, cobré o pasé de una cuenta a otra, o te mande la foto de un recibo, respóndeme con un bloque como este, dentro de un bloque de código para que pueda copiarlo. Cambia solo los valores:';
	@override String get rules => 'Reglas:\n- tipo: "gasto", "ingreso" o "transferencia" (entre dos cuentas mías).\n- importe: mayor que cero, con punto decimal y sin separador de miles.\n- moneda: el código de la moneda en que se pagó (USD, VES, USDT...). No conviertas.\n- fecha: el día del movimiento, como AAAA-MM-DD. Si no lo digo, es hoy; si no sabes qué día es hoy, pregúntame. Nunca una fecha futura.\n- concepto: corto, en qué o a quién.\n- cuenta y categoria: un nombre exacto de las listas de abajo, o null. No inventes.\n- En una transferencia, cuenta es de donde sale y cuenta_destino a donde llega. Si son de monedas distintas, importe_destino es lo que llegó.\n- Hasta 100 movimientos por bloque, y solo los nuevos: no repitas los de bloques anteriores.\n- Tú no guardas ni borras nada: yo reviso y confirmo en la app.';
	@override String get accounts => 'Mis cuentas:';
	@override String get expense_categories => 'Categorías de gasto:';
	@override String get income_categories => 'Categorías de ingreso:';
	@override String copied_on({required Object date}) => '(Copiado el ${date}. Si cambian mis cuentas, te lo copiaré de nuevo.)';
}

// Path: ai_paste.summary_text
class _Translations$ai_paste$summary_text$es extends Translations$ai_paste$summary_text$en {
	_Translations$ai_paste$summary_text$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String title({required Object from, required Object to}) => 'Resumen de mis cuentas en Nitido, del ${from} al ${to}.';
	@override String get accounts => 'Cuentas:';
	@override String account({required Object name, required Object currency, required Object income, required Object expense, required Object sent, required Object received, required Object date, required Object balance}) => '${name} (${currency}): ingresos ${income}, gastos ${expense}, enviado a otras cuentas ${sent}, recibido de otras cuentas ${received}. Saldo al ${date}: ${balance}.';
	@override String get expenses => 'Gastos por categoría:';
	@override String get incomes => 'Ingresos por categoría:';
	@override String get other_categories => 'Otras';
	@override String get only_totals => 'Solo totales: sin comercios, notas ni referencias.';
}

// Path: ai_mailbox.steps
class _Translations$ai_mailbox$steps$es extends Translations$ai_mailbox$steps$en {
	_Translations$ai_mailbox$steps$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get server => '1. Crea el buzón en Cloudflare';
	@override String get server_help => 'En dash.cloudflare.com, en Workers & Pages > Create application, importa desde GitHub tu copia del repositorio de la app. Nombre del proyecto: nitido-buzon. Build command: npm ci. Deploy command: npx wrangler deploy. Root directory: connector. La guía completa está en connector/README.md.';
	@override String get keys => '2. Guarda estas claves en el buzón';
	@override String get keys_help => 'En el Worker, en Settings > Variables and Secrets, añade dos secretos de tipo Secret con estos nombres y valores, y toca Deploy.';
	@override String get address => '3. Escribe la dirección del buzón';
	@override String get address_help => 'Está en Settings > Domains & Routes y termina en .workers.dev.';
}

// Path: ai_mailbox.sharing
class _Translations$ai_mailbox$sharing$es extends Translations$ai_mailbox$sharing$en {
	_Translations$ai_mailbox$sharing$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Qué ve Claude';
	@override String get none => 'Claude todavía no ve tus cuentas ni tus categorías.';
	@override String summary({required Object accounts, required Object categories}) => 'Cuentas compartidas: ${accounts}. Categorías: ${categories}.';
	@override String get choose => 'Elegir qué compartir';
	@override String get help => 'Claude solo ve los nombres marcados y la moneda de cada cuenta: nunca saldos ni movimientos. Las cuentas y categorías nuevas no se comparten hasta que vuelvas aquí.';
	@override String get savings_hidden => 'Con el Modo Oculto activado, las cuentas de ahorro no se comparten.';
	@override String get share => 'Compartir con Claude';
	@override String get shared => 'Listo. Claude ya ve esto.';
	@override String get not_sent => 'Guardado. Se enviará cuando se pueda llegar al buzón.';
}

// Path: ai_mailbox.claude
class _Translations$ai_mailbox$claude$es extends Translations$ai_mailbox$claude$en {
	_Translations$ai_mailbox$claude$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Conecta Claude (una sola vez)';
	@override String get help => 'En claude.ai/customize/connectors, toca «Add custom connector», ponle de nombre Nitido y usa esto:';
	@override String get api_key_help => 'Envíala como Authorization: Bearer.';
	@override String get no_sign_in => 'Si no aparece «API key»: elige «No sign-in» y añade el request header authorization con este valor.';
	@override String get notes => 'El teléfono, la web y Claude Code usan el mismo conector y la misma clave: no se puede desconectar solo uno. La clave no se puede editar: para cambiarla hay que quitar el conector y añadirlo otra vez. En el modo Research desactiva el conector: ahí Claude usa las herramientas sin preguntar.';
}

// Path: ai_mailbox.errors
class _Translations$ai_mailbox$errors$es extends Translations$ai_mailbox$errors$en {
	_Translations$ai_mailbox$errors$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get bad_address => 'Escribe la dirección del buzón. Tiene que empezar por https://.';
	@override String get unreachable => 'No se pudo llegar al buzón. Revisa la dirección y tu conexión.';
	@override String get server => 'El buzón tuvo un error. Vuelve a intentarlo.';
	@override String get wrong_app_key => 'El buzón no acepta la clave de la app. Revisa CLAVE_APP en Cloudflare y toca Deploy.';
	@override String get wrong_ai_key => 'El buzón no acepta la clave de Claude. Revisa CLAVE_IA en Cloudflare y toca Deploy.';
	@override String get same_keys => 'CLAVE_IA y CLAVE_APP tienen que ser distintas.';
	@override String get daily_limit => 'El buzón llegó a su límite de hoy. Prueba mañana.';
	@override String get unexpected => 'Esa dirección no responde como el buzón de Nitido.';
	@override String get failed => 'Algo falló. Vuelve a intentarlo.';
}

// Path: general.time.ranges
class _Translations$general$time$ranges$es extends Translations$general$time$ranges$en {
	_Translations$general$time$ranges$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Rango temporal';
	@override String get it_repeat => 'Se repite';
	@override String get it_ends => 'Termina';
	@override String get forever => 'Para siempre';
	@override late final _Translations$general$time$ranges$types$es types = _Translations$general$time$ranges$types$es._(_root);
	@override String each_range({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Cada ${range}',
		other: 'Cada ${n} ${range}',
	);
	@override String each_range_until_date({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Cada ${range} hasta el ${day}',
		other: 'Cada ${n} ${range} hasta el ${day}',
	);
	@override String each_range_until_times({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Cada ${range} ${limit} veces',
		other: 'Cada ${n} ${range} ${limit} veces',
	);
	@override String each_range_until_once({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Cada ${range} una vez',
		other: 'Cada ${n} ${range} una vez',
	);
	@override String month({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Mes',
		other: 'Meses',
	);
	@override String year({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Año',
		other: 'Años',
	);
	@override String day({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Día',
		other: 'Días',
	);
	@override String week({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Semana',
		other: 'Semanas',
	);
}

// Path: general.time.periodicity
class _Translations$general$time$periodicity$es extends Translations$general$time$periodicity$en {
	_Translations$general$time$periodicity$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Periodicidad';
	@override String get no_repeat => 'Sin repetición';
	@override String repeat({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Repetición',
		other: 'Repeticiones',
	);
	@override String get diary => 'Diaría';
	@override String get monthly => 'Mensual';
	@override String get annually => 'Anual';
	@override String get quaterly => 'Trimestral';
	@override String get weekly => 'Semanal';
	@override String get custom => 'Personalizado';
	@override String get infinite => 'Siempre';
}

// Path: general.time.current
class _Translations$general$time$current$es extends Translations$general$time$current$en {
	_Translations$general$time$current$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get monthly => 'Este mes';
	@override String get annually => 'Este año';
	@override String get quaterly => 'Este trimestre';
	@override String get weekly => 'Esta semana';
	@override String get infinite => 'Desde siempre';
	@override String get custom => 'Rango personalizado';
	@override String get diary => 'Este día';
}

// Path: general.time.all
class _Translations$general$time$all$es extends Translations$general$time$all$en {
	_Translations$general$time$all$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get diary => 'Todos los días';
	@override String get monthly => 'Todos los meses';
	@override String get annually => 'Todos los años';
	@override String get quaterly => 'Todos los trimestres';
	@override String get weekly => 'Todas las semanas';
}

// Path: home.dashboard_widgets.total_balance_summary
class _Translations$home$dashboard_widgets$total_balance_summary$es extends Translations$home$dashboard_widgets$total_balance_summary$en {
	_Translations$home$dashboard_widgets$total_balance_summary$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Saldo total';
	@override String get description => 'Tu saldo total convertido a tu moneda preferida.';
}

// Path: home.dashboard_widgets.account_carousel
class _Translations$home$dashboard_widgets$account_carousel$es extends Translations$home$dashboard_widgets$account_carousel$en {
	_Translations$home$dashboard_widgets$account_carousel$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Mis cuentas';
	@override String get description => 'Acceso rápido a cada una de tus cuentas.';
	@override String get list => 'Lista';
	@override String get carousel => 'Carrusel';
}

// Path: home.dashboard_widgets.income_expense_period
class _Translations$home$dashboard_widgets$income_expense_period$es extends Translations$home$dashboard_widgets$income_expense_period$en {
	_Translations$home$dashboard_widgets$income_expense_period$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Ingresos y gastos';
	@override String get description => 'Ingresos y gastos del período activo.';
}

// Path: home.dashboard_widgets.recent_transactions
class _Translations$home$dashboard_widgets$recent_transactions$es extends Translations$home$dashboard_widgets$recent_transactions$en {
	_Translations$home$dashboard_widgets$recent_transactions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Movimientos recientes';
	@override String get description => 'Los últimos movimientos de tus cuentas.';
}

// Path: home.dashboard_widgets.exchange_rate_card
class _Translations$home$dashboard_widgets$exchange_rate_card$es extends Translations$home$dashboard_widgets$exchange_rate_card$en {
	_Translations$home$dashboard_widgets$exchange_rate_card$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Tasas de cambio';
	@override String get description => 'Tasas USD ↔ VES del BCV y Paralelo.';
	@override String get pivot_label => 'Mostrar tasas en';
	@override String get pivot_auto => 'Automático';
	@override String get pivot_help => '1 unidad de cada divisa = N unidades de la divisa elegida.';
	@override String get configure => 'Configurar divisas';
	@override String get shown => 'Mostradas';
	@override String get none_shown => 'No hay divisas seleccionadas.';
	@override String get add_currency => 'Agregar divisa';
	@override String get all_used => 'Todas las divisas disponibles ya están en uso.';
}

// Path: home.dashboard_widgets.quick_use
class _Translations$home$dashboard_widgets$quick_use$es extends Translations$home$dashboard_widgets$quick_use$en {
	_Translations$home$dashboard_widgets$quick_use$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Atajos rápidos';
	@override String get description => 'Atajos de un toque que tú eliges.';
	@override String get configure => 'Configurar atajos';
	@override String get shown => 'Mostrados';
	@override String get hidden => 'Ocultos';
	@override String get none_shown => 'Añade atajos desde la pestaña "Ocultos".';
	@override String get all_used => 'Todos los atajos disponibles ya están en uso.';
	@override String get toggles => 'Interruptores';
	@override String get navigation => 'Atajos';
	@override String get quick_actions => 'Acciones rápidas';
}

// Path: home.dashboard_widgets.pending_imports_alert
class _Translations$home$dashboard_widgets$pending_imports_alert$es extends Translations$home$dashboard_widgets$pending_imports_alert$en {
	_Translations$home$dashboard_widgets$pending_imports_alert$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Movimientos por revisar';
	@override String get description => 'Movimientos pendientes de revisión.';
	@override String to_review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} movimiento por revisar',
		other: '${n} movimientos por revisar',
	);
	@override String get tap_to_confirm => 'Capturados automáticamente · toca para confirmar';
	@override String get hidden_placeholder => 'Aparecerá cuando tengas movimientos por revisar';
}

// Path: home.dashboard_widgets.look
class _Translations$home$dashboard_widgets$look$es extends Translations$home$dashboard_widgets$look$en {
	_Translations$home$dashboard_widgets$look$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Personalizar Inicio';
	@override String get start_from => 'Empezar desde';
	@override String get start_from_descr => 'Cambia el aspecto. No quita ninguno de tus bloques.';
	@override String get original => 'Como siempre';
	@override String get monekin => 'Tipo Monekin';
	@override String get rial => 'Tipo Rial';
	@override String get detail => 'Nivel de detalle';
	@override String get detail_descr => 'Para todos los bloques a la vez. Después puedes ajustar cada uno.';
	@override String get clean => 'Limpio';
	@override String get normal => 'Normal';
	@override String get detailed => 'Detallado';
	@override String get page => 'Página';
	@override String get sticky_header => 'El saldo te sigue al bajar';
	@override String get sticky_header_descr => 'Deja arriba el saldo y el período';
	@override String get gradient => 'Color arriba';
	@override String get gradient_descr => 'Un degradado con tu color de acento';
	@override String get add_button => 'Botón +';
	@override String get shape => 'Forma';
	@override String get round => 'Redondo';
	@override String get squared => 'Cuadrado';
	@override String get solid => 'Color sólido';
	@override String get solid_descr => 'Si no, es translúcido';
	@override String get size => 'Tamaño';
	@override String get small => 'Pequeño';
	@override String get medium => 'Normal';
	@override String get large => 'Grande';
	@override String get colors => 'Colores';
	@override String get colors_descr => 'Acento y fondo, para el tema claro y el oscuro';
	@override String get blocks => 'Mover, quitar y ajustar bloques';
}

// Path: home.dashboard_widgets.options
class _Translations$home$dashboard_widgets$options$es extends Translations$home$dashboard_widgets$options$en {
	_Translations$home$dashboard_widgets$options$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get frame => 'Fondo';
	@override String get no_card => 'Sin tarjeta';
	@override String get card => 'Tarjeta';
	@override String get align => 'Posición';
	@override String get start => 'Izquierda';
	@override String get center => 'Centro';
	@override String get rate_button => 'Botón de la tasa';
	@override String get both => 'Dos botones';
	@override String get single => 'Uno solo';
	@override String get none => 'No';
	@override String get button_size => 'Tamaño de los botones';
	@override String get equivalent => 'Equivalente en la otra moneda';
	@override String get change => 'Cambio del período';
	@override String get rate => 'Tasa usada';
	@override String get eye => 'Ojito para ocultar montos';
	@override String get chart => 'Gráfica';
	@override String get currency_buttons => 'Botones de moneda';
	@override String get currency_buttons_descr => 'Para ver el total en otra moneda con un toque';
	@override String get show => 'Mostrar';
	@override String get income => 'Ingresos';
	@override String get expense => 'Gastos';
	@override String get icons => 'Iconos';
	@override String get soft => 'Suaves';
	@override String get solid => 'De color';
	@override String get comparison => 'Comparar con el período anterior';
	@override String get buttons => 'Botones';
	@override String get menu => 'Menú';
	@override String get view => 'Vista';
	@override String get account_change => 'Cambio de cada cuenta';
	@override String get account_currency => 'Moneda de cada cuenta';
	@override String get round => 'Redondos';
	@override String get squared => 'Cuadrados';
	@override String get cards => 'Tarjetas';
	@override String get labels => 'Nombres';
	@override String get add_more => 'Botón «Más»';
	@override String get appearance => 'Aspecto';
	@override String get average => 'Promedio';
	@override String get dates => 'Fecha de las tasas';
	@override String get configure => 'Ajustar: {name}';
	@override String get both_types => 'Los dos';
}

// Path: home.dashboard_widgets.period_selector
class _Translations$home$dashboard_widgets$period_selector$es extends Translations$home$dashboard_widgets$period_selector$en {
	_Translations$home$dashboard_widgets$period_selector$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Período';
	@override String get description => 'Elige las fechas de los montos de Inicio';
}

// Path: home.dashboard_widgets.currency_balances
class _Translations$home$dashboard_widgets$currency_balances$es extends Translations$home$dashboard_widgets$currency_balances$en {
	_Translations$home$dashboard_widgets$currency_balances$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get name => 'Saldos por moneda';
	@override String get description => 'Cuánto tienes en cada moneda';
	@override String get empty => 'Todavía no hay saldos';
}

// Path: calculator.keypad.a11y
class _Translations$calculator$keypad$a11y$es extends Translations$calculator$keypad$a11y$en {
	_Translations$calculator$keypad$a11y$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String digit_n({required Object n}) => 'Dígito ${n}';
	@override String get decimal => 'Separador decimal';
	@override String get backspace => 'Borrar';
	@override String get clear => 'Limpiar';
	@override String get plus => 'Sumar';
	@override String get minus => 'Restar';
	@override String get equals => 'Igual';
}

// Path: financial_health.review.descr
class _Translations$financial_health$review$descr$es extends Translations$financial_health$review$descr$en {
	_Translations$financial_health$review$descr$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get insufficient_data => 'Parece que no tenemos gastos suficientes para calcular tu salud financiera. Añade unos pocos gastos e ingresos para que podamos ayudarte mas!';
	@override String get very_good => 'Enhorabuena! Tu salud financiera es formidable. Esperamos que sigas con tu buena racha y que continues aprendiendo con NITIDO';
	@override String get good => 'Genial! Tu salud financiera es buena. Visita la pestaña de análisis para ver como ahorrar aun mas!';
	@override String get normal => 'Tu salud financiera se encuentra mas o menos en la media del resto de la población para este periodo';
	@override String get bad => 'Parece que tu situación financiera no es la mejor aun. Explora el resto de pestañas de análisis para conocer mas sobre tus finanzas';
	@override String get very_bad => 'Mmm, tu salud financera esta muy por debajo de lo que debería. Trata de ver donde esta el problema gracias a los distintos gráficos y estadisticas que te proporcionamos';
}

// Path: financial_health.savings_percentage.text
class _Translations$financial_health$savings_percentage$text$es extends Translations$financial_health$savings_percentage$text$en {
	_Translations$financial_health$savings_percentage$text$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String good({required Object value}) => 'Enhorabuena! Has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo. Parece que ya eres todo un expert@, sigue asi!';
	@override String normal({required Object value}) => 'Enhorabuena, has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo.';
	@override String bad({required Object value}) => 'Has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo. Sin embargo, creemos que aun puedes hacer mucho mas!';
	@override String get very_bad => 'Vaya, no has conseguido ahorrar nada durante este periodo.';
}

// Path: transaction.list.bulk_edit
class _Translations$transaction$list$bulk_edit$es extends Translations$transaction$list$bulk_edit$en {
	_Translations$transaction$list$bulk_edit$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get dates => 'Editar fechas';
	@override String get categories => 'Editar categorías';
	@override String get status => 'Editar estados';
	@override String transfers_skipped({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${n} transferencia no ha cambiado, porque las transferencias no tienen categoría',
		other: '${n} transferencias no han cambiado, porque las transferencias no tienen categoría',
	);
}

// Path: transaction.filters.saved
class _Translations$transaction$filters$saved$es extends Translations$transaction$filters$saved$en {
	_Translations$transaction$filters$saved$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Filtros guardados';
	@override String get new_title => 'Nuevo filtro';
	@override String get edit_title => 'Editar filtro';
	@override String get name_label => 'Nombre del filtro';
	@override String get name_hint => 'Mi filtro personalizado';
	@override String get save_dialog_title => 'Guardar filtro';
	@override String get save_tooltip => 'Guardar filtro actual';
	@override String get load_tooltip => 'Cargar filtro guardado';
	@override String get empty_title => 'No se encontraron filtros guardados';
	@override String get empty_description => 'Guarda filtros aquí para acceder a ellos rápidamente más tarde.';
	@override String get save_success => 'Filtro guardado correctamente';
	@override String get delete_success => 'Filtro eliminado correctamente';
}

// Path: transaction.form.validators
class _Translations$transaction$form$validators$es extends Translations$transaction$form$validators$en {
	_Translations$transaction$form$validators$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get zero => 'El valor de una transacción no puede ser igual a cero';
	@override String get date_max => 'La fecha seleccionada es posterior a la actual. Se añadirá la transacción como pendiente';
	@override String get date_after_account_creation => 'No puedes crear una transacción cuya fecha es anterior a la fecha de creación de la cuenta a la que pertenece';
	@override String get negative_transfer => 'El valor monetario de una transferencia no puede ser negativo';
	@override String get transfer_between_same_accounts => 'Las cuentas de origen y destino no pueden coincidir';
	@override String get category_required => 'Selecciona una categoría antes de guardar';
}

// Path: transaction.receipt_import.error
class _Translations$transaction$receipt_import$error$es extends Translations$transaction$receipt_import$error$en {
	_Translations$transaction$receipt_import$error$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get ocr_empty => 'No se detectó texto en la imagen';
	@override String get ai_failed => 'No se pudo procesar con IA, se usó extracción local';
	@override String get image_corrupt => 'La imagen parece estar dañada';
	@override String get no_amount => 'No se pudo detectar un monto';
	@override String get ambiguous_currency => 'Moneda ambigua, revísala antes de continuar';
	@override String get date_missing => 'No se pudo leer la fecha. Revísala.';
	@override String no_account({required Object currency}) => 'No tienes una cuenta en ${currency}. Elige otra y revisa el monto.';
	@override String amount_converted({required Object from, required Object to}) => 'El monto se convirtió de ${from} a ${to} con la tasa del día. Revísalo.';
	@override String amount_without_rate({required Object from, required Object to}) => 'El monto está en ${from} y no se pudo convertir a ${to}. Escríbelo antes de guardar.';
}

// Path: transaction.receipt_import.field
class _Translations$transaction$receipt_import$field$es extends Translations$transaction$receipt_import$field$en {
	_Translations$transaction$receipt_import$field$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get amount => 'Monto';
	@override String get currency => 'Moneda';
	@override String get date => 'Fecha';
	@override String get type => 'Tipo';
	@override String get counterparty => 'Contraparte';
	@override String get reference => 'Referencia';
}

// Path: transfer.form.value_in_destiny
class _Translations$transfer$form$value_in_destiny$es extends Translations$transfer$form$value_in_destiny$en {
	_Translations$transfer$form$value_in_destiny$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cantidad transferida en destino';
	@override String get required => 'Indica cuánto dinero llega a la cuenta destino';
	@override String amount_short({required Object amount}) => '${amount} a cuenta de destino';
}

// Path: budgets.progress.labels
class _Translations$budgets$progress$labels$es extends Translations$budgets$progress$labels$en {
	_Translations$budgets$progress$labels$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'Vas bien';
	@override String get active_overspending => 'Gastando de más';
	@override String get active_indeterminate => 'Activo';
	@override String get success => 'Objetivo cumplido';
	@override String get fail => 'Presupuesto excedido';
}

// Path: budgets.progress.description
class _Translations$budgets$progress$description$es extends Translations$budgets$progress$description$en {
	_Translations$budgets$progress$description$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => 'Puedes gastar ${dailyAmount} al día para cumplir con el presupuesto. Días restantes: ${remainingDays}';
	@override String active_overspending({required Object dailyAmount, required Object remainingDays}) => 'Para volver al camino correcto, deberías limitar tu gasto a ${dailyAmount} al día. Días restantes: ${remainingDays}';
	@override String active_indeterminate({required Object amount}) => 'Te queda ${amount} para gastar.';
	@override String active_exceeded({required Object amount}) => 'Ya has excedido el límite de tu presupuesto por ${amount}. Si no encuentras ningún ingreso para este presupuesto, deberías dejar de gastar durante el resto de su periodo';
	@override String get success => '¡Buen trabajo! Este presupuesto ha finalizado con éxito. Sigue creando presupuestos para gestionar tus gastos';
	@override String fail({required Object amount}) => 'Has excedido el presupuesto por ${amount}. ¡Intenta tener más cuidado la próxima vez!';
}

// Path: goals.type.income
class _Translations$goals$type$income$es extends Translations$goals$type$income$en {
	_Translations$goals$type$income$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objetivo de ahorro';
	@override String get descr => 'Ideal para ahorrar dinero. Tienes éxito cuando el saldo supera tu objetivo. Si eliges cuentas, también cuentan sus transferencias y gastos; si filtras por categoría, solo los ingresos.';
}

// Path: goals.type.expense
class _Translations$goals$type$expense$es extends Translations$goals$type$expense$en {
	_Translations$goals$type$expense$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Objetivo de gasto';
	@override String get descr => 'Sigue cuánto gastas y apunta a alcanzar una cantidad objetivo. Funciona bien para donaciones, caridad, gastos de ocio...';
}

// Path: goals.progress.labels
class _Translations$goals$progress$labels$es extends Translations$goals$progress$labels$en {
	_Translations$goals$progress$labels$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get active_on_track => 'En camino';
	@override String get active_behind_schedule => 'Por detrás';
	@override String get active_indeterminate => 'Activo';
	@override String get success => 'Objetivo alcanzado';
	@override String get fail => 'Objetivo fallido';
}

// Path: goals.progress.description
class _Translations$goals$progress$description$es extends Translations$goals$progress$description$en {
	_Translations$goals$progress$description$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String active_on_track({required Object dailyAmount, required Object remainingDays}) => '¡Vas por buen camino! Tienes que ahorrar ${dailyAmount} al día. Días restantes: ${remainingDays}';
	@override String active_behind_schedule({required Object dailyAmount, required Object remainingDays}) => 'Vas con retraso. Tienes que ahorrar ${dailyAmount} al día para alcanzar tu objetivo. Días restantes: ${remainingDays}';
	@override String active_indeterminate({required Object amount}) => 'Necesitas ${amount} más para alcanzar tu objetivo.';
	@override String get success => '¡Felicidades! Has alcanzado tu objetivo.';
	@override String fail({required Object amount}) => 'No has alcanzado tu objetivo por ${amount}.';
}

// Path: debts.form.from_transaction
class _Translations$debts$form$from_transaction$es extends Translations$debts$form$from_transaction$en {
	_Translations$debts$form$from_transaction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'De una transacción';
	@override String get tap_to_select => 'Toque para seleccionar una transacción';
}

// Path: debts.form.from_amount
class _Translations$debts$form$from_amount$es extends Translations$debts$form$from_amount$en {
	_Translations$debts$form$from_amount$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'A partir de un importe inicial';
	@override String get description => 'Este importe no se tendrá en cuenta a efectos estadísticos como gasto/ingreso. Se utilizará para calcular saldos y patrimonio neto.';
}

// Path: debts.actions.edit
class _Translations$debts$actions$edit$es extends Translations$debts$actions$edit$en {
	_Translations$debts$actions$edit$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Editar deuda';
	@override String get success => 'Deuda editada exitosamente';
}

// Path: debts.actions.delete
class _Translations$debts$actions$delete$es extends Translations$debts$actions$delete$en {
	_Translations$debts$actions$delete$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get warning_header => '¿Eliminar esta deuda?';
	@override String get warning_text => 'Esta acción no se puede deshacer. Las transacciones vinculadas no se eliminarán pero ya no estarán asociadas con esta deuda.';
}

// Path: debts.actions.add_register
class _Translations$debts$actions$add_register$es extends Translations$debts$actions$add_register$en {
	_Translations$debts$actions$add_register$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Agregar movimiento';
	@override String get success => 'Movimiento agregado exitosamente';
	@override String get fab_label => 'Añadir registro';
	@override String get modal_title => 'Añadir registro a esta deuda';
	@override String get modal_subtitle => 'Elija una de las siguientes opciones para vincular una transacción a esta deuda';
}

// Path: debts.actions.link_transaction
class _Translations$debts$actions$link_transaction$es extends Translations$debts$actions$link_transaction$en {
	_Translations$debts$actions$link_transaction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Vincular transacción existente';
	@override String get description => 'Elija un registro existente para vincularlo a esta deuda';
	@override String get success => 'Transacción vinculada a deuda';
	@override String creating({required Object name}) => 'Estás creando una transacción vinculada a la deuda ${name}';
}

// Path: debts.actions.unlink_transaction
class _Translations$debts$actions$unlink_transaction$es extends Translations$debts$actions$unlink_transaction$en {
	_Translations$debts$actions$unlink_transaction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Desvincular de la deuda';
	@override String get warning_text => 'Esta transacción ya no estará asociada a esta deuda.';
	@override String get success => 'Transacción desvinculada de la deuda';
}

// Path: debts.actions.new_transaction
class _Translations$debts$actions$new_transaction$es extends Translations$debts$actions$new_transaction$en {
	_Translations$debts$actions$new_transaction$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Agregar nueva transacción';
	@override String get description => 'Agregue o reduzca manualmente la deuda creando una nueva transacción vinculada a esta deuda';
}

// Path: debts.actions.create
class _Translations$debts$actions$create$es extends Translations$debts$actions$create$en {
	_Translations$debts$actions$create$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Crear deuda';
	@override String get success => 'Deuda creada exitosamente';
}

// Path: backup.import.manual_import
class _Translations$backup$import$manual_import$es extends Translations$backup$import$manual_import$en {
	_Translations$backup$import$manual_import$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Importación manual';
	@override String get descr => 'Importa transacciones desde un fichero .csv de forma manual';
	@override String get default_account => 'Cuenta por defecto';
	@override String get remove_default_account => 'Eliminar cuenta por defecto';
	@override String get default_category => 'Categoría por defecto';
	@override String get select_a_column => 'Selecciona una columna del .csv';
	@override List<String> get steps => [
		'Selecciona tu fichero',
		'Columna para la cantidad',
		'Columna para la cuenta',
		'Columna para la categoría',
		'Columna para la fecha',
		'Otras columnas',
	];
	@override List<String> get steps_descr => [
		'Selecciona un fichero .csv de tu dispositivo. Asegurate de que este tenga una primera fila que describa el nombre de cada columna',
		'Selecciona la columna donde se especifica el valor de cada transacción. Usa valores negativos para los gastos y positivos para los ingresos.',
		'Selecciona la columna donde se especifica la cuenta a la que pertenece cada transacción. Podrás también seleccionar una cuenta por defecto en el caso de que no encontremos la cuenta que desea. Si no se especifica una cuenta por defecto, crearemos una con el mismo nombre',
		'Especifica la columna donde se encuentra el nombre de la categoría de la transacción. Debes especificar una categoría por defecto para que asignemos esta categoría a las transacciones, en caso de que la categoría no se pueda encontrar',
		'Selecciona la columna donde se especifica la fecha de cada transacción. En caso de no especificarse, se crearan transacciones con la fecha actual',
		'Especifica las columnas para otros atributos optativos de las transacciones',
	];
	@override String success({required Object x}) => 'Se han importado correctamente ${x} transacciones';
	@override String get currency_column => 'Columna para la moneda';
	@override String get currency_column_none => 'Si no eliges ninguna, los montos están en la moneda de cada cuenta';
	@override String get decimal_separator => 'Separador decimal';
	@override String get decimal_separator_point => 'Punto (1,234.56)';
	@override String get decimal_separator_comma => 'Coma (1.234,56)';
	@override String decimal_separator_ask({required Object x}) => 'No podemos saber si montos como ${x} tienen decimales. Elígelo antes de continuar.';
	@override String get date_format => 'Formato de la fecha';
	@override String get note_column => 'Columna para la nota';
	@override String get title_column => 'Columna para el título';
	@override String skipped_duplicates({required Object x}) => '${x} ya estaban en la app y se omitieron.';
	@override String skipped_transfers({required Object x}) => 'Se omitieron ${x} filas de transferencias porque falta la otra cuenta.';
	@override late final _Translations$backup$import$manual_import$errors$es errors = _Translations$backup$import$manual_import$errors$es._(_root);
	@override late final _Translations$backup$import$manual_import$possible_duplicates$es possible_duplicates = _Translations$backup$import$manual_import$possible_duplicates$es._(_root);
	@override String more_rows({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '+${n} fila',
		other: '+${n} filas',
	);
}

// Path: backup.repair.orphans
class _Translations$backup$repair$orphans$es extends Translations$backup$repair$orphans$en {
	_Translations$backup$repair$orphans$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => '¿Borrar archivos sin usar?';
	@override String get descr => 'Las fotos y archivos que no estén unidos a ningún movimiento se borrarán para siempre. Si restauraste una copia antigua, eso incluye los recibos que agregaste después.';
}

// Path: backup.auto.errors
class _Translations$backup$auto$errors$es extends Translations$backup$auto$errors$en {
	_Translations$backup$auto$errors$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get folder_unavailable => 'La carpeta ya no existe o Nitido ya no puede usarla. Elígela de nuevo.';
	@override String get incomplete => 'La copia no se guardó completa. Revisa el espacio libre del teléfono.';
	@override String get failed => 'No se pudo guardar la copia. Prueba con otra carpeta.';
	@override String get missing_files => 'Faltan fotos de recibos en el teléfono, así que la última copia no las tiene. Se conserva la última copia que las tenía todas.';
}

// Path: settings.general.language
class _Translations$settings$general$language$es extends Translations$settings$general$language$en {
	_Translations$settings$general$language$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get section => 'Idioma y textos';
	@override String get title => 'Idioma de la aplicación';
	@override String get descr => 'Idioma en el que se mostrarán los textos en la aplicación';
	@override String get help => 'Si quieres colaborar con las traducciones de esta app puedes consultar <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>nuestra guía</a> ';
}

// Path: settings.general.locale
class _Translations$settings$general$locale$es extends Translations$settings$general$locale$en {
	_Translations$settings$general$locale$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Región';
	@override String get auto => 'Sistema';
	@override String get descr => 'Establecer el formato a utilizar para fechas, números...';
	@override String get warn => 'Al cambiar la región, la aplicación se actualizará';
	@override String get first_day_of_week => 'Primer día de la semana';
}

// Path: settings.security.biometric
class _Translations$settings$security$biometric$es extends Translations$settings$security$biometric$en {
	_Translations$settings$security$biometric$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Usar huella/biometría';
	@override String get descr => 'Solicitar autenticación al abrir la aplicación y al volver a ella tras 30 segundos';
	@override String get section_title => 'Bloqueo biométrico';
	@override String get reason => 'Desbloquea Nitido para acceder a tus finanzas';
	@override String get tap_to_unlock => 'Toca para desbloquear';
	@override String get failed => 'No se pudo verificar tu identidad';
	@override String get no_credentials => 'Configura primero un PIN, un patrón o una huella en los ajustes del teléfono';
}

// Path: settings.hidden_mode.pin
class _Translations$settings$hidden_mode$pin$es extends Translations$settings$hidden_mode$pin$en {
	_Translations$settings$hidden_mode$pin$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get setup_title => 'Crea tu PIN';
	@override String get setup_subtitle => 'Este PIN desbloqueará tus cuentas ocultas';
	@override String get confirm_title => 'Confirma tu PIN';
	@override String get unlock_title => 'Ingresa tu PIN';
	@override String get change_old_title => 'Ingresa tu PIN actual';
	@override String get change_new_title => 'Crea un PIN nuevo';
	@override String get change_confirm_title => 'Confirma el PIN nuevo';
	@override String get disable_title => 'Confirma tu PIN para desactivar el Modo Oculto';
	@override String get mismatch => 'Los PINs no coinciden';
	@override String get incorrect => 'PIN incorrecto';
	@override String too_many_attempts({required Object seconds}) => 'Demasiados intentos. Intenta de nuevo en ${seconds}s';
	@override String get use_biometric => 'Usar huella';
	@override String get biometric_reason => 'Desbloquea NITIDO';
	@override String get pin_changed => 'PIN actualizado';
	@override String get unlocked => 'Modo completo activado';
	@override String get forgot => 'Olvidé mi PIN';
	@override String get unreadable => 'No se pudo leer el PIN guardado';
}

// Path: settings.transactions.style
class _Translations$settings$transactions$style$es extends Translations$settings$transactions$style$en {
	_Translations$settings$transactions$style$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Estilo de transacción';
	@override String get subtitle => 'Configura cómo se ven las transacciones en las listas';
	@override String get show_tags => 'Ver Etiquetas';
	@override String get show_time => 'Ver Hora';
}

// Path: settings.transactions.swipe_actions
class _Translations$settings$transactions$swipe_actions$es extends Translations$settings$transactions$swipe_actions$en {
	_Translations$settings$transactions$swipe_actions$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Acciones al deslizar el dedo';
	@override String get choose_description => 'Elije qué acción se activará cuando deslices una transacción del listado de transacciones usando esta dirección de deslizamiento';
	@override String get swipe_left => 'Desliza hacia la izquierda';
	@override String get swipe_right => 'Desliza hacia la derecha';
	@override String get none => 'Sin acción';
	@override String get toggle_reconciled => 'Alternar conciliado';
	@override String get toggle_pending => 'Alternar pendiente';
	@override String get toggle_voided => 'Alternar anulado';
	@override String get toggle_unreconciled => 'Alternar no reconciliado';
	@override String get remove_status => 'Eliminar estado';
}

// Path: settings.transactions.default_values
class _Translations$settings$transactions$default_values$es extends Translations$settings$transactions$default_values$en {
	_Translations$settings$transactions$default_values$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Valores por defecto';
	@override String get page_title => 'Nueva transacción: Valores por defecto';
	@override String get reuse_last_transaction => 'Reutilizar valores de la última transacción';
	@override String get reuse_last_transaction_descr => 'Rellenar automáticamente el formulario con valores de la última transacción creada';
	@override String get fields_to_reuse => 'Campos a reutilizar';
	@override String get reuse_last_values_modal_descr => 'Selecciona los campos que deben rellenarse con los valores de la última transacción creada.';
	@override String get default_values_separator => 'Valores por defecto';
	@override String get default_category => 'Categoría por defecto';
	@override String get default_status => 'Estado por defecto';
	@override String get default_tags => 'Etiquetas por defecto';
	@override String get no_tags_selected => 'Sin etiquetas seleccionadas';
}

// Path: settings.transactions.default_type
class _Translations$settings$transactions$default_type$es extends Translations$settings$transactions$default_type$en {
	_Translations$settings$transactions$default_type$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tipo por defecto';
	@override String get modal_title => 'Seleccionar tipo por defecto';
}

// Path: settings.auto_import.listener
class _Translations$settings$auto_import$listener$es extends Translations$settings$auto_import$listener$en {
	_Translations$settings$auto_import$listener$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get connected => 'Nitido recibe los avisos de tu banco';
	@override String last_event({required Object date}) => 'Último aviso: ${date}';
	@override String get no_events => 'Todavía no ha llegado ninguno';
	@override String get disconnected => 'Android no ha conectado Nitido con tus avisos';
	@override String get disconnected_descr => 'Toca para reintentar. Si sigue igual, revisa los permisos.';
	@override String get no_permission => 'Nitido no puede leer los avisos de tu banco';
	@override String get no_permission_descr => 'Toca para dar el acceso a notificaciones. Si ya lo tenías, esta versión necesita que lo des otra vez.';
	@override String get enable => 'Activar';
}

// Path: settings.auto_import.ai
class _Translations$settings$auto_import$ai$es extends Translations$settings$auto_import$ai$en {
	_Translations$settings$auto_import$ai$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Leer otros bancos con IA';
	@override String get descr => 'El texto del aviso se envía a tu proveedor de IA, también el de los avisos del Banco de Venezuela que la app no entienda. Los que parecen tener claves no se envían.';
	@override String get needs_ai => 'Falta activar la IA';
	@override String get needs_ai_descr => 'Sin ella, estos bancos no se leen';
	@override String get badge => 'Requiere IA';
	@override String get no_banks => 'No hay otros bancos instalados';
}

// Path: settings.appearance.theme
class _Translations$settings$appearance$theme$es extends Translations$settings$appearance$theme$en {
	_Translations$settings$appearance$theme$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tema';
	@override String get auto => 'Sistema';
	@override String get light => 'Claro';
	@override String get dark => 'Oscuro';
}

// Path: more.about_us.legal
class _Translations$more$about_us$legal$es extends Translations$more$about_us$legal$en {
	_Translations$more$about_us$legal$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Información legal';
	@override String get privacy => 'Política de privacidad';
	@override String get terms => 'Términos de uso';
	@override String get licenses => 'Licencias';
	@override String get app_license => 'Licencia de la app';
	@override String get upstream => 'Basado en Monekin';
	@override String get upstream_author => '© Enrique Lozano';
}

// Path: more.about_us.project
class _Translations$more$about_us$project$es extends Translations$more$about_us$project$en {
	_Translations$more$about_us$project$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get display => 'Proyecto';
	@override String get contributors => 'Colaboradores';
	@override String get contributors_descr => 'Todos los desarrolladores que han hecho que NITIDO crezca';
	@override String get contact => 'Contacta con nosotros';
}

// Path: general.time.ranges.types
class _Translations$general$time$ranges$types$es extends Translations$general$time$ranges$types$en {
	_Translations$general$time$ranges$types$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get cycle => 'Ciclos';
	@override String get last_days => 'Últimos días';
	@override String last_days_form({required Object x}) => '${x} días anteriores';
	@override String get all => 'Siempre';
	@override String get date_range => 'Rango personalizado';
}

// Path: backup.import.manual_import.errors
class _Translations$backup$import$manual_import$errors$es extends Translations$backup$import$manual_import$errors$en {
	_Translations$backup$import$manual_import$errors$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get empty => 'El archivo no tiene filas para importar';
	@override String amount({required Object row, required Object x}) => 'Fila ${row}: "${x}" no es un monto válido';
	@override String date({required Object row, required Object x, required Object format}) => 'Fila ${row}: "${x}" no es una fecha con el formato ${format}';
	@override String currency({required Object row, required Object x}) => 'Fila ${row}: la moneda "${x}" no existe';
	@override String currency_mismatch({required Object row, required Object x, required Object account, required Object y}) => 'Fila ${row}: el monto está en ${x}, pero la cuenta "${account}" está en ${y}';
	@override String get nothing_saved => 'No se importó nada';
	@override String columns({required Object row}) => 'La fila ${row} tiene más columnas que la primera. Si los montos llevan comas (1,234.56), deben ir entre comillas o el archivo debe usar otro separador.';
}

// Path: backup.import.manual_import.possible_duplicates
class _Translations$backup$import$manual_import$possible_duplicates$es extends Translations$backup$import$manual_import$possible_duplicates$en {
	_Translations$backup$import$manual_import$possible_duplicates$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Posibles movimientos repetidos';
	@override String descr({required Object x}) => '${x} movimientos del archivo tienen el mismo día, cuenta y monto que otros que ya tienes, y el archivo no trae una descripción para distinguirlos. ¿Qué quieres hacer con ellos?';
	@override String get skip => 'Omitirlos';
	@override String get import_all => 'Importarlos';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'ui_actions.cancel' => 'Cancelar',
			'ui_actions.confirm' => 'Confirmar',
			'ui_actions.continue_text' => 'Continuar',
			'ui_actions.save' => 'Guardar',
			'ui_actions.save_changes' => 'Guardar cambios',
			'ui_actions.close_and_save' => 'Guardar y cerrar',
			'ui_actions.add' => 'Añadir',
			'ui_actions.edit' => 'Editar',
			'ui_actions.delete' => 'Eliminar',
			'ui_actions.see_more' => 'Ver más',
			'ui_actions.select_all' => 'Seleccionar todo',
			'ui_actions.deselect_all' => 'Deseleccionar todo',
			'ui_actions.select' => 'Seleccionar',
			'ui_actions.search' => 'Buscar',
			'ui_actions.filter' => 'Filter',
			'ui_actions.reset' => 'Restablecer',
			'ui_actions.submit' => 'Enviar',
			'ui_actions.next' => 'Siguiente',
			'ui_actions.previous' => 'Anterior',
			'ui_actions.back' => 'Atrás',
			'ui_actions.reload' => 'Recargar',
			'ui_actions.view' => 'Ver',
			'ui_actions.download' => 'Descargar',
			'ui_actions.upload' => 'Subir',
			'ui_actions.retry' => 'Reintentar',
			'ui_actions.copy' => 'Copiar',
			'ui_actions.paste' => 'Pegar',
			'ui_actions.undo' => 'Deshacer',
			'ui_actions.redo' => 'Rehacer',
			'ui_actions.open' => 'Abrir',
			'ui_actions.close' => 'Cerrar',
			'ui_actions.apply' => 'Aplicar',
			'ui_actions.discard' => 'Descartar',
			'ui_actions.refresh' => 'Actualizar',
			'ui_actions.share' => 'Compartir',
			'ui_actions.done' => 'Listo',
			'general.or' => 'o',
			'general.understood' => 'Entendido',
			'general.unspecified' => 'Sin especificar',
			'general.quick_actions' => 'Acciones rápidas',
			'general.details' => 'Detalles',
			'general.balance' => 'Balance',
			'general.account' => 'Cuenta',
			'general.accounts' => 'Cuentas',
			'general.categories' => 'Categorías',
			'general.category' => 'Categoría',
			'general.today' => 'Hoy',
			'general.yesterday' => 'Ayer',
			'general.filters' => 'Filtros',
			'general.empty_warn' => 'Ops! Esto esta muy vacio',
			'general.search_no_results' => 'No hay elementos que coincidan con tus criterios de búsqueda',
			'general.insufficient_data' => 'Datos insuficientes',
			'general.show_more_fields' => 'Mostrar más campos',
			'general.show_less_fields' => 'Show less fields',
			'general.tap_to_search' => 'Toca para buscar',
			'general.delete_success' => 'Elemento eliminado con éxito',
			'general.leave_without_saving.title' => '¿Salir sin guardar?',
			'general.leave_without_saving.message' => 'Tienes cambios sin guardar, ¿estás seguro de que quieres continuar y salir sin guardarlos?',
			'general.clipboard.success' => ({required Object x}) => '${x} copiado al portapapeles',
			'general.clipboard.error' => 'Error al copiar',
			'general.time.start_date' => 'Fecha de inicio',
			'general.time.end_date' => 'Fecha de fin',
			'general.time.from_date' => 'Desde fecha',
			'general.time.until_date' => 'Hasta fecha',
			'general.time.date' => 'Fecha',
			'general.time.datetime' => 'Fecha y hora',
			'general.time.time' => 'Hora',
			'general.time.each' => 'Cada',
			'general.time.after' => 'Tras',
			'general.time.ranges.display' => 'Rango temporal',
			'general.time.ranges.it_repeat' => 'Se repite',
			'general.time.ranges.it_ends' => 'Termina',
			'general.time.ranges.forever' => 'Para siempre',
			'general.time.ranges.types.cycle' => 'Ciclos',
			'general.time.ranges.types.last_days' => 'Últimos días',
			'general.time.ranges.types.last_days_form' => ({required Object x}) => '${x} días anteriores',
			'general.time.ranges.types.all' => 'Siempre',
			'general.time.ranges.types.date_range' => 'Rango personalizado',
			'general.time.ranges.each_range' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Cada ${range}', other: 'Cada ${n} ${range}', ), 
			'general.time.ranges.each_range_until_date' => ({required num n, required Object range, required Object day}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Cada ${range} hasta el ${day}', other: 'Cada ${n} ${range} hasta el ${day}', ), 
			'general.time.ranges.each_range_until_times' => ({required num n, required Object range, required Object limit}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Cada ${range} ${limit} veces', other: 'Cada ${n} ${range} ${limit} veces', ), 
			'general.time.ranges.each_range_until_once' => ({required num n, required Object range}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Cada ${range} una vez', other: 'Cada ${n} ${range} una vez', ), 
			'general.time.ranges.month' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Mes', other: 'Meses', ), 
			'general.time.ranges.year' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Año', other: 'Años', ), 
			'general.time.ranges.day' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Día', other: 'Días', ), 
			'general.time.ranges.week' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Semana', other: 'Semanas', ), 
			'general.time.periodicity.display' => 'Periodicidad',
			'general.time.periodicity.no_repeat' => 'Sin repetición',
			'general.time.periodicity.repeat' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Repetición', other: 'Repeticiones', ), 
			'general.time.periodicity.diary' => 'Diaría',
			'general.time.periodicity.monthly' => 'Mensual',
			'general.time.periodicity.annually' => 'Anual',
			'general.time.periodicity.quaterly' => 'Trimestral',
			'general.time.periodicity.weekly' => 'Semanal',
			'general.time.periodicity.custom' => 'Personalizado',
			'general.time.periodicity.infinite' => 'Siempre',
			'general.time.current.monthly' => 'Este mes',
			'general.time.current.annually' => 'Este año',
			'general.time.current.quaterly' => 'Este trimestre',
			'general.time.current.weekly' => 'Esta semana',
			'general.time.current.infinite' => 'Desde siempre',
			'general.time.current.custom' => 'Rango personalizado',
			'general.time.current.diary' => 'Este día',
			'general.time.all.diary' => 'Todos los días',
			'general.time.all.monthly' => 'Todos los meses',
			'general.time.all.annually' => 'Todos los años',
			'general.time.all.quaterly' => 'Todos los trimestres',
			'general.time.all.weekly' => 'Todas las semanas',
			'general.transaction_order.display' => 'Ordenar transacciones',
			'general.transaction_order.category' => 'Por categoría',
			'general.transaction_order.quantity' => 'Por cantidad',
			'general.transaction_order.date' => 'Por fecha',
			'general.validations.form_error' => 'Corrije los campos indicados en el formulario para continuar',
			'general.validations.required' => 'Campo obligatorio',
			'general.validations.positive' => 'Debe ser positivo',
			'general.validations.min_number' => ({required Object x}) => 'Debe ser mayor que ${x}',
			'general.validations.max_number' => ({required Object x}) => 'Debe ser menor que ${x}',
			'general.validations.invalid_number' => 'Escribe un número válido',
			'general.validations.max_decimals' => ({required Object x}) => 'Máximo ${x} decimales',
			'general.trend_up' => 'Subió',
			'general.trend_down' => 'Bajó',
			'general.trend_flat' => 'Sin cambios',
			'general.saving' => 'Guardando...',
			'shared.app_tagline' => '100% libre, 100% gratis',
			'home.title' => 'Inicio',
			'home.filter_transactions' => 'Filtrar transacciones',
			'home.hello_day' => 'Buenos días,',
			'home.hello_night' => 'Buenas noches,',
			'home.total_balance' => 'Saldo total',
			'home.my_accounts' => 'Mis cuentas',
			'home.active_accounts' => 'Cuentas activas',
			'home.no_accounts' => 'Aún no hay cuentas creadas',
			'home.no_accounts_descr' => 'Empieza a usar toda la magia de NITIDO. Crea al menos una cuenta para empezar a añadir transacciones',
			'home.last_transactions' => 'Últimas transacciones',
			'home.should_create_account_header' => 'Ops!',
			'home.should_create_account_message' => 'Debes tener al menos una cuenta no archivada que no sea de ahorros antes de empezar a crear transacciones',
			'home.dashboard_widgets.edit_banner' => 'Mantén presionado para reordenar · X para quitar · + para agregar',
			'home.dashboard_widgets.exit_edit_mode' => 'Salir de edición',
			'home.dashboard_widgets.edit_dashboard' => 'Editar dashboard',
			'home.dashboard_widgets.remove_widget_title' => 'Quitar widget',
			'home.dashboard_widgets.remove_widget_message' => '¿Quitar "{name}" del dashboard?',
			'home.dashboard_widgets.add_widget' => 'Agregar widget',
			'home.dashboard_widgets.recommended_badge' => 'Recomendado',
			'home.dashboard_widgets.reset_to_goals_action' => 'Restablecer diseño',
			'home.dashboard_widgets.reset_to_goals_confirm_title' => '¿Restablecer dashboard?',
			'home.dashboard_widgets.reset_to_goals_confirm_message' => 'Se reemplazará el diseño actual de Inicio por el predeterminado.',
			'home.dashboard_widgets.drag_handle_tooltip' => 'Mantén presionado para reordenar',
			'home.dashboard_widgets.configure_tooltip' => 'Configurar',
			'home.dashboard_widgets.remove_tooltip' => 'Quitar',
			'home.dashboard_widgets.total_balance_summary.name' => 'Saldo total',
			'home.dashboard_widgets.total_balance_summary.description' => 'Tu saldo total convertido a tu moneda preferida.',
			'home.dashboard_widgets.account_carousel.name' => 'Mis cuentas',
			'home.dashboard_widgets.account_carousel.description' => 'Acceso rápido a cada una de tus cuentas.',
			'home.dashboard_widgets.account_carousel.list' => 'Lista',
			'home.dashboard_widgets.account_carousel.carousel' => 'Carrusel',
			'home.dashboard_widgets.income_expense_period.name' => 'Ingresos y gastos',
			'home.dashboard_widgets.income_expense_period.description' => 'Ingresos y gastos del período activo.',
			'home.dashboard_widgets.recent_transactions.name' => 'Movimientos recientes',
			'home.dashboard_widgets.recent_transactions.description' => 'Los últimos movimientos de tus cuentas.',
			'home.dashboard_widgets.exchange_rate_card.name' => 'Tasas de cambio',
			'home.dashboard_widgets.exchange_rate_card.description' => 'Tasas USD ↔ VES del BCV y Paralelo.',
			'home.dashboard_widgets.exchange_rate_card.pivot_label' => 'Mostrar tasas en',
			'home.dashboard_widgets.exchange_rate_card.pivot_auto' => 'Automático',
			'home.dashboard_widgets.exchange_rate_card.pivot_help' => '1 unidad de cada divisa = N unidades de la divisa elegida.',
			'home.dashboard_widgets.exchange_rate_card.configure' => 'Configurar divisas',
			'home.dashboard_widgets.exchange_rate_card.shown' => 'Mostradas',
			'home.dashboard_widgets.exchange_rate_card.none_shown' => 'No hay divisas seleccionadas.',
			'home.dashboard_widgets.exchange_rate_card.add_currency' => 'Agregar divisa',
			'home.dashboard_widgets.exchange_rate_card.all_used' => 'Todas las divisas disponibles ya están en uso.',
			'home.dashboard_widgets.quick_use.name' => 'Atajos rápidos',
			'home.dashboard_widgets.quick_use.description' => 'Atajos de un toque que tú eliges.',
			'home.dashboard_widgets.quick_use.configure' => 'Configurar atajos',
			'home.dashboard_widgets.quick_use.shown' => 'Mostrados',
			'home.dashboard_widgets.quick_use.hidden' => 'Ocultos',
			'home.dashboard_widgets.quick_use.none_shown' => 'Añade atajos desde la pestaña "Ocultos".',
			'home.dashboard_widgets.quick_use.all_used' => 'Todos los atajos disponibles ya están en uso.',
			'home.dashboard_widgets.quick_use.toggles' => 'Interruptores',
			'home.dashboard_widgets.quick_use.navigation' => 'Atajos',
			'home.dashboard_widgets.quick_use.quick_actions' => 'Acciones rápidas',
			'home.dashboard_widgets.pending_imports_alert.name' => 'Movimientos por revisar',
			'home.dashboard_widgets.pending_imports_alert.description' => 'Movimientos pendientes de revisión.',
			'home.dashboard_widgets.pending_imports_alert.to_review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} movimiento por revisar', other: '${n} movimientos por revisar', ), 
			'home.dashboard_widgets.pending_imports_alert.tap_to_confirm' => 'Capturados automáticamente · toca para confirmar',
			'home.dashboard_widgets.pending_imports_alert.hidden_placeholder' => 'Aparecerá cuando tengas movimientos por revisar',
			'home.dashboard_widgets.empty_placeholder' => 'Este widget aparecerá cuando tenga datos',
			'home.dashboard_widgets.look.title' => 'Personalizar Inicio',
			'home.dashboard_widgets.look.start_from' => 'Empezar desde',
			'home.dashboard_widgets.look.start_from_descr' => 'Cambia el aspecto. No quita ninguno de tus bloques.',
			'home.dashboard_widgets.look.original' => 'Como siempre',
			'home.dashboard_widgets.look.monekin' => 'Tipo Monekin',
			'home.dashboard_widgets.look.rial' => 'Tipo Rial',
			'home.dashboard_widgets.look.detail' => 'Nivel de detalle',
			'home.dashboard_widgets.look.detail_descr' => 'Para todos los bloques a la vez. Después puedes ajustar cada uno.',
			'home.dashboard_widgets.look.clean' => 'Limpio',
			'home.dashboard_widgets.look.normal' => 'Normal',
			'home.dashboard_widgets.look.detailed' => 'Detallado',
			'home.dashboard_widgets.look.page' => 'Página',
			'home.dashboard_widgets.look.sticky_header' => 'El saldo te sigue al bajar',
			'home.dashboard_widgets.look.sticky_header_descr' => 'Deja arriba el saldo y el período',
			'home.dashboard_widgets.look.gradient' => 'Color arriba',
			'home.dashboard_widgets.look.gradient_descr' => 'Un degradado con tu color de acento',
			'home.dashboard_widgets.look.add_button' => 'Botón +',
			'home.dashboard_widgets.look.shape' => 'Forma',
			'home.dashboard_widgets.look.round' => 'Redondo',
			'home.dashboard_widgets.look.squared' => 'Cuadrado',
			'home.dashboard_widgets.look.solid' => 'Color sólido',
			'home.dashboard_widgets.look.solid_descr' => 'Si no, es translúcido',
			'home.dashboard_widgets.look.size' => 'Tamaño',
			'home.dashboard_widgets.look.small' => 'Pequeño',
			'home.dashboard_widgets.look.medium' => 'Normal',
			'home.dashboard_widgets.look.large' => 'Grande',
			'home.dashboard_widgets.look.colors' => 'Colores',
			'home.dashboard_widgets.look.colors_descr' => 'Acento y fondo, para el tema claro y el oscuro',
			'home.dashboard_widgets.look.blocks' => 'Mover, quitar y ajustar bloques',
			'home.dashboard_widgets.options.frame' => 'Fondo',
			'home.dashboard_widgets.options.no_card' => 'Sin tarjeta',
			'home.dashboard_widgets.options.card' => 'Tarjeta',
			'home.dashboard_widgets.options.align' => 'Posición',
			'home.dashboard_widgets.options.start' => 'Izquierda',
			'home.dashboard_widgets.options.center' => 'Centro',
			'home.dashboard_widgets.options.rate_button' => 'Botón de la tasa',
			'home.dashboard_widgets.options.both' => 'Dos botones',
			'home.dashboard_widgets.options.single' => 'Uno solo',
			'home.dashboard_widgets.options.none' => 'No',
			'home.dashboard_widgets.options.button_size' => 'Tamaño de los botones',
			'home.dashboard_widgets.options.equivalent' => 'Equivalente en la otra moneda',
			'home.dashboard_widgets.options.change' => 'Cambio del período',
			'home.dashboard_widgets.options.rate' => 'Tasa usada',
			'home.dashboard_widgets.options.eye' => 'Ojito para ocultar montos',
			'home.dashboard_widgets.options.chart' => 'Gráfica',
			'home.dashboard_widgets.options.currency_buttons' => 'Botones de moneda',
			'home.dashboard_widgets.options.currency_buttons_descr' => 'Para ver el total en otra moneda con un toque',
			'home.dashboard_widgets.options.show' => 'Mostrar',
			'home.dashboard_widgets.options.income' => 'Ingresos',
			'home.dashboard_widgets.options.expense' => 'Gastos',
			'home.dashboard_widgets.options.icons' => 'Iconos',
			'home.dashboard_widgets.options.soft' => 'Suaves',
			'home.dashboard_widgets.options.solid' => 'De color',
			'home.dashboard_widgets.options.comparison' => 'Comparar con el período anterior',
			'home.dashboard_widgets.options.buttons' => 'Botones',
			'home.dashboard_widgets.options.menu' => 'Menú',
			'home.dashboard_widgets.options.view' => 'Vista',
			'home.dashboard_widgets.options.account_change' => 'Cambio de cada cuenta',
			'home.dashboard_widgets.options.account_currency' => 'Moneda de cada cuenta',
			'home.dashboard_widgets.options.round' => 'Redondos',
			'home.dashboard_widgets.options.squared' => 'Cuadrados',
			'home.dashboard_widgets.options.cards' => 'Tarjetas',
			'home.dashboard_widgets.options.labels' => 'Nombres',
			'home.dashboard_widgets.options.add_more' => 'Botón «Más»',
			'home.dashboard_widgets.options.appearance' => 'Aspecto',
			'home.dashboard_widgets.options.average' => 'Promedio',
			'home.dashboard_widgets.options.dates' => 'Fecha de las tasas',
			'home.dashboard_widgets.options.configure' => 'Ajustar: {name}',
			'home.dashboard_widgets.options.both_types' => 'Los dos',
			'home.dashboard_widgets.period_selector.name' => 'Período',
			'home.dashboard_widgets.period_selector.description' => 'Elige las fechas de los montos de Inicio',
			'home.dashboard_widgets.currency_balances.name' => 'Saldos por moneda',
			'home.dashboard_widgets.currency_balances.description' => 'Cuánto tienes en cada moneda',
			'home.dashboard_widgets.currency_balances.empty' => 'Todavía no hay saldos',
			'home.quick_actions.toggle_private_mode' => 'Modo privado',
			'home.quick_actions.toggle_hidden_mode' => 'Modo oculto',
			'home.quick_actions.toggle_preferred_currency' => 'Moneda',
			'home.quick_actions.go_to_settings' => 'Ajustes',
			'home.quick_actions.new_expense_transaction' => 'Nuevo gasto',
			'home.quick_actions.new_income_transaction' => 'Nuevo ingreso',
			'home.quick_actions.new_transfer_transaction' => 'Transferir',
			'home.quick_actions.go_to_budgets' => 'Presupuestos',
			'home.quick_actions.go_to_reports' => 'Reportes',
			'home.quick_actions.open_transactions' => 'Transacciones',
			'home.quick_actions.open_exchange_rates' => 'Tasas de cambio',
			'home.quick_actions.go_to_calculator' => 'Calculadora',
			'home.thanks_for_trusting' => 'Gracias por confiar en nosotros ❤️',
			'home.periods.week' => '1S',
			'home.periods.month' => '1M',
			'home.periods.half_year' => '6M',
			'home.periods.year' => '1A',
			'home.periods.max' => 'MAX',
			'home.periods.other' => 'Otro periodo',
			'home.vs_previous' => 'vs ant.',
			'home.balance_history' => 'Historial del saldo',
			'home.hello_afternoon' => 'Buenas tardes,',
			'calculator.title' => 'Calculadora',
			'calculator.settings_subtitle' => 'Conversor rápido USD/EUR/USDT a VES',
			'calculator.swap.a11y' => 'Invertir conversión',
			'calculator.keypad.a11y.digit_n' => ({required Object n}) => 'Dígito ${n}',
			'calculator.keypad.a11y.decimal' => 'Separador decimal',
			'calculator.keypad.a11y.backspace' => 'Borrar',
			'calculator.keypad.a11y.clear' => 'Limpiar',
			'calculator.keypad.a11y.plus' => 'Sumar',
			'calculator.keypad.a11y.minus' => 'Restar',
			'calculator.keypad.a11y.equals' => 'Igual',
			'calculator.source.bcv' => 'BCV',
			'calculator.source.paralelo' => 'Paralelo',
			'calculator.source.promedio' => 'Promedio',
			'calculator.source.manual' => 'Manual',
			'calculator.source.usdt_label' => 'Paralelo (USDT)',
			'calculator.source.updated_ago' => ({required Object minutes}) => 'hace ${minutes} min',
			'calculator.source.updated_just_now' => 'ahora',
			'calculator.source.updated_unknown' => '—',
			'calculator.source.a11y_label' => ({required Object source, required Object age}) => 'Fuente de tasa: ${source}, actualizada ${age}',
			'calculator.manual.field_hint' => ({required Object currency}) => 'Tasa por 1 ${currency}',
			'calculator.manual.field_label' => 'Tasa manual',
			'calculator.manual.field_invalid' => 'Ingresá un valor mayor a 0',
			'calculator.manual.save_link' => 'Guardar como tasa manual',
			'calculator.warn.no_rate' => 'Sin tasa en caché. Usá el modo Manual o conectate a internet.',
			'calculator.warn.no_pair_rate' => ({required Object from, required Object to}) => 'No hay una tasa entre ${from} y ${to}. El modo Manual solo sirve para convertir bolívares.',
			'calculator.refresh.a11y' => 'Actualizar tasas',
			'calculator.refresh.error' => 'No se pudieron actualizar las tasas. Mostrando valores en caché.',
			'calculator.share.action_a11y' => 'Compartir conversión',
			'calculator.share.footer' => 'Generado con NITIDO',
			'calculator.share.subject' => 'Conversión cambiaria',
			'calculator.share.equals_separator' => '=',
			'calculator.rate_explicit.format' => ({required Object from, required Object to, required Object amount}) => '${from} 1 = ${to} ${amount}',
			'calculator.rate_explicit.timestamp_long' => ({required Object date}) => 'Actualizado ${date}',
			'calculator.rate_explicit.timestamp_unknown' => 'Sin tasa',
			'calculator.rate_explicit.timestamp_manual' => 'Tasa manual',
			'calculator.copy.tooltip' => 'Copiar',
			'calculator.copy.a11y' => 'Copiar monto',
			'calculator.copy.snackbar' => ({required Object value}) => '${value} copiado',
			'financial_health.display' => 'Salud financiera',
			'financial_health.review.very_good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Excelente!'; case GenderContext.female: return 'Excelente!'; } }, 
			'financial_health.review.good' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Bueno'; case GenderContext.female: return 'Buena'; } }, 
			'financial_health.review.normal' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'En la media'; case GenderContext.female: return 'En la media'; } }, 
			'financial_health.review.bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Regular'; case GenderContext.female: return 'Regular'; } }, 
			'financial_health.review.very_bad' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Muy malo'; case GenderContext.female: return 'Muy mala'; } }, 
			'financial_health.review.insufficient_data' => ({required GenderContext context}) { switch (context) { case GenderContext.male: return 'Datos insuficientes'; case GenderContext.female: return 'Datos insuficientes'; } }, 
			'financial_health.review.descr.insufficient_data' => 'Parece que no tenemos gastos suficientes para calcular tu salud financiera. Añade unos pocos gastos e ingresos para que podamos ayudarte mas!',
			'financial_health.review.descr.very_good' => 'Enhorabuena! Tu salud financiera es formidable. Esperamos que sigas con tu buena racha y que continues aprendiendo con NITIDO',
			'financial_health.review.descr.good' => 'Genial! Tu salud financiera es buena. Visita la pestaña de análisis para ver como ahorrar aun mas!',
			'financial_health.review.descr.normal' => 'Tu salud financiera se encuentra mas o menos en la media del resto de la población para este periodo',
			'financial_health.review.descr.bad' => 'Parece que tu situación financiera no es la mejor aun. Explora el resto de pestañas de análisis para conocer mas sobre tus finanzas',
			'financial_health.review.descr.very_bad' => 'Mmm, tu salud financera esta muy por debajo de lo que debería. Trata de ver donde esta el problema gracias a los distintos gráficos y estadisticas que te proporcionamos',
			'financial_health.months_without_income.title' => 'Ratio de supervivencia',
			'financial_health.months_without_income.subtitle' => 'Dado tu saldo, cantidad de tiempo que podrías pasar sin ingresos',
			'financial_health.months_without_income.text_zero' => '¡No podrías sobrevivir un mes sin ingresos con este ritmo de gastos!',
			'financial_health.months_without_income.text_one' => '¡Apenas podrías sobrevivir aproximadamente un mes sin ingresos con este ritmo de gastos!',
			'financial_health.months_without_income.text_other' => ({required Object n}) => 'Podrías sobrevivir aproximadamente <b>${n} meses</b> sin ingresos a este ritmo de gasto.',
			'financial_health.months_without_income.text_infinite' => 'Podrías sobrevivir aproximadamente <b>casi toda tu vida</b> sin ingresos a este ritmo de gasto.',
			'financial_health.months_without_income.suggestion' => 'Recuerda que es recomendable mantener este ratio siempre por encima de 5 meses como mínimo. Si ves que no tienes un colchon de ahorro suficiente, reduce los gastos no necesarios.',
			'financial_health.months_without_income.insufficient_data' => 'Parece que no tenemos gastos suficientes para calcular cuantos meses podrías sobrevivir sin ingresos. Introduce unas pocas transacciones y regresa aquí para consultar tu salud financiera',
			'financial_health.savings_percentage.title' => 'Porcentaje de ahorro',
			'financial_health.savings_percentage.subtitle' => 'Que parte de tus ingresos no son gastados en este periodo',
			'financial_health.savings_percentage.text.good' => ({required Object value}) => 'Enhorabuena! Has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo. Parece que ya eres todo un expert@, sigue asi!',
			'financial_health.savings_percentage.text.normal' => ({required Object value}) => 'Enhorabuena, has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo.',
			'financial_health.savings_percentage.text.bad' => ({required Object value}) => 'Has conseguido ahorrar un <b>${value}%</b> de tus ingresos durante este periodo. Sin embargo, creemos que aun puedes hacer mucho mas!',
			'financial_health.savings_percentage.text.very_bad' => 'Vaya, no has conseguido ahorrar nada durante este periodo.',
			'financial_health.savings_percentage.suggestion' => 'Recuerda que es recomendable ahorrar al menos un 15-20% de lo que ingresas.',
			'stats.title' => 'Estadísticas',
			'stats.balance' => 'Saldo',
			'stats.final_balance' => 'Saldo final',
			'stats.balance_by_account' => 'Saldo por cuentas',
			'stats.balance_by_account_subtitle' => '¿Dónde tengo la mayor parte de mi dinero?',
			'stats.balance_by_currency' => 'Saldo por divisas',
			'stats.balance_by_currency_subtitle' => '¿Cuánto dinero tengo en moneda extranjera?',
			'stats.balance_evolution' => 'Tendencia de saldo',
			'stats.balance_evolution_subtitle' => '¿Tengo más dinero que antes?',
			'stats.compared_to_previous_period' => 'Frente al periodo anterior',
			'stats.cash_flow' => 'Flujo de caja',
			'stats.cash_flow_subtitle' => '¿Estoy gastando menos de lo que gano?',
			'stats.by_periods' => 'Por periodos',
			'stats.by_categories' => 'Por categorías',
			'stats.by_tags' => 'Por etiquetas',
			'stats.distribution' => 'Distribución',
			'stats.finance_health_resume' => 'Resumen',
			'stats.finance_health_breakdown' => 'Desglose',
			'stats.income' => 'Ingresos',
			'stats.income_total' => 'Total de ingresos del periodo',
			'stats.income_evolution' => 'Evolución por periodo',
			'stats.income_breakdown' => 'Desglose detallado',
			'icon_selector.name' => 'Nombre:',
			'icon_selector.icon' => 'Icono',
			'icon_selector.color' => 'Color',
			'icon_selector.select_icon' => 'Selecciona un icono',
			'icon_selector.select_color' => 'Selecciona un color',
			'icon_selector.custom_color' => 'Color personalizado',
			'icon_selector.current_color_selection' => 'Selección actual',
			'icon_selector.select_account_icon' => 'Identifica tu cuenta',
			'icon_selector.select_category_icon' => 'Identifica tu categoría',
			'icon_selector.scopes.transport' => 'Transporte',
			'icon_selector.scopes.money' => 'Dinero',
			'icon_selector.scopes.food' => 'Comida',
			'icon_selector.scopes.medical' => 'Salud',
			'icon_selector.scopes.entertainment' => 'Entretenimiento',
			'icon_selector.scopes.technology' => 'Technología',
			'icon_selector.scopes.other' => 'Otros',
			'icon_selector.scopes.logos_financial_institutions' => 'Financial institutions',
			'transaction.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Transacción', other: 'Transacciones', ), 
			'transaction.select' => 'Seleccionar transacción',
			'transaction.create' => 'Nueva transacción',
			'transaction.new_income' => 'Nuevo ingreso',
			'transaction.new_expense' => 'Nuevo gasto',
			'transaction.new_success' => 'Transacción creada correctamente',
			'transaction.edit' => 'Editar transacción',
			'transaction.edit_success' => 'Transacción editada correctamente',
			'transaction.edit_multiple' => 'Editar transacciones',
			'transaction.edit_multiple_success' => ({required Object x}) => '${x} transacciones editadas correctamente',
			'transaction.duplicate' => 'Clonar transacción',
			'transaction.duplicate_short' => 'Clonar',
			'transaction.duplicate_warning_message' => 'Se creará una transacción identica a esta con su misma fecha, ¿deseas continuar?',
			'transaction.duplicate_success' => 'Transacción clonada con exito',
			'transaction.delete' => 'Eliminar transacción',
			'transaction.delete_warning_message' => 'Esta acción es irreversible. El balance actual de tus cuentas y todas tus estadisticas serán recalculadas',
			'transaction.delete_success' => 'Transacción eliminada correctamente',
			'transaction.delete_multiple' => 'Eliminar transacciones',
			'transaction.delete_multiple_warning_message' => ({required Object x}) => 'Esta acción es irreversible y borrará definitivamente ${x} transacciones. El balance actual de tus cuentas y todas tus estadisticas serán recalculadas',
			'transaction.delete_multiple_success' => ({required Object x}) => '${x} transacciones eliminadas correctamente',
			'transaction.details' => 'Detalles del movimiento',
			'transaction.receipt_attached' => 'Comprobante adjunto',
			'transaction.view_receipt' => 'Ver comprobante',
			'transaction.fixed_amount.title' => 'El monto está fijado en',
			'transaction.fixed_amount.dollars' => 'Dólares',
			'transaction.fixed_amount.euros' => 'Euros',
			'transaction.fixed_amount.bolivars' => 'Bolívares',
			'transaction.fixed_amount.rate' => ({required Object currency}) => 'Tasa para pasarlo a ${currency}',
			'transaction.fixed_amount.today' => 'Hoy serían',
			'transaction.fixed_amount.agreed' => 'Monto fijado',
			'transaction.fixed_amount.resulting_rate' => 'Tasa que resulta',
			'transaction.fixed_amount.received' => 'Recibiste',
			'transaction.fixed_amount.paid' => 'Pagaste',
			'transaction.fixed_amount.hint' => 'Si fue otro monto, cámbialo y la tasa se ajusta sola.',
			'transaction.next_payments.accept' => 'Aceptar',
			'transaction.next_payments.skip' => 'Saltar',
			'transaction.next_payments.skip_success' => 'Transacción saltada con exito',
			'transaction.next_payments.skip_dialog_title' => 'Saltar transacción',
			'transaction.next_payments.skip_dialog_msg' => ({required Object date}) => 'Esta acción es irreversible. Desplazaremos la fecha del proximo movimiento al día ${date}',
			'transaction.next_payments.accept_today' => 'Aceptar hoy',
			'transaction.next_payments.accept_in_required_date' => ({required Object date}) => 'Aceptar en la fecha requerida (${date})',
			'transaction.next_payments.accept_dialog_title' => 'Aceptar transacción',
			'transaction.next_payments.accept_dialog_msg_single' => 'El estado de la transacción pasará a ser nulo. Puedes volver a editar el estado de esta transacción cuando lo desees',
			'transaction.next_payments.accept_dialog_msg' => ({required Object date}) => 'Esta acción creará una transacción nueva con fecha ${date}. Podrás consultar los detalles de esta transacción en la página de transacciones',
			'transaction.next_payments.recurrent_rule_finished' => 'La regla recurrente se ha completado, ya no hay más pagos a realizar!',
			'transaction.list.all' => 'Todas las transacciones',
			'transaction.list.empty' => 'No se han encontrado transacciones que mostrar aquí. Añade unas cuantas transacciones en la app y quizas tengas más suerte la proxima vez',
			'transaction.list.searcher_placeholder' => 'Busca por categoría, descripción...',
			'transaction.list.searcher_no_results' => 'No se han encontrado transacciones que coincidan con los criterios de busqueda',
			'transaction.list.loading' => 'Cargando más transacciones...',
			'transaction.list.selected_short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} seleccionada', other: '${n} seleccionadas', ), 
			'transaction.list.selected_long' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} transacción seleccionada', other: '${n} transacciones seleccionadas', ), 
			'transaction.list.bulk_edit.dates' => 'Editar fechas',
			'transaction.list.bulk_edit.categories' => 'Editar categorías',
			'transaction.list.bulk_edit.status' => 'Editar estados',
			'transaction.list.bulk_edit.transfers_skipped' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} transferencia no ha cambiado, porque las transferencias no tienen categoría', other: '${n} transferencias no han cambiado, porque las transferencias no tienen categoría', ), 
			'transaction.list.upcoming' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} transacción próxima', other: '${n} transacciones próximas', ), 
			'transaction.filters.title' => 'Filtros de transacciones',
			'transaction.filters.from_value' => 'Desde monto',
			'transaction.filters.to_value' => 'Hasta monto',
			'transaction.filters.from_value_def' => ({required Object x}) => 'Desde ${x}',
			'transaction.filters.to_value_def' => ({required Object x}) => 'Hasta ${x}',
			'transaction.filters.from_date_def' => ({required Object date}) => 'Desde el ${date}',
			'transaction.filters.to_date_def' => ({required Object date}) => 'Hasta el ${date}',
			'transaction.filters.reset' => 'Restablecer filtros',
			'transaction.filters.saved.title' => 'Filtros guardados',
			'transaction.filters.saved.new_title' => 'Nuevo filtro',
			'transaction.filters.saved.edit_title' => 'Editar filtro',
			'transaction.filters.saved.name_label' => 'Nombre del filtro',
			'transaction.filters.saved.name_hint' => 'Mi filtro personalizado',
			'transaction.filters.saved.save_dialog_title' => 'Guardar filtro',
			'transaction.filters.saved.save_tooltip' => 'Guardar filtro actual',
			'transaction.filters.saved.load_tooltip' => 'Cargar filtro guardado',
			'transaction.filters.saved.empty_title' => 'No se encontraron filtros guardados',
			'transaction.filters.saved.empty_description' => 'Guarda filtros aquí para acceder a ellos rápidamente más tarde.',
			'transaction.filters.saved.save_success' => 'Filtro guardado correctamente',
			'transaction.filters.saved.delete_success' => 'Filtro eliminado correctamente',
			'transaction.form.validators.zero' => 'El valor de una transacción no puede ser igual a cero',
			'transaction.form.validators.date_max' => 'La fecha seleccionada es posterior a la actual. Se añadirá la transacción como pendiente',
			'transaction.form.validators.date_after_account_creation' => 'No puedes crear una transacción cuya fecha es anterior a la fecha de creación de la cuenta a la que pertenece',
			'transaction.form.validators.negative_transfer' => 'El valor monetario de una transferencia no puede ser negativo',
			'transaction.form.validators.transfer_between_same_accounts' => 'Las cuentas de origen y destino no pueden coincidir',
			'transaction.form.validators.category_required' => 'Selecciona una categoría antes de guardar',
			'transaction.form.title' => 'Título de la transacción',
			'transaction.form.title_short' => 'Título',
			'transaction.form.value' => 'Valor de la transacción',
			'transaction.form.tap_to_see_more' => 'Toca para ver más detalles',
			'transaction.form.no_tags' => '-- Sin etiquetas --',
			'transaction.form.description' => 'Descripción',
			'transaction.form.description_info' => 'Toca aquí para escribir una descripción más detallada sobre esta transacción',
			'transaction.form.exchange_to_preferred_title' => ({required Object currency}) => 'Cambio a ${currency}',
			'transaction.form.exchange_to_preferred_in_date' => 'El día de la transacción',
			'transaction.form.rate_applied' => 'Tasa aplicada',
			'transaction.receipt_import.entry_gallery' => 'Desde comprobante (galería)',
			'transaction.receipt_import.entry_camera' => 'Desde comprobante (cámara)',
			'transaction.receipt_import.processing_ocr' => 'Procesando OCR...',
			'transaction.receipt_import.processing_ai' => 'Procesando IA...',
			'transaction.receipt_import.processing_done' => 'Listo',
			'transaction.receipt_import.review_title' => 'Revisar comprobante',
			'transaction.receipt_import.review_subtitle' => 'Valida y corrige los datos antes de crear la transacción',
			'transaction.receipt_import.review_cta_continue' => 'Continuar',
			'transaction.receipt_import.review_cta_retry' => 'Reintentar',
			'transaction.receipt_import.error.ocr_empty' => 'No se detectó texto en la imagen',
			'transaction.receipt_import.error.ai_failed' => 'No se pudo procesar con IA, se usó extracción local',
			'transaction.receipt_import.error.image_corrupt' => 'La imagen parece estar dañada',
			'transaction.receipt_import.error.no_amount' => 'No se pudo detectar un monto',
			'transaction.receipt_import.error.ambiguous_currency' => 'Moneda ambigua, revísala antes de continuar',
			'transaction.receipt_import.error.date_missing' => 'No se pudo leer la fecha. Revísala.',
			'transaction.receipt_import.error.no_account' => ({required Object currency}) => 'No tienes una cuenta en ${currency}. Elige otra y revisa el monto.',
			'transaction.receipt_import.error.amount_converted' => ({required Object from, required Object to}) => 'El monto se convirtió de ${from} a ${to} con la tasa del día. Revísalo.',
			'transaction.receipt_import.error.amount_without_rate' => ({required Object from, required Object to}) => 'El monto está en ${from} y no se pudo convertir a ${to}. Escríbelo antes de guardar.',
			'transaction.receipt_import.field.amount' => 'Monto',
			'transaction.receipt_import.field.currency' => 'Moneda',
			'transaction.receipt_import.field.date' => 'Fecha',
			'transaction.receipt_import.field.type' => 'Tipo',
			'transaction.receipt_import.field.counterparty' => 'Contraparte',
			'transaction.receipt_import.field.reference' => 'Referencia',
			'transaction.receipt_import.original_amount' => ({required Object amount}) => 'Monto original: ${amount}',
			'transaction.reversed.title' => 'Transacción invertida',
			'transaction.reversed.title_short' => 'Tr. invertida',
			'transaction.reversed.description_for_expenses' => 'A pesar de ser una transacción de tipo gasto, esta transacción tiene un monto positivo. Este tipo de transacciones pueden usarse para representar la devolución de un gasto previamente registrado, como un reembolso o que te realicen el pago de una deuda.',
			'transaction.reversed.description_for_incomes' => 'A pesar de ser una transacción de tipo ingreso, esta transacción tiene un monto negativo. Este tipo de transacciones pueden usarse para anular o corregir un ingreso que fue registrado incorrectamente, para reflejar una devolución o reembolso de dinero o para registrar el pago de deudas.',
			'transaction.status.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Estado', other: 'Estados', ), 
			'transaction.status.display_long' => 'Estado de la transacción',
			'transaction.status.tr_status' => ({required Object status}) => 'Transacción ${status}',
			'transaction.status.none' => 'Sin estado',
			_ => null,
		} ?? switch (path) {
			'transaction.status.none_descr' => 'Transacción sin un estado concreto',
			'transaction.status.reconciled' => 'Reconciliada',
			'transaction.status.reconciled_descr' => 'Esta transacción ha sido validada ya y se corresponde con una transacción real de su banco',
			'transaction.status.unreconciled' => 'No reconciliada',
			'transaction.status.unreconciled_descr' => 'Esta transacción aun no ha sido validada y por tanto aun no figura en sus cuentas bancarias reales. Sin embargo, es tenida en cuenta para el calculo de balances y estadisticas en NITIDO',
			'transaction.status.pending' => 'Pendiente',
			'transaction.status.pending_descr' => 'Esta transacción esta pendiente y por tanto no será tenida en cuenta a la hora de calcular balances y estadísticas',
			'transaction.status.voided' => 'Nula',
			'transaction.status.voided_descr' => 'Transacción nula/cancelada debido a un error en el pago o cualquier otro motivo. No será tenida en cuenta a la hora de calcular balances y estadísticas',
			'transaction.types.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Tipo de transacción', other: 'Tipos de transacción', ), 
			'transaction.types.income' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Ingreso', other: 'Ingresos', ), 
			'transaction.types.expense' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Gasto', other: 'Gastos', ), 
			'transaction.types.transfer' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Transferencia', other: 'Transferencias', ), 
			'attachments.view' => 'Ver adjunto',
			'attachments.remove' => 'Eliminar adjunto',
			'attachments.replace' => 'Reemplazar',
			'attachments.upload_from_gallery' => 'Subir desde galería',
			'attachments.upload_from_camera' => 'Tomar foto',
			'attachments.empty_state' => 'No hay adjuntos',
			'nitido_ai.voice_settings_title' => 'Entrada por voz',
			'nitido_ai.voice_settings_subtitle' => 'Dicta gastos y haz preguntas al asistente',
			'nitido_ai.voice_permission_title' => 'Acceso al micrófono',
			'nitido_ai.voice_permission_body' => 'NITIDO necesita el micrófono para transcribir lo que dictas y convertirlo en transacciones o preguntas. El audio no se guarda.',
			'nitido_ai.voice_permission_cta' => 'Entendido, seguir',
			'nitido_ai.voice_permission_denied_title' => 'Permiso de micrófono denegado',
			'nitido_ai.voice_permission_denied_body' => 'Para dictar o chatear con voz, habilita el permiso en los ajustes del sistema.',
			'nitido_ai.voice_permission_denied_snackbar' => 'Permiso de micrófono denegado',
			'nitido_ai.voice_permission_open_settings' => 'Abrir ajustes',
			'nitido_ai.voice_offline_hint' => 'Revisa tu conexión a internet para usar el dictado.',
			'nitido_ai.voice_stt_unavailable' => 'El reconocimiento de voz no está disponible en este dispositivo.',
			'nitido_ai.voice_empty_transcript' => 'No escuché nada, inténtalo de nuevo.',
			'nitido_ai.voice_fab_tooltip' => 'Dictar gasto',
			'nitido_ai.voice_listening_title' => 'Escuchando...',
			'nitido_ai.voice_listening_subtitle' => 'Dime el gasto en una frase.',
			'nitido_ai.voice_listening_hint' => 'Ej: "gasté 20 dolares en almuerzo"',
			'nitido_ai.voice_error_title' => 'Hubo un problema',
			'nitido_ai.voice_error_fallback' => 'Error de reconocimiento',
			'nitido_ai.voice_cancel' => 'Cancelar',
			'nitido_ai.voice_done' => 'Listo',
			'nitido_ai.voice_retry' => 'Reintentar',
			'nitido_ai.voice_processing' => 'Procesando...',
			'nitido_ai.voice_review_title' => 'Nueva transacción por voz',
			'nitido_ai.voice_review_tap_to_edit' => 'Toca para editar',
			'nitido_ai.voice_review_account_label' => 'Cuenta',
			'nitido_ai.voice_review_auto_countdown' => ({required Object seconds}) => 'Auto ${seconds}s',
			'nitido_ai.voice_review_save' => 'Guardar',
			'nitido_ai.voice_review_edit_more' => 'Editar más',
			'nitido_ai.voice_review_description_placeholder' => 'Descripción',
			'nitido_ai.voice_review_amount_placeholder' => 'Monto',
			'nitido_ai.voice_review_category_placeholder' => 'Categoría',
			'nitido_ai.voice_review_category_none' => 'Sin categoría',
			'nitido_ai.voice_review_date_placeholder' => 'Fecha',
			'nitido_ai.voice_review_date_today' => 'Hoy',
			'nitido_ai.voice_review_account_placeholder' => 'Selecciona cuenta',
			'nitido_ai.voice_review_description_hint' => '¿En qué fue...?',
			'nitido_ai.voice_save_success_auto' => 'Gasto guardado',
			'nitido_ai.voice_save_success_manual' => 'Listo, guardado.',
			'nitido_ai.voice_save_undo_label' => 'Deshacer',
			'nitido_ai.voice_save_undo_success' => 'Eliminado',
			'nitido_ai.voice_validation_amount_zero' => 'Agrega un monto mayor a 0 para continuar.',
			'nitido_ai.voice_validation_account_missing' => 'Selecciona una cuenta.',
			'nitido_ai.voice_validation_category_missing' => 'Selecciona una categoría.',
			'nitido_ai.voice_flow_no_proposal' => 'No pude extraer un gasto de lo que dijiste.',
			'nitido_ai.voice_flow_error_title' => 'No pude interpretar eso',
			'nitido_ai.voice_flow_gateway_unavailable_title' => 'Servicio de IA no disponible',
			'nitido_ai.voice_flow_gateway_unavailable' => 'El servicio de IA no está disponible. Inténtalo de nuevo en un momento.',
			'nitido_ai.chat_input_hint_default' => 'Pregunta sobre tus finanzas...',
			'nitido_ai.chat_input_hint_using_tools' => 'Consultando tus datos...',
			'nitido_ai.chat_error_generic' => 'No pude procesar tu pregunta, intenta de nuevo.',
			'nitido_ai.chat_error_loop_cap' => 'No pude completar la consulta.',
			'nitido_ai.chat_tool_create_transaction_expense' => 'Crear gasto',
			'nitido_ai.chat_tool_create_transaction_income' => 'Registrar ingreso',
			'nitido_ai.chat_tool_create_transfer' => 'Crear transferencia',
			'nitido_ai.chat_tool_review_subtitle' => 'Revisa los datos antes de confirmar.',
			'nitido_ai.chat_tool_cta_approve' => 'Aprobar y ejecutar',
			'nitido_ai.chat_tool_cta_cancel' => 'Cancelar',
			'nitido_ai.chat_tool_field_amount' => 'Monto',
			'nitido_ai.chat_tool_field_description' => 'Descripción',
			'nitido_ai.chat_tool_field_category' => 'Categoría',
			'nitido_ai.chat_tool_field_account' => 'Cuenta',
			'nitido_ai.chat_tool_field_date' => 'Fecha',
			'nitido_ai.chat_tool_field_from_account' => 'Desde',
			'nitido_ai.chat_tool_field_to_account' => 'Hacia',
			'nitido_ai.chat_tool_field_value_in_destiny' => 'Monto destino',
			'nitido_ai.chat_header' => 'Niti',
			'nitido_ai.chat_disabled' => 'El chat de IA está deshabilitado en configuración.',
			'nitido_ai.chat_welcome_message' => '¡Hola! Soy Niti 🎯, claridad total para tus finanzas. ¿En qué te ayudo hoy?',
			'nitido_ai.ai_error_missing_key' => 'El proveedor de IA activo no tiene API key. Agrégala en Ajustes > IA.',
			'nitido_ai.ai_error_wrong_key' => 'El proveedor de IA rechazó la API key: es inválida o no tiene permiso. Revísala en Ajustes > IA.',
			'nitido_ai.ai_error_quota' => 'Se agotó la cuota de tu proveedor de IA, o hubo demasiadas peticiones. Inténtalo más tarde.',
			'nitido_ai.ai_error_timeout' => 'El proveedor de IA tardó demasiado en responder. Inténtalo de nuevo.',
			'nitido_ai.ai_error_network' => 'Sin conexión. Revisa tu internet e inténtalo de nuevo.',
			'nitido_ai.ai_error_http' => ({required Object status}) => 'El proveedor de IA devolvió un error (HTTP ${status}).',
			'nitido_ai.chat_saved' => 'Lo que aprobaste ya está guardado.',
			'nitido_ai.chat_save_failed' => 'Algo no se pudo guardar. Revisa tus últimas transacciones antes de intentarlo de nuevo.',
			'nitido_ai.chat_card_no_rate' => 'Sin tasa: no está en el total',
			'nitido_ai.chat_tool_field_said_amount' => 'Dijiste',
			'nitido_ai.chat_tool_field_notes' => 'Notas',
			'nitido_ai.voice_review_converted' => ({required Object said, required Object currency, required Object amount}) => 'Dijiste ${said} y la cuenta es en ${currency}: se guardarán ${amount}.',
			'nitido_ai.voice_review_no_rate' => ({required Object said, required Object currency}) => 'Dijiste ${said} y no hay tasa para convertirlo a ${currency}. Agrega la tasa o elige una cuenta en la moneda que dijiste.',
			'nitido_ai.budget_prediction_pace' => ({required Object percent}) => 'A tu ritmo actual, usarás el ${percent}% del presupuesto.',
			'nitido_ai.budget_prediction_history' => ({required Object percent}) => 'Si sigues gastando como en los periodos anteriores, usarás el ${percent}% del presupuesto.',
			'nitido_ai.wizard_key_privacy' => 'Tu API key se guarda cifrada en tu dispositivo, y solo se envía al proveedor que elijas.',
			'nitido_ai.wizard_choose_features' => 'Elige qué activar. Puedes cambiarlo después en Ajustes.',
			'nitido_ai.wizard_feature_ai' => 'Usar la IA',
			'nitido_ai.wizard_feature_ai_hint' => ({required Object provider}) => 'Las funciones que actives envían a ${provider} los datos que necesitan. Incluye la voz y los recibos, que se pueden apagar en Ajustes.',
			'nitido_ai.wizard_feature_categorization' => 'Categorización automática',
			'nitido_ai.wizard_feature_categorization_hint' => 'Sugiere la categoría de lo que importas',
			'nitido_ai.wizard_feature_chat' => 'Chat de finanzas',
			'nitido_ai.wizard_feature_chat_hint' => 'Responde preguntas sobre tus cuentas y gastos',
			'nitido_ai.chat_tool_field_status' => 'Estado',
			'nitido_ai.chat_tool_pending' => 'Pendiente: no cambiará tu saldo hasta que la confirmes.',
			'nitido_ai.ai_error_insecure_address' => 'La dirección del servidor tiene que empezar por https://.',
			'transfer.display' => 'Transferencia',
			'transfer.transfers' => 'Transferencias',
			'transfer.transfer_to' => ({required Object account}) => 'Transferencia hacia ${account}',
			'transfer.create' => 'Nueva transferencia',
			'transfer.need_two_accounts_warning_header' => 'Ops!',
			'transfer.need_two_accounts_warning_message' => 'Se necesitan al menos dos cuentas para realizar esta acción. Si lo que necesitas es ajustar o editar el balance actual de esta cuenta pulsa el botón de editar',
			'transfer.form.from' => 'Cuenta origen',
			'transfer.form.to' => 'Cuenta destino',
			'transfer.form.received_amount' => 'Recibido',
			'transfer.form.value_in_destiny.title' => 'Cantidad transferida en destino',
			'transfer.form.value_in_destiny.required' => 'Indica cuánto dinero llega a la cuenta destino',
			'transfer.form.value_in_destiny.amount_short' => ({required Object amount}) => '${amount} a cuenta de destino',
			'recurrent_transactions.title' => 'Movimientos recurrentes',
			'recurrent_transactions.title_short' => 'Mov. recurrentes',
			'recurrent_transactions.empty' => 'Parece que no posees ninguna transacción recurrente. Crea una transacción que se repita mensual, anual o semanalmente y aparecerá aquí',
			'recurrent_transactions.total_expense_title' => 'Gasto total por periodo',
			'recurrent_transactions.total_expense_descr' => '* Sin las transferencias entre cuentas, y sin tener en cuenta la fecha de inicio y fin de cada recurrencia',
			'recurrent_transactions.details.title' => 'Transacción recurrente',
			'recurrent_transactions.details.descr' => 'A continuación se muestran próximos movimientos de esta transacción. Podrás aceptar el primero de ellos o saltar este movimiento',
			'recurrent_transactions.details.last_payment_info' => 'Este movimiento es el último de la regla recurrente, por lo que se eliminará esta regla de forma automática al confirmar esta acción',
			'recurrent_transactions.details.delete_header' => 'Eliminar transacción recurrente',
			'recurrent_transactions.details.delete_message' => 'Esta acción es irreversible y no afectará a transacciones que ya hayas confirmado/pagado',
			'recurrent_transactions.status.delayed_by' => ({required Object x}) => 'Atrasado por ${x}d',
			'recurrent_transactions.status.coming_in' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'En ${n} día', other: 'En ${n} días', ), 
			'recurrent_transactions.all' => 'Todos',
			'recurrent_transactions.total_income_title' => 'Ingreso total por periodo',
			'recurrent_transactions.total_balance_title' => 'Balance por periodo',
			'account.details' => 'Detalles de la cuenta',
			'account.date' => 'Fecha de apertura',
			'account.close_date' => 'Fecha de cierre',
			'account.reopen' => 'Reabrir cuenta',
			'account.reopen_short' => 'Reabrir',
			'account.reopen_descr' => '¿Seguro que quieres volver a abrir esta cuenta?',
			'account.balance' => 'Saldo de la cuenta',
			'account.n_transactions' => 'Número de transacciones',
			'account.add_money' => 'Añadir dinero',
			'account.withdraw_money' => 'Retirar dinero',
			'account.no_accounts' => 'No se han encontrado cuentas que mostrar aquí. Añade una cuenta pulsando el botón \'+\' de la parte inferior',
			'account.types.title' => 'Tipo de cuenta',
			'account.types.warning' => 'Una vez elegido el tipo de cuenta este no podrá cambiarse en un futuro',
			'account.types.normal' => 'Cuenta corriente',
			'account.types.normal_descr' => 'Útil para registrar tus finanzas del día a día. Es la cuenta más común, permite añadir gastos, ingresos...',
			'account.types.saving' => 'Cuenta de ahorros',
			'account.types.saving_descr' => 'Solo podrás añadir y retirar dinero de ella desde otras cuentas. Perfecta para empezar a ahorrar',
			'account.types.to_saving' => '¿Cambiarla a cuenta de ahorros?',
			'account.types.to_saving_descr' => 'Los movimientos que ya tiene se conservan. Ya no podrás elegirla al añadir un ingreso o un gasto a mano, y el Modo Oculto la esconderá.',
			'account.form.name' => 'Nombre de la cuenta',
			'account.form.name_placeholder' => 'Ej: Cuenta de ahorros',
			'account.form.notes' => 'Notas',
			'account.form.notes_placeholder' => 'Escribe algunas notas/descripciones sobre esta cuenta',
			'account.form.initial_balance' => 'Balance inicial',
			'account.form.current_balance' => 'Balance actual',
			'account.form.create' => 'Crear cuenta',
			'account.form.edit' => 'Editar cuenta',
			'account.form.currency_not_found_warn' => 'No posees información sobre tipos de cambio para esta divisa. Se usará 1.0 como tipo de cambio por defecto. Puedes modificar esto en los ajustes',
			'account.form.already_exists' => 'Ya existe otra cuenta con el mismo nombre. Por favor, escriba otro',
			'account.form.tr_before_opening_date' => 'Existen transacciones en esta cuenta con fecha anterior a la fecha de apertura',
			'account.form.iban' => 'IBAN',
			'account.form.swift' => 'SWIFT',
			'account.form.tracked_since' => 'Rastrear desde',
			'account.form.tracked_since_hint' => 'Opcional',
			'account.form.tracked_since_info' => 'Las transacciones anteriores a esta fecha aparecerán en el historial pero no afectarán el balance.',
			'account.form.tracked_since_validation_after_closing' => 'La fecha de seguimiento no puede ser posterior a la fecha de cierre de la cuenta.',
			'account.form.gone' => 'Esta cuenta ya no existe',
			'account.badge.pre_tracking' => 'Histórico',
			'account.badge.pre_tracking_tooltip' => 'No afecta el balance actual',
			'account.retroactive.preview_title' => 'Impacto en el balance',
			'account.retroactive.preview_message' => ({required Object current, required Object simulated}) => 'Balance actual: ${current} → Balance nuevo: ${simulated}',
			'account.retroactive.strong_confirm_hint' => 'Escribe CONFIRMAR para continuar',
			'account.retroactive.strong_confirm_mismatch' => 'El texto no coincide. Se canceló el cambio.',
			'account.retroactive.accept' => 'Aceptar',
			'account.retroactive.cancel' => 'Cancelar',
			'account.retroactive.new_visible_rows' => ({required Object n}) => '${n} movimientos empezarán a contar para el balance.',
			'account.delete.warning_header' => '¿Eliminar cuenta?',
			'account.delete.warning_text' => 'Esta acción borrara esta cuenta y todas sus transacciones. No podrás volver a recuperar esta información tras el borrado.',
			'account.delete.success' => 'Cuenta eliminada correctamente',
			'account.close.title' => 'Cerrar cuenta',
			'account.close.title_short' => 'Cerrar',
			'account.close.warn' => 'Esta cuenta ya no aparecerá en ciertos listados y no podrá crear transacciones en ella con fecha posterior a la especificada debajo. Esta acción no afecta a ninguna transacción ni balance, y además, podrás volver a abrir esta cuenta cuando quieras',
			'account.close.should_have_zero_balance' => 'Debes tener un saldo actual en la cuenta de 0 para poder cerrarla. Edita esta cuenta antes de continuar',
			'account.close.should_have_no_transactions' => 'Esta cuenta posee transacciones posteriores a la fecha de cierre especificada. Borralas o edita la fecha de cierre de la cuenta antes de continuar',
			'account.close.success' => 'Cuenta cerrada exitosamente',
			'account.close.unarchive_succes' => 'Cuenta re-abierta exitosamente',
			'account.select.one' => 'Selecciona una cuenta',
			'account.select.all' => 'Todas las cuentas',
			'account.select.multiple' => 'Selecciona cuentas',
			'account.balance_correction.binance_title' => 'Ajustar al saldo de Binance',
			'account.balance_correction.binance_body' => 'El saldo de hoy de tu cuenta Binance será el que dice Binance, guardado como una corrección de saldo. Los saldos anteriores y tus movimientos no cambian.',
			'account.balance_correction.binance_confirm' => 'Ajustar',
			'account.balance_correction.binance_done' => 'Saldo de Binance ajustado',
			'account.balance_correction.binance_failed' => 'No se pudo ajustar. Revisa la conexión y que tengas una cuenta llamada Binance en USD.',
			'account.balance_correction.title' => 'Corregir saldo',
			'account.balance_correction.app_balance' => 'Saldo en la app',
			'account.balance_correction.real_balance' => 'Saldo real ahora',
			'account.balance_correction.difference' => 'Diferencia',
			'account.balance_correction.info' => 'Todo lo anterior a este momento queda incluido: confirmarlo después no cambiará el saldo.',
			'account.balance_correction.pending' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Esta cuenta tiene ${n} movimiento por confirmar.', other: 'Esta cuenta tiene ${n} movimientos por confirmar.', ), 
			'account.balance_correction.saved' => 'Saldo corregido',
			'account.balance_correction.followed' => 'El saldo de esta cuenta lo sigue Binance.',
			'account.balance_correction.update_from_binance' => 'Actualizar desde Binance',
			'account.balance_correction.last' => 'Última corrección de saldo',
			'account.balance_correction.remove' => 'Quitar la corrección',
			'account.balance_correction.remove_descr' => 'El saldo volverá a calcularse sin ella, con lo que hay anotado en la app.',
			'account.balance_correction.currency_locked' => 'Una cuenta con saldos corregidos no puede cambiar de moneda. Quita antes las correcciones.',
			'account.balance_correction.opening_after' => 'La fecha de apertura no puede ser posterior a una corrección de saldo.',
			'account.balance_correction.closing_before' => 'La fecha de cierre no puede ser anterior a la última corrección de saldo.',
			'account.balance_correction.included' => ({required Object accounts}) => 'Ya está incluido en el saldo corregido de ${accounts}: no lo cambiará.',
			'account.balance_correction.batch_included' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} no cambia el saldo: ya está incluido en el que corregiste.', other: '${n} no cambian el saldo: ya están incluidos en el que corregiste.', ), 
			'account.balance_correction.accept_today' => 'Este pago vencía antes de que corrigieras el saldo. Si ya lo habías pagado, está incluido: acéptalo con su fecha prevista, porque con la de hoy se contaría dos veces.',
			'currencies.currency_converter' => 'Conversor de divisas',
			'currencies.currency' => 'Divisa',
			'currencies.currency_settings' => 'Configuración de la divisa',
			'currencies.currency_manager' => 'Administrador de divisas',
			'currencies.currency_manager_descr' => 'Configura tu divisa y sus tipos de cambio con otras',
			'currencies.preferred_currency' => 'Divisa predeterminada/base',
			'currencies.tap_to_change_preferred_currency' => 'Toca para cambiar',
			'currencies.change_preferred_currency_title' => 'Cambiar divisa predeterminada',
			'currencies.change_preferred_currency_msg' => 'Todas las estadísticas y presupuestos se mostrarán en esta divisa a partir de ahora. Las cuentas y transacciones mantendrán la divisa que tenían. ¿Deseas continuar?',
			'currencies.exchange_rate_form.equal_to_preferred_warn' => 'La divisa seleccionada no puede ser la misma que la divisa predeterminada',
			'currencies.exchange_rate_form.override_existing_warn' => 'Ya existe un tipo de cambio para esta moneda en esta fecha. Si continúas se sobrescribirá el anterior.',
			'currencies.exchange_rate_form.specify_a_currency' => 'Por favor, especifica una divisa',
			'currencies.exchange_rate_form.last_known' => ({required Object rate}) => 'Última tasa: ${rate}',
			'currencies.exchange_rate_form.unusual_rate_warn' => ({required Object rate}) => 'Es muy distinta de la última tasa (${rate}). Comprueba que no esté al revés',
			'currencies.exchange_rate_form.swap_currencies' => 'Escribirla al revés',
			'currencies.exchange_rate_form.missing_base_rate' => ({required Object currency}) => 'Añade primero cuánto vale 1 USD en ${currency}',
			'currencies.exchange_rate_form.add' => 'Añadir tipo de cambio',
			'currencies.exchange_rate_form.add_success' => 'Tipo de cambio añadido correctamente',
			'currencies.exchange_rate_form.edit' => 'Editar tipo de cambio',
			'currencies.exchange_rate_form.edit_success' => 'Tipo de cambio editado correctamente',
			'currencies.exchange_rate_form.remove_all' => 'Eliminar todos los tipos de cambio',
			'currencies.exchange_rate_form.remove_all_warning' => 'Esta acción es irreversible y eliminará todos los tipos de cambio de esta moneda.',
			'currencies.exchange_rate_refresh.title' => 'Actualizar tasas',
			'currencies.exchange_rate_refresh.descr' => 'Oficial y paralela del bolívar, y las de tus otras divisas',
			'currencies.exchange_rate_refresh.updating' => 'Actualizando tasas…',
			'currencies.exchange_rate_refresh.success' => 'Tasas actualizadas',
			'currencies.exchange_rate_refresh.partial' => ({required Object currencies}) => 'No se pudieron actualizar todas las tasas de ${currencies}',
			'currencies.exchange_rate_refresh.error' => 'No se pudieron actualizar las tasas. Revisa tu conexión',
			'currencies.exchange_rate_refresh.unavailable' => ({required Object currencies}) => 'No hay tasa automática para ${currencies}. Añádela a mano',
			'currencies.types.display' => 'Tipo de moneda',
			'currencies.types.fiat' => 'FIAT',
			'currencies.types.crypto' => 'Criptomoneda',
			'currencies.types.other' => 'Otro',
			'currencies.currency_form.name' => 'Nombre a mostrar',
			'currencies.currency_form.code' => 'Código de la divisa',
			'currencies.currency_form.symbol' => 'Símbolo',
			'currencies.currency_form.decimal_digits' => 'Dígitos decimales',
			'currencies.currency_form.create' => 'Crear divisa',
			'currencies.currency_form.create_success' => 'Divisa creada exitosamente',
			'currencies.currency_form.edit' => 'Editar divisa',
			'currencies.currency_form.edit_success' => 'Divisa editada correctamente',
			'currencies.currency_form.delete' => 'Eliminar moneda',
			'currencies.currency_form.delete_success' => 'Moneda eliminada exitosamente',
			'currencies.currency_form.already_exists' => 'Ya existe una divisa con este código. Quizás quieras editarlo',
			'currencies.currency_form.delete_warning' => 'También se borrarán sus tasas de cambio. Esta acción es irreversible.',
			'currencies.currency_form.in_use' => 'Esta moneda está en uso',
			'currencies.currency_form.in_use_descr' => 'Si se eliminara, también se perdería todo lo que la usa. Cambia antes la moneda de tus cuentas y deudas, o elimínalas.',
			'currencies.currency_form.in_use_accounts' => ({required Object names}) => 'Cuentas: ${names}',
			'currencies.currency_form.in_use_debts' => ({required Object names}) => 'Deudas: ${names}',
			'currencies.currency_form.in_use_display' => 'Además, es una de las monedas en las que la app muestra tus totales.',
			'currencies.delete_all_success' => 'Tipos de cambio borrados con exito',
			'currencies.historical' => 'Histórico de tasas',
			'currencies.historical_empty' => 'No se encontraron tipos de cambio históricos para esta divisa',
			'currencies.exchange_rate' => 'Tipo de cambio',
			'currencies.exchange_rates' => 'Tipos de cambio',
			'currencies.exchange_rate_not_available' => 'Tasa no disponible',
			'currencies.min_exchange_rate' => 'Tipo de cambio mínimo',
			'currencies.max_exchange_rate' => 'Tipo de cambio máximo',
			'currencies.empty' => 'Añade tipos de cambio aqui para que en caso de tener cuentas en otras divisas distintas a tu divisa base nuestros gráficos sean mas exactos',
			'currencies.select_a_currency' => 'Selecciona una divisa',
			'currencies.search' => 'Busca por nombre o por código de la divisa',
			'currencies.missing_rates_hint' => ({required Object currencies}) => 'Sin tasa de cambio para ${currencies}: ese dinero no está en el total. Toca para añadirla',
			'currencies.missing_rate' => ({required Object currencies}) => 'No hay tasa de cambio para: ${currencies}',
			'currencies.average_short' => 'Prom.',
			'currencies.mode.title' => 'Modo de moneda',
			'currencies.mode.descr' => 'Cambia cómo se muestran los totales en el dashboard. Tus cuentas y transacciones no se modifican.',
			'currencies.mode.single_usd' => 'Solo USD',
			'currencies.mode.single_usd_descr' => 'Totales en USD.',
			'currencies.mode.single_bs' => 'Solo Bs',
			'currencies.mode.single_bs_descr' => 'Totales en Bs.',
			'currencies.mode.single_currency' => ({required Object currency}) => 'Solo ${currency}',
			'currencies.mode.single_other' => 'Solo otra moneda',
			'currencies.mode.single_other_current' => ({required Object currency}) => 'Moneda actual: ${currency}. Toca para cambiar.',
			'currencies.mode.single_other_descr' => 'Elige cualquier moneda del catálogo.',
			'currencies.mode.dual' => 'Dual',
			'currencies.mode.dual_descr' => 'Dos monedas a la vez. Por defecto USD/Bs.',
			'currencies.mode.dual_pair' => ({required Object primary, required Object secondary}) => 'Dual (${primary} / ${secondary})',
			'currencies.mode.pair' => 'Monedas del par',
			'currencies.mode.primary' => 'Principal',
			'currencies.mode.secondary' => 'Secundaria',
			'currencies.mode.updated_usd' => 'Modo actualizado: Solo USD.',
			'currencies.mode.updated_bs' => 'Modo actualizado: Solo Bs.',
			'currencies.mode.updated_other' => 'Modo actualizado: una sola moneda.',
			'currencies.mode.updated_dual' => 'Modo actualizado: Dual.',
			'tags.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Etiqueta', other: 'Etiquetas', ), 
			'tags.form.name' => 'Nombre de la etiqueta',
			'tags.form.description' => 'Descripción',
			'tags.select.title' => 'Selecciona etiquetas',
			'tags.select.all' => 'Todas las etiquetas',
			'tags.empty_list' => 'No has creado ninguna etiqueta aun. Las etiquetas y las categorías son una gran forma de categorizar tus movimientos',
			'tags.without_tags' => 'Sin etiquetas',
			'tags.add' => 'Añadir etiqueta',
			'tags.create' => 'Crear etiqueta',
			'tags.create_success' => 'Etiqueta creada correctamente',
			'tags.already_exists' => 'El nombre de esta etiqueta ya existe. Puede que quieras editarla',
			'tags.edit' => 'Editar etiqueta',
			'tags.edit_success' => 'Etiqueta editada correctamente',
			'tags.delete_success' => 'Categoría eliminada correctamente',
			'tags.delete_warning_header' => '¿Eliminar etiqueta?',
			'tags.delete_warning_message' => 'Esta acción no borrará las transacciones que poseen esta etiqueta.',
			'categories.unknown' => 'Categoría desconocida',
			'categories.create' => 'Crear categoría',
			'categories.create_success' => 'Categoría creada correctamente',
			'categories.new_category' => 'Nueva categoría',
			'categories.already_exists' => 'El nombre de esta categoría ya existe. Puede que quieras editarla',
			'categories.edit' => 'Editar categoría',
			'categories.edit_success' => 'Categoría editada correctamente',
			'categories.name' => 'Nombre de la categoría',
			'categories.type' => 'Tipo de categoría',
			'categories.both_types' => 'Ambos tipos',
			'categories.subcategories' => 'Subcategorías',
			'categories.subcategories_add' => 'Añadir subcategoría',
			'categories.make_parent' => 'Convertir en categoría',
			'categories.make_child' => 'Convertir en subcategoría',
			'categories.make_child_warning1' => ({required Object destiny}) => 'Esta categoría y sus subcategorías pasarán a ser subcategorías de <b>${destiny}</b>.',
			'categories.make_child_warning2' => ({required Object x, required Object destiny}) => 'Sus transacciones <b>(${x})</b> pasarán a las nuevas subcategorías creadas dentro de la categoría <b>${destiny}</b>.',
			'categories.make_child_success' => 'Subcategorías creadas con exito',
			'categories.merge' => 'Fusionar con otra categoría',
			'categories.merge_warning1' => ({required Object x, required Object from, required Object destiny}) => 'Todas las transacciones (${x}) asocidadas con la categoría <b>${from}</b> serán movidas a la categoría <b>${destiny}</b>.',
			'categories.merge_warning2' => ({required Object from}) => 'La categoría <b>${from}</b> será eliminada de forma irreversible.',
			'categories.merge_success' => 'Categoría fusionada correctamente',
			'categories.delete_success' => 'Categoría eliminada correctamente',
			'categories.delete_warning_header' => '¿Eliminar categoría?',
			'categories.delete_warning_message' => ({required Object x}) => 'Esta acción borrará de forma irreversible todas las transacciones <b>(${x})</b> relativas a esta categoría.',
			'categories.select.title' => 'Selecciona categorías',
			'categories.select.select_one' => 'Selecciona una categoría',
			'categories.select.select_subcategory' => 'Elige una subcategoría',
			'categories.select.without_subcategory' => 'Sin subcategoría',
			'categories.select.all' => 'Todas las categorías',
			'categories.select.all_short' => 'Todas',
			'categories.merge_subcategories' => ({required Object destiny}) => 'Sus subcategorías se conservarán, dentro de <b>${destiny}</b>.',
			'budgets.title' => 'Presupuestos',
			'budgets.status' => 'Estado del presupuesto',
			'budgets.repeated' => 'Periódicos',
			'budgets.one_time' => 'Una vez',
			'budgets.actives' => 'Activos',
			'budgets.from_budgeted' => 'De un total de ',
			'budgets.days_left' => 'días restantes',
			'budgets.days_to_start' => 'días para empezar',
			'budgets.since_expiration' => 'días desde su expiración',
			'budgets.no_budgets' => 'Parece que no hay presupuestos que mostrar en esta sección. Empieza creando un presupuesto pulsando el botón inferior',
			'budgets.delete' => 'Eliminar presupuesto',
			'budgets.delete_warning' => 'Esta acción es irreversible. Categorías y transacciones referentes a este presupuesto no serán eliminados',
			'budgets.form.title' => 'Nuevo presupuesto',
			'budgets.form.name' => 'Nombre',
			'budgets.form.value' => 'Límite',
			'budgets.form.create' => 'Crear presupuesto',
			'budgets.form.create_success' => 'Presupuesto creado correctamente',
			'budgets.form.edit' => 'Editar presupuesto',
			'budgets.form.edit_success' => 'Presupuesto editado correctamente',
			'budgets.form.negative_warn' => 'El límite de un presupuesto no puede ser negativo',
			'budgets.details.title' => 'Detalles del presupuesto',
			'budgets.details.statistics' => 'Estadísticas',
			'budgets.details.budget_value' => 'Presupuestado',
			'budgets.details.expend_evolution' => 'Evolución del gasto',
			'budgets.details.no_transactions' => 'Parece que no has realizado ningún gasto relativo a este presupuesto',
			'budgets.target_timeline_statuses.active' => 'Presupuesto activo',
			'budgets.target_timeline_statuses.past' => 'Presupuesto finalizado',
			'budgets.target_timeline_statuses.future' => 'Presupuesto futuro',
			'budgets.progress.labels.active_on_track' => 'Vas bien',
			'budgets.progress.labels.active_overspending' => 'Gastando de más',
			'budgets.progress.labels.active_indeterminate' => 'Activo',
			'budgets.progress.labels.success' => 'Objetivo cumplido',
			'budgets.progress.labels.fail' => 'Presupuesto excedido',
			'budgets.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => 'Puedes gastar ${dailyAmount} al día para cumplir con el presupuesto. Días restantes: ${remainingDays}',
			'budgets.progress.description.active_overspending' => ({required Object dailyAmount, required Object remainingDays}) => 'Para volver al camino correcto, deberías limitar tu gasto a ${dailyAmount} al día. Días restantes: ${remainingDays}',
			'budgets.progress.description.active_indeterminate' => ({required Object amount}) => 'Te queda ${amount} para gastar.',
			'budgets.progress.description.active_exceeded' => ({required Object amount}) => 'Ya has excedido el límite de tu presupuesto por ${amount}. Si no encuentras ningún ingreso para este presupuesto, deberías dejar de gastar durante el resto de su periodo',
			'budgets.progress.description.success' => '¡Buen trabajo! Este presupuesto ha finalizado con éxito. Sigue creando presupuestos para gestionar tus gastos',
			'budgets.progress.description.fail' => ({required Object amount}) => 'Has excedido el presupuesto por ${amount}. ¡Intenta tener más cuidado la próxima vez!',
			'budgets.starts_in_days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} día para empezar', other: '${n} días para empezar', ), 
			'budgets.expired_days_ago' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} día desde su expiración', other: '${n} días desde su expiración', ), 
			'goals.title' => 'Objetivos',
			'goals.status' => 'Estado del objetivo',
			'goals.type.display' => 'Tipo de objetivo',
			'goals.type.income.title' => 'Objetivo de ahorro',
			'goals.type.income.descr' => 'Ideal para ahorrar dinero. Tienes éxito cuando el saldo supera tu objetivo. Si eliges cuentas, también cuentan sus transferencias y gastos; si filtras por categoría, solo los ingresos.',
			'goals.type.expense.title' => 'Objetivo de gasto',
			'goals.type.expense.descr' => 'Sigue cuánto gastas y apunta a alcanzar una cantidad objetivo. Funciona bien para donaciones, caridad, gastos de ocio...',
			'goals.empty_title' => 'No se encontraron objetivos',
			'goals.empty_description' => '¡Crea un nuevo objetivo para empezar a seguir tus ahorros!',
			'goals.delete' => 'Borrar objetivo',
			'goals.delete_warning' => 'Esta acción es irreversible. Categorías y transacciones referentes a este objetivo no serán eliminados',
			'goals.form.new_title' => 'Nuevo objetivo',
			'goals.form.edit_title' => 'Editar objetivo',
			'goals.form.target_amount' => 'Cantidad objetivo',
			'goals.form.initial_amount' => 'Cantidad inicial',
			'goals.form.name' => 'Nombre',
			'goals.form.name_hint' => 'Mi objetivo de ahorro',
			'goals.form.create_success' => 'Objetivo creado correctamente',
			'goals.form.edit_success' => 'Objetivo editado correctamente',
			'goals.form.negative_warn' => 'La cantidad del objetivo no puede ser negativa',
			'goals.details.title' => 'Detalles del objetivo',
			'goals.details.statistics' => 'Estadísticas',
			'goals.details.goal_value' => 'Objetivo',
			'goals.details.evolution' => 'Evolución',
			'goals.details.no_transactions' => 'Parece que no has realizado movimientos relacionados con este objetivo',
			'goals.target_timeline_statuses.active' => 'Objetivo activo',
			'goals.target_timeline_statuses.past' => 'Objetivo finalizado',
			'goals.target_timeline_statuses.future' => 'Objetivo futuro',
			'goals.progress.labels.active_on_track' => 'En camino',
			'goals.progress.labels.active_behind_schedule' => 'Por detrás',
			'goals.progress.labels.active_indeterminate' => 'Activo',
			'goals.progress.labels.success' => 'Objetivo alcanzado',
			'goals.progress.labels.fail' => 'Objetivo fallido',
			'goals.progress.description.active_on_track' => ({required Object dailyAmount, required Object remainingDays}) => '¡Vas por buen camino! Tienes que ahorrar ${dailyAmount} al día. Días restantes: ${remainingDays}',
			'goals.progress.description.active_behind_schedule' => ({required Object dailyAmount, required Object remainingDays}) => 'Vas con retraso. Tienes que ahorrar ${dailyAmount} al día para alcanzar tu objetivo. Días restantes: ${remainingDays}',
			'goals.progress.description.active_indeterminate' => ({required Object amount}) => 'Necesitas ${amount} más para alcanzar tu objetivo.',
			'goals.progress.description.success' => '¡Felicidades! Has alcanzado tu objetivo.',
			'goals.progress.description.fail' => ({required Object amount}) => 'No has alcanzado tu objetivo por ${amount}.',
			'debts.display' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Deuda', other: 'Deudas', ), 
			'debts.form.name' => 'Nombre de la deuda',
			'debts.form.initial_amount' => 'Monto inicial',
			'debts.form.total_amount' => 'Monto total',
			'debts.form.step_initial_value' => 'Valor inicial',
			'debts.form.step_details' => 'Detalles',
			'debts.form.from_transaction.title' => 'De una transacción',
			'debts.form.from_transaction.tap_to_select' => 'Toque para seleccionar una transacción',
			'debts.form.from_amount.title' => 'A partir de un importe inicial',
			'debts.form.from_amount.description' => 'Este importe no se tendrá en cuenta a efectos estadísticos como gasto/ingreso. Se utilizará para calcular saldos y patrimonio neto.',
			'debts.direction.lent' => 'Presté',
			'debts.direction.borrowed' => 'Me prestaron',
			'debts.status.active' => 'Activas',
			'debts.status.close' => 'Cerradas',
			'debts.details.collected_amount' => 'Monto cobrado',
			'debts.details.remaining' => 'Restante',
			'debts.details.no_deadline' => 'Sin fecha límite',
			'debts.details.in_days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'En ${n} día', other: 'En ${n} días', ), 
			'debts.details.due_today' => 'Vencimiento hoy',
			'debts.details.days_ago' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Hace ${n} día', other: 'Hace ${n} días', ), 
			'debts.details.overdue_by' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Vencido por ${n} día', other: 'Vencido por ${n} días', ), 
			'debts.details.per_day' => '/ día',
			'debts.details.no_transactions' => 'No se encontraron transacciones para esta deuda',
			'debts.empty.no_debts_active' => 'No se encontraron deudas activas. Comience creando una nueva deuda haciendo clic en el botón de abajo',
			'debts.empty.no_debts_closed' => 'No se encontraron deudas cerradas. Una deuda se cierra cuando has cobrado todo el dinero de ella o has pagado todo el dinero que debías.',
			'debts.actions.edit.title' => 'Editar deuda',
			'debts.actions.edit.success' => 'Deuda editada exitosamente',
			'debts.actions.delete.warning_header' => '¿Eliminar esta deuda?',
			'debts.actions.delete.warning_text' => 'Esta acción no se puede deshacer. Las transacciones vinculadas no se eliminarán pero ya no estarán asociadas con esta deuda.',
			'debts.actions.add_register.title' => 'Agregar movimiento',
			'debts.actions.add_register.success' => 'Movimiento agregado exitosamente',
			'debts.actions.add_register.fab_label' => 'Añadir registro',
			'debts.actions.add_register.modal_title' => 'Añadir registro a esta deuda',
			'debts.actions.add_register.modal_subtitle' => 'Elija una de las siguientes opciones para vincular una transacción a esta deuda',
			'debts.actions.link_transaction.title' => 'Vincular transacción existente',
			'debts.actions.link_transaction.description' => 'Elija un registro existente para vincularlo a esta deuda',
			'debts.actions.link_transaction.success' => 'Transacción vinculada a deuda',
			'debts.actions.link_transaction.creating' => ({required Object name}) => 'Estás creando una transacción vinculada a la deuda ${name}',
			'debts.actions.unlink_transaction.title' => 'Desvincular de la deuda',
			'debts.actions.unlink_transaction.warning_text' => 'Esta transacción ya no estará asociada a esta deuda.',
			'debts.actions.unlink_transaction.success' => 'Transacción desvinculada de la deuda',
			'debts.actions.new_transaction.title' => 'Agregar nueva transacción',
			'debts.actions.new_transaction.description' => 'Agregue o reduzca manualmente la deuda creando una nueva transacción vinculada a esta deuda',
			'debts.actions.create.title' => 'Crear deuda',
			'debts.actions.create.success' => 'Deuda creada exitosamente',
			'target_timeline_statuses.active' => 'Activo',
			'target_timeline_statuses.past' => 'Finalizado',
			'target_timeline_statuses.future' => 'Futuro',
			'backup.no_file_selected' => 'Ningún archivo seleccionado',
			'backup.no_directory_selected' => 'Ningún directorio seleccionado',
			'backup.export.title' => 'Exportar datos',
			'backup.export.title_short' => 'Exportar',
			'backup.export.type_of_export' => 'Tipo de exportación',
			'backup.export.other_options' => 'Opciones',
			'backup.export.all' => 'Respaldo total',
			'backup.export.all_descr' => 'Exporta todos tus datos (cuentas, transacciones, presupuestos, ajustes, fotos de recibos...). Impórtalos de nuevo en cualquier momento para no perder nada.',
			'backup.export.transactions' => 'Respaldo de transacciones',
			'backup.export.transactions_descr' => 'Exporta tus transacciones en CSV para que puedas analizarlas mas facilmente en otros programas o aplicaciones.',
			'backup.export.transactions_to_export' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '1 transacción para exportar', other: '${n} transacciones para exportar', ), 
			'backup.export.description' => 'Exporta tus datos en diferentes formatos',
			'backup.export.send_file' => 'Enviar archivo',
			'backup.export.see_folder' => 'Ver carpeta',
			'backup.export.success' => ({required Object x}) => 'Archivo guardado correctamente en ${x}',
			'backup.export.save_failed' => 'No se pudo guardar en esa carpeta. Puedes compartirlo para guardarlo en otro sitio.',
			'backup.export.error' => 'Error al descargar el archivo. Por favor contacte con el desarrollador via ramsesdb.dev@gmail.com',
			'backup.export.dialog_title' => 'Guardar/Enviar archivo',
			'backup.import.title' => 'Importar tus datos',
			'backup.import.title_short' => 'Importar',
			'backup.import.restore_backup' => 'Restaurar copia de seguridad',
			'backup.import.restore_backup_descr' => 'Importa una base de datos anteriormente guardada desde NITIDO. Esta acción remplazará cualquier dato actual de la aplicación por los nuevos datos',
			'backup.import.restore_backup_warn_description' => 'Al importar una nueva base de datos, perderas toda la información actualmente guardada en la app. Se recomienda hacer una copia de seguridad antes de continuar. No subas aquí ningún fichero cuyo origen no conozcas, sube solo ficheros que hayas descargado previamente desde NITIDO',
			'backup.import.restore_backup_warn_title' => 'Sobreescribir todos los datos',
			'backup.import.select_other_file' => 'Selecciona otro fichero',
			'backup.import.tap_to_select_file' => 'Pulsa para seleccionar un archivo',
			'backup.import.manual_import.title' => 'Importación manual',
			'backup.import.manual_import.descr' => 'Importa transacciones desde un fichero .csv de forma manual',
			'backup.import.manual_import.default_account' => 'Cuenta por defecto',
			'backup.import.manual_import.remove_default_account' => 'Eliminar cuenta por defecto',
			'backup.import.manual_import.default_category' => 'Categoría por defecto',
			'backup.import.manual_import.select_a_column' => 'Selecciona una columna del .csv',
			_ => null,
		} ?? switch (path) {
			'backup.import.manual_import.steps.0' => 'Selecciona tu fichero',
			'backup.import.manual_import.steps.1' => 'Columna para la cantidad',
			'backup.import.manual_import.steps.2' => 'Columna para la cuenta',
			'backup.import.manual_import.steps.3' => 'Columna para la categoría',
			'backup.import.manual_import.steps.4' => 'Columna para la fecha',
			'backup.import.manual_import.steps.5' => 'Otras columnas',
			'backup.import.manual_import.steps_descr.0' => 'Selecciona un fichero .csv de tu dispositivo. Asegurate de que este tenga una primera fila que describa el nombre de cada columna',
			'backup.import.manual_import.steps_descr.1' => 'Selecciona la columna donde se especifica el valor de cada transacción. Usa valores negativos para los gastos y positivos para los ingresos.',
			'backup.import.manual_import.steps_descr.2' => 'Selecciona la columna donde se especifica la cuenta a la que pertenece cada transacción. Podrás también seleccionar una cuenta por defecto en el caso de que no encontremos la cuenta que desea. Si no se especifica una cuenta por defecto, crearemos una con el mismo nombre',
			'backup.import.manual_import.steps_descr.3' => 'Especifica la columna donde se encuentra el nombre de la categoría de la transacción. Debes especificar una categoría por defecto para que asignemos esta categoría a las transacciones, en caso de que la categoría no se pueda encontrar',
			'backup.import.manual_import.steps_descr.4' => 'Selecciona la columna donde se especifica la fecha de cada transacción. En caso de no especificarse, se crearan transacciones con la fecha actual',
			'backup.import.manual_import.steps_descr.5' => 'Especifica las columnas para otros atributos optativos de las transacciones',
			'backup.import.manual_import.success' => ({required Object x}) => 'Se han importado correctamente ${x} transacciones',
			'backup.import.manual_import.currency_column' => 'Columna para la moneda',
			'backup.import.manual_import.currency_column_none' => 'Si no eliges ninguna, los montos están en la moneda de cada cuenta',
			'backup.import.manual_import.decimal_separator' => 'Separador decimal',
			'backup.import.manual_import.decimal_separator_point' => 'Punto (1,234.56)',
			'backup.import.manual_import.decimal_separator_comma' => 'Coma (1.234,56)',
			'backup.import.manual_import.decimal_separator_ask' => ({required Object x}) => 'No podemos saber si montos como ${x} tienen decimales. Elígelo antes de continuar.',
			'backup.import.manual_import.date_format' => 'Formato de la fecha',
			'backup.import.manual_import.note_column' => 'Columna para la nota',
			'backup.import.manual_import.title_column' => 'Columna para el título',
			'backup.import.manual_import.skipped_duplicates' => ({required Object x}) => '${x} ya estaban en la app y se omitieron.',
			'backup.import.manual_import.skipped_transfers' => ({required Object x}) => 'Se omitieron ${x} filas de transferencias porque falta la otra cuenta.',
			'backup.import.manual_import.errors.empty' => 'El archivo no tiene filas para importar',
			'backup.import.manual_import.errors.amount' => ({required Object row, required Object x}) => 'Fila ${row}: "${x}" no es un monto válido',
			'backup.import.manual_import.errors.date' => ({required Object row, required Object x, required Object format}) => 'Fila ${row}: "${x}" no es una fecha con el formato ${format}',
			'backup.import.manual_import.errors.currency' => ({required Object row, required Object x}) => 'Fila ${row}: la moneda "${x}" no existe',
			'backup.import.manual_import.errors.currency_mismatch' => ({required Object row, required Object x, required Object account, required Object y}) => 'Fila ${row}: el monto está en ${x}, pero la cuenta "${account}" está en ${y}',
			'backup.import.manual_import.errors.nothing_saved' => 'No se importó nada',
			'backup.import.manual_import.errors.columns' => ({required Object row}) => 'La fila ${row} tiene más columnas que la primera. Si los montos llevan comas (1,234.56), deben ir entre comillas o el archivo debe usar otro separador.',
			'backup.import.manual_import.possible_duplicates.title' => 'Posibles movimientos repetidos',
			'backup.import.manual_import.possible_duplicates.descr' => ({required Object x}) => '${x} movimientos del archivo tienen el mismo día, cuenta y monto que otros que ya tienes, y el archivo no trae una descripción para distinguirlos. ¿Qué quieres hacer con ellos?',
			'backup.import.manual_import.possible_duplicates.skip' => 'Omitirlos',
			'backup.import.manual_import.possible_duplicates.import_all' => 'Importarlos',
			'backup.import.manual_import.more_rows' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '+${n} fila', other: '+${n} filas', ), 
			'backup.import.success' => 'Importación realizada con exito',
			'backup.import.error' => 'Error al importar el archivo. Por favor contacte con el desarrollador via ramsesdb.dev@gmail.com',
			'backup.import.cancelled' => 'La importación fue cancelada por el usuario',
			'backup.import.invalid_file' => 'Este archivo no es una copia de Nitido o está dañado. Tus datos no han cambiado.',
			'backup.import.newer_version' => 'Esta copia se hizo con una versión más nueva de Nitido. Actualiza la app e inténtalo de nuevo. Tus datos no han cambiado.',
			'backup.import.undo_restore' => 'Deshacer la última restauración',
			'backup.import.undo_restore_descr' => 'Vuelve a los datos que tenías antes de restaurar una copia',
			'backup.import.undo_restore_warn' => 'Los datos actuales se reemplazarán por los que tenías antes de la última restauración. Esto también se puede deshacer.',
			'backup.import.recover_failed_restore' => 'Recuperar los datos de una restauración fallida',
			'backup.import.recover_failed_restore_descr' => 'Vuelve a lo que tenías antes de una restauración que falló',
			'backup.import.recover_failed_restore_warn' => 'Los datos actuales se reemplazarán por los que tenías antes de la restauración que falló. Esto también se puede deshacer.',
			'backup.import.incomplete_title' => 'Puede faltar lo último',
			'backup.import.incomplete_message' => 'Este archivo puede venir de una versión anterior de Nitido, que a veces dejaba fuera lo último que habías anotado. Si todavía tienes esos datos en otro teléfono, actualiza la app allí y haz una copia nueva. Si restauras este, revisa tus movimientos: puedes volver atrás con "Deshacer la última restauración".',
			'backup.import.copy_failed' => 'No pudimos guardar una copia de tus datos actuales, así que no se restauró nada. Revisa el espacio libre del teléfono e inténtalo de nuevo.',
			'backup.import.hidden_mode_lost' => 'Esta copia tenía activado el modo oculto, pero su PIN no se guarda en ella. Ahora está desactivado, así que las cuentas ocultas se pueden ver.',
			'backup.import.rollback_failed' => 'No se pudo restaurar la copia ni dejar tus datos como estaban. Se guardó una copia de ellos: usa "Deshacer la última restauración" para recuperarlos.',
			'backup.import.storage_failed' => 'Nitido no pudo leer o escribir en tu teléfono, así que no se restauró nada. Revisa el espacio libre y vuelve a intentarlo.',
			'backup.import.sync_on_again' => 'La sincronización con la nube se volvió a encender, como estaba antes de restaurar.',
			'backup.about.title' => 'Información sobre tu base de datos',
			'backup.about.create_date' => 'Fecha de creación',
			'backup.about.modify_date' => 'Última modificación',
			'backup.about.last_backup' => 'Última copia de seguridad',
			'backup.about.size' => 'Tamaño',
			'backup.repair.orphans.title' => '¿Borrar archivos sin usar?',
			'backup.repair.orphans.descr' => 'Las fotos y archivos que no estén unidos a ningún movimiento se borrarán para siempre. Si restauraste una copia antigua, eso incluye los recibos que agregaste después.',
			'backup.repair.restored' => ({required Object x}) => '${x} categorías creadas de nuevo',
			'backup.repair.nothing_missing' => 'No faltaba ninguna categoría',
			'backup.sync.done' => ({required Object uploaded, required Object downloaded}) => 'Sincronizado: ${uploaded} subidos, ${downloaded} descargados.',
			'backup.sync.skipped' => ({required Object n}) => '${n} elementos de la nube todavía no se pueden guardar en este dispositivo.',
			'backup.sync.rejected' => ({required Object n}) => '${n} elementos no se pudieron subir.',
			'backup.sync.offline' => 'No hay conexión. Tus cambios se subirán más tarde.',
			'backup.sync.signed_out' => 'Inicia sesión para sincronizar tus datos.',
			'backup.sync.disabled' => 'La sincronización está desactivada.',
			'backup.sync.not_owner' => 'Los datos de este dispositivo son de otra cuenta, así que no se sincronizaron.',
			'backup.sync.restored_backup' => 'Has restaurado una copia. Elige si quieres subirla a la nube o descargar lo que hay en ella.',
			'backup.sync.failed' => 'La sincronización falló. Inténtalo más tarde.',
			'backup.sync.title' => 'Copia en la nube',
			'backup.sync.upload' => 'Subir a la nube',
			'backup.sync.upload_descr' => 'Compara todo y sube lo que falte allí',
			'backup.sync.upload_confirm' => 'Se subirá lo que hay en este teléfono y no está en la nube. Si algo cambió en los dos, queda el cambio más reciente.',
			'backup.sync.download' => 'Descargar de la nube',
			'backup.sync.download_descr' => 'Trae aquí lo que hay en la nube',
			'backup.sync.download_confirm' => 'Lo que hay en la nube reemplazará lo que sea distinto en este teléfono, y lo que se borró allí se borrará también aquí. Los cambios que aún no has subido se conservan.',
			'backup.sync.last' => ({required Object date}) => 'Última sincronización: ${date}',
			'backup.sync.never' => 'Todavía no se ha sincronizado',
			'backup.sync.pending' => ({required Object n}) => '${n} cambios por subir',
			'backup.sync.running' => 'Sincronizando...',
			'backup.sync.sign_in' => 'Iniciar sesión',
			'backup.sync.sign_in_descr' => 'Sin una cuenta, tus datos solo están en este teléfono. Inicia sesión para tener una copia en la nube.',
			'backup.sync.turn_on' => 'Activar la sincronización',
			'backup.sync.turn_on_descr' => 'Está desactivada: tus cambios no se están subiendo',
			'backup.sync.restored_title' => '¿Qué hacemos con la nube?',
			'backup.sync.restored_message' => 'Has restaurado una copia, y en la nube hay otros datos. Si te quedas con la copia, lo que no esté en ella se borrará también de la nube y de tus otros dispositivos. Si usas la nube, lo que se borró allí volverá a borrarse de este teléfono, y lo que allí sea distinto reemplazará a lo de la copia. Lo que hayas cambiado después de restaurar se conserva.',
			'backup.sync.restored_other_owner' => ({required Object email}) => 'La copia no era de esta cuenta. Si te quedas con ella, la nube de ${email} quedará igual que este teléfono, y lo que no esté aquí se borrará. Si usas la nube, la copia se quitará de este teléfono.',
			'backup.sync.keep_backup' => 'Quedarme con la copia',
			'backup.sync.keep_confirm_title' => '¿Borrar de la nube lo que no está en la copia?',
			'backup.sync.keep_confirm_message' => 'La nube quedará igual que este teléfono: lo que no esté en la copia se borrará de ella y de tus otros dispositivos. No se puede deshacer.',
			'backup.sync.keep_confirm' => 'Borrar de la nube',
			'backup.sync.use_cloud' => 'Usar la nube',
			'backup.sync.not_now' => 'Ahora no',
			'backup.sync.restored_unknown_owner' => ({required Object email}) => 'No sabemos de qué cuenta es esta copia. Si te quedas con ella, la nube de ${email} quedará igual que este teléfono, y lo que no esté aquí se borrará. Si usas la nube, la copia se quitará de este teléfono.',
			'backup.auto.title' => 'Copias automáticas',
			'backup.auto.enabled' => 'Activadas',
			'backup.auto.disabled' => 'Desactivadas',
			'backup.auto.descr' => 'Nitido guarda copias solo en una carpeta del teléfono y conserva las últimas. Lo revisa al abrir y al salir de la app.',
			'backup.auto.warning' => 'Las copias no están cifradas e incluyen las cuentas del modo oculto y las fotos de recibos. Quien pueda abrir la carpeta, también otras apps, puede leerlas.',
			'backup.auto.folder' => 'Carpeta',
			'backup.auto.no_folder' => 'Ninguna',
			'backup.auto.frequency' => 'Cada cuánto',
			'backup.auto.weekly' => 'Semanal',
			'backup.auto.monthly' => 'Mensual',
			'backup.auto.keep' => 'Copias a conservar',
			'backup.auto.keep_descr' => 'Se borran las más antiguas. Nunca las de otro teléfono ni las de antes de restaurar o borrar los datos.',
			'backup.auto.last' => 'Última copia',
			'backup.auto.never' => 'Todavía ninguna',
			'backup.auto.back_up_now' => 'Hacer copia ahora',
			'backup.auto.done' => 'Copia guardada',
			'backup.auto.channel' => 'Copias de seguridad',
			'backup.auto.notification_title' => 'No se hizo la copia automática',
			'backup.auto.notification_body' => 'Abre Nitido para revisar la carpeta',
			'backup.auto.deletion_notice' => 'Al borrar los datos del teléfono se apagan las copias automáticas. Las que ya están en tu carpeta no se borran.',
			'backup.auto.off_after_restore' => 'Las copias automáticas quedaron apagadas. Puedes activarlas de nuevo en Datos > Copias automáticas.',
			'backup.auto.errors.folder_unavailable' => 'La carpeta ya no existe o Nitido ya no puede usarla. Elígela de nuevo.',
			'backup.auto.errors.incomplete' => 'La copia no se guardó completa. Revisa el espacio libre del teléfono.',
			'backup.auto.errors.failed' => 'No se pudo guardar la copia. Prueba con otra carpeta.',
			'backup.auto.errors.missing_files' => 'Faltan fotos de recibos en el teléfono, así que la última copia no las tiene. Se conserva la última copia que las tenía todas.',
			'backup.reminder.title' => 'Haz una copia de seguridad',
			'backup.reminder.descr' => ({required Object x}) => 'Tienes ${x} cambios o más sin copia de seguridad.',
			'backup.reminder.action' => 'Hacer copia',
			'backup.reminder.later' => 'Más tarde',
			'backup.reminder.failing_title' => 'Revisa las copias automáticas',
			'backup.reminder.review' => 'Revisar',
			'profile.your_avatar' => 'Tu avatar',
			'profile.upload_photo' => 'Subir foto',
			'profile.replace_photo' => 'Reemplazar',
			'profile.your_photo_badge' => 'Tu foto',
			'profile.name_label' => 'Tu nombre visible',
			'profile.options_count' => ({required Object count}) => '${count} opciones',
			'settings.title_long' => 'Ajustes y Personalización',
			'settings.title_short' => 'Configuración',
			'settings.description' => 'Tema, Idioma, Datos y más',
			'settings.edit_profile' => 'Editar perfil',
			'settings.general.menu_title' => 'Ajustes generales',
			'settings.general.menu_descr' => 'Idioma, privacidad y más',
			'settings.general.show_all_decimals' => 'Mostrar todos los decimales',
			'settings.general.show_all_decimals_descr' => 'Mostrar todos los decimales incluso si hay ceros finales',
			'settings.general.language.section' => 'Idioma y textos',
			'settings.general.language.title' => 'Idioma de la aplicación',
			'settings.general.language.descr' => 'Idioma en el que se mostrarán los textos en la aplicación',
			'settings.general.language.help' => 'Si quieres colaborar con las traducciones de esta app puedes consultar <a href=\'https://github.com/Ramsesdb/Nitido/tree/main/lib/i18n\'>nuestra guía</a> ',
			'settings.general.locale.title' => 'Región',
			'settings.general.locale.auto' => 'Sistema',
			'settings.general.locale.descr' => 'Establecer el formato a utilizar para fechas, números...',
			'settings.general.locale.warn' => 'Al cambiar la región, la aplicación se actualizará',
			'settings.general.locale.first_day_of_week' => 'Primer día de la semana',
			'settings.security.title' => 'Seguridad',
			'settings.security.private_mode_at_launch' => 'Modo privado al arrancar',
			'settings.security.private_mode_at_launch_descr' => 'Arranca la app en modo privado por defecto',
			'settings.security.private_mode' => 'Modo privado',
			'settings.security.private_mode_descr' => 'Oculta todos los valores monetarios',
			'settings.security.private_mode_activated' => 'Modo privado activado',
			'settings.security.private_mode_deactivated' => 'Modo privado desactivado',
			'settings.security.biometric.title' => 'Usar huella/biometría',
			'settings.security.biometric.descr' => 'Solicitar autenticación al abrir la aplicación y al volver a ella tras 30 segundos',
			'settings.security.biometric.section_title' => 'Bloqueo biométrico',
			'settings.security.biometric.reason' => 'Desbloquea Nitido para acceder a tus finanzas',
			'settings.security.biometric.tap_to_unlock' => 'Toca para desbloquear',
			'settings.security.biometric.failed' => 'No se pudo verificar tu identidad',
			'settings.security.biometric.no_credentials' => 'Configura primero un PIN, un patrón o una huella en los ajustes del teléfono',
			'settings.security.crash_reports' => 'Enviar informes de fallos',
			'settings.security.crash_reports_descr' => 'Envía a Google (Firebase Crashlytics) el error y datos de tu teléfono. Antes la app intenta quitar tus datos.',
			'settings.hidden_mode.title' => 'Modo Oculto',
			'settings.hidden_mode.menu_descr' => 'Oculta tus cuentas de ahorro detrás de un PIN',
			'settings.hidden_mode.enable' => 'Activar Modo Oculto',
			'settings.hidden_mode.description' => 'Cuando está activo, las cuentas de ahorro y sus transacciones se ocultan del saldo, gráficos y listas. Para ver el saldo real: mantén pulsada tu foto de perfil en Inicio e ingresa el PIN.',
			'settings.hidden_mode.change_pin' => 'Cambiar PIN',
			'settings.hidden_mode.change_pin_descr' => 'Reemplaza tu PIN actual por uno nuevo',
			'settings.hidden_mode.enabled_badge' => 'Activo',
			'settings.hidden_mode.pin.setup_title' => 'Crea tu PIN',
			'settings.hidden_mode.pin.setup_subtitle' => 'Este PIN desbloqueará tus cuentas ocultas',
			'settings.hidden_mode.pin.confirm_title' => 'Confirma tu PIN',
			'settings.hidden_mode.pin.unlock_title' => 'Ingresa tu PIN',
			'settings.hidden_mode.pin.change_old_title' => 'Ingresa tu PIN actual',
			'settings.hidden_mode.pin.change_new_title' => 'Crea un PIN nuevo',
			'settings.hidden_mode.pin.change_confirm_title' => 'Confirma el PIN nuevo',
			'settings.hidden_mode.pin.disable_title' => 'Confirma tu PIN para desactivar el Modo Oculto',
			'settings.hidden_mode.pin.mismatch' => 'Los PINs no coinciden',
			'settings.hidden_mode.pin.incorrect' => 'PIN incorrecto',
			'settings.hidden_mode.pin.too_many_attempts' => ({required Object seconds}) => 'Demasiados intentos. Intenta de nuevo en ${seconds}s',
			'settings.hidden_mode.pin.use_biometric' => 'Usar huella',
			'settings.hidden_mode.pin.biometric_reason' => 'Desbloquea NITIDO',
			'settings.hidden_mode.pin.pin_changed' => 'PIN actualizado',
			'settings.hidden_mode.pin.unlocked' => 'Modo completo activado',
			'settings.hidden_mode.pin.forgot' => 'Olvidé mi PIN',
			'settings.hidden_mode.pin.unreadable' => 'No se pudo leer el PIN guardado',
			'settings.hidden_mode.hidden_account' => 'Esta cuenta está oculta',
			'settings.hidden_mode.hidden_accounts' => ({required Object n}) => 'Cuentas ocultas: ${n}',
			'settings.transactions.menu_title' => 'Transacciones',
			'settings.transactions.menu_descr' => 'Configura el comportamiento de tus transacciones',
			'settings.transactions.title' => 'Ajustes de transacciones',
			'settings.transactions.style.title' => 'Estilo de transacción',
			'settings.transactions.style.subtitle' => 'Configura cómo se ven las transacciones en las listas',
			'settings.transactions.style.show_tags' => 'Ver Etiquetas',
			'settings.transactions.style.show_time' => 'Ver Hora',
			'settings.transactions.swipe_actions.title' => 'Acciones al deslizar el dedo',
			'settings.transactions.swipe_actions.choose_description' => 'Elije qué acción se activará cuando deslices una transacción del listado de transacciones usando esta dirección de deslizamiento',
			'settings.transactions.swipe_actions.swipe_left' => 'Desliza hacia la izquierda',
			'settings.transactions.swipe_actions.swipe_right' => 'Desliza hacia la derecha',
			'settings.transactions.swipe_actions.none' => 'Sin acción',
			'settings.transactions.swipe_actions.toggle_reconciled' => 'Alternar conciliado',
			'settings.transactions.swipe_actions.toggle_pending' => 'Alternar pendiente',
			'settings.transactions.swipe_actions.toggle_voided' => 'Alternar anulado',
			'settings.transactions.swipe_actions.toggle_unreconciled' => 'Alternar no reconciliado',
			'settings.transactions.swipe_actions.remove_status' => 'Eliminar estado',
			'settings.transactions.default_values.title' => 'Valores por defecto',
			'settings.transactions.default_values.page_title' => 'Nueva transacción: Valores por defecto',
			'settings.transactions.default_values.reuse_last_transaction' => 'Reutilizar valores de la última transacción',
			'settings.transactions.default_values.reuse_last_transaction_descr' => 'Rellenar automáticamente el formulario con valores de la última transacción creada',
			'settings.transactions.default_values.fields_to_reuse' => 'Campos a reutilizar',
			'settings.transactions.default_values.reuse_last_values_modal_descr' => 'Selecciona los campos que deben rellenarse con los valores de la última transacción creada.',
			'settings.transactions.default_values.default_values_separator' => 'Valores por defecto',
			'settings.transactions.default_values.default_category' => 'Categoría por defecto',
			'settings.transactions.default_values.default_status' => 'Estado por defecto',
			'settings.transactions.default_values.default_tags' => 'Etiquetas por defecto',
			'settings.transactions.default_values.no_tags_selected' => 'Sin etiquetas seleccionadas',
			'settings.transactions.default_type.title' => 'Tipo por defecto',
			'settings.transactions.default_type.modal_title' => 'Seleccionar tipo por defecto',
			'settings.auto_import.menu_title' => 'Auto-import bancario',
			'settings.auto_import.listener.connected' => 'Nitido recibe los avisos de tu banco',
			'settings.auto_import.listener.last_event' => ({required Object date}) => 'Último aviso: ${date}',
			'settings.auto_import.listener.no_events' => 'Todavía no ha llegado ninguno',
			'settings.auto_import.listener.disconnected' => 'Android no ha conectado Nitido con tus avisos',
			'settings.auto_import.listener.disconnected_descr' => 'Toca para reintentar. Si sigue igual, revisa los permisos.',
			'settings.auto_import.listener.no_permission' => 'Nitido no puede leer los avisos de tu banco',
			'settings.auto_import.listener.no_permission_descr' => 'Toca para dar el acceso a notificaciones. Si ya lo tenías, esta versión necesita que lo des otra vez.',
			'settings.auto_import.listener.enable' => 'Activar',
			'settings.auto_import.sms' => 'SMS del banco',
			'settings.auto_import.sms_descr' => 'Se leen del aviso de tu app de mensajes, sin permiso de SMS',
			'settings.auto_import.binance_descr' => 'Se consulta al abrir la app y cada 15 minutos mientras la usas',
			'settings.auto_import.ai.title' => 'Leer otros bancos con IA',
			'settings.auto_import.ai.descr' => 'El texto del aviso se envía a tu proveedor de IA, también el de los avisos del Banco de Venezuela que la app no entienda. Los que parecen tener claves no se envían.',
			'settings.auto_import.ai.needs_ai' => 'Falta activar la IA',
			'settings.auto_import.ai.needs_ai_descr' => 'Sin ella, estos bancos no se leen',
			'settings.auto_import.ai.badge' => 'Requiere IA',
			'settings.auto_import.ai.no_banks' => 'No hay otros bancos instalados',
			'settings.appearance.menu_title' => 'Tema y estilo',
			'settings.appearance.menu_descr' => 'Selección de tema, colores y otras cosas relacionadas con la apariencia de la aplicación',
			'settings.appearance.theme_and_colors' => 'Tema y colores',
			'settings.appearance.theme.title' => 'Tema',
			'settings.appearance.theme.auto' => 'Sistema',
			'settings.appearance.theme.light' => 'Claro',
			'settings.appearance.theme.dark' => 'Oscuro',
			'settings.appearance.dynamic_colors' => 'Colores dinámicos',
			'settings.appearance.dynamic_colors_descr' => 'Usar el color de acento de su sistema siempre que sea posible',
			'settings.appearance.accent_color' => 'Color de acento',
			'settings.appearance.accent_color_descr' => 'Elegir el color que la aplicación usará para enfatizar ciertas partes de la interfaz',
			'settings.appearance.text' => 'Texto',
			'settings.appearance.font' => 'Fuente',
			'settings.appearance.font_platform' => 'Plataforma',
			'settings.appearance.background_dark' => 'Fondo del tema oscuro',
			'settings.appearance.background_light' => 'Fondo del tema claro',
			'settings.appearance.background_descr' => 'Las tarjetas, los campos y la barra toman su tono. Se ajusta para que los textos se lean.',
			'settings.appearance.bluish' => 'Azulado',
			'settings.appearance.neutral' => 'Neutro',
			'settings.appearance.black' => 'Negro',
			'settings.appearance.white' => 'Blanco',
			'settings.appearance.from_accent' => 'Del acento',
			'settings.appearance.other' => 'Otro',
			'settings.appearance.reset_colors' => 'Restablecer colores',
			'settings.reminders.channel' => 'Recordatorios',
			'settings.reminders.channel_descr' => 'Pagos que vencen y movimientos por revisar',
			'settings.reminders.to_review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} movimiento por revisar', other: '${n} movimientos por revisar', ), 
			'settings.reminders.title' => 'Recordatorios',
			'settings.reminders.payments' => 'Pagos que vencen',
			'settings.reminders.payments_descr' => 'El día en que vence un pago recurrente o programado',
			'settings.reminders.review' => 'Movimientos por revisar',
			'settings.reminders.review_descr' => 'Al día siguiente, si quedan movimientos importados sin revisar',
			'settings.reminders.time' => 'Hora del aviso',
			'settings.reminders.privacy' => 'Los avisos no dicen nombres ni importes. El teléfono puede retrasarlos unos minutos.',
			'settings.reminders.blocked' => 'Las notificaciones están desactivadas',
			'settings.reminders.blocked_descr' => 'Toca para permitirlas en los ajustes del sistema',
			'settings.reminders.due_on' => ({required num n, required Object date}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} pago vence el ${date}', other: '${n} pagos vencen el ${date}', ), 
			'statement_import.title' => 'Importar estado de cuenta',
			'statement_import.subtitle' => 'Procesaremos los movimientos con IA',
			'statement_import.ai_badge' => 'La imagen se envía al proveedor de IA que elegiste para leerla',
			'statement_import.capture.cta_camera' => 'Tomar foto',
			'statement_import.capture.cta_file' => 'Subir PDF o imagen',
			'statement_import.capture.pdf_warning_title' => 'PDF de varias páginas',
			'statement_import.capture.pdf_warning_body' => ({required Object pages}) => 'Este PDF tiene ${pages} páginas. Solo procesaremos la página 1.',
			'statement_import.capture.pdf_warning_continue' => 'Continuar',
			'statement_import.capture.date_picker_title' => '¿Cuándo tomaste la captura?',
			'statement_import.capture.error_read' => 'No se pudo leer la imagen',
			'statement_import.capture.multi_count' => ({required Object n}) => '${n} imágenes',
			'statement_import.capture.cap_reached' => ({required Object max}) => 'Máximo ${max} imágenes por sesión',
			'statement_import.capture.continue_cta' => ({required Object n}) => 'Continuar · ${n} imágenes',
			'statement_import.capture.missing_pivot_title' => 'Fechas pendientes',
			'statement_import.capture.missing_pivot_body' => 'Algunas imágenes no tienen fecha en sus metadatos. Asigna una para cada una.',
			'statement_import.capture.missing_pivot_all_today' => 'Usar hoy para todas',
			'statement_import.capture.missing_pivot_continue' => 'Continuar',
			'statement_import.capture.missing_pivot_select' => 'Selecciona una fecha',
			'statement_import.capture.missing_pivot_image_label' => ({required Object n}) => 'Imagen ${n}',
			'statement_import.processing.title' => 'Leyendo estado de cuenta…',
			'statement_import.processing.analyzing' => 'Analizando…',
			'statement_import.processing.found' => ({required Object n}) => '${n} encontrados',
			'statement_import.processing.cancel' => 'Cancelar',
			'statement_import.processing.error_timeout' => 'No pudimos leer en tiempo. Reintenta',
			'statement_import.processing.error_generic' => 'No pudimos leer. Reintenta',
			'statement_import.processing.retry' => 'Reintentar',
			'statement_import.processing.back' => 'Volver',
			'statement_import.processing.progress' => ({required Object current, required Object total}) => 'Procesando ${current} de ${total}',
			'statement_import.processing.all_failed' => 'No se pudo extraer nada de las imágenes',
			'statement_import.review.title' => 'Revisar movimientos',
			'statement_import.review.empty' => 'No se detectaron movimientos',
			'statement_import.review.toggle_all' => 'Todos',
			'statement_import.review.toggle_none' => 'Ninguno',
			'statement_import.review.continue_cta' => ({required Object n}) => 'Continuar · ${n} movimientos',
			'statement_import.review.and_label' => ({required Object n}) => 'AND · solo filas que cumplen ${n} criterios',
			'statement_import.review.clear' => 'Limpiar',
			'statement_import.review.informative_warning' => 'Algunas filas tienen fecha posterior al Fresh Start. Se incluirán en el historial pero no moverán el balance.',
			'statement_import.review.fresh_start_dialog_title' => 'Configura Fresh Start primero',
			'statement_import.review.fresh_start_dialog_body' => 'Para importar movimientos informativos (histórico) necesitas configurar la fecha desde la que rastreas esta cuenta.',
			'statement_import.review.fresh_start_configure' => 'Configurar ahora',
			'statement_import.review.tag_exists' => 'Ya existe',
			'statement_import.review.tag_fee' => 'Comisión',
			'statement_import.review.tag_prefresh' => 'Pre-Fresh',
			'statement_import.review.image_failed' => ({required Object index}) => 'Imagen ${index}: no se extrajeron movimientos',
			'statement_import.review.incomplete' => 'No se pudo leer el documento completo. Pueden faltar movimientos.',
			'statement_import.review.existing_skipped' => ({required Object n}) => '${n} movimientos parecen estar ya en la app y quedaron sin marcar.',
			'statement_import.review.unknown_dates' => ({required Object n}) => '${n} movimientos no tienen una fecha legible y quedaron sin marcar. Toca la fecha para corregirla.',
			'statement_import.review.repeated_hidden' => ({required Object n}) => '${n} movimientos parecían repetidos y se ocultaron. Comprueba que no falte ninguno.',
			'statement_import.review.tag_unknown_date' => 'Fecha dudosa',
			'statement_import.review.tag_maybe_exists' => 'Puede que ya exista',
			'statement_import.modes.missing' => 'Faltantes',
			'statement_import.modes.income' => 'Ingresos',
			'statement_import.modes.expense' => 'Gastos',
			'statement_import.modes.fees' => 'Comisiones',
			'statement_import.modes.informative' => 'Informativas',
			'statement_import.confirm.title' => 'Confirmar importación',
			'statement_import.confirm.movements' => ({required Object n}) => '${n} movimientos',
			'statement_import.confirm.informative_chip' => 'Historial · no afecta balance',
			'statement_import.confirm.breakdown_title' => 'Desglose',
			'statement_import.confirm.breakdown_income' => 'Ingresos',
			'statement_import.confirm.breakdown_expense' => 'Gastos',
			'statement_import.confirm.breakdown_fees' => 'Comisiones',
			'statement_import.confirm.breakdown_total' => 'Total neto',
			'statement_import.confirm.undo_hint' => 'Si algo se importa mal puedes deshacer desde el historial de la cuenta en los próximos 7 días.',
			'statement_import.confirm.back' => 'Volver',
			'statement_import.confirm.import_cta' => 'Importar',
			'statement_import.confirm.error' => 'No se pudo guardar. Reintenta.',
			'statement_import.confirm.existing_warning' => ({required Object n}) => '${n} de estos movimientos parecen estar ya en la app. Si los importas, quedarán duplicados.',
			'statement_import.confirm.before_opening_title' => 'Movimientos anteriores a la cuenta',
			'statement_import.confirm.before_opening_body' => ({required Object n, required Object date, required Object balance}) => '${n} movimientos son anteriores a la apertura de la cuenta (${date}). ¿El saldo actual (${balance}) ya los incluye?',
			'statement_import.confirm.before_opening_new_balance' => ({required Object balance}) => 'Si no los incluye, el saldo pasará a ser ${balance}.',
			'statement_import.confirm.before_opening_yes' => 'Sí, ya los incluye',
			'statement_import.confirm.before_opening_no' => 'No, cambiar el saldo',
			'statement_import.success.title' => ({required Object n}) => '${n} movimientos importados',
			'statement_import.success.view_history' => 'Ver en el historial',
			'statement_import.success.done' => 'Listo',
			'statement_import.undo.banner_title' => 'Importación reciente',
			'statement_import.undo.banner_body' => ({required Object n, required Object date}) => '${n} movimientos · ${date}',
			'statement_import.undo.undo_cta' => 'Deshacer',
			'statement_import.undo.dialog_title' => '¿Deshacer importación?',
			'statement_import.undo.dialog_body' => ({required Object n}) => 'Se eliminarán ${n} movimientos importados.',
			'statement_import.undo.dialog_confirm' => 'Deshacer',
			'statement_import.undo.dialog_cancel' => 'Cancelar',
			'statement_import.undo.success' => 'Importación deshecha',
			'statement_import.pre_fresh.auto_adjust_title' => 'Ajustar fecha de seguimiento',
			'statement_import.pre_fresh.auto_adjust_body' => ({required Object date}) => 'Estos movimientos son anteriores a tu fecha de seguimiento. ¿Mover el inicio de tracking a ${date}?',
			'statement_import.entry_point' => 'Importar estado de cuenta',
			'statement_import.ai_unavailable' => 'Para leer estados de cuenta necesitas activar la IA y configurar la clave de tu proveedor. No se ha enviado nada.',
			'statement_import.ai_settings_cta' => 'Abrir ajustes de IA',
			'more.title' => 'Más',
			'more.title_long' => 'Más acciones',
			'more.search.hint' => 'Buscar en ajustes…',
			'more.sections.quick_access' => 'Accesos rápidos',
			'more.sections.management' => 'Gestión',
			'more.sections.configuration' => 'Configuración',
			'more.sections.data' => 'Datos',
			'more.sections.tools' => 'Herramientas',
			'more.sections.about' => 'Acerca de',
			'more.account.sign_out' => 'Cerrar sesión',
			'more.account.sync_active' => 'Sincronizado',
			'more.account.sync_inactive' => 'Sincronización desactivada',
			'more.account.no_account' => 'Sin cuenta vinculada',
			'more.account.fallback_name' => 'Tu cuenta',
			'more.account.firebase_sync' => 'Sincronización Firebase',
			'more.account.sign_in' => 'Iniciar sesión',
			'more.account.sign_in_failed' => 'No se pudo iniciar sesión. Vuelve a intentarlo.',
			'more.account.sign_in_offline' => 'No hay conexión, y no sabemos si ya tienes datos guardados. Vuelve a intentarlo.',
			'more.account.other_owner_title' => 'Aquí hay datos de otra cuenta',
			'more.account.other_owner_message' => 'Para entrar con esta cuenta hay que borrar lo que hay en este teléfono. Lo que no se haya subido a la otra cuenta se perderá.',
			'more.account.other_owner_confirm' => 'Borrar y continuar',
			'more.account.both_title' => 'Tienes datos en dos sitios',
			'more.account.both_message' => 'En este teléfono hay datos sin cuenta, y tu cuenta ya tiene otros en la nube. Si los juntas, algo podría quedar repetido. Si usas los de la nube, se borrará lo que hay en este teléfono.',
			'more.account.both_merge' => 'Juntarlos',
			'more.account.both_cloud' => 'Usar los de la nube',
			'more.account.continue_failed' => 'No pudimos continuar. Vuelve a intentarlo.',
			'more.account.sign_out_message' => 'Puedes dejar tus datos en este teléfono o borrarlos. Si los dejas, quien abra la app podrá verlos.',
			'more.account.sign_out_keep' => 'Dejarlos aquí',
			'more.account.sign_out_delete' => 'Borrarlos',
			'more.account.sign_out_delete_message' => 'Tus datos se borrarán de este teléfono, pero no de la nube. Hay cosas que solo están aquí y se perderán: las fotos de los recibos, las claves de Binance y de la IA, la conexión con Claude y el PIN.',
			'more.account.sign_out_unsynced' => 'Atención: hay cambios que no se pudieron subir a la nube. Si continúas, los perderás para siempre.',
			'more.account.sign_out_failed' => 'No se pudo cerrar la sesión. Vuelve a intentarlo.',
			'more.account.delete' => 'Eliminar cuenta',
			'more.account.delete_message' => ({required Object email}) => 'Tu cuenta ${email} y todo lo que tiene en la nube se borrarán para siempre. Lo que hay en este teléfono se queda aquí. Antes tendrás que elegir tu cuenta otra vez, para confirmar que eres tú.',
			'more.account.delete_done' => 'Se borraron tu cuenta y tus datos de la nube',
			'more.account.delete_not_verified' => 'No pudimos confirmar que la cuenta es tuya. No se ha borrado nada.',
			'more.account.delete_cloud_failed' => 'No se pudo borrar todo lo de la nube, así que tu cuenta sigue ahí. Revisa tu conexión y vuelve a intentarlo.',
			'more.account.delete_account_failed' => 'Se borraron tus datos de la nube, pero no la cuenta. La sincronización está desactivada. Vuelve a intentarlo.',
			'more.account.unowned_title' => 'En este teléfono ya hay datos',
			'more.account.unowned_message' => ({required Object email}) => 'No son de ninguna cuenta. Si son tuyos, puedes subirlos a ${email}. Si empiezas limpio, se borrarán de este teléfono para siempre.',
			'more.account.unowned_keep' => 'Son míos, subirlos',
			'more.account.unowned_discard' => 'Empezar limpio',
			'more.account.sign_out_pending_imports' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Atención: tienes ${n} movimiento por revisar que solo está aquí. Si continúas, lo perderás.', other: 'Atención: tienes ${n} movimientos por revisar que solo están aquí. Si continúas, los perderás.', ), 
			'more.account.discard_confirm_title' => '¿Borrar lo de este teléfono?',
			'more.account.discard_confirm_message' => 'Se borrarán las cuentas, los movimientos y todo lo demás que hay en este teléfono. Sin una copia de seguridad no podrás recuperarlo.',
			'more.account.discard_confirm' => 'Borrar todo',
			'more.theme.title' => 'Tema',
			'more.theme.system' => 'Sistema',
			'more.theme.light' => 'Claro',
			'more.theme.dark' => 'Oscuro',
			'more.theme.amoled' => 'Modo AMOLED',
			'more.theme.more_options' => 'Más opciones de apariencia',
			'more.ai.title' => 'Niti',
			'more.ai.configure' => 'Configura tu asistente financiero',
			'more.ai.active_with' => 'Activado · {provider}',
			'more.data.display' => 'Datos',
			'more.data.display_descr' => 'Exporta y importa tus datos para no perder nada',
			'more.data.delete_all' => 'Eliminar mis datos',
			'more.data.delete_all_header1' => 'Alto ahí padawan ⚠️⚠️',
			'more.data.delete_all_message1' => 'Se borrarán todos los datos de este teléfono: cuentas, transacciones, presupuestos, recibos, ajustes y claves. No se podrán recuperar.',
			'more.data.delete_all_header2' => 'Un último paso ⚠️⚠️',
			'more.data.delete_all_message2' => 'Esto no se puede deshacer. Si quieres guardar algo, exporta antes una copia. ¿Quieres borrar todo?',
			'more.data.delete_all_where' => ({required Object email}) => 'Has iniciado sesión con ${email}. Si solo borras este teléfono, la copia de la nube volverá cuando inicies sesión de nuevo.',
			'more.data.delete_all_device' => 'Solo este teléfono',
			'more.data.delete_all_cloud' => 'También la nube',
			'more.data.delete_all_cloud_failed' => 'No se pudo borrar todo lo de la nube, así que no hemos borrado nada de este teléfono. Revisa tu conexión y vuelve a intentarlo.',
			'more.data.delete_all_device_failed' => 'No se pudieron borrar los datos de este teléfono. Cierra la app y vuelve a intentarlo.',
			'more.data.delete_all_incomplete_title' => 'Algo no se pudo borrar',
			'more.data.delete_all_incomplete' => 'Tus cuentas y transacciones ya no están aquí, pero podría quedar algún archivo o clave. Para borrarlo, elimina los datos de NITIDO en los ajustes de Android, o desinstálala.',
			'more.about_us.display' => 'Información de la app',
			'more.about_us.description' => 'Consulta información relevante sobre NITIDO. Conecta reportando errores o compartiendo ideas',
			'more.about_us.legal.display' => 'Información legal',
			'more.about_us.legal.privacy' => 'Política de privacidad',
			'more.about_us.legal.terms' => 'Términos de uso',
			'more.about_us.legal.licenses' => 'Licencias',
			'more.about_us.legal.app_license' => 'Licencia de la app',
			'more.about_us.legal.upstream' => 'Basado en Monekin',
			'more.about_us.legal.upstream_author' => '© Enrique Lozano',
			'more.about_us.project.display' => 'Proyecto',
			'more.about_us.project.contributors' => 'Colaboradores',
			'more.about_us.project.contributors_descr' => 'Todos los desarrolladores que han hecho que NITIDO crezca',
			'more.about_us.project.contact' => 'Contacta con nosotros',
			'more.help_us.display' => 'Ayúdanos',
			'more.help_us.description' => 'Descubre de que formas puedes ayudar a que NITIDO sea cada vez mejor',
			'more.help_us.rate_us' => 'Califícanos',
			'more.help_us.rate_us_descr' => '¡Cualquier valoración es bienvenida!',
			'more.help_us.share' => 'Comparte NITIDO',
			'more.help_us.share_descr' => 'Comparte nuestra app a amigos y familiares',
			'more.help_us.share_text' => 'NITIDO! La mejor app de finanzas personales. Descargala aquí',
			'more.help_us.thanks' => '¡Gracias!',
			'more.help_us.report' => 'Reporta errores, deja sugerencias...',
			'more.help_us.thanks_long' => 'Tus contribuciones a NITIDO y otros proyectos de código abierto, grandes o pequeños, hacen posibles grandes proyectos como este. Gracias por tomarse el tiempo para contribuir.',
			'onboarding.restricted_settings.title' => 'Permite la configuración restringida',
			'onboarding.restricted_settings.subtitle' => 'Android bloquea ciertos permisos en apps instaladas fuera de Play Store. Lo arreglamos en 3 toques.',
			'onboarding.restricted_settings.step1' => 'Toca el menú ⋮ arriba a la derecha.',
			'onboarding.restricted_settings.step2' => 'Selecciona "Permitir configuración restringida".',
			'onboarding.restricted_settings.step3' => 'Activa el toggle y vuelve a NITIDO.',
			'onboarding.restricted_settings.step1_xiaomi' => 'Desliza hasta el final de la pantalla.',
			'onboarding.restricted_settings.step2_xiaomi' => 'Activa el toggle "Permitir ajustes restringidos".',
			'onboarding.restricted_settings.cta_primary' => 'Abrir información de la app',
			'onboarding.restricted_settings.cta_skip' => 'Hacer esto más tarde',
			'onboarding.restricted_settings.cta_done' => 'Listo, continuar',
			'onboarding.restricted_settings.still_blocked_hint' => 'Si ya lo activaste, vuelve a abrir la información de la app.',
			'onboarding.restricted_settings.success_toast' => 'Listo, configuración desbloqueada',
			'onboarding.seeding_error.title' => 'No pudimos preparar tus cuentas',
			'onboarding.seeding_error.message' => 'No se guardó nada. Puedes intentarlo de nuevo, o continuar y crear tus cuentas después.',
			'onboarding.seeding_error.retry' => 'Reintentar',
			'onboarding.auto_import.sell_title' => 'Anota tus movimientos casi solo.',
			'onboarding.auto_import.sell_descr' => 'Nitido lee los avisos de tu banco y prepara cada movimiento. Tú solo lo confirmas.',
			'onboarding.auto_import.sell_bank_title' => 'Pago móvil enviado',
			'onboarding.auto_import.sell_bank_body' => 'Enviaste un Pago Móvil por Bs. 1.250,00',
			'onboarding.auto_import.sell_nitido_title' => '1 movimiento por revisar',
			'onboarding.auto_import.sell_nitido_body' => 'Tócalo para confirmarlo',
			'onboarding.auto_import.listener_descr' => 'Con el acceso a notificaciones, Nitido lee solo los avisos de los bancos que elijas, y los SMS de tu banco desde tu app de mensajes. Ignora todo lo demás.',
			'onboarding.auto_import.open_extra_steps' => 'Abrir estos ajustes',
			'onboarding.auto_import.ai_banks_note' => 'Los bancos marcados con «Requiere IA» funcionan cuando actives la IA en Ajustes. El texto de sus avisos, y el de los avisos del Banco de Venezuela que la app no entienda, se envía a tu proveedor de IA.',
			'onboarding.auto_import.binance_badge' => 'Con tu clave API',
			'onboarding.auto_import.ready_on' => 'Tus movimientos del banco, listos para confirmar',
			'onboarding.auto_import.ready_off' => 'La lectura de avisos del banco está apagada. Puedes activarla en Ajustes.',
			'startup_error.title' => 'Nitido no pudo abrir tus datos',
			'startup_error.description' => 'Tus datos siguen en este dispositivo. No desinstales la aplicación: antes exporta una copia de la base de datos y guárdala en un lugar seguro.',
			'startup_error.export' => 'Exportar base de datos',
			'startup_error.export_failed' => 'No se pudo exportar la base de datos',
			'pending_imports.select_many' => 'Seleccionar varios',
			'pending_imports.selected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} seleccionado', other: '${n} seleccionados', ), 
			'pending_imports.discard_before' => 'Descartar anteriores a una fecha',
			'pending_imports.discard_title' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '¿Descartar ${n} propuesta?', other: '¿Descartar ${n} propuestas?', ), 
			'pending_imports.discard_body' => 'No se registra nada, y no vuelven a aparecer en las próximas capturas.',
			'pending_imports.discard_before_body' => ({required Object date}) => 'Son las que tienen fecha anterior al ${date}.',
			'pending_imports.nothing_before' => 'No hay propuestas anteriores a esa fecha',
			'pending_imports.discarded' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} propuesta descartada', other: '${n} propuestas descartadas', ), 
			'pending_imports.batch_title' => 'Confirmar varios',
			'pending_imports.batch_ready' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Se va a guardar ${n} movimiento:', other: 'Se van a guardar ${n} movimientos:', ), 
			'pending_imports.batch_nothing' => 'Nada de esto se puede confirmar sin revisarlo.',
			'pending_imports.converted' => ({required Object original, required Object converted}) => '${original} se guarda como ${converted}',
			'pending_imports.batch_left' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} queda por revisar:', other: '${n} quedan por revisar:', ), 
			'pending_imports.save_n' => ({required Object n}) => 'Guardar ${n}',
			'pending_imports.saved' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} movimiento guardado', other: '${n} movimientos guardados', ), 
			'pending_imports.undone' => 'Deshecho',
			'pending_imports.failed' => 'No se pudo completar. No se cambió nada.',
			'pending_imports.reasons.already_reviewed' => 'Ya revisada',
			'pending_imports.reasons.possible_duplicate' => 'Posible duplicado',
			'pending_imports.reasons.p2p' => 'Orden P2P, o movimiento que puede ser su otra parte',
			'pending_imports.reasons.no_amount' => 'Sin un monto válido',
			'pending_imports.reasons.no_account' => 'Sin cuenta',
			_ => null,
		} ?? switch (path) {
			'pending_imports.reasons.no_category' => 'Sin categoría',
			'pending_imports.reasons.no_rate' => 'En otra moneda, sin tasa para convertirla',
			'pending_imports.reasons.no_destination' => 'Transferencia sin cuenta destino o sin monto recibido',
			'pending_imports.reasons.low_confidence' => 'Lectura dudosa',
			'pending_imports.reasons.other_currency' => 'En otra moneda que la de la cuenta',
			'pending_imports.reasons.before_opening' => 'Con fecha anterior a la apertura de la cuenta',
			'pending_imports.learned' => 'Como la última vez con esta contraparte',
			'pending_imports.forget' => 'Olvidar',
			'pending_imports.forgotten' => 'Ya no se propondrá para esta contraparte',
			'pending_imports.union.title' => '¿Es el mismo dinero?',
			'pending_imports.union.help' => 'Si lo es, únelos en una sola transferencia para no contarlo dos veces.',
			'pending_imports.union.bank' => 'Movimiento del banco',
			'pending_imports.union.sale' => 'Venta P2P',
			'pending_imports.union.purchase' => 'Compra P2P',
			'pending_imports.union.written' => 'Transferencia ya registrada',
			'pending_imports.union.saved' => 'ya guardado',
			'pending_imports.union.to_review' => 'por revisar',
			'pending_imports.union.unite' => 'Unir',
			'pending_imports.union.confirm_title' => 'Unir en una transferencia',
			'pending_imports.union.confirm_result' => ({required Object from, required Object to, required Object sent, required Object received}) => 'De ${from} a ${to}: ${sent} → ${received}',
			'pending_imports.union.confirm_saved' => 'Lo que ya estaba guardado se convierte en esta transferencia, sin repetirse.',
			'pending_imports.union.coins_account' => 'Cuenta de la cripto',
			'pending_imports.union.bank_account' => 'Cuenta del banco',
			'pending_imports.union.united' => 'Unidos en una transferencia',
			'pending_imports.union.changed' => 'Algo cambió mientras tanto. Vuelve a abrirla.',
			'pending_imports.union.undo_failed' => 'No se pudo deshacer: la transferencia cambió.',
			'pending_imports.union.separate_title' => '¿Guardar por separado?',
			'pending_imports.union.separate_body' => 'Puede ser el mismo dinero que el movimiento de arriba. Si lo guardas aparte, se contará dos veces.',
			'pending_imports.union.separate' => 'Guardar aparte',
			'pending_imports.union.duplicate' => 'posible duplicado',
			'pending_imports.transfer_tile' => ({required Object sent, required Object received}) => 'Transferencia ${sent} → ${received}',
			'pending_imports.transfer_tile_unknown' => ({required Object sent}) => 'Transferencia ${sent}',
			'pending_imports.batch_categories' => ({required Object list}) => 'Categorías: ${list}',
			'pending_imports.before_opening' => ({required Object account, required Object date}) => '${account} se abrió el ${date}. Si su saldo ya incluye este movimiento, recházalo. Si no, pon la fecha de apertura de la cuenta antes del movimiento.',
			'ai_paste.added_by_ai' => 'Añadido por IA',
			'ai_paste.unknown_origin' => 'Otro origen',
			'ai_paste.currency_mismatch' => ({required Object account, required Object currency, required Object amountCurrency}) => 'La IA nombró ${account}, que está en ${currency}, pero el monto está en ${amountCurrency}. Revisa la moneda y el monto.',
			'ai_paste.paste' => 'Pegar de la IA',
			'ai_paste.instructions' => 'Instrucciones para mi IA',
			'ai_paste.summary' => 'Copiar resumen para mi IA',
			'ai_paste.instructions_help' => 'Cópialas una vez en un proyecto de Claude o en un Gem de Gemini. Cuando la IA te dé el bloque, usa «Copiar» (nunca «Compartir», que crea un enlace público) y toca «Pegar de la IA».',
			'ai_paste.summary_help' => 'Pégalo en el chat para preguntar por tus cuentas. Lleva totales y saldos, sin comercios, notas ni referencias.',
			'ai_paste.accounts' => 'Cuentas',
			'ai_paste.accounts_help' => 'Solo se incluyen las marcadas, con el nombre que escribas aquí.',
			'ai_paste.categories' => 'Categorías',
			'ai_paste.categories_selected' => ({required Object n, required Object total}) => '${n} de ${total} marcadas',
			'ai_paste.name_taken' => 'Otra cuenta ya usa este nombre',
			'ai_paste.preview' => 'Vista previa',
			'ai_paste.copy' => 'Copiar',
			'ai_paste.copied' => 'Copiado. Pégalo en tu IA.',
			'ai_paste.period.this_month' => 'Este mes',
			'ai_paste.period.last_month' => 'Mes pasado',
			'ai_paste.period.last_30_days' => 'Últimos 30 días',
			'ai_paste.period.custom' => 'Otras fechas',
			'ai_paste.result_title' => 'Pegado de la IA',
			'ai_paste.found' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} movimiento encontrado.', other: '${n} movimientos encontrados.', ), 
			'ai_paste.already' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} ya se había pegado antes.', other: '${n} ya se habían pegado antes.', ), 
			'ai_paste.rejected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} no se puede añadir:', other: '${n} no se pueden añadir:', ), 
			'ai_paste.review_later' => 'Revisar luego',
			'ai_paste.unnamed' => 'Sin concepto',
			'ai_paste.error_title' => 'No se pudo pegar',
			'ai_paste.errors.empty' => 'El portapapeles está vacío. Copia primero el bloque en el chat de la IA.',
			'ai_paste.errors.too_big' => 'El texto es demasiado largo. Copia solo el bloque de la IA.',
			'ai_paste.errors.not_found' => 'No hay ningún bloque de movimientos en lo que copiaste. Con «Instrucciones para mi IA», la IA sabrá cómo escribirlo.',
			'ai_paste.errors.cut_off' => 'El bloque está cortado: falta una parte. Cópialo entero o pide a la IA bloques más cortos.',
			'ai_paste.errors.invalid' => 'El bloque tiene un error de formato. Pide a la IA que lo escriba otra vez.',
			'ai_paste.errors.several_blocks' => 'Hay varios bloques. Copia y pega uno a la vez.',
			'ai_paste.errors.unknown_version' => 'El bloque tiene un formato que esta versión no conoce. Copia de nuevo las instrucciones para tu IA.',
			'ai_paste.errors.no_rows' => 'El bloque no tiene movimientos.',
			'ai_paste.errors.too_many_rows' => 'El bloque tiene más de 100 movimientos. Pide a la IA que los reparta en varios.',
			'ai_paste.rejection.type' => 'no dice si es gasto, ingreso o transferencia',
			'ai_paste.rejection.amount' => 'monto inválido',
			'ai_paste.rejection.currency' => 'moneda desconocida',
			'ai_paste.rejection.date' => 'fecha inválida',
			'ai_paste.rejection.future_date' => 'fecha futura',
			'ai_paste.rejection.closed_account' => 'la cuenta está cerrada',
			'ai_paste.prompt.intro' => 'Vas a anotar mis movimientos de dinero para la app Nitido. Cuando te cuente lo que gasté, cobré o pasé de una cuenta a otra, o te mande la foto de un recibo, respóndeme con un bloque como este, dentro de un bloque de código para que pueda copiarlo. Cambia solo los valores:',
			'ai_paste.prompt.rules' => 'Reglas:\n- tipo: "gasto", "ingreso" o "transferencia" (entre dos cuentas mías).\n- importe: mayor que cero, con punto decimal y sin separador de miles.\n- moneda: el código de la moneda en que se pagó (USD, VES, USDT...). No conviertas.\n- fecha: el día del movimiento, como AAAA-MM-DD. Si no lo digo, es hoy; si no sabes qué día es hoy, pregúntame. Nunca una fecha futura.\n- concepto: corto, en qué o a quién.\n- cuenta y categoria: un nombre exacto de las listas de abajo, o null. No inventes.\n- En una transferencia, cuenta es de donde sale y cuenta_destino a donde llega. Si son de monedas distintas, importe_destino es lo que llegó.\n- Hasta 100 movimientos por bloque, y solo los nuevos: no repitas los de bloques anteriores.\n- Tú no guardas ni borras nada: yo reviso y confirmo en la app.',
			'ai_paste.prompt.accounts' => 'Mis cuentas:',
			'ai_paste.prompt.expense_categories' => 'Categorías de gasto:',
			'ai_paste.prompt.income_categories' => 'Categorías de ingreso:',
			'ai_paste.prompt.copied_on' => ({required Object date}) => '(Copiado el ${date}. Si cambian mis cuentas, te lo copiaré de nuevo.)',
			'ai_paste.summary_text.title' => ({required Object from, required Object to}) => 'Resumen de mis cuentas en Nitido, del ${from} al ${to}.',
			'ai_paste.summary_text.accounts' => 'Cuentas:',
			'ai_paste.summary_text.account' => ({required Object name, required Object currency, required Object income, required Object expense, required Object sent, required Object received, required Object date, required Object balance}) => '${name} (${currency}): ingresos ${income}, gastos ${expense}, enviado a otras cuentas ${sent}, recibido de otras cuentas ${received}. Saldo al ${date}: ${balance}.',
			'ai_paste.summary_text.expenses' => 'Gastos por categoría:',
			'ai_paste.summary_text.incomes' => 'Ingresos por categoría:',
			'ai_paste.summary_text.other_categories' => 'Otras',
			'ai_paste.summary_text.only_totals' => 'Solo totales: sin comercios, notas ni referencias.',
			'ai_paste.unnamed_account' => 'Cuenta',
			'ai_paste.closed_account' => 'Cuenta cerrada',
			'ai_paste.add_again' => 'Son otros movimientos: añadirlos',
			'ai_paste.added_again' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} queda en «Por revisar», como posible duplicado.', other: '${n} quedan en «Por revisar», como posibles duplicados.', ), 
			'ai_mailbox.title' => 'Conectar con Claude',
			'ai_mailbox.intro' => 'Claude puede proponer movimientos desde su app, su web o Claude Code. Quedan en «Por revisar», con la etiqueta «Añadido por IA», hasta que tú los confirmes. Claude no puede borrar, editar ni confirmar nada.',
			'ai_mailbox.intro_server' => 'Necesita un buzón en tu cuenta de Cloudflare (el plan gratis alcanza). Allí solo van los nombres que elijas compartir y lo que Claude propone, hasta que la app lo recoja.',
			'ai_mailbox.start' => 'Empezar',
			'ai_mailbox.steps.server' => '1. Crea el buzón en Cloudflare',
			'ai_mailbox.steps.server_help' => 'En dash.cloudflare.com, en Workers & Pages > Create application, importa desde GitHub tu copia del repositorio de la app. Nombre del proyecto: nitido-buzon. Build command: npm ci. Deploy command: npx wrangler deploy. Root directory: connector. La guía completa está en connector/README.md.',
			'ai_mailbox.steps.keys' => '2. Guarda estas claves en el buzón',
			'ai_mailbox.steps.keys_help' => 'En el Worker, en Settings > Variables and Secrets, añade dos secretos de tipo Secret con estos nombres y valores, y toca Deploy.',
			'ai_mailbox.steps.address' => '3. Escribe la dirección del buzón',
			'ai_mailbox.steps.address_help' => 'Está en Settings > Domains & Routes y termina en .workers.dev.',
			'ai_mailbox.address' => 'Dirección del buzón',
			'ai_mailbox.test' => 'Probar y conectar',
			'ai_mailbox.connected' => 'Conectado',
			'ai_mailbox.last_ai_use' => ({required Object date}) => 'Claude lo usó por última vez: ${date}',
			'ai_mailbox.no_ai_use' => 'Claude todavía no lo ha usado',
			'ai_mailbox.last_collect' => ({required Object date}) => 'Última recogida: ${date}',
			'ai_mailbox.collect_now' => 'Recoger ahora',
			'ai_mailbox.collected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} propuesta nueva en «Por revisar»', other: '${n} propuestas nuevas en «Por revisar»', ), 
			'ai_mailbox.nothing_new' => 'No hay propuestas nuevas',
			'ai_mailbox.expired' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} propuesta caducó en el buzón sin que la app la recogiera.', other: '${n} propuestas caducaron en el buzón sin que la app las recogiera.', ), 
			'ai_mailbox.understood' => 'Entendido',
			'ai_mailbox.rejected' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${n} propuesta de Claude no se puede añadir:', other: '${n} propuestas de Claude no se pueden añadir:', ), 
			'ai_mailbox.discard_rejected' => 'Descartarlas',
			'ai_mailbox.sharing.title' => 'Qué ve Claude',
			'ai_mailbox.sharing.none' => 'Claude todavía no ve tus cuentas ni tus categorías.',
			'ai_mailbox.sharing.summary' => ({required Object accounts, required Object categories}) => 'Cuentas compartidas: ${accounts}. Categorías: ${categories}.',
			'ai_mailbox.sharing.choose' => 'Elegir qué compartir',
			'ai_mailbox.sharing.help' => 'Claude solo ve los nombres marcados y la moneda de cada cuenta: nunca saldos ni movimientos. Las cuentas y categorías nuevas no se comparten hasta que vuelvas aquí.',
			'ai_mailbox.sharing.savings_hidden' => 'Con el Modo Oculto activado, las cuentas de ahorro no se comparten.',
			'ai_mailbox.sharing.share' => 'Compartir con Claude',
			'ai_mailbox.sharing.shared' => 'Listo. Claude ya ve esto.',
			'ai_mailbox.sharing.not_sent' => 'Guardado. Se enviará cuando se pueda llegar al buzón.',
			'ai_mailbox.claude.title' => 'Conecta Claude (una sola vez)',
			'ai_mailbox.claude.help' => 'En claude.ai/customize/connectors, toca «Add custom connector», ponle de nombre Nitido y usa esto:',
			'ai_mailbox.claude.api_key_help' => 'Envíala como Authorization: Bearer.',
			'ai_mailbox.claude.no_sign_in' => 'Si no aparece «API key»: elige «No sign-in» y añade el request header authorization con este valor.',
			'ai_mailbox.claude.notes' => 'El teléfono, la web y Claude Code usan el mismo conector y la misma clave: no se puede desconectar solo uno. La clave no se puede editar: para cambiarla hay que quitar el conector y añadirlo otra vez. En el modo Research desactiva el conector: ahí Claude usa las herramientas sin preguntar.',
			'ai_mailbox.keys_title' => 'Claves del buzón',
			'ai_mailbox.show' => 'Mostrar',
			'ai_mailbox.hide' => 'Ocultar',
			'ai_mailbox.copied' => 'Copiado',
			'ai_mailbox.disconnect' => 'Desconectar',
			'ai_mailbox.disconnect_message' => 'Se borra lo que haya en el buzón y las claves de este teléfono; al volver a conectar se crean claves nuevas. En claude.ai, quita también el conector. Para quitar el buzón del todo, borra el Worker en Cloudflare.',
			'ai_mailbox.disconnect_offline' => 'No se pudo vaciar el buzón. Si desconectas igual, lo que haya en él caduca en 30 días; también puedes borrar el Worker en Cloudflare.',
			'ai_mailbox.disconnect_anyway' => 'Desconectar igual',
			'ai_mailbox.delete_keys' => 'Borrar las claves',
			'ai_mailbox.delete_keys_message' => 'Se borran las claves de este teléfono y al empezar otra vez serán otras. Si ya las pusiste en Cloudflare o en Claude, habrá que cambiarlas allí.',
			'ai_mailbox.review' => 'Revisar',
			'ai_mailbox.errors.bad_address' => 'Escribe la dirección del buzón. Tiene que empezar por https://.',
			'ai_mailbox.errors.unreachable' => 'No se pudo llegar al buzón. Revisa la dirección y tu conexión.',
			'ai_mailbox.errors.server' => 'El buzón tuvo un error. Vuelve a intentarlo.',
			'ai_mailbox.errors.wrong_app_key' => 'El buzón no acepta la clave de la app. Revisa CLAVE_APP en Cloudflare y toca Deploy.',
			'ai_mailbox.errors.wrong_ai_key' => 'El buzón no acepta la clave de Claude. Revisa CLAVE_IA en Cloudflare y toca Deploy.',
			'ai_mailbox.errors.same_keys' => 'CLAVE_IA y CLAVE_APP tienen que ser distintas.',
			'ai_mailbox.errors.daily_limit' => 'El buzón llegó a su límite de hoy. Prueba mañana.',
			'ai_mailbox.errors.unexpected' => 'Esa dirección no responde como el buzón de Nitido.',
			'ai_mailbox.errors.failed' => 'Algo falló. Vuelve a intentarlo.',
			'ai_mailbox.collect_failed' => ({required Object reason}) => 'No se pudo recoger lo de Claude. ${reason}',
			'ai_mailbox.result_title' => 'Propuestas de Claude',
			'ai_mailbox.proposed' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Claude propuso ${n} movimiento.', other: 'Claude propuso ${n} movimientos.', ), 
			_ => null,
		};
	}
}
