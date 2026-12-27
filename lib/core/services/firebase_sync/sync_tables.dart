import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

typedef Json = Map<String, dynamic>;

/// What to do with a row of the cloud whose name (that has to be unique) is
/// already used by other one of this device.
enum SameName {
  /// They are different things. The new one gets another name.
  rename,

  /// They are the same thing, so everything that refers to the one of the
  /// cloud will use the local one. See the `syncAliases` table.
  associate,
}

/// A table with its own collection in the cloud, that has the same name. Each
/// document has the columns of its row.
///
/// Its changes are noted down by triggers. See the end of `tables.drift`.
class SyncTable {
  final TableInfo<Table, dynamic> table;

  /// Reads the row from the columns of the document.
  final DataClass Function(Json json, {ValueSerializer? serializer}) fromJson;

  /// The name of the columns that identify a row.
  final List<String> idColumns;

  /// `null` if the names can be repeated.
  final SameName? sameName;

  /// Columns that refer to a table where the rows can have an alias.
  final Map<String, String> aliasedReferences;

  /// Whether it has a `filterID`. That filter goes inside of the document.
  final bool hasFilter;

  /// Columns that only mean something in this device.
  final Set<String> localColumns;

  const SyncTable(
    this.table,
    this.fromJson, {
    this.idColumns = const ['id'],
    this.sameName,
    this.aliasedReferences = const {},
    this.hasFilter = false,
    this.localColumns = const {},
  });

  String get collection => table.actualTableName;

  /// The id of the document of each row.
  Expression<String> get docId => idColumns
      .map<Expression<String>>(
        (column) => table.columnsByName[column]! as Expression<String>,
      )
      .reduce((id, column) => id + const Constant('_') + column);

  String docIdOf(Json row) =>
      idColumns.map((column) => row[column] as String).join('_');

  /// Whether the cloud needs a [row]. Every device creates by itself the
  /// default currencies, and the user can not change them.
  bool isUploaded(Json row) =>
      !isOnlyLocal(collection, docIdOf(row)) &&
      !isPlaceholder(collection, row) &&
      (collection != 'currencies' || row['isDefault'] == false);

  /// The rows before the ones that refer to them.
  static List<SyncTable> of(AppDB db) => [
    SyncTable(db.currencies, CurrencyInDB.fromJson, idColumns: const ['code']),
    SyncTable(
      db.categories,
      CategoryInDB.fromJson,
      sameName: SameName.associate,
      aliasedReferences: const {'parentCategoryID': 'categories'},
    ),
    SyncTable(db.accounts, AccountInDB.fromJson, sameName: SameName.rename),
    SyncTable(db.balanceCorrections, BalanceCorrectionInDB.fromJson),
    SyncTable(db.tags, TagInDB.fromJson, sameName: SameName.associate),
    SyncTable(db.debts, DebtInDB.fromJson, sameName: SameName.rename),
    SyncTable(db.exchangeRates, ExchangeRateInDB.fromJson),
    SyncTable(
      db.transactions,
      TransactionInDB.fromJson,
      aliasedReferences: const {'categoryID': 'categories'},
      // They refer to the `users` table, that only knows who has signed in here
      localColumns: const {'createdBy', 'modifiedBy'},
    ),
    SyncTable(
      db.transactionTags,
      TransactionTag.fromJson,
      idColumns: const ['transactionID', 'tagID'],
      aliasedReferences: const {'tagID': 'tags'},
    ),
    SyncTable(db.savedFilters, SavedFilterInDB.fromJson, hasFilter: true),
    SyncTable(
      db.budgets,
      BudgetInDB.fromJson,
      sameName: SameName.rename,
      hasFilter: true,
    ),
    SyncTable(
      db.goals,
      GoalInDB.fromJson,
      sameName: SameName.rename,
      hasFilter: true,
    ),
    SyncTable(
      db.userSettings,
      UserSetting.fromJson,
      idColumns: const ['settingKey'],
    ),
  ];

  /// The document of a [row], without the fields that say who uploaded it.
  Json toDocument(DataClass row, {TransactionFilterSetInDB? filter}) {
    final data = row.toJson(serializer: cloudSerializer)
      ..removeWhere((column, _) => localColumns.contains(column));

    if (row is CategoryInDB) _inheritFromParent(data);

    return {
      ...data,
      'id': docIdOf(data),
      if (hasFilter) 'trFilters': filter?.toJson(serializer: cloudSerializer),
      // The previous versions did not have this field, and the rate was
      // against the currency that the user preferred
      if (row is ExchangeRateInDB) 'base': ExchangeRateTable.baseCurrency,
    };
  }
}

/// A subcategory has the color and the type of its parent. The database does
/// not accept its own ones, that some versions uploaded.
void _inheritFromParent(Json category) {
  if (category['parentCategoryID'] != null) {
    category['color'] = null;
    category['type'] = null;
  }
}

/// Values for the columns that some documents do not have, because they were
/// uploaded by a version that ignored them.
Json defaultsFor(SyncTable table, Json document) => switch (table.collection) {
  'transactions' => {'isHidden': false, 'createdAt': document['date']},
  'categories' || 'tags' => {'displayOrder': 0},
  _ => const {},
};

/// Fixes the known mistakes of the documents that other versions uploaded.
/// Returns `null` if it can not be used.
Json? repairDocument(
  SyncTable table,
  Json document, {
  required bool isLegacy,
  required String? accountCurrency,
  required String? receivingCurrency,
  required String? preferredCurrency,
}) {
  final data = {...document};

  if (table.collection == 'categories') _inheritFromParent(data);
  if (!isLegacy) return data;

  return switch (table.collection) {
    'exchangeRates' => repairExchangeRate(
      data,
      preferredCurrency: preferredCurrency,
    ),
    'transactions' => repairTransaction(
      data,
      accountCurrency: accountCurrency,
      receivingCurrency: receivingCurrency,
      preferredCurrency: preferredCurrency,
    ),
    _ => data,
  };
}

/// 'DUAL' was saved by mistake as a currency. The app takes it as dollars.
String _preferredOf(String? preferredCurrency) =>
    preferredCurrency == null || preferredCurrency == 'DUAL'
    ? ExchangeRateTable.baseCurrency
    : preferredCurrency;

/// The rates of the previous versions depended on the [preferredCurrency]. With
/// the dollar they mean the same as now, and with the bolivar they are converted
/// as the migration v30 does. The other ones are not accepted.
Json? repairExchangeRate(Json data, {required String? preferredCurrency}) {
  const dollar = ExchangeRateTable.baseCurrency;

  var currencyCode = data['currencyCode'] as String;
  var exchangeRate = (data['exchangeRate'] as num).toDouble();
  if (exchangeRate <= 0) return null;

  if (data['base'] == dollar) {
    return currencyCode == dollar ? null : data;
  }

  final preferred = _preferredOf(preferredCurrency);
  if (preferred != dollar && preferred != 'VES') return null;

  // The ones of the internet never were in bolivars
  final isFromInternet = data['source'] == 'auto_frankfurter';
  String? rateCurrency;

  if (currencyCode == dollar) {
    // "1 USD = 500 VES"
    if (preferred == dollar || isFromInternet) return null;
    currencyCode = 'VES';
    exchangeRate = 1 / exchangeRate;
  }

  if (currencyCode == 'VES') {
    if (exchangeRate > 1) exchangeRate = 1 / exchangeRate;
  } else if (currencyCode == 'EUR' && exchangeRate > 20) {
    // It was in bolivars
    rateCurrency = 'VES';
  } else if (preferred == 'VES' && currencyCode != 'EUR' && !isFromInternet) {
    // It may be in bolivars or in dollars: better not to guess
    return null;
  }

  return {
    ...data,
    'currencyCode': currencyCode,
    'exchangeRate': exchangeRate,
    'exchangeRateCurrency': rateCurrency,
  };
}

/// The transactions of the previous versions can have the same mistakes that
/// the migration v30 repairs in the database.
Json repairTransaction(
  Json data, {
  required String? accountCurrency,
  required String? receivingCurrency,
  required String? preferredCurrency,
}) {
  var value = (data['value'] as num).toDouble();
  var valueInDestiny = (data['valueInDestiny'] as num?)?.toDouble();
  var rateApplied = (data['exchangeRateApplied'] as num?)?.toDouble();
  var rateSource = data['exchangeRateSource'] as String?;
  String? rateCurrency;

  if (data['type'] == TransactionType.transfer.name) {
    value = value.abs();

    final isKnown = accountCurrency != null && receivingCurrency != null;
    if (isKnown && accountCurrency == receivingCurrency) {
      // There is nothing to convert
      rateApplied = null;
      rateSource = null;
    } else {
      // The amount received was not always saved, and then the app took the one
      // sent even between currencies
      if (isKnown) valueInDestiny ??= value;
      if (valueInDestiny != null && value != 0) {
        rateApplied = valueInDestiny / value;
      }
    }
  } else if (rateApplied != null && rateApplied > 0) {
    final preferred = _preferredOf(preferredCurrency);
    final source = data['exchangeRateSource'] as String?;
    final isMarket = source == 'bcv' || source == 'paralelo';

    final isUpsideDown = switch (accountCurrency) {
      // A bolivar is never worth more than a dollar or a euro
      'VES' =>
        rateApplied > 1 && const {'USD', 'EUR', 'VES'}.contains(preferred),
      // And they are worth many bolivars
      'USD' || 'EUR' =>
        rateApplied < 1 &&
            (rateApplied < 0.05 || preferred == 'VES') &&
            (accountCurrency == 'USD'
                ? !(isMarket && preferred == 'EUR')
                : source == 'manual'),
      _ => false,
    };
    if (isUpsideDown) rateApplied = 1 / rateApplied;

    rateCurrency = switch (accountCurrency) {
      'VES' when preferred == 'EUR' => 'EUR',
      'VES' when preferred == 'VES' || isMarket => 'USD',
      'VES' => preferred,
      'USD' when rateApplied > 20 => 'VES',
      'EUR' when rateApplied > 20 && !isMarket => 'VES',
      _ => null,
    };
  }

  return {
    ...data,
    'value': value,
    'valueInDestiny': ?valueInDestiny,
    'exchangeRateApplied': rateApplied,
    'exchangeRateSource': rateSource,
    'exchangeRateCurrency': rateCurrency,
  };
}

/// Settings that only make sense in this device: its permissions, its security
/// and what it has read so far.
const _deviceSettings = {
  SettingKey.firebaseSyncEnabled,
  SettingKey.biometricEnabled,
  SettingKey.hiddenModeEnabled,
  SettingKey.privateMode,
  SettingKey.privateModeAtLaunch,
  SettingKey.autoImportEnabled,
  SettingKey.smsImportEnabled,
  SettingKey.notifListenerEnabled,
  SettingKey.bdvSmsProfileEnabled,
  SettingKey.bdvNotifProfileEnabled,
  SettingKey.zinliNotifProfileEnabled,
  SettingKey.binanceApiEnabled,
  SettingKey.binanceApiProfileEnabled,
  SettingKey.genericLlmParserEnabled,
  // The permission to send what a bank notifies to the AI
  SettingKey.aiParsedBanks,
  SettingKey.autoImportLastPollSms,
  SettingKey.autoImportLastPollNotif,
  SettingKey.autoImportLastPollBinance,
  SettingKey.autoBackupEnabled,
  SettingKey.autoBackupFolder,
  SettingKey.pendingReminders,
  SettingKey.reviewReminder,
  SettingKey.remindersTime,
};

final _deviceSettingNames = {for (final key in _deviceSettings) key.name};

/// Whether a document has to stay in this device.
///
/// The secrets are in another storage, but if one ends up in the settings it
/// will not be uploaded.
bool isOnlyLocal(String collection, String docId) =>
    collection == 'userSettings' &&
    (_deviceSettingNames.contains(docId) ||
        RegExp(
          'apikey|secret|token|password',
          caseSensitive: false,
        ).hasMatch(docId));

/// The previous versions created this account when they did not find the one of
/// a transaction, with the same id and always in dollars. It is not real, so it
/// never goes to the cloud, and it is replaced as soon as the good one arrives.
///
/// If the user changes it, it becomes an account like the others.
bool isPlaceholder(String collection, Json row) =>
    collection == 'accounts' &&
    row['name'] == 'Cuenta Recuperada' &&
    row['iconId'] == 'help_outline' &&
    row['currencyId'] == 'USD' &&
    row['iniValue'] == 0;

/// Writes the values in a way that Firestore accepts, and that does not change
/// between versions: the enums by name, and the dates without a time zone.
const cloudSerializer = _CloudSerializer();

class _CloudSerializer extends ValueSerializer {
  const _CloudSerializer();

  @override
  dynamic toJson<T>(T value) => switch (value) {
    final DateTime date => date.toIso8601String(),
    final Enum item => item.name,
    final List<dynamic> list => [for (final item in list) toJson(item)],
    _ => value,
  };

  @override
  T fromJson<T>(dynamic json) {
    if (json == null) {
      if (null is T) return null as T;
      throw FormatException('A $T is missing');
    }

    // It is also the case when T is nullable
    final list = <T>[];

    return switch (list) {
          List<DateTime?> _ => DateTime.parse(json as String),
          List<double?> _ => (json as num).toDouble(),
          List<int?> _ => (json as num).toInt(),
          List<TransactionType?> _ => TransactionType.values.byName(json),
          List<TransactionStatus?> _ => TransactionStatus.values.byName(json),
          List<GoalType?> _ => GoalType.values.byName(json),
          List<DebtDirection?> _ => DebtDirection.values.byName(json),
          List<List<String>?> _ => _list<String>(json),
          List<List<String?>?> _ => _list<String?>(json),
          List<List<TransactionType>?> _ => _list<TransactionType>(json),
          List<List<TransactionStatus?>?> _ => _list<TransactionStatus?>(json),
          _ => json,
        }
        as T;
  }

  List<T> _list<T>(dynamic json) => [
    for (final item in json as List) fromJson<T>(item),
  ];
}
