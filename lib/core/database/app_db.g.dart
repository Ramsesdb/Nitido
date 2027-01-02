// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class Currencies extends Table with TableInfo<Currencies, CurrencyInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Currencies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _decimalPlacesMeta = const VerificationMeta(
    'decimalPlaces',
  );
  late final GeneratedColumn<int> decimalPlaces = GeneratedColumn<int>(
    'decimalPlaces',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'isDefault',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    symbol,
    name,
    decimalPlaces,
    isDefault,
    type,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'currencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<CurrencyInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('decimalPlaces')) {
      context.handle(
        _decimalPlacesMeta,
        decimalPlaces.isAcceptableOrUnknown(
          data['decimalPlaces']!,
          _decimalPlacesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decimalPlacesMeta);
    }
    if (data.containsKey('isDefault')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['isDefault']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CurrencyInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CurrencyInDB(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      decimalPlaces: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decimalPlaces'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isDefault'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
    );
  }

  @override
  Currencies createAlias(String alias) {
    return Currencies(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class CurrencyInDB extends DataClass implements Insertable<CurrencyInDB> {
  /// ISO 4217 currency code. Identifies a currency uniquely ([see more](https://en.wikipedia.org/wiki/ISO_4217#List_of_ISO_4217_currency_codes))
  final String code;

  /// Symbol to represent the currency
  final String symbol;

  /// Name of the currency (in the user language at database creation)
  final String name;

  /// Number of decimal places used by this currency
  final int decimalPlaces;

  /// Whether this currency is one of the default currencies of the app
  final bool isDefault;

  /// Type of currency:
  /// 0 = fiat
  /// 1 = crypto
  /// 2 = other
  final int type;
  const CurrencyInDB({
    required this.code,
    required this.symbol,
    required this.name,
    required this.decimalPlaces,
    required this.isDefault,
    required this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['symbol'] = Variable<String>(symbol);
    map['name'] = Variable<String>(name);
    map['decimalPlaces'] = Variable<int>(decimalPlaces);
    map['isDefault'] = Variable<bool>(isDefault);
    map['type'] = Variable<int>(type);
    return map;
  }

  CurrenciesCompanion toCompanion(bool nullToAbsent) {
    return CurrenciesCompanion(
      code: Value(code),
      symbol: Value(symbol),
      name: Value(name),
      decimalPlaces: Value(decimalPlaces),
      isDefault: Value(isDefault),
      type: Value(type),
    );
  }

  factory CurrencyInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CurrencyInDB(
      code: serializer.fromJson<String>(json['code']),
      symbol: serializer.fromJson<String>(json['symbol']),
      name: serializer.fromJson<String>(json['name']),
      decimalPlaces: serializer.fromJson<int>(json['decimalPlaces']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      type: serializer.fromJson<int>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'symbol': serializer.toJson<String>(symbol),
      'name': serializer.toJson<String>(name),
      'decimalPlaces': serializer.toJson<int>(decimalPlaces),
      'isDefault': serializer.toJson<bool>(isDefault),
      'type': serializer.toJson<int>(type),
    };
  }

  CurrencyInDB copyWith({
    String? code,
    String? symbol,
    String? name,
    int? decimalPlaces,
    bool? isDefault,
    int? type,
  }) => CurrencyInDB(
    code: code ?? this.code,
    symbol: symbol ?? this.symbol,
    name: name ?? this.name,
    decimalPlaces: decimalPlaces ?? this.decimalPlaces,
    isDefault: isDefault ?? this.isDefault,
    type: type ?? this.type,
  );
  CurrencyInDB copyWithCompanion(CurrenciesCompanion data) {
    return CurrencyInDB(
      code: data.code.present ? data.code.value : this.code,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      name: data.name.present ? data.name.value : this.name,
      decimalPlaces: data.decimalPlaces.present
          ? data.decimalPlaces.value
          : this.decimalPlaces,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CurrencyInDB(')
          ..write('code: $code, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('decimalPlaces: $decimalPlaces, ')
          ..write('isDefault: $isDefault, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, symbol, name, decimalPlaces, isDefault, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurrencyInDB &&
          other.code == this.code &&
          other.symbol == this.symbol &&
          other.name == this.name &&
          other.decimalPlaces == this.decimalPlaces &&
          other.isDefault == this.isDefault &&
          other.type == this.type);
}

class CurrenciesCompanion extends UpdateCompanion<CurrencyInDB> {
  final Value<String> code;
  final Value<String> symbol;
  final Value<String> name;
  final Value<int> decimalPlaces;
  final Value<bool> isDefault;
  final Value<int> type;
  final Value<int> rowid;
  const CurrenciesCompanion({
    this.code = const Value.absent(),
    this.symbol = const Value.absent(),
    this.name = const Value.absent(),
    this.decimalPlaces = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CurrenciesCompanion.insert({
    required String code,
    required String symbol,
    required String name,
    required int decimalPlaces,
    required bool isDefault,
    required int type,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       symbol = Value(symbol),
       name = Value(name),
       decimalPlaces = Value(decimalPlaces),
       isDefault = Value(isDefault),
       type = Value(type);
  static Insertable<CurrencyInDB> custom({
    Expression<String>? code,
    Expression<String>? symbol,
    Expression<String>? name,
    Expression<int>? decimalPlaces,
    Expression<bool>? isDefault,
    Expression<int>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (symbol != null) 'symbol': symbol,
      if (name != null) 'name': name,
      if (decimalPlaces != null) 'decimalPlaces': decimalPlaces,
      if (isDefault != null) 'isDefault': isDefault,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CurrenciesCompanion copyWith({
    Value<String>? code,
    Value<String>? symbol,
    Value<String>? name,
    Value<int>? decimalPlaces,
    Value<bool>? isDefault,
    Value<int>? type,
    Value<int>? rowid,
  }) {
    return CurrenciesCompanion(
      code: code ?? this.code,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      decimalPlaces: decimalPlaces ?? this.decimalPlaces,
      isDefault: isDefault ?? this.isDefault,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (decimalPlaces.present) {
      map['decimalPlaces'] = Variable<int>(decimalPlaces.value);
    }
    if (isDefault.present) {
      map['isDefault'] = Variable<bool>(isDefault.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurrenciesCompanion(')
          ..write('code: $code, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('decimalPlaces: $decimalPlaces, ')
          ..write('isDefault: $isDefault, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Accounts extends Table with TableInfo<Accounts, AccountInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Accounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  static const VerificationMeta _iniValueMeta = const VerificationMeta(
    'iniValue',
  );
  late final GeneratedColumn<double> iniValue = GeneratedColumn<double>(
    'iniValue',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<AccountType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (type IN (\'normal\', \'saving\'))',
      ).withConverter<AccountType>(Accounts.$convertertype);
  static const VerificationMeta _iconIdMeta = const VerificationMeta('iconId');
  late final GeneratedColumn<String> iconId = GeneratedColumn<String>(
    'iconId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'displayOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _closingDateMeta = const VerificationMeta(
    'closingDate',
  );
  late final GeneratedColumn<DateTime> closingDate = GeneratedColumn<DateTime>(
    'closingDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _trackedSinceMeta = const VerificationMeta(
    'trackedSince',
  );
  late final GeneratedColumn<DateTime> trackedSince = GeneratedColumn<DateTime>(
    'trackedSince',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _currencyIdMeta = const VerificationMeta(
    'currencyId',
  );
  late final GeneratedColumn<String> currencyId = GeneratedColumn<String>(
    'currencyId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _ibanMeta = const VerificationMeta('iban');
  late final GeneratedColumn<String> iban = GeneratedColumn<String>(
    'iban',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _swiftMeta = const VerificationMeta('swift');
  late final GeneratedColumn<String> swift = GeneratedColumn<String>(
    'swift',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iniValue,
    date,
    description,
    type,
    iconId,
    displayOrder,
    color,
    closingDate,
    trackedSince,
    currencyId,
    iban,
    swift,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('iniValue')) {
      context.handle(
        _iniValueMeta,
        iniValue.isAcceptableOrUnknown(data['iniValue']!, _iniValueMeta),
      );
    } else if (isInserting) {
      context.missing(_iniValueMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('iconId')) {
      context.handle(
        _iconIdMeta,
        iconId.isAcceptableOrUnknown(data['iconId']!, _iconIdMeta),
      );
    } else if (isInserting) {
      context.missing(_iconIdMeta);
    }
    if (data.containsKey('displayOrder')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['displayOrder']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('closingDate')) {
      context.handle(
        _closingDateMeta,
        closingDate.isAcceptableOrUnknown(
          data['closingDate']!,
          _closingDateMeta,
        ),
      );
    }
    if (data.containsKey('trackedSince')) {
      context.handle(
        _trackedSinceMeta,
        trackedSince.isAcceptableOrUnknown(
          data['trackedSince']!,
          _trackedSinceMeta,
        ),
      );
    }
    if (data.containsKey('currencyId')) {
      context.handle(
        _currencyIdMeta,
        currencyId.isAcceptableOrUnknown(data['currencyId']!, _currencyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyIdMeta);
    }
    if (data.containsKey('iban')) {
      context.handle(
        _ibanMeta,
        iban.isAcceptableOrUnknown(data['iban']!, _ibanMeta),
      );
    }
    if (data.containsKey('swift')) {
      context.handle(
        _swiftMeta,
        swift.isAcceptableOrUnknown(data['swift']!, _swiftMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iniValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iniValue'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      type: Accounts.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      iconId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iconId'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displayOrder'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      closingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closingDate'],
      ),
      trackedSince: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trackedSince'],
      ),
      currencyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currencyId'],
      )!,
      iban: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iban'],
      ),
      swift: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}swift'],
      ),
    );
  }

  @override
  Accounts createAlias(String alias) {
    return Accounts(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountType, String, String> $convertertype =
      const EnumNameConverter<AccountType>(AccountType.values);
  @override
  bool get dontWriteConstraints => true;
}

class AccountInDB extends DataClass implements Insertable<AccountInDB> {
  final String id;

  /// Account name (unique among user accounts)
  final String name;
  final double iniValue;

  /// Creation/Opening date of this account. Before this date, no transactions can exists on it.
  final DateTime date;
  final String? description;
  final AccountType type;
  final String iconId;

  /// The display order when listing accounts
  final int displayOrder;

  /// If null, an automatic color will be applied
  final String? color;

  /// The closing date of the account. After this date, no transactions can exists on it.
  final DateTime? closingDate;

  /// Date from which transactions count toward the current balance. Transactions with date < trackedSince still appear in listings but do not affect the balance. NULL = backwards-compatible behavior (all transactions count).
  final DateTime? trackedSince;

  /// ID of the currency used by this account and therefore all transactions contained in it
  final String currencyId;
  final String? iban;
  final String? swift;
  const AccountInDB({
    required this.id,
    required this.name,
    required this.iniValue,
    required this.date,
    this.description,
    required this.type,
    required this.iconId,
    required this.displayOrder,
    this.color,
    this.closingDate,
    this.trackedSince,
    required this.currencyId,
    this.iban,
    this.swift,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['iniValue'] = Variable<double>(iniValue);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['type'] = Variable<String>(Accounts.$convertertype.toSql(type));
    }
    map['iconId'] = Variable<String>(iconId);
    map['displayOrder'] = Variable<int>(displayOrder);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || closingDate != null) {
      map['closingDate'] = Variable<DateTime>(closingDate);
    }
    if (!nullToAbsent || trackedSince != null) {
      map['trackedSince'] = Variable<DateTime>(trackedSince);
    }
    map['currencyId'] = Variable<String>(currencyId);
    if (!nullToAbsent || iban != null) {
      map['iban'] = Variable<String>(iban);
    }
    if (!nullToAbsent || swift != null) {
      map['swift'] = Variable<String>(swift);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      iniValue: Value(iniValue),
      date: Value(date),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      type: Value(type),
      iconId: Value(iconId),
      displayOrder: Value(displayOrder),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      closingDate: closingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(closingDate),
      trackedSince: trackedSince == null && nullToAbsent
          ? const Value.absent()
          : Value(trackedSince),
      currencyId: Value(currencyId),
      iban: iban == null && nullToAbsent ? const Value.absent() : Value(iban),
      swift: swift == null && nullToAbsent
          ? const Value.absent()
          : Value(swift),
    );
  }

  factory AccountInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iniValue: serializer.fromJson<double>(json['iniValue']),
      date: serializer.fromJson<DateTime>(json['date']),
      description: serializer.fromJson<String?>(json['description']),
      type: Accounts.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      iconId: serializer.fromJson<String>(json['iconId']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      color: serializer.fromJson<String?>(json['color']),
      closingDate: serializer.fromJson<DateTime?>(json['closingDate']),
      trackedSince: serializer.fromJson<DateTime?>(json['trackedSince']),
      currencyId: serializer.fromJson<String>(json['currencyId']),
      iban: serializer.fromJson<String?>(json['iban']),
      swift: serializer.fromJson<String?>(json['swift']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iniValue': serializer.toJson<double>(iniValue),
      'date': serializer.toJson<DateTime>(date),
      'description': serializer.toJson<String?>(description),
      'type': serializer.toJson<String>(Accounts.$convertertype.toJson(type)),
      'iconId': serializer.toJson<String>(iconId),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'color': serializer.toJson<String?>(color),
      'closingDate': serializer.toJson<DateTime?>(closingDate),
      'trackedSince': serializer.toJson<DateTime?>(trackedSince),
      'currencyId': serializer.toJson<String>(currencyId),
      'iban': serializer.toJson<String?>(iban),
      'swift': serializer.toJson<String?>(swift),
    };
  }

  AccountInDB copyWith({
    String? id,
    String? name,
    double? iniValue,
    DateTime? date,
    Value<String?> description = const Value.absent(),
    AccountType? type,
    String? iconId,
    int? displayOrder,
    Value<String?> color = const Value.absent(),
    Value<DateTime?> closingDate = const Value.absent(),
    Value<DateTime?> trackedSince = const Value.absent(),
    String? currencyId,
    Value<String?> iban = const Value.absent(),
    Value<String?> swift = const Value.absent(),
  }) => AccountInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    iniValue: iniValue ?? this.iniValue,
    date: date ?? this.date,
    description: description.present ? description.value : this.description,
    type: type ?? this.type,
    iconId: iconId ?? this.iconId,
    displayOrder: displayOrder ?? this.displayOrder,
    color: color.present ? color.value : this.color,
    closingDate: closingDate.present ? closingDate.value : this.closingDate,
    trackedSince: trackedSince.present ? trackedSince.value : this.trackedSince,
    currencyId: currencyId ?? this.currencyId,
    iban: iban.present ? iban.value : this.iban,
    swift: swift.present ? swift.value : this.swift,
  );
  AccountInDB copyWithCompanion(AccountsCompanion data) {
    return AccountInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iniValue: data.iniValue.present ? data.iniValue.value : this.iniValue,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
      type: data.type.present ? data.type.value : this.type,
      iconId: data.iconId.present ? data.iconId.value : this.iconId,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      color: data.color.present ? data.color.value : this.color,
      closingDate: data.closingDate.present
          ? data.closingDate.value
          : this.closingDate,
      trackedSince: data.trackedSince.present
          ? data.trackedSince.value
          : this.trackedSince,
      currencyId: data.currencyId.present
          ? data.currencyId.value
          : this.currencyId,
      iban: data.iban.present ? data.iban.value : this.iban,
      swift: data.swift.present ? data.swift.value : this.swift,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iniValue: $iniValue, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('iconId: $iconId, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('color: $color, ')
          ..write('closingDate: $closingDate, ')
          ..write('trackedSince: $trackedSince, ')
          ..write('currencyId: $currencyId, ')
          ..write('iban: $iban, ')
          ..write('swift: $swift')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    iniValue,
    date,
    description,
    type,
    iconId,
    displayOrder,
    color,
    closingDate,
    trackedSince,
    currencyId,
    iban,
    swift,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.iniValue == this.iniValue &&
          other.date == this.date &&
          other.description == this.description &&
          other.type == this.type &&
          other.iconId == this.iconId &&
          other.displayOrder == this.displayOrder &&
          other.color == this.color &&
          other.closingDate == this.closingDate &&
          other.trackedSince == this.trackedSince &&
          other.currencyId == this.currencyId &&
          other.iban == this.iban &&
          other.swift == this.swift);
}

class AccountsCompanion extends UpdateCompanion<AccountInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> iniValue;
  final Value<DateTime> date;
  final Value<String?> description;
  final Value<AccountType> type;
  final Value<String> iconId;
  final Value<int> displayOrder;
  final Value<String?> color;
  final Value<DateTime?> closingDate;
  final Value<DateTime?> trackedSince;
  final Value<String> currencyId;
  final Value<String?> iban;
  final Value<String?> swift;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iniValue = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.iconId = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.color = const Value.absent(),
    this.closingDate = const Value.absent(),
    this.trackedSince = const Value.absent(),
    this.currencyId = const Value.absent(),
    this.iban = const Value.absent(),
    this.swift = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String name,
    required double iniValue,
    required DateTime date,
    this.description = const Value.absent(),
    required AccountType type,
    required String iconId,
    required int displayOrder,
    this.color = const Value.absent(),
    this.closingDate = const Value.absent(),
    this.trackedSince = const Value.absent(),
    required String currencyId,
    this.iban = const Value.absent(),
    this.swift = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iniValue = Value(iniValue),
       date = Value(date),
       type = Value(type),
       iconId = Value(iconId),
       displayOrder = Value(displayOrder),
       currencyId = Value(currencyId);
  static Insertable<AccountInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? iniValue,
    Expression<DateTime>? date,
    Expression<String>? description,
    Expression<String>? type,
    Expression<String>? iconId,
    Expression<int>? displayOrder,
    Expression<String>? color,
    Expression<DateTime>? closingDate,
    Expression<DateTime>? trackedSince,
    Expression<String>? currencyId,
    Expression<String>? iban,
    Expression<String>? swift,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iniValue != null) 'iniValue': iniValue,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (iconId != null) 'iconId': iconId,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (color != null) 'color': color,
      if (closingDate != null) 'closingDate': closingDate,
      if (trackedSince != null) 'trackedSince': trackedSince,
      if (currencyId != null) 'currencyId': currencyId,
      if (iban != null) 'iban': iban,
      if (swift != null) 'swift': swift,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? iniValue,
    Value<DateTime>? date,
    Value<String?>? description,
    Value<AccountType>? type,
    Value<String>? iconId,
    Value<int>? displayOrder,
    Value<String?>? color,
    Value<DateTime?>? closingDate,
    Value<DateTime?>? trackedSince,
    Value<String>? currencyId,
    Value<String?>? iban,
    Value<String?>? swift,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iniValue: iniValue ?? this.iniValue,
      date: date ?? this.date,
      description: description ?? this.description,
      type: type ?? this.type,
      iconId: iconId ?? this.iconId,
      displayOrder: displayOrder ?? this.displayOrder,
      color: color ?? this.color,
      closingDate: closingDate ?? this.closingDate,
      trackedSince: trackedSince ?? this.trackedSince,
      currencyId: currencyId ?? this.currencyId,
      iban: iban ?? this.iban,
      swift: swift ?? this.swift,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iniValue.present) {
      map['iniValue'] = Variable<double>(iniValue.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(Accounts.$convertertype.toSql(type.value));
    }
    if (iconId.present) {
      map['iconId'] = Variable<String>(iconId.value);
    }
    if (displayOrder.present) {
      map['displayOrder'] = Variable<int>(displayOrder.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (closingDate.present) {
      map['closingDate'] = Variable<DateTime>(closingDate.value);
    }
    if (trackedSince.present) {
      map['trackedSince'] = Variable<DateTime>(trackedSince.value);
    }
    if (currencyId.present) {
      map['currencyId'] = Variable<String>(currencyId.value);
    }
    if (iban.present) {
      map['iban'] = Variable<String>(iban.value);
    }
    if (swift.present) {
      map['swift'] = Variable<String>(swift.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iniValue: $iniValue, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('iconId: $iconId, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('color: $color, ')
          ..write('closingDate: $closingDate, ')
          ..write('trackedSince: $trackedSince, ')
          ..write('currencyId: $currencyId, ')
          ..write('iban: $iban, ')
          ..write('swift: $swift, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Debts extends Table with TableInfo<Debts, DebtInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Debts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<DebtDirection, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (type IN (0, 1))',
      ).withConverter<DebtDirection>(Debts.$convertertype);
  static const VerificationMeta _iconIdMeta = const VerificationMeta('iconId');
  late final GeneratedColumn<String> iconId = GeneratedColumn<String>(
    'iconId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyIdMeta = const VerificationMeta(
    'currencyId',
  );
  late final GeneratedColumn<String> currencyId = GeneratedColumn<String>(
    'currencyId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _initialAmountMeta = const VerificationMeta(
    'initialAmount',
  );
  late final GeneratedColumn<double> initialAmount = GeneratedColumn<double>(
    'initialAmount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'startDate',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'endDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    iconId,
    currencyId,
    initialAmount,
    startDate,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('iconId')) {
      context.handle(
        _iconIdMeta,
        iconId.isAcceptableOrUnknown(data['iconId']!, _iconIdMeta),
      );
    } else if (isInserting) {
      context.missing(_iconIdMeta);
    }
    if (data.containsKey('currencyId')) {
      context.handle(
        _currencyIdMeta,
        currencyId.isAcceptableOrUnknown(data['currencyId']!, _currencyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyIdMeta);
    }
    if (data.containsKey('initialAmount')) {
      context.handle(
        _initialAmountMeta,
        initialAmount.isAcceptableOrUnknown(
          data['initialAmount']!,
          _initialAmountMeta,
        ),
      );
    }
    if (data.containsKey('startDate')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['startDate']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('endDate')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['endDate']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: Debts.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      iconId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iconId'],
      )!,
      currencyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currencyId'],
      )!,
      initialAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}initialAmount'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}startDate'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}endDate'],
      ),
    );
  }

  @override
  Debts createAlias(String alias) {
    return Debts(attachedDatabase, alias);
  }

  static TypeConverter<DebtDirection, int> $convertertype = CustomEnumConverter(
    DebtDirection.values,
  );
  @override
  bool get dontWriteConstraints => true;
}

class DebtInDB extends DataClass implements Insertable<DebtInDB> {
  final String id;

  /// Debt name (unique among user debts)
  final String name;
  final DebtDirection type;
  final String iconId;

  /// ID of the currency used by this debt. The transactions related to this debt can be in different accounts and therefore in different currencies, but they will all be converted to this currency when calculating the total amount of the debt
  final String currencyId;

  /// Initial amount of the debt, in the currency of the debt. This amount will not be used to calculate user balances
  final double initialAmount;

  /// Date on which the debt was created or the money was lent/borrowed. Before this date, no transactions can exists on it.
  final DateTime startDate;

  /// The closing date of the debt. After this date, no transactions can exists on it.
  final DateTime? endDate;
  const DebtInDB({
    required this.id,
    required this.name,
    required this.type,
    required this.iconId,
    required this.currencyId,
    required this.initialAmount,
    required this.startDate,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<int>(Debts.$convertertype.toSql(type));
    }
    map['iconId'] = Variable<String>(iconId);
    map['currencyId'] = Variable<String>(currencyId);
    map['initialAmount'] = Variable<double>(initialAmount);
    map['startDate'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['endDate'] = Variable<DateTime>(endDate);
    }
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      iconId: Value(iconId),
      currencyId: Value(currencyId),
      initialAmount: Value(initialAmount),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory DebtInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<DebtDirection>(json['type']),
      iconId: serializer.fromJson<String>(json['iconId']),
      currencyId: serializer.fromJson<String>(json['currencyId']),
      initialAmount: serializer.fromJson<double>(json['initialAmount']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<DebtDirection>(type),
      'iconId': serializer.toJson<String>(iconId),
      'currencyId': serializer.toJson<String>(currencyId),
      'initialAmount': serializer.toJson<double>(initialAmount),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
    };
  }

  DebtInDB copyWith({
    String? id,
    String? name,
    DebtDirection? type,
    String? iconId,
    String? currencyId,
    double? initialAmount,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
  }) => DebtInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    iconId: iconId ?? this.iconId,
    currencyId: currencyId ?? this.currencyId,
    initialAmount: initialAmount ?? this.initialAmount,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  DebtInDB copyWithCompanion(DebtsCompanion data) {
    return DebtInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      iconId: data.iconId.present ? data.iconId.value : this.iconId,
      currencyId: data.currencyId.present
          ? data.currencyId.value
          : this.currencyId,
      initialAmount: data.initialAmount.present
          ? data.initialAmount.value
          : this.initialAmount,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('iconId: $iconId, ')
          ..write('currencyId: $currencyId, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    iconId,
    currencyId,
    initialAmount,
    startDate,
    endDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.iconId == this.iconId &&
          other.currencyId == this.currencyId &&
          other.initialAmount == this.initialAmount &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class DebtsCompanion extends UpdateCompanion<DebtInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<DebtDirection> type;
  final Value<String> iconId;
  final Value<String> currencyId;
  final Value<double> initialAmount;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<int> rowid;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.iconId = const Value.absent(),
    this.currencyId = const Value.absent(),
    this.initialAmount = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DebtsCompanion.insert({
    required String id,
    required String name,
    required DebtDirection type,
    required String iconId,
    required String currencyId,
    this.initialAmount = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       iconId = Value(iconId),
       currencyId = Value(currencyId),
       startDate = Value(startDate);
  static Insertable<DebtInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? type,
    Expression<String>? iconId,
    Expression<String>? currencyId,
    Expression<double>? initialAmount,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (iconId != null) 'iconId': iconId,
      if (currencyId != null) 'currencyId': currencyId,
      if (initialAmount != null) 'initialAmount': initialAmount,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DebtsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DebtDirection>? type,
    Value<String>? iconId,
    Value<String>? currencyId,
    Value<double>? initialAmount,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<int>? rowid,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconId: iconId ?? this.iconId,
      currencyId: currencyId ?? this.currencyId,
      initialAmount: initialAmount ?? this.initialAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(Debts.$convertertype.toSql(type.value));
    }
    if (iconId.present) {
      map['iconId'] = Variable<String>(iconId.value);
    }
    if (currencyId.present) {
      map['currencyId'] = Variable<String>(currencyId.value);
    }
    if (initialAmount.present) {
      map['initialAmount'] = Variable<double>(initialAmount.value);
    }
    if (startDate.present) {
      map['startDate'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['endDate'] = Variable<DateTime>(endDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('iconId: $iconId, ')
          ..write('currencyId: $currencyId, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Categories extends Table with TableInfo<Categories, CategoryInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  static const VerificationMeta _iconIdMeta = const VerificationMeta('iconId');
  late final GeneratedColumn<String> iconId = GeneratedColumn<String>(
    'iconId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'displayOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<CategoryType?, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (type IN (\'E\', \'I\', \'B\'))',
      ).withConverter<CategoryType?>(Categories.$convertertypen);
  static const VerificationMeta _parentCategoryIDMeta = const VerificationMeta(
    'parentCategoryID',
  );
  late final GeneratedColumn<String> parentCategoryID = GeneratedColumn<String>(
    'parentCategoryID',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'REFERENCES categories(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconId,
    color,
    displayOrder,
    type,
    parentCategoryID,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('iconId')) {
      context.handle(
        _iconIdMeta,
        iconId.isAcceptableOrUnknown(data['iconId']!, _iconIdMeta),
      );
    } else if (isInserting) {
      context.missing(_iconIdMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('displayOrder')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['displayOrder']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('parentCategoryID')) {
      context.handle(
        _parentCategoryIDMeta,
        parentCategoryID.isAcceptableOrUnknown(
          data['parentCategoryID']!,
          _parentCategoryIDMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iconId'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displayOrder'],
      )!,
      type: Categories.$convertertypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        ),
      ),
      parentCategoryID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parentCategoryID'],
      ),
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoryType, String, String> $convertertype =
      const EnumNameConverter<CategoryType>(CategoryType.values);
  static JsonTypeConverter2<CategoryType?, String?, String?> $convertertypen =
      JsonTypeConverter2.asNullable($convertertype);
  @override
  List<String> get customConstraints => const [
    'CHECK((parentCategoryID IS NULL)!=(color IS NULL AND type IS NULL))',
    'CHECK((color IS NULL)==(type IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CategoryInDB extends DataClass implements Insertable<CategoryInDB> {
  final String id;

  /// The name of the category
  final String name;

  /// Id of the icon that represents this category
  final String iconId;

  /// Color that will be used to represent this category in some screens. If null, the color of the parent's category will be used
  final String? color;

  /// The display order when listing categories
  final int displayOrder;

  /// Type of the category. If null, the type of the parent's category will be used
  final CategoryType? type;

  /// Parent category of this category (if any)
  final String? parentCategoryID;
  const CategoryInDB({
    required this.id,
    required this.name,
    required this.iconId,
    this.color,
    required this.displayOrder,
    this.type,
    this.parentCategoryID,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['iconId'] = Variable<String>(iconId);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['displayOrder'] = Variable<int>(displayOrder);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(Categories.$convertertypen.toSql(type));
    }
    if (!nullToAbsent || parentCategoryID != null) {
      map['parentCategoryID'] = Variable<String>(parentCategoryID);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      iconId: Value(iconId),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      displayOrder: Value(displayOrder),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      parentCategoryID: parentCategoryID == null && nullToAbsent
          ? const Value.absent()
          : Value(parentCategoryID),
    );
  }

  factory CategoryInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconId: serializer.fromJson<String>(json['iconId']),
      color: serializer.fromJson<String?>(json['color']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      type: Categories.$convertertypen.fromJson(
        serializer.fromJson<String?>(json['type']),
      ),
      parentCategoryID: serializer.fromJson<String?>(json['parentCategoryID']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconId': serializer.toJson<String>(iconId),
      'color': serializer.toJson<String?>(color),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'type': serializer.toJson<String?>(
        Categories.$convertertypen.toJson(type),
      ),
      'parentCategoryID': serializer.toJson<String?>(parentCategoryID),
    };
  }

  CategoryInDB copyWith({
    String? id,
    String? name,
    String? iconId,
    Value<String?> color = const Value.absent(),
    int? displayOrder,
    Value<CategoryType?> type = const Value.absent(),
    Value<String?> parentCategoryID = const Value.absent(),
  }) => CategoryInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    iconId: iconId ?? this.iconId,
    color: color.present ? color.value : this.color,
    displayOrder: displayOrder ?? this.displayOrder,
    type: type.present ? type.value : this.type,
    parentCategoryID: parentCategoryID.present
        ? parentCategoryID.value
        : this.parentCategoryID,
  );
  CategoryInDB copyWithCompanion(CategoriesCompanion data) {
    return CategoryInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconId: data.iconId.present ? data.iconId.value : this.iconId,
      color: data.color.present ? data.color.value : this.color,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      type: data.type.present ? data.type.value : this.type,
      parentCategoryID: data.parentCategoryID.present
          ? data.parentCategoryID.value
          : this.parentCategoryID,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconId: $iconId, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('type: $type, ')
          ..write('parentCategoryID: $parentCategoryID')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    iconId,
    color,
    displayOrder,
    type,
    parentCategoryID,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconId == this.iconId &&
          other.color == this.color &&
          other.displayOrder == this.displayOrder &&
          other.type == this.type &&
          other.parentCategoryID == this.parentCategoryID);
}

class CategoriesCompanion extends UpdateCompanion<CategoryInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconId;
  final Value<String?> color;
  final Value<int> displayOrder;
  final Value<CategoryType?> type;
  final Value<String?> parentCategoryID;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconId = const Value.absent(),
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.parentCategoryID = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String iconId,
    this.color = const Value.absent(),
    required int displayOrder,
    this.type = const Value.absent(),
    this.parentCategoryID = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconId = Value(iconId),
       displayOrder = Value(displayOrder);
  static Insertable<CategoryInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconId,
    Expression<String>? color,
    Expression<int>? displayOrder,
    Expression<String>? type,
    Expression<String>? parentCategoryID,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconId != null) 'iconId': iconId,
      if (color != null) 'color': color,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (type != null) 'type': type,
      if (parentCategoryID != null) 'parentCategoryID': parentCategoryID,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconId,
    Value<String?>? color,
    Value<int>? displayOrder,
    Value<CategoryType?>? type,
    Value<String?>? parentCategoryID,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconId: iconId ?? this.iconId,
      color: color ?? this.color,
      displayOrder: displayOrder ?? this.displayOrder,
      type: type ?? this.type,
      parentCategoryID: parentCategoryID ?? this.parentCategoryID,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconId.present) {
      map['iconId'] = Variable<String>(iconId.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (displayOrder.present) {
      map['displayOrder'] = Variable<int>(displayOrder.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        Categories.$convertertypen.toSql(type.value),
      );
    }
    if (parentCategoryID.present) {
      map['parentCategoryID'] = Variable<String>(parentCategoryID.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconId: $iconId, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('type: $type, ')
          ..write('parentCategoryID: $parentCategoryID, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Users extends Table with TableInfo<Users, UserInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Users(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'displayName',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'user\'',
    defaultValue: const CustomExpression('\'user\''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastLoginMeta = const VerificationMeta(
    'lastLogin',
  );
  late final GeneratedColumn<DateTime> lastLogin = GeneratedColumn<DateTime>(
    'lastLogin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    email,
    displayName,
    role,
    createdAt,
    lastLogin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('displayName')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['displayName']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('lastLogin')) {
      context.handle(
        _lastLoginMeta,
        lastLogin.isAcceptableOrUnknown(data['lastLogin']!, _lastLoginMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}displayName'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
      lastLogin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}lastLogin'],
      ),
    );
  }

  @override
  Users createAlias(String alias) {
    return Users(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class UserInDB extends DataClass implements Insertable<UserInDB> {
  /// Firebase UID
  final String id;

  /// User email from Firebase Auth
  final String email;

  /// Display name
  final String? displayName;

  /// User role label for local metadata. No fixed role set is enforced.
  final String role;

  /// Timestamps
  final DateTime createdAt;
  final DateTime? lastLogin;
  const UserInDB({
    required this.id,
    required this.email,
    this.displayName,
    required this.role,
    required this.createdAt,
    this.lastLogin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    if (!nullToAbsent || displayName != null) {
      map['displayName'] = Variable<String>(displayName);
    }
    map['role'] = Variable<String>(role);
    map['createdAt'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastLogin != null) {
      map['lastLogin'] = Variable<DateTime>(lastLogin);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      email: Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      role: Value(role),
      createdAt: Value(createdAt),
      lastLogin: lastLogin == null && nullToAbsent
          ? const Value.absent()
          : Value(lastLogin),
    );
  }

  factory UserInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserInDB(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastLogin: serializer.fromJson<DateTime?>(json['lastLogin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'role': serializer.toJson<String>(role),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastLogin': serializer.toJson<DateTime?>(lastLogin),
    };
  }

  UserInDB copyWith({
    String? id,
    String? email,
    Value<String?> displayName = const Value.absent(),
    String? role,
    DateTime? createdAt,
    Value<DateTime?> lastLogin = const Value.absent(),
  }) => UserInDB(
    id: id ?? this.id,
    email: email ?? this.email,
    displayName: displayName.present ? displayName.value : this.displayName,
    role: role ?? this.role,
    createdAt: createdAt ?? this.createdAt,
    lastLogin: lastLogin.present ? lastLogin.value : this.lastLogin,
  );
  UserInDB copyWithCompanion(UsersCompanion data) {
    return UserInDB(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastLogin: data.lastLogin.present ? data.lastLogin.value : this.lastLogin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserInDB(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLogin: $lastLogin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, email, displayName, role, createdAt, lastLogin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserInDB &&
          other.id == this.id &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.createdAt == this.createdAt &&
          other.lastLogin == this.lastLogin);
}

class UsersCompanion extends UpdateCompanion<UserInDB> {
  final Value<String> id;
  final Value<String> email;
  final Value<String?> displayName;
  final Value<String> role;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastLogin;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastLogin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String email,
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    required DateTime createdAt,
    this.lastLogin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       createdAt = Value(createdAt);
  static Insertable<UserInDB> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastLogin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (displayName != null) 'displayName': displayName,
      if (role != null) 'role': role,
      if (createdAt != null) 'createdAt': createdAt,
      if (lastLogin != null) 'lastLogin': lastLogin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String?>? displayName,
    Value<String>? role,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastLogin,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['displayName'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    if (lastLogin.present) {
      map['lastLogin'] = Variable<DateTime>(lastLogin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastLogin: $lastLogin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Transactions extends Table with TableInfo<Transactions, TransactionInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Transactions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountIDMeta = const VerificationMeta(
    'accountID',
  );
  late final GeneratedColumn<String> accountID = GeneratedColumn<String>(
    'accountID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES accounts(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<TransactionType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (type IN (\'E\', \'I\', \'T\'))',
      ).withConverter<TransactionType>(Transactions.$convertertype);
  late final GeneratedColumnWithTypeConverter<TransactionStatus?, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (status IN (\'V\', \'P\', \'R\', \'U\'))',
  ).withConverter<TransactionStatus?>(Transactions.$converterstatusn);
  static const VerificationMeta _categoryIDMeta = const VerificationMeta(
    'categoryID',
  );
  late final GeneratedColumn<String> categoryID = GeneratedColumn<String>(
    'categoryID',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'REFERENCES categories(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  late final GeneratedColumn<String> debtId = GeneratedColumn<String>(
    'debtId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'REFERENCES debts(id)ON UPDATE CASCADE ON DELETE SET NULL',
  );
  static const VerificationMeta _valueInDestinyMeta = const VerificationMeta(
    'valueInDestiny',
  );
  late final GeneratedColumn<double> valueInDestiny = GeneratedColumn<double>(
    'valueInDestiny',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _receivingAccountIDMeta =
      const VerificationMeta('receivingAccountID');
  late final GeneratedColumn<String> receivingAccountID =
      GeneratedColumn<String>(
        'receivingAccountID',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints:
            'REFERENCES accounts(id)ON UPDATE CASCADE ON DELETE CASCADE',
      );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'isHidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _exchangeRateAppliedMeta =
      const VerificationMeta('exchangeRateApplied');
  late final GeneratedColumn<double> exchangeRateApplied =
      GeneratedColumn<double>(
        'exchangeRateApplied',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _exchangeRateSourceMeta =
      const VerificationMeta('exchangeRateSource');
  late final GeneratedColumn<String>
  exchangeRateSource = GeneratedColumn<String>(
    'exchangeRateSource',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (exchangeRateSource IN (\'bcv\', \'paralelo\', \'manual\', \'auto_frankfurter\'))',
  );
  static const VerificationMeta _exchangeRateCurrencyMeta =
      const VerificationMeta('exchangeRateCurrency');
  late final GeneratedColumn<String> exchangeRateCurrency =
      GeneratedColumn<String>(
        'exchangeRateCurrency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  static const VerificationMeta _fixedValueMeta = const VerificationMeta(
    'fixedValue',
  );
  late final GeneratedColumn<double> fixedValue = GeneratedColumn<double>(
    'fixedValue',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fixedCurrencyMeta = const VerificationMeta(
    'fixedCurrency',
  );
  late final GeneratedColumn<String> fixedCurrency = GeneratedColumn<String>(
    'fixedCurrency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fixedRateSourceMeta = const VerificationMeta(
    'fixedRateSource',
  );
  late final GeneratedColumn<String> fixedRateSource = GeneratedColumn<String>(
    'fixedRateSource',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'createdBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'REFERENCES users(id)ON UPDATE CASCADE ON DELETE SET NULL',
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modifiedBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'REFERENCES users(id)ON UPDATE CASCADE ON DELETE SET NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT CURRENT_TIMESTAMP',
    defaultValue: const CustomExpression('CURRENT_TIMESTAMP'),
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modifiedAt',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _locLatitudeMeta = const VerificationMeta(
    'locLatitude',
  );
  late final GeneratedColumn<double> locLatitude = GeneratedColumn<double>(
    'locLatitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _locLongitudeMeta = const VerificationMeta(
    'locLongitude',
  );
  late final GeneratedColumn<double> locLongitude = GeneratedColumn<double>(
    'locLongitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _locAddressMeta = const VerificationMeta(
    'locAddress',
  );
  late final GeneratedColumn<String> locAddress = GeneratedColumn<String>(
    'locAddress',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<Periodicity?, String>
  intervalPeriod = GeneratedColumn<String>(
    'intervalPeriod',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (intervalPeriod IN (\'day\', \'week\', \'month\', \'year\'))',
  ).withConverter<Periodicity?>(Transactions.$converterintervalPeriodn);
  static const VerificationMeta _intervalEachMeta = const VerificationMeta(
    'intervalEach',
  );
  late final GeneratedColumn<int> intervalEach = GeneratedColumn<int>(
    'intervalEach',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'endDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _remainingTransactionsMeta =
      const VerificationMeta('remainingTransactions');
  late final GeneratedColumn<int> remainingTransactions = GeneratedColumn<int>(
    'remainingTransactions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    accountID,
    value,
    title,
    notes,
    type,
    status,
    categoryID,
    debtId,
    valueInDestiny,
    receivingAccountID,
    isHidden,
    exchangeRateApplied,
    exchangeRateSource,
    exchangeRateCurrency,
    fixedValue,
    fixedCurrency,
    fixedRateSource,
    createdBy,
    modifiedBy,
    createdAt,
    modifiedAt,
    locLatitude,
    locLongitude,
    locAddress,
    intervalPeriod,
    intervalEach,
    endDate,
    remainingTransactions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('accountID')) {
      context.handle(
        _accountIDMeta,
        accountID.isAcceptableOrUnknown(data['accountID']!, _accountIDMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIDMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('categoryID')) {
      context.handle(
        _categoryIDMeta,
        categoryID.isAcceptableOrUnknown(data['categoryID']!, _categoryIDMeta),
      );
    }
    if (data.containsKey('debtId')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debtId']!, _debtIdMeta),
      );
    }
    if (data.containsKey('valueInDestiny')) {
      context.handle(
        _valueInDestinyMeta,
        valueInDestiny.isAcceptableOrUnknown(
          data['valueInDestiny']!,
          _valueInDestinyMeta,
        ),
      );
    }
    if (data.containsKey('receivingAccountID')) {
      context.handle(
        _receivingAccountIDMeta,
        receivingAccountID.isAcceptableOrUnknown(
          data['receivingAccountID']!,
          _receivingAccountIDMeta,
        ),
      );
    }
    if (data.containsKey('isHidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['isHidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('exchangeRateApplied')) {
      context.handle(
        _exchangeRateAppliedMeta,
        exchangeRateApplied.isAcceptableOrUnknown(
          data['exchangeRateApplied']!,
          _exchangeRateAppliedMeta,
        ),
      );
    }
    if (data.containsKey('exchangeRateSource')) {
      context.handle(
        _exchangeRateSourceMeta,
        exchangeRateSource.isAcceptableOrUnknown(
          data['exchangeRateSource']!,
          _exchangeRateSourceMeta,
        ),
      );
    }
    if (data.containsKey('exchangeRateCurrency')) {
      context.handle(
        _exchangeRateCurrencyMeta,
        exchangeRateCurrency.isAcceptableOrUnknown(
          data['exchangeRateCurrency']!,
          _exchangeRateCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('fixedValue')) {
      context.handle(
        _fixedValueMeta,
        fixedValue.isAcceptableOrUnknown(data['fixedValue']!, _fixedValueMeta),
      );
    }
    if (data.containsKey('fixedCurrency')) {
      context.handle(
        _fixedCurrencyMeta,
        fixedCurrency.isAcceptableOrUnknown(
          data['fixedCurrency']!,
          _fixedCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('fixedRateSource')) {
      context.handle(
        _fixedRateSourceMeta,
        fixedRateSource.isAcceptableOrUnknown(
          data['fixedRateSource']!,
          _fixedRateSourceMeta,
        ),
      );
    }
    if (data.containsKey('createdBy')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta),
      );
    }
    if (data.containsKey('modifiedBy')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modifiedBy']!, _modifiedByMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    }
    if (data.containsKey('modifiedAt')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modifiedAt']!, _modifiedAtMeta),
      );
    }
    if (data.containsKey('locLatitude')) {
      context.handle(
        _locLatitudeMeta,
        locLatitude.isAcceptableOrUnknown(
          data['locLatitude']!,
          _locLatitudeMeta,
        ),
      );
    }
    if (data.containsKey('locLongitude')) {
      context.handle(
        _locLongitudeMeta,
        locLongitude.isAcceptableOrUnknown(
          data['locLongitude']!,
          _locLongitudeMeta,
        ),
      );
    }
    if (data.containsKey('locAddress')) {
      context.handle(
        _locAddressMeta,
        locAddress.isAcceptableOrUnknown(data['locAddress']!, _locAddressMeta),
      );
    }
    if (data.containsKey('intervalEach')) {
      context.handle(
        _intervalEachMeta,
        intervalEach.isAcceptableOrUnknown(
          data['intervalEach']!,
          _intervalEachMeta,
        ),
      );
    }
    if (data.containsKey('endDate')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['endDate']!, _endDateMeta),
      );
    }
    if (data.containsKey('remainingTransactions')) {
      context.handle(
        _remainingTransactionsMeta,
        remainingTransactions.isAcceptableOrUnknown(
          data['remainingTransactions']!,
          _remainingTransactionsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accountID'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      type: Transactions.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      status: Transactions.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
      categoryID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoryID'],
      ),
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}debtId'],
      ),
      valueInDestiny: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valueInDestiny'],
      ),
      receivingAccountID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receivingAccountID'],
      ),
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isHidden'],
      )!,
      exchangeRateApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exchangeRateApplied'],
      ),
      exchangeRateSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchangeRateSource'],
      ),
      exchangeRateCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchangeRateCurrency'],
      ),
      fixedValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fixedValue'],
      ),
      fixedCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fixedCurrency'],
      ),
      fixedRateSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fixedRateSource'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdBy'],
      ),
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modifiedBy'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modifiedAt'],
      ),
      locLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}locLatitude'],
      ),
      locLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}locLongitude'],
      ),
      locAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locAddress'],
      ),
      intervalPeriod: Transactions.$converterintervalPeriodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}intervalPeriod'],
        ),
      ),
      intervalEach: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervalEach'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}endDate'],
      ),
      remainingTransactions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remainingTransactions'],
      ),
    );
  }

  @override
  Transactions createAlias(String alias) {
    return Transactions(attachedDatabase, alias);
  }

  static TypeConverter<TransactionType, String> $convertertype =
      CustomEnumConverter(TransactionType.values);
  static TypeConverter<TransactionStatus, String> $converterstatus =
      CustomEnumConverter(TransactionStatus.values);
  static TypeConverter<TransactionStatus?, String?> $converterstatusn =
      NullAwareTypeConverter.wrap($converterstatus);
  static JsonTypeConverter2<Periodicity, String, String>
  $converterintervalPeriod = const EnumNameConverter<Periodicity>(
    Periodicity.values,
  );
  static JsonTypeConverter2<Periodicity?, String?, String?>
  $converterintervalPeriodn = JsonTypeConverter2.asNullable(
    $converterintervalPeriod,
  );
  @override
  List<String> get customConstraints => const [
    'CHECK((receivingAccountID IS NULL)!=(categoryID IS NULL))',
    'CHECK((intervalPeriod IS NULL)==(intervalEach IS NULL))',
    'CHECK((intervalPeriod IS NOT NULL)OR(endDate IS NULL))',
    'CHECK((intervalPeriod IS NOT NULL)OR(remainingTransactions IS NULL))',
    'CHECK((locLongitude IS NULL AND locLatitude IS NULL)OR(locLongitude IS NOT NULL AND locLatitude IS NOT NULL))',
    'CHECK((locAddress IS NULL)OR(locLatitude IS NOT NULL AND locLongitude IS NOT NULL))',
    'CHECK(categoryID IS NULL OR valueInDestiny IS NULL)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TransactionInDB extends DataClass implements Insertable<TransactionInDB> {
  final String id;

  /// Date on which the payment of this transaction was made
  final DateTime date;
  final String accountID;

  /// Monetary amount related to this transaction, in the currency of its account
  final double value;

  /// Title or main label of this transaction. If not defined, the category name is used normally as fallback
  final String? title;

  /// Some description, notes or extra info about the transaction.
  final String? notes;

  /// Whether the transacton is an income, an expense or a transfer
  final TransactionType type;
  final TransactionStatus? status;
  final String? categoryID;

  /// If this transaction is related to a debt, the ID of the debt. This field is independent of the account and category fields, so it can be used in transactions of different accounts and categories as long as they are related to the same debt. It will be null for transactions that are not related to any debt.
  final String? debtId;
  final double? valueInDestiny;
  final String? receivingAccountID;
  final bool isHidden;

  /// The exchange rate that was applied when this transaction was created. In a transfer, how many units of the receiving currency one unit of the origin is worth.
  /// In the rest, how much of exchangeRateCurrency one unit of the account is worth.
  final double? exchangeRateApplied;

  /// The source of the exchange rate applied to this transaction.
  /// Lowercase canonical (post v28 migration). Legacy 'auto' is migrated to
  /// 'auto_frankfurter'. See RateSource enum.
  final String? exchangeRateSource;

  /// In incomes and expenses, the currency that exchangeRateApplied converts to (the preferred one when it was saved).
  /// Null when it is unknown, and in the transfers, where it is the currency of the receiving account
  final String? exchangeRateCurrency;

  /// Only in the recurrent incomes and expenses agreed in another currency than the one of the account ("120 dollars, paid in bolivars").
  /// `value` is then only an estimate: each payment is calculated with the rate of its day. It has the same sign as `value`.
  final double? fixedValue;
  final String? fixedCurrency;

  /// The Venezuelan market of that rate ('bcv' or 'paralelo'). Null when there are no bolivars.
  final String? fixedRateSource;

  ///--------- Audit data --------------
  /// User who created this transaction (Firebase UID)
  final String? createdBy;

  /// User who last modified this transaction (Firebase UID)
  final String? modifiedBy;

  /// Timestamp when this transaction was created
  final DateTime createdAt;

  /// Timestamp when this transaction was last modified
  final DateTime? modifiedAt;

  ///--------- Location data --------------
  /// Latitude of the location where the transaction occurred
  final double? locLatitude;

  /// Longitude of the location where the transaction occurred
  final double? locLongitude;

  /// Address, name or description of the location where the transaction occurred
  final String? locAddress;

  ///----------- Recurrency data ---------------
  /// The time range with which new transactions to be paid will appear (weekly, monthly...)
  final Periodicity? intervalPeriod;

  /// Within the time range chosen in the `intervalPeriod` attribute, every few times new transactions will appear to be paid. For example, putting a 2 here and having monthly as `intervalPeriod`, new payments will appear every two months
  final int? intervalEach;

  /// Date until which payments will continue to appear. If this field or the `remainingTransactions` field is not specified, the recurring transaction will never end.
  final DateTime? endDate;

  /// Number of payments remaining. This value must dicrease by one in the case a new payment is done within this rule. If this field or the `endDate` field is not specified, the recurring transaction will never end.
  final int? remainingTransactions;
  const TransactionInDB({
    required this.id,
    required this.date,
    required this.accountID,
    required this.value,
    this.title,
    this.notes,
    required this.type,
    this.status,
    this.categoryID,
    this.debtId,
    this.valueInDestiny,
    this.receivingAccountID,
    required this.isHidden,
    this.exchangeRateApplied,
    this.exchangeRateSource,
    this.exchangeRateCurrency,
    this.fixedValue,
    this.fixedCurrency,
    this.fixedRateSource,
    this.createdBy,
    this.modifiedBy,
    required this.createdAt,
    this.modifiedAt,
    this.locLatitude,
    this.locLongitude,
    this.locAddress,
    this.intervalPeriod,
    this.intervalEach,
    this.endDate,
    this.remainingTransactions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['accountID'] = Variable<String>(accountID);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['type'] = Variable<String>(Transactions.$convertertype.toSql(type));
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        Transactions.$converterstatusn.toSql(status),
      );
    }
    if (!nullToAbsent || categoryID != null) {
      map['categoryID'] = Variable<String>(categoryID);
    }
    if (!nullToAbsent || debtId != null) {
      map['debtId'] = Variable<String>(debtId);
    }
    if (!nullToAbsent || valueInDestiny != null) {
      map['valueInDestiny'] = Variable<double>(valueInDestiny);
    }
    if (!nullToAbsent || receivingAccountID != null) {
      map['receivingAccountID'] = Variable<String>(receivingAccountID);
    }
    map['isHidden'] = Variable<bool>(isHidden);
    if (!nullToAbsent || exchangeRateApplied != null) {
      map['exchangeRateApplied'] = Variable<double>(exchangeRateApplied);
    }
    if (!nullToAbsent || exchangeRateSource != null) {
      map['exchangeRateSource'] = Variable<String>(exchangeRateSource);
    }
    if (!nullToAbsent || exchangeRateCurrency != null) {
      map['exchangeRateCurrency'] = Variable<String>(exchangeRateCurrency);
    }
    if (!nullToAbsent || fixedValue != null) {
      map['fixedValue'] = Variable<double>(fixedValue);
    }
    if (!nullToAbsent || fixedCurrency != null) {
      map['fixedCurrency'] = Variable<String>(fixedCurrency);
    }
    if (!nullToAbsent || fixedRateSource != null) {
      map['fixedRateSource'] = Variable<String>(fixedRateSource);
    }
    if (!nullToAbsent || createdBy != null) {
      map['createdBy'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || modifiedBy != null) {
      map['modifiedBy'] = Variable<String>(modifiedBy);
    }
    map['createdAt'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || modifiedAt != null) {
      map['modifiedAt'] = Variable<DateTime>(modifiedAt);
    }
    if (!nullToAbsent || locLatitude != null) {
      map['locLatitude'] = Variable<double>(locLatitude);
    }
    if (!nullToAbsent || locLongitude != null) {
      map['locLongitude'] = Variable<double>(locLongitude);
    }
    if (!nullToAbsent || locAddress != null) {
      map['locAddress'] = Variable<String>(locAddress);
    }
    if (!nullToAbsent || intervalPeriod != null) {
      map['intervalPeriod'] = Variable<String>(
        Transactions.$converterintervalPeriodn.toSql(intervalPeriod),
      );
    }
    if (!nullToAbsent || intervalEach != null) {
      map['intervalEach'] = Variable<int>(intervalEach);
    }
    if (!nullToAbsent || endDate != null) {
      map['endDate'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || remainingTransactions != null) {
      map['remainingTransactions'] = Variable<int>(remainingTransactions);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      date: Value(date),
      accountID: Value(accountID),
      value: Value(value),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      type: Value(type),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      categoryID: categoryID == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryID),
      debtId: debtId == null && nullToAbsent
          ? const Value.absent()
          : Value(debtId),
      valueInDestiny: valueInDestiny == null && nullToAbsent
          ? const Value.absent()
          : Value(valueInDestiny),
      receivingAccountID: receivingAccountID == null && nullToAbsent
          ? const Value.absent()
          : Value(receivingAccountID),
      isHidden: Value(isHidden),
      exchangeRateApplied: exchangeRateApplied == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeRateApplied),
      exchangeRateSource: exchangeRateSource == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeRateSource),
      exchangeRateCurrency: exchangeRateCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeRateCurrency),
      fixedValue: fixedValue == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedValue),
      fixedCurrency: fixedCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedCurrency),
      fixedRateSource: fixedRateSource == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedRateSource),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      modifiedBy: modifiedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedBy),
      createdAt: Value(createdAt),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      locLatitude: locLatitude == null && nullToAbsent
          ? const Value.absent()
          : Value(locLatitude),
      locLongitude: locLongitude == null && nullToAbsent
          ? const Value.absent()
          : Value(locLongitude),
      locAddress: locAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(locAddress),
      intervalPeriod: intervalPeriod == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalPeriod),
      intervalEach: intervalEach == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalEach),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      remainingTransactions: remainingTransactions == null && nullToAbsent
          ? const Value.absent()
          : Value(remainingTransactions),
    );
  }

  factory TransactionInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionInDB(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountID: serializer.fromJson<String>(json['accountID']),
      value: serializer.fromJson<double>(json['value']),
      title: serializer.fromJson<String?>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      type: serializer.fromJson<TransactionType>(json['type']),
      status: serializer.fromJson<TransactionStatus?>(json['status']),
      categoryID: serializer.fromJson<String?>(json['categoryID']),
      debtId: serializer.fromJson<String?>(json['debtId']),
      valueInDestiny: serializer.fromJson<double?>(json['valueInDestiny']),
      receivingAccountID: serializer.fromJson<String?>(
        json['receivingAccountID'],
      ),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      exchangeRateApplied: serializer.fromJson<double?>(
        json['exchangeRateApplied'],
      ),
      exchangeRateSource: serializer.fromJson<String?>(
        json['exchangeRateSource'],
      ),
      exchangeRateCurrency: serializer.fromJson<String?>(
        json['exchangeRateCurrency'],
      ),
      fixedValue: serializer.fromJson<double?>(json['fixedValue']),
      fixedCurrency: serializer.fromJson<String?>(json['fixedCurrency']),
      fixedRateSource: serializer.fromJson<String?>(json['fixedRateSource']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      modifiedBy: serializer.fromJson<String?>(json['modifiedBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
      locLatitude: serializer.fromJson<double?>(json['locLatitude']),
      locLongitude: serializer.fromJson<double?>(json['locLongitude']),
      locAddress: serializer.fromJson<String?>(json['locAddress']),
      intervalPeriod: Transactions.$converterintervalPeriodn.fromJson(
        serializer.fromJson<String?>(json['intervalPeriod']),
      ),
      intervalEach: serializer.fromJson<int?>(json['intervalEach']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      remainingTransactions: serializer.fromJson<int?>(
        json['remainingTransactions'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'accountID': serializer.toJson<String>(accountID),
      'value': serializer.toJson<double>(value),
      'title': serializer.toJson<String?>(title),
      'notes': serializer.toJson<String?>(notes),
      'type': serializer.toJson<TransactionType>(type),
      'status': serializer.toJson<TransactionStatus?>(status),
      'categoryID': serializer.toJson<String?>(categoryID),
      'debtId': serializer.toJson<String?>(debtId),
      'valueInDestiny': serializer.toJson<double?>(valueInDestiny),
      'receivingAccountID': serializer.toJson<String?>(receivingAccountID),
      'isHidden': serializer.toJson<bool>(isHidden),
      'exchangeRateApplied': serializer.toJson<double?>(exchangeRateApplied),
      'exchangeRateSource': serializer.toJson<String?>(exchangeRateSource),
      'exchangeRateCurrency': serializer.toJson<String?>(exchangeRateCurrency),
      'fixedValue': serializer.toJson<double?>(fixedValue),
      'fixedCurrency': serializer.toJson<String?>(fixedCurrency),
      'fixedRateSource': serializer.toJson<String?>(fixedRateSource),
      'createdBy': serializer.toJson<String?>(createdBy),
      'modifiedBy': serializer.toJson<String?>(modifiedBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
      'locLatitude': serializer.toJson<double?>(locLatitude),
      'locLongitude': serializer.toJson<double?>(locLongitude),
      'locAddress': serializer.toJson<String?>(locAddress),
      'intervalPeriod': serializer.toJson<String?>(
        Transactions.$converterintervalPeriodn.toJson(intervalPeriod),
      ),
      'intervalEach': serializer.toJson<int?>(intervalEach),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'remainingTransactions': serializer.toJson<int?>(remainingTransactions),
    };
  }

  TransactionInDB copyWith({
    String? id,
    DateTime? date,
    String? accountID,
    double? value,
    Value<String?> title = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    TransactionType? type,
    Value<TransactionStatus?> status = const Value.absent(),
    Value<String?> categoryID = const Value.absent(),
    Value<String?> debtId = const Value.absent(),
    Value<double?> valueInDestiny = const Value.absent(),
    Value<String?> receivingAccountID = const Value.absent(),
    bool? isHidden,
    Value<double?> exchangeRateApplied = const Value.absent(),
    Value<String?> exchangeRateSource = const Value.absent(),
    Value<String?> exchangeRateCurrency = const Value.absent(),
    Value<double?> fixedValue = const Value.absent(),
    Value<String?> fixedCurrency = const Value.absent(),
    Value<String?> fixedRateSource = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    Value<String?> modifiedBy = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> modifiedAt = const Value.absent(),
    Value<double?> locLatitude = const Value.absent(),
    Value<double?> locLongitude = const Value.absent(),
    Value<String?> locAddress = const Value.absent(),
    Value<Periodicity?> intervalPeriod = const Value.absent(),
    Value<int?> intervalEach = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
    Value<int?> remainingTransactions = const Value.absent(),
  }) => TransactionInDB(
    id: id ?? this.id,
    date: date ?? this.date,
    accountID: accountID ?? this.accountID,
    value: value ?? this.value,
    title: title.present ? title.value : this.title,
    notes: notes.present ? notes.value : this.notes,
    type: type ?? this.type,
    status: status.present ? status.value : this.status,
    categoryID: categoryID.present ? categoryID.value : this.categoryID,
    debtId: debtId.present ? debtId.value : this.debtId,
    valueInDestiny: valueInDestiny.present
        ? valueInDestiny.value
        : this.valueInDestiny,
    receivingAccountID: receivingAccountID.present
        ? receivingAccountID.value
        : this.receivingAccountID,
    isHidden: isHidden ?? this.isHidden,
    exchangeRateApplied: exchangeRateApplied.present
        ? exchangeRateApplied.value
        : this.exchangeRateApplied,
    exchangeRateSource: exchangeRateSource.present
        ? exchangeRateSource.value
        : this.exchangeRateSource,
    exchangeRateCurrency: exchangeRateCurrency.present
        ? exchangeRateCurrency.value
        : this.exchangeRateCurrency,
    fixedValue: fixedValue.present ? fixedValue.value : this.fixedValue,
    fixedCurrency: fixedCurrency.present
        ? fixedCurrency.value
        : this.fixedCurrency,
    fixedRateSource: fixedRateSource.present
        ? fixedRateSource.value
        : this.fixedRateSource,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    modifiedBy: modifiedBy.present ? modifiedBy.value : this.modifiedBy,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    locLatitude: locLatitude.present ? locLatitude.value : this.locLatitude,
    locLongitude: locLongitude.present ? locLongitude.value : this.locLongitude,
    locAddress: locAddress.present ? locAddress.value : this.locAddress,
    intervalPeriod: intervalPeriod.present
        ? intervalPeriod.value
        : this.intervalPeriod,
    intervalEach: intervalEach.present ? intervalEach.value : this.intervalEach,
    endDate: endDate.present ? endDate.value : this.endDate,
    remainingTransactions: remainingTransactions.present
        ? remainingTransactions.value
        : this.remainingTransactions,
  );
  TransactionInDB copyWithCompanion(TransactionsCompanion data) {
    return TransactionInDB(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      accountID: data.accountID.present ? data.accountID.value : this.accountID,
      value: data.value.present ? data.value.value : this.value,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      categoryID: data.categoryID.present
          ? data.categoryID.value
          : this.categoryID,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      valueInDestiny: data.valueInDestiny.present
          ? data.valueInDestiny.value
          : this.valueInDestiny,
      receivingAccountID: data.receivingAccountID.present
          ? data.receivingAccountID.value
          : this.receivingAccountID,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      exchangeRateApplied: data.exchangeRateApplied.present
          ? data.exchangeRateApplied.value
          : this.exchangeRateApplied,
      exchangeRateSource: data.exchangeRateSource.present
          ? data.exchangeRateSource.value
          : this.exchangeRateSource,
      exchangeRateCurrency: data.exchangeRateCurrency.present
          ? data.exchangeRateCurrency.value
          : this.exchangeRateCurrency,
      fixedValue: data.fixedValue.present
          ? data.fixedValue.value
          : this.fixedValue,
      fixedCurrency: data.fixedCurrency.present
          ? data.fixedCurrency.value
          : this.fixedCurrency,
      fixedRateSource: data.fixedRateSource.present
          ? data.fixedRateSource.value
          : this.fixedRateSource,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      locLatitude: data.locLatitude.present
          ? data.locLatitude.value
          : this.locLatitude,
      locLongitude: data.locLongitude.present
          ? data.locLongitude.value
          : this.locLongitude,
      locAddress: data.locAddress.present
          ? data.locAddress.value
          : this.locAddress,
      intervalPeriod: data.intervalPeriod.present
          ? data.intervalPeriod.value
          : this.intervalPeriod,
      intervalEach: data.intervalEach.present
          ? data.intervalEach.value
          : this.intervalEach,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      remainingTransactions: data.remainingTransactions.present
          ? data.remainingTransactions.value
          : this.remainingTransactions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionInDB(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('accountID: $accountID, ')
          ..write('value: $value, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('categoryID: $categoryID, ')
          ..write('debtId: $debtId, ')
          ..write('valueInDestiny: $valueInDestiny, ')
          ..write('receivingAccountID: $receivingAccountID, ')
          ..write('isHidden: $isHidden, ')
          ..write('exchangeRateApplied: $exchangeRateApplied, ')
          ..write('exchangeRateSource: $exchangeRateSource, ')
          ..write('exchangeRateCurrency: $exchangeRateCurrency, ')
          ..write('fixedValue: $fixedValue, ')
          ..write('fixedCurrency: $fixedCurrency, ')
          ..write('fixedRateSource: $fixedRateSource, ')
          ..write('createdBy: $createdBy, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('locLatitude: $locLatitude, ')
          ..write('locLongitude: $locLongitude, ')
          ..write('locAddress: $locAddress, ')
          ..write('intervalPeriod: $intervalPeriod, ')
          ..write('intervalEach: $intervalEach, ')
          ..write('endDate: $endDate, ')
          ..write('remainingTransactions: $remainingTransactions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    date,
    accountID,
    value,
    title,
    notes,
    type,
    status,
    categoryID,
    debtId,
    valueInDestiny,
    receivingAccountID,
    isHidden,
    exchangeRateApplied,
    exchangeRateSource,
    exchangeRateCurrency,
    fixedValue,
    fixedCurrency,
    fixedRateSource,
    createdBy,
    modifiedBy,
    createdAt,
    modifiedAt,
    locLatitude,
    locLongitude,
    locAddress,
    intervalPeriod,
    intervalEach,
    endDate,
    remainingTransactions,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionInDB &&
          other.id == this.id &&
          other.date == this.date &&
          other.accountID == this.accountID &&
          other.value == this.value &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.type == this.type &&
          other.status == this.status &&
          other.categoryID == this.categoryID &&
          other.debtId == this.debtId &&
          other.valueInDestiny == this.valueInDestiny &&
          other.receivingAccountID == this.receivingAccountID &&
          other.isHidden == this.isHidden &&
          other.exchangeRateApplied == this.exchangeRateApplied &&
          other.exchangeRateSource == this.exchangeRateSource &&
          other.exchangeRateCurrency == this.exchangeRateCurrency &&
          other.fixedValue == this.fixedValue &&
          other.fixedCurrency == this.fixedCurrency &&
          other.fixedRateSource == this.fixedRateSource &&
          other.createdBy == this.createdBy &&
          other.modifiedBy == this.modifiedBy &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.locLatitude == this.locLatitude &&
          other.locLongitude == this.locLongitude &&
          other.locAddress == this.locAddress &&
          other.intervalPeriod == this.intervalPeriod &&
          other.intervalEach == this.intervalEach &&
          other.endDate == this.endDate &&
          other.remainingTransactions == this.remainingTransactions);
}

class TransactionsCompanion extends UpdateCompanion<TransactionInDB> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> accountID;
  final Value<double> value;
  final Value<String?> title;
  final Value<String?> notes;
  final Value<TransactionType> type;
  final Value<TransactionStatus?> status;
  final Value<String?> categoryID;
  final Value<String?> debtId;
  final Value<double?> valueInDestiny;
  final Value<String?> receivingAccountID;
  final Value<bool> isHidden;
  final Value<double?> exchangeRateApplied;
  final Value<String?> exchangeRateSource;
  final Value<String?> exchangeRateCurrency;
  final Value<double?> fixedValue;
  final Value<String?> fixedCurrency;
  final Value<String?> fixedRateSource;
  final Value<String?> createdBy;
  final Value<String?> modifiedBy;
  final Value<DateTime> createdAt;
  final Value<DateTime?> modifiedAt;
  final Value<double?> locLatitude;
  final Value<double?> locLongitude;
  final Value<String?> locAddress;
  final Value<Periodicity?> intervalPeriod;
  final Value<int?> intervalEach;
  final Value<DateTime?> endDate;
  final Value<int?> remainingTransactions;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.accountID = const Value.absent(),
    this.value = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.categoryID = const Value.absent(),
    this.debtId = const Value.absent(),
    this.valueInDestiny = const Value.absent(),
    this.receivingAccountID = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.exchangeRateApplied = const Value.absent(),
    this.exchangeRateSource = const Value.absent(),
    this.exchangeRateCurrency = const Value.absent(),
    this.fixedValue = const Value.absent(),
    this.fixedCurrency = const Value.absent(),
    this.fixedRateSource = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.locLatitude = const Value.absent(),
    this.locLongitude = const Value.absent(),
    this.locAddress = const Value.absent(),
    this.intervalPeriod = const Value.absent(),
    this.intervalEach = const Value.absent(),
    this.endDate = const Value.absent(),
    this.remainingTransactions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required DateTime date,
    required String accountID,
    required double value,
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    required TransactionType type,
    this.status = const Value.absent(),
    this.categoryID = const Value.absent(),
    this.debtId = const Value.absent(),
    this.valueInDestiny = const Value.absent(),
    this.receivingAccountID = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.exchangeRateApplied = const Value.absent(),
    this.exchangeRateSource = const Value.absent(),
    this.exchangeRateCurrency = const Value.absent(),
    this.fixedValue = const Value.absent(),
    this.fixedCurrency = const Value.absent(),
    this.fixedRateSource = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.locLatitude = const Value.absent(),
    this.locLongitude = const Value.absent(),
    this.locAddress = const Value.absent(),
    this.intervalPeriod = const Value.absent(),
    this.intervalEach = const Value.absent(),
    this.endDate = const Value.absent(),
    this.remainingTransactions = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       accountID = Value(accountID),
       value = Value(value),
       type = Value(type);
  static Insertable<TransactionInDB> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? accountID,
    Expression<double>? value,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? categoryID,
    Expression<String>? debtId,
    Expression<double>? valueInDestiny,
    Expression<String>? receivingAccountID,
    Expression<bool>? isHidden,
    Expression<double>? exchangeRateApplied,
    Expression<String>? exchangeRateSource,
    Expression<String>? exchangeRateCurrency,
    Expression<double>? fixedValue,
    Expression<String>? fixedCurrency,
    Expression<String>? fixedRateSource,
    Expression<String>? createdBy,
    Expression<String>? modifiedBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<double>? locLatitude,
    Expression<double>? locLongitude,
    Expression<String>? locAddress,
    Expression<String>? intervalPeriod,
    Expression<int>? intervalEach,
    Expression<DateTime>? endDate,
    Expression<int>? remainingTransactions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (accountID != null) 'accountID': accountID,
      if (value != null) 'value': value,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (categoryID != null) 'categoryID': categoryID,
      if (debtId != null) 'debtId': debtId,
      if (valueInDestiny != null) 'valueInDestiny': valueInDestiny,
      if (receivingAccountID != null) 'receivingAccountID': receivingAccountID,
      if (isHidden != null) 'isHidden': isHidden,
      if (exchangeRateApplied != null)
        'exchangeRateApplied': exchangeRateApplied,
      if (exchangeRateSource != null) 'exchangeRateSource': exchangeRateSource,
      if (exchangeRateCurrency != null)
        'exchangeRateCurrency': exchangeRateCurrency,
      if (fixedValue != null) 'fixedValue': fixedValue,
      if (fixedCurrency != null) 'fixedCurrency': fixedCurrency,
      if (fixedRateSource != null) 'fixedRateSource': fixedRateSource,
      if (createdBy != null) 'createdBy': createdBy,
      if (modifiedBy != null) 'modifiedBy': modifiedBy,
      if (createdAt != null) 'createdAt': createdAt,
      if (modifiedAt != null) 'modifiedAt': modifiedAt,
      if (locLatitude != null) 'locLatitude': locLatitude,
      if (locLongitude != null) 'locLongitude': locLongitude,
      if (locAddress != null) 'locAddress': locAddress,
      if (intervalPeriod != null) 'intervalPeriod': intervalPeriod,
      if (intervalEach != null) 'intervalEach': intervalEach,
      if (endDate != null) 'endDate': endDate,
      if (remainingTransactions != null)
        'remainingTransactions': remainingTransactions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<String>? accountID,
    Value<double>? value,
    Value<String?>? title,
    Value<String?>? notes,
    Value<TransactionType>? type,
    Value<TransactionStatus?>? status,
    Value<String?>? categoryID,
    Value<String?>? debtId,
    Value<double?>? valueInDestiny,
    Value<String?>? receivingAccountID,
    Value<bool>? isHidden,
    Value<double?>? exchangeRateApplied,
    Value<String?>? exchangeRateSource,
    Value<String?>? exchangeRateCurrency,
    Value<double?>? fixedValue,
    Value<String?>? fixedCurrency,
    Value<String?>? fixedRateSource,
    Value<String?>? createdBy,
    Value<String?>? modifiedBy,
    Value<DateTime>? createdAt,
    Value<DateTime?>? modifiedAt,
    Value<double?>? locLatitude,
    Value<double?>? locLongitude,
    Value<String?>? locAddress,
    Value<Periodicity?>? intervalPeriod,
    Value<int?>? intervalEach,
    Value<DateTime?>? endDate,
    Value<int?>? remainingTransactions,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      accountID: accountID ?? this.accountID,
      value: value ?? this.value,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      type: type ?? this.type,
      status: status ?? this.status,
      categoryID: categoryID ?? this.categoryID,
      debtId: debtId ?? this.debtId,
      valueInDestiny: valueInDestiny ?? this.valueInDestiny,
      receivingAccountID: receivingAccountID ?? this.receivingAccountID,
      isHidden: isHidden ?? this.isHidden,
      exchangeRateApplied: exchangeRateApplied ?? this.exchangeRateApplied,
      exchangeRateSource: exchangeRateSource ?? this.exchangeRateSource,
      exchangeRateCurrency: exchangeRateCurrency ?? this.exchangeRateCurrency,
      fixedValue: fixedValue ?? this.fixedValue,
      fixedCurrency: fixedCurrency ?? this.fixedCurrency,
      fixedRateSource: fixedRateSource ?? this.fixedRateSource,
      createdBy: createdBy ?? this.createdBy,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      locLatitude: locLatitude ?? this.locLatitude,
      locLongitude: locLongitude ?? this.locLongitude,
      locAddress: locAddress ?? this.locAddress,
      intervalPeriod: intervalPeriod ?? this.intervalPeriod,
      intervalEach: intervalEach ?? this.intervalEach,
      endDate: endDate ?? this.endDate,
      remainingTransactions:
          remainingTransactions ?? this.remainingTransactions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountID.present) {
      map['accountID'] = Variable<String>(accountID.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        Transactions.$convertertype.toSql(type.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        Transactions.$converterstatusn.toSql(status.value),
      );
    }
    if (categoryID.present) {
      map['categoryID'] = Variable<String>(categoryID.value);
    }
    if (debtId.present) {
      map['debtId'] = Variable<String>(debtId.value);
    }
    if (valueInDestiny.present) {
      map['valueInDestiny'] = Variable<double>(valueInDestiny.value);
    }
    if (receivingAccountID.present) {
      map['receivingAccountID'] = Variable<String>(receivingAccountID.value);
    }
    if (isHidden.present) {
      map['isHidden'] = Variable<bool>(isHidden.value);
    }
    if (exchangeRateApplied.present) {
      map['exchangeRateApplied'] = Variable<double>(exchangeRateApplied.value);
    }
    if (exchangeRateSource.present) {
      map['exchangeRateSource'] = Variable<String>(exchangeRateSource.value);
    }
    if (exchangeRateCurrency.present) {
      map['exchangeRateCurrency'] = Variable<String>(
        exchangeRateCurrency.value,
      );
    }
    if (fixedValue.present) {
      map['fixedValue'] = Variable<double>(fixedValue.value);
    }
    if (fixedCurrency.present) {
      map['fixedCurrency'] = Variable<String>(fixedCurrency.value);
    }
    if (fixedRateSource.present) {
      map['fixedRateSource'] = Variable<String>(fixedRateSource.value);
    }
    if (createdBy.present) {
      map['createdBy'] = Variable<String>(createdBy.value);
    }
    if (modifiedBy.present) {
      map['modifiedBy'] = Variable<String>(modifiedBy.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modifiedAt'] = Variable<DateTime>(modifiedAt.value);
    }
    if (locLatitude.present) {
      map['locLatitude'] = Variable<double>(locLatitude.value);
    }
    if (locLongitude.present) {
      map['locLongitude'] = Variable<double>(locLongitude.value);
    }
    if (locAddress.present) {
      map['locAddress'] = Variable<String>(locAddress.value);
    }
    if (intervalPeriod.present) {
      map['intervalPeriod'] = Variable<String>(
        Transactions.$converterintervalPeriodn.toSql(intervalPeriod.value),
      );
    }
    if (intervalEach.present) {
      map['intervalEach'] = Variable<int>(intervalEach.value);
    }
    if (endDate.present) {
      map['endDate'] = Variable<DateTime>(endDate.value);
    }
    if (remainingTransactions.present) {
      map['remainingTransactions'] = Variable<int>(remainingTransactions.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('accountID: $accountID, ')
          ..write('value: $value, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('categoryID: $categoryID, ')
          ..write('debtId: $debtId, ')
          ..write('valueInDestiny: $valueInDestiny, ')
          ..write('receivingAccountID: $receivingAccountID, ')
          ..write('isHidden: $isHidden, ')
          ..write('exchangeRateApplied: $exchangeRateApplied, ')
          ..write('exchangeRateSource: $exchangeRateSource, ')
          ..write('exchangeRateCurrency: $exchangeRateCurrency, ')
          ..write('fixedValue: $fixedValue, ')
          ..write('fixedCurrency: $fixedCurrency, ')
          ..write('fixedRateSource: $fixedRateSource, ')
          ..write('createdBy: $createdBy, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('locLatitude: $locLatitude, ')
          ..write('locLongitude: $locLongitude, ')
          ..write('locAddress: $locAddress, ')
          ..write('intervalPeriod: $intervalPeriod, ')
          ..write('intervalEach: $intervalEach, ')
          ..write('endDate: $endDate, ')
          ..write('remainingTransactions: $remainingTransactions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tags extends Table with TableInfo<Tags, TagInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tags(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'UNIQUE NOT NULL',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'displayOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    displayOrder,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('displayOrder')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['displayOrder']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displayOrder'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  Tags createAlias(String alias) {
    return Tags(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TagInDB extends DataClass implements Insertable<TagInDB> {
  final String id;

  /// The name of the tag
  final String name;

  /// The display color of the tag
  final String color;

  /// The display order when listing tag
  final int displayOrder;

  /// The description of the tag
  final String? description;
  const TagInDB({
    required this.id,
    required this.name,
    required this.color,
    required this.displayOrder,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    map['displayOrder'] = Variable<int>(displayOrder);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      color: Value(color),
      displayOrder: Value(displayOrder),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory TagInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'description': serializer.toJson<String?>(description),
    };
  }

  TagInDB copyWith({
    String? id,
    String? name,
    String? color,
    int? displayOrder,
    Value<String?> description = const Value.absent(),
  }) => TagInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    displayOrder: displayOrder ?? this.displayOrder,
    description: description.present ? description.value : this.description,
  );
  TagInDB copyWithCompanion(TagsCompanion data) {
    return TagInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, color, displayOrder, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.displayOrder == this.displayOrder &&
          other.description == this.description);
}

class TagsCompanion extends UpdateCompanion<TagInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> color;
  final Value<int> displayOrder;
  final Value<String?> description;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    required String color,
    required int displayOrder,
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       color = Value(color),
       displayOrder = Value(displayOrder);
  static Insertable<TagInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<int>? displayOrder,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? color,
    Value<int>? displayOrder,
    Value<String?>? description,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      displayOrder: displayOrder ?? this.displayOrder,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (displayOrder.present) {
      map['displayOrder'] = Variable<int>(displayOrder.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionTags extends Table
    with TableInfo<TransactionTags, TransactionTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionTags(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIDMeta = const VerificationMeta(
    'transactionID',
  );
  late final GeneratedColumn<String> transactionID = GeneratedColumn<String>(
    'transactionID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES transactions(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _tagIDMeta = const VerificationMeta('tagID');
  late final GeneratedColumn<String> tagID = GeneratedColumn<String>(
    'tagID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES tags(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [transactionID, tagID];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactionTags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transactionID')) {
      context.handle(
        _transactionIDMeta,
        transactionID.isAcceptableOrUnknown(
          data['transactionID']!,
          _transactionIDMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIDMeta);
    }
    if (data.containsKey('tagID')) {
      context.handle(
        _tagIDMeta,
        tagID.isAcceptableOrUnknown(data['tagID']!, _tagIDMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIDMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  TransactionTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionTag(
      transactionID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transactionID'],
      )!,
      tagID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tagID'],
      )!,
    );
  }

  @override
  TransactionTags createAlias(String alias) {
    return TransactionTags(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TransactionTag extends DataClass implements Insertable<TransactionTag> {
  final String transactionID;
  final String tagID;
  const TransactionTag({required this.transactionID, required this.tagID});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transactionID'] = Variable<String>(transactionID);
    map['tagID'] = Variable<String>(tagID);
    return map;
  }

  TransactionTagsCompanion toCompanion(bool nullToAbsent) {
    return TransactionTagsCompanion(
      transactionID: Value(transactionID),
      tagID: Value(tagID),
    );
  }

  factory TransactionTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionTag(
      transactionID: serializer.fromJson<String>(json['transactionID']),
      tagID: serializer.fromJson<String>(json['tagID']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transactionID': serializer.toJson<String>(transactionID),
      'tagID': serializer.toJson<String>(tagID),
    };
  }

  TransactionTag copyWith({String? transactionID, String? tagID}) =>
      TransactionTag(
        transactionID: transactionID ?? this.transactionID,
        tagID: tagID ?? this.tagID,
      );
  TransactionTag copyWithCompanion(TransactionTagsCompanion data) {
    return TransactionTag(
      transactionID: data.transactionID.present
          ? data.transactionID.value
          : this.transactionID,
      tagID: data.tagID.present ? data.tagID.value : this.tagID,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionTag(')
          ..write('transactionID: $transactionID, ')
          ..write('tagID: $tagID')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(transactionID, tagID);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionTag &&
          other.transactionID == this.transactionID &&
          other.tagID == this.tagID);
}

class TransactionTagsCompanion extends UpdateCompanion<TransactionTag> {
  final Value<String> transactionID;
  final Value<String> tagID;
  final Value<int> rowid;
  const TransactionTagsCompanion({
    this.transactionID = const Value.absent(),
    this.tagID = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionTagsCompanion.insert({
    required String transactionID,
    required String tagID,
    this.rowid = const Value.absent(),
  }) : transactionID = Value(transactionID),
       tagID = Value(tagID);
  static Insertable<TransactionTag> custom({
    Expression<String>? transactionID,
    Expression<String>? tagID,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionID != null) 'transactionID': transactionID,
      if (tagID != null) 'tagID': tagID,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionTagsCompanion copyWith({
    Value<String>? transactionID,
    Value<String>? tagID,
    Value<int>? rowid,
  }) {
    return TransactionTagsCompanion(
      transactionID: transactionID ?? this.transactionID,
      tagID: tagID ?? this.tagID,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionID.present) {
      map['transactionID'] = Variable<String>(transactionID.value);
    }
    if (tagID.present) {
      map['tagID'] = Variable<String>(tagID.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionTagsCompanion(')
          ..write('transactionID: $transactionID, ')
          ..write('tagID: $tagID, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionFilterSets extends Table
    with TableInfo<TransactionFilterSets, TransactionFilterSetInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionFilterSets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  accountsIDs = GeneratedColumn<String>(
    'accountsIDs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  ).withConverter<List<String>?>(TransactionFilterSets.$converteraccountsIDsn);
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  categoriesIds =
      GeneratedColumn<String>(
        'categoriesIds',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<List<String>?>(
        TransactionFilterSets.$convertercategoriesIdsn,
      );
  late final GeneratedColumnWithTypeConverter<List<TransactionStatus?>?, String>
  status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<List<TransactionStatus?>?>(
        TransactionFilterSets.$converterstatusn,
      );
  static const VerificationMeta _minDateMeta = const VerificationMeta(
    'minDate',
  );
  late final GeneratedColumn<DateTime> minDate = GeneratedColumn<DateTime>(
    'minDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _maxDateMeta = const VerificationMeta(
    'maxDate',
  );
  late final GeneratedColumn<DateTime> maxDate = GeneratedColumn<DateTime>(
    'maxDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _searchValueMeta = const VerificationMeta(
    'searchValue',
  );
  late final GeneratedColumn<String> searchValue = GeneratedColumn<String>(
    'searchValue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<List<TransactionType>?, String>
  transactionTypes =
      GeneratedColumn<String>(
        'transactionTypes',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<List<TransactionType>?>(
        TransactionFilterSets.$convertertransactionTypesn,
      );
  static const VerificationMeta _minValueMeta = const VerificationMeta(
    'minValue',
  );
  late final GeneratedColumn<double> minValue = GeneratedColumn<double>(
    'minValue',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _maxValueMeta = const VerificationMeta(
    'maxValue',
  );
  late final GeneratedColumn<double> maxValue = GeneratedColumn<double>(
    'maxValue',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<List<String?>?, String> tagsIDs =
      GeneratedColumn<String>(
        'tagsIDs',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      ).withConverter<List<String?>?>(TransactionFilterSets.$convertertagsIDsn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountsIDs,
    categoriesIds,
    status,
    minDate,
    maxDate,
    searchValue,
    transactionTypes,
    minValue,
    maxValue,
    tagsIDs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactionFilterSets';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionFilterSetInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('minDate')) {
      context.handle(
        _minDateMeta,
        minDate.isAcceptableOrUnknown(data['minDate']!, _minDateMeta),
      );
    }
    if (data.containsKey('maxDate')) {
      context.handle(
        _maxDateMeta,
        maxDate.isAcceptableOrUnknown(data['maxDate']!, _maxDateMeta),
      );
    }
    if (data.containsKey('searchValue')) {
      context.handle(
        _searchValueMeta,
        searchValue.isAcceptableOrUnknown(
          data['searchValue']!,
          _searchValueMeta,
        ),
      );
    }
    if (data.containsKey('minValue')) {
      context.handle(
        _minValueMeta,
        minValue.isAcceptableOrUnknown(data['minValue']!, _minValueMeta),
      );
    }
    if (data.containsKey('maxValue')) {
      context.handle(
        _maxValueMeta,
        maxValue.isAcceptableOrUnknown(data['maxValue']!, _maxValueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionFilterSetInDB map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionFilterSetInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountsIDs: TransactionFilterSets.$converteraccountsIDsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}accountsIDs'],
        ),
      ),
      categoriesIds: TransactionFilterSets.$convertercategoriesIdsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}categoriesIds'],
        ),
      ),
      status: TransactionFilterSets.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
      minDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}minDate'],
      ),
      maxDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maxDate'],
      ),
      searchValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}searchValue'],
      ),
      transactionTypes: TransactionFilterSets.$convertertransactionTypesn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}transactionTypes'],
            ),
          ),
      minValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}minValue'],
      ),
      maxValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}maxValue'],
      ),
      tagsIDs: TransactionFilterSets.$convertertagsIDsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tagsIDs'],
        ),
      ),
    );
  }

  @override
  TransactionFilterSets createAlias(String alias) {
    return TransactionFilterSets(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteraccountsIDs =
      const StringListTypeConverter();
  static TypeConverter<List<String>?, String?> $converteraccountsIDsn =
      NullAwareTypeConverter.wrap($converteraccountsIDs);
  static TypeConverter<List<String>, String> $convertercategoriesIds =
      const StringListTypeConverter();
  static TypeConverter<List<String>?, String?> $convertercategoriesIdsn =
      NullAwareTypeConverter.wrap($convertercategoriesIds);
  static TypeConverter<List<TransactionStatus?>, String> $converterstatus =
      OptEnumListTypeConverter(TransactionStatus.values);
  static TypeConverter<List<TransactionStatus?>?, String?> $converterstatusn =
      NullAwareTypeConverter.wrap($converterstatus);
  static TypeConverter<List<TransactionType>, String>
  $convertertransactionTypes = EnumListTypeConverter(TransactionType.values);
  static TypeConverter<List<TransactionType>?, String?>
  $convertertransactionTypesn = NullAwareTypeConverter.wrap(
    $convertertransactionTypes,
  );
  static TypeConverter<List<String?>, String> $convertertagsIDs =
      const OptStringListTypeConverter();
  static TypeConverter<List<String?>?, String?> $convertertagsIDsn =
      NullAwareTypeConverter.wrap($convertertagsIDs);
  @override
  bool get dontWriteConstraints => true;
}

class TransactionFilterSetInDB extends DataClass
    implements Insertable<TransactionFilterSetInDB> {
  final String id;

  /// JSON list of account IDs. Will be null if this filter is not in use, or if all accounts are selected
  final List<String>? accountsIDs;

  /// JSON list of category IDs. Will be null if this filter is not in use, or if all categories are selected
  final List<String>? categoriesIds;

  /// JSON list of transaction statuses
  final List<TransactionStatus?>? status;
  final DateTime? minDate;
  final DateTime? maxDate;
  final String? searchValue;

  /// JSON list of transaction types
  final List<TransactionType>? transactionTypes;
  final double? minValue;
  final double? maxValue;

  /// JSON list of tag IDs
  final List<String?>? tagsIDs;
  const TransactionFilterSetInDB({
    required this.id,
    this.accountsIDs,
    this.categoriesIds,
    this.status,
    this.minDate,
    this.maxDate,
    this.searchValue,
    this.transactionTypes,
    this.minValue,
    this.maxValue,
    this.tagsIDs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountsIDs != null) {
      map['accountsIDs'] = Variable<String>(
        TransactionFilterSets.$converteraccountsIDsn.toSql(accountsIDs),
      );
    }
    if (!nullToAbsent || categoriesIds != null) {
      map['categoriesIds'] = Variable<String>(
        TransactionFilterSets.$convertercategoriesIdsn.toSql(categoriesIds),
      );
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        TransactionFilterSets.$converterstatusn.toSql(status),
      );
    }
    if (!nullToAbsent || minDate != null) {
      map['minDate'] = Variable<DateTime>(minDate);
    }
    if (!nullToAbsent || maxDate != null) {
      map['maxDate'] = Variable<DateTime>(maxDate);
    }
    if (!nullToAbsent || searchValue != null) {
      map['searchValue'] = Variable<String>(searchValue);
    }
    if (!nullToAbsent || transactionTypes != null) {
      map['transactionTypes'] = Variable<String>(
        TransactionFilterSets.$convertertransactionTypesn.toSql(
          transactionTypes,
        ),
      );
    }
    if (!nullToAbsent || minValue != null) {
      map['minValue'] = Variable<double>(minValue);
    }
    if (!nullToAbsent || maxValue != null) {
      map['maxValue'] = Variable<double>(maxValue);
    }
    if (!nullToAbsent || tagsIDs != null) {
      map['tagsIDs'] = Variable<String>(
        TransactionFilterSets.$convertertagsIDsn.toSql(tagsIDs),
      );
    }
    return map;
  }

  TransactionFilterSetsCompanion toCompanion(bool nullToAbsent) {
    return TransactionFilterSetsCompanion(
      id: Value(id),
      accountsIDs: accountsIDs == null && nullToAbsent
          ? const Value.absent()
          : Value(accountsIDs),
      categoriesIds: categoriesIds == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriesIds),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      minDate: minDate == null && nullToAbsent
          ? const Value.absent()
          : Value(minDate),
      maxDate: maxDate == null && nullToAbsent
          ? const Value.absent()
          : Value(maxDate),
      searchValue: searchValue == null && nullToAbsent
          ? const Value.absent()
          : Value(searchValue),
      transactionTypes: transactionTypes == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionTypes),
      minValue: minValue == null && nullToAbsent
          ? const Value.absent()
          : Value(minValue),
      maxValue: maxValue == null && nullToAbsent
          ? const Value.absent()
          : Value(maxValue),
      tagsIDs: tagsIDs == null && nullToAbsent
          ? const Value.absent()
          : Value(tagsIDs),
    );
  }

  factory TransactionFilterSetInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionFilterSetInDB(
      id: serializer.fromJson<String>(json['id']),
      accountsIDs: serializer.fromJson<List<String>?>(json['accountsIDs']),
      categoriesIds: serializer.fromJson<List<String>?>(json['categoriesIds']),
      status: serializer.fromJson<List<TransactionStatus?>?>(json['status']),
      minDate: serializer.fromJson<DateTime?>(json['minDate']),
      maxDate: serializer.fromJson<DateTime?>(json['maxDate']),
      searchValue: serializer.fromJson<String?>(json['searchValue']),
      transactionTypes: serializer.fromJson<List<TransactionType>?>(
        json['transactionTypes'],
      ),
      minValue: serializer.fromJson<double?>(json['minValue']),
      maxValue: serializer.fromJson<double?>(json['maxValue']),
      tagsIDs: serializer.fromJson<List<String?>?>(json['tagsIDs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountsIDs': serializer.toJson<List<String>?>(accountsIDs),
      'categoriesIds': serializer.toJson<List<String>?>(categoriesIds),
      'status': serializer.toJson<List<TransactionStatus?>?>(status),
      'minDate': serializer.toJson<DateTime?>(minDate),
      'maxDate': serializer.toJson<DateTime?>(maxDate),
      'searchValue': serializer.toJson<String?>(searchValue),
      'transactionTypes': serializer.toJson<List<TransactionType>?>(
        transactionTypes,
      ),
      'minValue': serializer.toJson<double?>(minValue),
      'maxValue': serializer.toJson<double?>(maxValue),
      'tagsIDs': serializer.toJson<List<String?>?>(tagsIDs),
    };
  }

  TransactionFilterSetInDB copyWith({
    String? id,
    Value<List<String>?> accountsIDs = const Value.absent(),
    Value<List<String>?> categoriesIds = const Value.absent(),
    Value<List<TransactionStatus?>?> status = const Value.absent(),
    Value<DateTime?> minDate = const Value.absent(),
    Value<DateTime?> maxDate = const Value.absent(),
    Value<String?> searchValue = const Value.absent(),
    Value<List<TransactionType>?> transactionTypes = const Value.absent(),
    Value<double?> minValue = const Value.absent(),
    Value<double?> maxValue = const Value.absent(),
    Value<List<String?>?> tagsIDs = const Value.absent(),
  }) => TransactionFilterSetInDB(
    id: id ?? this.id,
    accountsIDs: accountsIDs.present ? accountsIDs.value : this.accountsIDs,
    categoriesIds: categoriesIds.present
        ? categoriesIds.value
        : this.categoriesIds,
    status: status.present ? status.value : this.status,
    minDate: minDate.present ? minDate.value : this.minDate,
    maxDate: maxDate.present ? maxDate.value : this.maxDate,
    searchValue: searchValue.present ? searchValue.value : this.searchValue,
    transactionTypes: transactionTypes.present
        ? transactionTypes.value
        : this.transactionTypes,
    minValue: minValue.present ? minValue.value : this.minValue,
    maxValue: maxValue.present ? maxValue.value : this.maxValue,
    tagsIDs: tagsIDs.present ? tagsIDs.value : this.tagsIDs,
  );
  TransactionFilterSetInDB copyWithCompanion(
    TransactionFilterSetsCompanion data,
  ) {
    return TransactionFilterSetInDB(
      id: data.id.present ? data.id.value : this.id,
      accountsIDs: data.accountsIDs.present
          ? data.accountsIDs.value
          : this.accountsIDs,
      categoriesIds: data.categoriesIds.present
          ? data.categoriesIds.value
          : this.categoriesIds,
      status: data.status.present ? data.status.value : this.status,
      minDate: data.minDate.present ? data.minDate.value : this.minDate,
      maxDate: data.maxDate.present ? data.maxDate.value : this.maxDate,
      searchValue: data.searchValue.present
          ? data.searchValue.value
          : this.searchValue,
      transactionTypes: data.transactionTypes.present
          ? data.transactionTypes.value
          : this.transactionTypes,
      minValue: data.minValue.present ? data.minValue.value : this.minValue,
      maxValue: data.maxValue.present ? data.maxValue.value : this.maxValue,
      tagsIDs: data.tagsIDs.present ? data.tagsIDs.value : this.tagsIDs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionFilterSetInDB(')
          ..write('id: $id, ')
          ..write('accountsIDs: $accountsIDs, ')
          ..write('categoriesIds: $categoriesIds, ')
          ..write('status: $status, ')
          ..write('minDate: $minDate, ')
          ..write('maxDate: $maxDate, ')
          ..write('searchValue: $searchValue, ')
          ..write('transactionTypes: $transactionTypes, ')
          ..write('minValue: $minValue, ')
          ..write('maxValue: $maxValue, ')
          ..write('tagsIDs: $tagsIDs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountsIDs,
    categoriesIds,
    status,
    minDate,
    maxDate,
    searchValue,
    transactionTypes,
    minValue,
    maxValue,
    tagsIDs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionFilterSetInDB &&
          other.id == this.id &&
          other.accountsIDs == this.accountsIDs &&
          other.categoriesIds == this.categoriesIds &&
          other.status == this.status &&
          other.minDate == this.minDate &&
          other.maxDate == this.maxDate &&
          other.searchValue == this.searchValue &&
          other.transactionTypes == this.transactionTypes &&
          other.minValue == this.minValue &&
          other.maxValue == this.maxValue &&
          other.tagsIDs == this.tagsIDs);
}

class TransactionFilterSetsCompanion
    extends UpdateCompanion<TransactionFilterSetInDB> {
  final Value<String> id;
  final Value<List<String>?> accountsIDs;
  final Value<List<String>?> categoriesIds;
  final Value<List<TransactionStatus?>?> status;
  final Value<DateTime?> minDate;
  final Value<DateTime?> maxDate;
  final Value<String?> searchValue;
  final Value<List<TransactionType>?> transactionTypes;
  final Value<double?> minValue;
  final Value<double?> maxValue;
  final Value<List<String?>?> tagsIDs;
  final Value<int> rowid;
  const TransactionFilterSetsCompanion({
    this.id = const Value.absent(),
    this.accountsIDs = const Value.absent(),
    this.categoriesIds = const Value.absent(),
    this.status = const Value.absent(),
    this.minDate = const Value.absent(),
    this.maxDate = const Value.absent(),
    this.searchValue = const Value.absent(),
    this.transactionTypes = const Value.absent(),
    this.minValue = const Value.absent(),
    this.maxValue = const Value.absent(),
    this.tagsIDs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionFilterSetsCompanion.insert({
    required String id,
    this.accountsIDs = const Value.absent(),
    this.categoriesIds = const Value.absent(),
    this.status = const Value.absent(),
    this.minDate = const Value.absent(),
    this.maxDate = const Value.absent(),
    this.searchValue = const Value.absent(),
    this.transactionTypes = const Value.absent(),
    this.minValue = const Value.absent(),
    this.maxValue = const Value.absent(),
    this.tagsIDs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<TransactionFilterSetInDB> custom({
    Expression<String>? id,
    Expression<String>? accountsIDs,
    Expression<String>? categoriesIds,
    Expression<String>? status,
    Expression<DateTime>? minDate,
    Expression<DateTime>? maxDate,
    Expression<String>? searchValue,
    Expression<String>? transactionTypes,
    Expression<double>? minValue,
    Expression<double>? maxValue,
    Expression<String>? tagsIDs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountsIDs != null) 'accountsIDs': accountsIDs,
      if (categoriesIds != null) 'categoriesIds': categoriesIds,
      if (status != null) 'status': status,
      if (minDate != null) 'minDate': minDate,
      if (maxDate != null) 'maxDate': maxDate,
      if (searchValue != null) 'searchValue': searchValue,
      if (transactionTypes != null) 'transactionTypes': transactionTypes,
      if (minValue != null) 'minValue': minValue,
      if (maxValue != null) 'maxValue': maxValue,
      if (tagsIDs != null) 'tagsIDs': tagsIDs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionFilterSetsCompanion copyWith({
    Value<String>? id,
    Value<List<String>?>? accountsIDs,
    Value<List<String>?>? categoriesIds,
    Value<List<TransactionStatus?>?>? status,
    Value<DateTime?>? minDate,
    Value<DateTime?>? maxDate,
    Value<String?>? searchValue,
    Value<List<TransactionType>?>? transactionTypes,
    Value<double?>? minValue,
    Value<double?>? maxValue,
    Value<List<String?>?>? tagsIDs,
    Value<int>? rowid,
  }) {
    return TransactionFilterSetsCompanion(
      id: id ?? this.id,
      accountsIDs: accountsIDs ?? this.accountsIDs,
      categoriesIds: categoriesIds ?? this.categoriesIds,
      status: status ?? this.status,
      minDate: minDate ?? this.minDate,
      maxDate: maxDate ?? this.maxDate,
      searchValue: searchValue ?? this.searchValue,
      transactionTypes: transactionTypes ?? this.transactionTypes,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      tagsIDs: tagsIDs ?? this.tagsIDs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountsIDs.present) {
      map['accountsIDs'] = Variable<String>(
        TransactionFilterSets.$converteraccountsIDsn.toSql(accountsIDs.value),
      );
    }
    if (categoriesIds.present) {
      map['categoriesIds'] = Variable<String>(
        TransactionFilterSets.$convertercategoriesIdsn.toSql(
          categoriesIds.value,
        ),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        TransactionFilterSets.$converterstatusn.toSql(status.value),
      );
    }
    if (minDate.present) {
      map['minDate'] = Variable<DateTime>(minDate.value);
    }
    if (maxDate.present) {
      map['maxDate'] = Variable<DateTime>(maxDate.value);
    }
    if (searchValue.present) {
      map['searchValue'] = Variable<String>(searchValue.value);
    }
    if (transactionTypes.present) {
      map['transactionTypes'] = Variable<String>(
        TransactionFilterSets.$convertertransactionTypesn.toSql(
          transactionTypes.value,
        ),
      );
    }
    if (minValue.present) {
      map['minValue'] = Variable<double>(minValue.value);
    }
    if (maxValue.present) {
      map['maxValue'] = Variable<double>(maxValue.value);
    }
    if (tagsIDs.present) {
      map['tagsIDs'] = Variable<String>(
        TransactionFilterSets.$convertertagsIDsn.toSql(tagsIDs.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionFilterSetsCompanion(')
          ..write('id: $id, ')
          ..write('accountsIDs: $accountsIDs, ')
          ..write('categoriesIds: $categoriesIds, ')
          ..write('status: $status, ')
          ..write('minDate: $minDate, ')
          ..write('maxDate: $maxDate, ')
          ..write('searchValue: $searchValue, ')
          ..write('transactionTypes: $transactionTypes, ')
          ..write('minValue: $minValue, ')
          ..write('maxValue: $maxValue, ')
          ..write('tagsIDs: $tagsIDs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Budgets extends Table with TableInfo<Budgets, BudgetInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Budgets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _limitAmountMeta = const VerificationMeta(
    'limitAmount',
  );
  late final GeneratedColumn<double> limitAmount = GeneratedColumn<double>(
    'limitAmount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<Periodicity?, String>
  intervalPeriod = GeneratedColumn<String>(
    'intervalPeriod',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (intervalPeriod IN (\'day\', \'week\', \'month\', \'year\'))',
  ).withConverter<Periodicity?>(Budgets.$converterintervalPeriodn);
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'startDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'endDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _filterIDMeta = const VerificationMeta(
    'filterID',
  );
  late final GeneratedColumn<String> filterID = GeneratedColumn<String>(
    'filterID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES transactionFilterSets(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    limitAmount,
    intervalPeriod,
    startDate,
    endDate,
    filterID,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('limitAmount')) {
      context.handle(
        _limitAmountMeta,
        limitAmount.isAcceptableOrUnknown(
          data['limitAmount']!,
          _limitAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_limitAmountMeta);
    }
    if (data.containsKey('startDate')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['startDate']!, _startDateMeta),
      );
    }
    if (data.containsKey('endDate')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['endDate']!, _endDateMeta),
      );
    }
    if (data.containsKey('filterID')) {
      context.handle(
        _filterIDMeta,
        filterID.isAcceptableOrUnknown(data['filterID']!, _filterIDMeta),
      );
    } else if (isInserting) {
      context.missing(_filterIDMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      limitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}limitAmount'],
      )!,
      intervalPeriod: Budgets.$converterintervalPeriodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}intervalPeriod'],
        ),
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}startDate'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}endDate'],
      ),
      filterID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filterID'],
      )!,
    );
  }

  @override
  Budgets createAlias(String alias) {
    return Budgets(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Periodicity, String, String>
  $converterintervalPeriod = const EnumNameConverter<Periodicity>(
    Periodicity.values,
  );
  static JsonTypeConverter2<Periodicity?, String?, String?>
  $converterintervalPeriodn = JsonTypeConverter2.asNullable(
    $converterintervalPeriod,
  );
  @override
  List<String> get customConstraints => const [
    'CHECK((startDate IS NULL AND endDate IS NULL)!=(intervalPeriod IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BudgetInDB extends DataClass implements Insertable<BudgetInDB> {
  final String id;

  /// Title of the budget and its identificator. For instance, this name is unique (the user can not have another budget with the same name)
  final String name;

  ///  Maximum value that the budget takes. It will always be in the user's preferred currency
  final double limitAmount;

  /// Periodicity of the budget. If null, the budget is a single-time budget
  final Periodicity? intervalPeriod;

  /// Custom start date. Only if the budget has no periodicity
  final DateTime? startDate;

  /// Custom end date. Only if the budget has no periodicity
  final DateTime? endDate;
  final String filterID;
  const BudgetInDB({
    required this.id,
    required this.name,
    required this.limitAmount,
    this.intervalPeriod,
    this.startDate,
    this.endDate,
    required this.filterID,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['limitAmount'] = Variable<double>(limitAmount);
    if (!nullToAbsent || intervalPeriod != null) {
      map['intervalPeriod'] = Variable<String>(
        Budgets.$converterintervalPeriodn.toSql(intervalPeriod),
      );
    }
    if (!nullToAbsent || startDate != null) {
      map['startDate'] = Variable<DateTime>(startDate);
    }
    if (!nullToAbsent || endDate != null) {
      map['endDate'] = Variable<DateTime>(endDate);
    }
    map['filterID'] = Variable<String>(filterID);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      name: Value(name),
      limitAmount: Value(limitAmount),
      intervalPeriod: intervalPeriod == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalPeriod),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      filterID: Value(filterID),
    );
  }

  factory BudgetInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      limitAmount: serializer.fromJson<double>(json['limitAmount']),
      intervalPeriod: Budgets.$converterintervalPeriodn.fromJson(
        serializer.fromJson<String?>(json['intervalPeriod']),
      ),
      startDate: serializer.fromJson<DateTime?>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      filterID: serializer.fromJson<String>(json['filterID']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'limitAmount': serializer.toJson<double>(limitAmount),
      'intervalPeriod': serializer.toJson<String?>(
        Budgets.$converterintervalPeriodn.toJson(intervalPeriod),
      ),
      'startDate': serializer.toJson<DateTime?>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'filterID': serializer.toJson<String>(filterID),
    };
  }

  BudgetInDB copyWith({
    String? id,
    String? name,
    double? limitAmount,
    Value<Periodicity?> intervalPeriod = const Value.absent(),
    Value<DateTime?> startDate = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
    String? filterID,
  }) => BudgetInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    limitAmount: limitAmount ?? this.limitAmount,
    intervalPeriod: intervalPeriod.present
        ? intervalPeriod.value
        : this.intervalPeriod,
    startDate: startDate.present ? startDate.value : this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    filterID: filterID ?? this.filterID,
  );
  BudgetInDB copyWithCompanion(BudgetsCompanion data) {
    return BudgetInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      limitAmount: data.limitAmount.present
          ? data.limitAmount.value
          : this.limitAmount,
      intervalPeriod: data.intervalPeriod.present
          ? data.intervalPeriod.value
          : this.intervalPeriod,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      filterID: data.filterID.present ? data.filterID.value : this.filterID,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('intervalPeriod: $intervalPeriod, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('filterID: $filterID')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    limitAmount,
    intervalPeriod,
    startDate,
    endDate,
    filterID,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.limitAmount == this.limitAmount &&
          other.intervalPeriod == this.intervalPeriod &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.filterID == this.filterID);
}

class BudgetsCompanion extends UpdateCompanion<BudgetInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> limitAmount;
  final Value<Periodicity?> intervalPeriod;
  final Value<DateTime?> startDate;
  final Value<DateTime?> endDate;
  final Value<String> filterID;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.limitAmount = const Value.absent(),
    this.intervalPeriod = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.filterID = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String id,
    required String name,
    required double limitAmount,
    this.intervalPeriod = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    required String filterID,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       limitAmount = Value(limitAmount),
       filterID = Value(filterID);
  static Insertable<BudgetInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? limitAmount,
    Expression<String>? intervalPeriod,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? filterID,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (limitAmount != null) 'limitAmount': limitAmount,
      if (intervalPeriod != null) 'intervalPeriod': intervalPeriod,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (filterID != null) 'filterID': filterID,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? limitAmount,
    Value<Periodicity?>? intervalPeriod,
    Value<DateTime?>? startDate,
    Value<DateTime?>? endDate,
    Value<String>? filterID,
    Value<int>? rowid,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      limitAmount: limitAmount ?? this.limitAmount,
      intervalPeriod: intervalPeriod ?? this.intervalPeriod,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      filterID: filterID ?? this.filterID,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (limitAmount.present) {
      map['limitAmount'] = Variable<double>(limitAmount.value);
    }
    if (intervalPeriod.present) {
      map['intervalPeriod'] = Variable<String>(
        Budgets.$converterintervalPeriodn.toSql(intervalPeriod.value),
      );
    }
    if (startDate.present) {
      map['startDate'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['endDate'] = Variable<DateTime>(endDate.value);
    }
    if (filterID.present) {
      map['filterID'] = Variable<String>(filterID.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('limitAmount: $limitAmount, ')
          ..write('intervalPeriod: $intervalPeriod, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('filterID: $filterID, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Goals extends Table with TableInfo<Goals, GoalInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Goals(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _initialAmountMeta = const VerificationMeta(
    'initialAmount',
  );
  late final GeneratedColumn<double> initialAmount = GeneratedColumn<double>(
    'initialAmount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'startDate',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'endDate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<GoalType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (type IN (0, 1))',
      ).withConverter<GoalType>(Goals.$convertertype);
  static const VerificationMeta _filterIDMeta = const VerificationMeta(
    'filterID',
  );
  late final GeneratedColumn<String> filterID = GeneratedColumn<String>(
    'filterID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES transactionFilterSets(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    amount,
    initialAmount,
    startDate,
    endDate,
    type,
    filterID,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('initialAmount')) {
      context.handle(
        _initialAmountMeta,
        initialAmount.isAcceptableOrUnknown(
          data['initialAmount']!,
          _initialAmountMeta,
        ),
      );
    }
    if (data.containsKey('startDate')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['startDate']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('endDate')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['endDate']!, _endDateMeta),
      );
    }
    if (data.containsKey('filterID')) {
      context.handle(
        _filterIDMeta,
        filterID.isAcceptableOrUnknown(data['filterID']!, _filterIDMeta),
      );
    } else if (isInserting) {
      context.missing(_filterIDMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      initialAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}initialAmount'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}startDate'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}endDate'],
      ),
      type: Goals.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      filterID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filterID'],
      )!,
    );
  }

  @override
  Goals createAlias(String alias) {
    return Goals(attachedDatabase, alias);
  }

  static TypeConverter<GoalType, int> $convertertype = CustomEnumConverter(
    GoalType.values,
  );
  @override
  bool get dontWriteConstraints => true;
}

class GoalInDB extends DataClass implements Insertable<GoalInDB> {
  final String id;

  /// Title of the goal and its identificator. For instance, this name is unique (the user can not have another goal with the same name)
  final String name;

  ///  Target amount of the goal. It will always be in the user's preferred currency
  final double amount;
  final double initialAmount;

  /// Custom start date
  final DateTime startDate;

  /// Custom end date
  final DateTime? endDate;
  final GoalType type;
  final String filterID;
  const GoalInDB({
    required this.id,
    required this.name,
    required this.amount,
    required this.initialAmount,
    required this.startDate,
    this.endDate,
    required this.type,
    required this.filterID,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['initialAmount'] = Variable<double>(initialAmount);
    map['startDate'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['endDate'] = Variable<DateTime>(endDate);
    }
    {
      map['type'] = Variable<int>(Goals.$convertertype.toSql(type));
    }
    map['filterID'] = Variable<String>(filterID);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      initialAmount: Value(initialAmount),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      type: Value(type),
      filterID: Value(filterID),
    );
  }

  factory GoalInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      initialAmount: serializer.fromJson<double>(json['initialAmount']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      type: serializer.fromJson<GoalType>(json['type']),
      filterID: serializer.fromJson<String>(json['filterID']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'initialAmount': serializer.toJson<double>(initialAmount),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'type': serializer.toJson<GoalType>(type),
      'filterID': serializer.toJson<String>(filterID),
    };
  }

  GoalInDB copyWith({
    String? id,
    String? name,
    double? amount,
    double? initialAmount,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    GoalType? type,
    String? filterID,
  }) => GoalInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    initialAmount: initialAmount ?? this.initialAmount,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    type: type ?? this.type,
    filterID: filterID ?? this.filterID,
  );
  GoalInDB copyWithCompanion(GoalsCompanion data) {
    return GoalInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      initialAmount: data.initialAmount.present
          ? data.initialAmount.value
          : this.initialAmount,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      type: data.type.present ? data.type.value : this.type,
      filterID: data.filterID.present ? data.filterID.value : this.filterID,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('type: $type, ')
          ..write('filterID: $filterID')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amount,
    initialAmount,
    startDate,
    endDate,
    type,
    filterID,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.initialAmount == this.initialAmount &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.type == this.type &&
          other.filterID == this.filterID);
}

class GoalsCompanion extends UpdateCompanion<GoalInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<double> amount;
  final Value<double> initialAmount;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<GoalType> type;
  final Value<String> filterID;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.initialAmount = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.type = const Value.absent(),
    this.filterID = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String name,
    required double amount,
    this.initialAmount = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
    required GoalType type,
    required String filterID,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       amount = Value(amount),
       startDate = Value(startDate),
       type = Value(type),
       filterID = Value(filterID);
  static Insertable<GoalInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<double>? initialAmount,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<int>? type,
    Expression<String>? filterID,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (initialAmount != null) 'initialAmount': initialAmount,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (type != null) 'type': type,
      if (filterID != null) 'filterID': filterID,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double>? amount,
    Value<double>? initialAmount,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<GoalType>? type,
    Value<String>? filterID,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      initialAmount: initialAmount ?? this.initialAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      filterID: filterID ?? this.filterID,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (initialAmount.present) {
      map['initialAmount'] = Variable<double>(initialAmount.value);
    }
    if (startDate.present) {
      map['startDate'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['endDate'] = Variable<DateTime>(endDate.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(Goals.$convertertype.toSql(type.value));
    }
    if (filterID.present) {
      map['filterID'] = Variable<String>(filterID.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('type: $type, ')
          ..write('filterID: $filterID, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SavedFilters extends Table with TableInfo<SavedFilters, SavedFilterInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SavedFilters(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'displayOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _filterIDMeta = const VerificationMeta(
    'filterID',
  );
  late final GeneratedColumn<String> filterID = GeneratedColumn<String>(
    'filterID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES transactionFilterSets(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, displayOrder, filterID];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savedFilters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedFilterInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('displayOrder')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['displayOrder']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('filterID')) {
      context.handle(
        _filterIDMeta,
        filterID.isAcceptableOrUnknown(data['filterID']!, _filterIDMeta),
      );
    } else if (isInserting) {
      context.missing(_filterIDMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedFilterInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedFilterInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displayOrder'],
      )!,
      filterID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filterID'],
      )!,
    );
  }

  @override
  SavedFilters createAlias(String alias) {
    return SavedFilters(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SavedFilterInDB extends DataClass implements Insertable<SavedFilterInDB> {
  final String id;
  final String name;

  /// The display order when listing the saved filters
  final int displayOrder;
  final String filterID;
  const SavedFilterInDB({
    required this.id,
    required this.name,
    required this.displayOrder,
    required this.filterID,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['displayOrder'] = Variable<int>(displayOrder);
    map['filterID'] = Variable<String>(filterID);
    return map;
  }

  SavedFiltersCompanion toCompanion(bool nullToAbsent) {
    return SavedFiltersCompanion(
      id: Value(id),
      name: Value(name),
      displayOrder: Value(displayOrder),
      filterID: Value(filterID),
    );
  }

  factory SavedFilterInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedFilterInDB(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      filterID: serializer.fromJson<String>(json['filterID']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'filterID': serializer.toJson<String>(filterID),
    };
  }

  SavedFilterInDB copyWith({
    String? id,
    String? name,
    int? displayOrder,
    String? filterID,
  }) => SavedFilterInDB(
    id: id ?? this.id,
    name: name ?? this.name,
    displayOrder: displayOrder ?? this.displayOrder,
    filterID: filterID ?? this.filterID,
  );
  SavedFilterInDB copyWithCompanion(SavedFiltersCompanion data) {
    return SavedFilterInDB(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      filterID: data.filterID.present ? data.filterID.value : this.filterID,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedFilterInDB(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('filterID: $filterID')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, displayOrder, filterID);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedFilterInDB &&
          other.id == this.id &&
          other.name == this.name &&
          other.displayOrder == this.displayOrder &&
          other.filterID == this.filterID);
}

class SavedFiltersCompanion extends UpdateCompanion<SavedFilterInDB> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> displayOrder;
  final Value<String> filterID;
  final Value<int> rowid;
  const SavedFiltersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.filterID = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedFiltersCompanion.insert({
    required String id,
    required String name,
    required int displayOrder,
    required String filterID,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       displayOrder = Value(displayOrder),
       filterID = Value(filterID);
  static Insertable<SavedFilterInDB> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? displayOrder,
    Expression<String>? filterID,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (filterID != null) 'filterID': filterID,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedFiltersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? displayOrder,
    Value<String>? filterID,
    Value<int>? rowid,
  }) {
    return SavedFiltersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      displayOrder: displayOrder ?? this.displayOrder,
      filterID: filterID ?? this.filterID,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (displayOrder.present) {
      map['displayOrder'] = Variable<int>(displayOrder.value);
    }
    if (filterID.present) {
      map['filterID'] = Variable<String>(filterID.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedFiltersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('filterID: $filterID, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ExchangeRates extends Table
    with TableInfo<ExchangeRates, ExchangeRateInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ExchangeRates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currencyCode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES currencies(code)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _exchangeRateMeta = const VerificationMeta(
    'exchangeRate',
  );
  late final GeneratedColumn<double> exchangeRate = GeneratedColumn<double>(
    'exchangeRate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _exchangeRateCurrencyMeta =
      const VerificationMeta('exchangeRateCurrency');
  late final GeneratedColumn<String> exchangeRateCurrency =
      GeneratedColumn<String>(
        'exchangeRateCurrency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: '',
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    currencyCode,
    exchangeRate,
    source,
    exchangeRateCurrency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchangeRates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExchangeRateInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('currencyCode')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currencyCode']!,
          _currencyCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyCodeMeta);
    }
    if (data.containsKey('exchangeRate')) {
      context.handle(
        _exchangeRateMeta,
        exchangeRate.isAcceptableOrUnknown(
          data['exchangeRate']!,
          _exchangeRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exchangeRateMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('exchangeRateCurrency')) {
      context.handle(
        _exchangeRateCurrencyMeta,
        exchangeRateCurrency.isAcceptableOrUnknown(
          data['exchangeRateCurrency']!,
          _exchangeRateCurrencyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExchangeRateInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRateInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currencyCode'],
      )!,
      exchangeRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exchangeRate'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      exchangeRateCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchangeRateCurrency'],
      ),
    );
  }

  @override
  ExchangeRates createAlias(String alias) {
    return ExchangeRates(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class ExchangeRateInDB extends DataClass
    implements Insertable<ExchangeRateInDB> {
  final String id;
  final DateTime date;
  final String currencyCode;

  /// How many US dollars one unit of the currency is worth, whatever the preferred currency is
  final double exchangeRate;

  /// Where it comes from. The rates without it were typed by the user. See the RateSource enum
  final String? source;

  /// The currency of exchangeRate when it is not the US dollar: a rate of an older
  /// version that waits for the rate of that currency. Null in all the new ones
  final String? exchangeRateCurrency;
  const ExchangeRateInDB({
    required this.id,
    required this.date,
    required this.currencyCode,
    required this.exchangeRate,
    this.source,
    this.exchangeRateCurrency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<DateTime>(date);
    map['currencyCode'] = Variable<String>(currencyCode);
    map['exchangeRate'] = Variable<double>(exchangeRate);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || exchangeRateCurrency != null) {
      map['exchangeRateCurrency'] = Variable<String>(exchangeRateCurrency);
    }
    return map;
  }

  ExchangeRatesCompanion toCompanion(bool nullToAbsent) {
    return ExchangeRatesCompanion(
      id: Value(id),
      date: Value(date),
      currencyCode: Value(currencyCode),
      exchangeRate: Value(exchangeRate),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      exchangeRateCurrency: exchangeRateCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(exchangeRateCurrency),
    );
  }

  factory ExchangeRateInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRateInDB(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      exchangeRate: serializer.fromJson<double>(json['exchangeRate']),
      source: serializer.fromJson<String?>(json['source']),
      exchangeRateCurrency: serializer.fromJson<String?>(
        json['exchangeRateCurrency'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<DateTime>(date),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'exchangeRate': serializer.toJson<double>(exchangeRate),
      'source': serializer.toJson<String?>(source),
      'exchangeRateCurrency': serializer.toJson<String?>(exchangeRateCurrency),
    };
  }

  ExchangeRateInDB copyWith({
    String? id,
    DateTime? date,
    String? currencyCode,
    double? exchangeRate,
    Value<String?> source = const Value.absent(),
    Value<String?> exchangeRateCurrency = const Value.absent(),
  }) => ExchangeRateInDB(
    id: id ?? this.id,
    date: date ?? this.date,
    currencyCode: currencyCode ?? this.currencyCode,
    exchangeRate: exchangeRate ?? this.exchangeRate,
    source: source.present ? source.value : this.source,
    exchangeRateCurrency: exchangeRateCurrency.present
        ? exchangeRateCurrency.value
        : this.exchangeRateCurrency,
  );
  ExchangeRateInDB copyWithCompanion(ExchangeRatesCompanion data) {
    return ExchangeRateInDB(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      exchangeRate: data.exchangeRate.present
          ? data.exchangeRate.value
          : this.exchangeRate,
      source: data.source.present ? data.source.value : this.source,
      exchangeRateCurrency: data.exchangeRateCurrency.present
          ? data.exchangeRateCurrency.value
          : this.exchangeRateCurrency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateInDB(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('exchangeRate: $exchangeRate, ')
          ..write('source: $source, ')
          ..write('exchangeRateCurrency: $exchangeRateCurrency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    currencyCode,
    exchangeRate,
    source,
    exchangeRateCurrency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRateInDB &&
          other.id == this.id &&
          other.date == this.date &&
          other.currencyCode == this.currencyCode &&
          other.exchangeRate == this.exchangeRate &&
          other.source == this.source &&
          other.exchangeRateCurrency == this.exchangeRateCurrency);
}

class ExchangeRatesCompanion extends UpdateCompanion<ExchangeRateInDB> {
  final Value<String> id;
  final Value<DateTime> date;
  final Value<String> currencyCode;
  final Value<double> exchangeRate;
  final Value<String?> source;
  final Value<String?> exchangeRateCurrency;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.exchangeRate = const Value.absent(),
    this.source = const Value.absent(),
    this.exchangeRateCurrency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required String id,
    required DateTime date,
    required String currencyCode,
    required double exchangeRate,
    this.source = const Value.absent(),
    this.exchangeRateCurrency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       currencyCode = Value(currencyCode),
       exchangeRate = Value(exchangeRate);
  static Insertable<ExchangeRateInDB> custom({
    Expression<String>? id,
    Expression<DateTime>? date,
    Expression<String>? currencyCode,
    Expression<double>? exchangeRate,
    Expression<String>? source,
    Expression<String>? exchangeRateCurrency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (currencyCode != null) 'currencyCode': currencyCode,
      if (exchangeRate != null) 'exchangeRate': exchangeRate,
      if (source != null) 'source': source,
      if (exchangeRateCurrency != null)
        'exchangeRateCurrency': exchangeRateCurrency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? date,
    Value<String>? currencyCode,
    Value<double>? exchangeRate,
    Value<String?>? source,
    Value<String?>? exchangeRateCurrency,
    Value<int>? rowid,
  }) {
    return ExchangeRatesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      currencyCode: currencyCode ?? this.currencyCode,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      source: source ?? this.source,
      exchangeRateCurrency: exchangeRateCurrency ?? this.exchangeRateCurrency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (currencyCode.present) {
      map['currencyCode'] = Variable<String>(currencyCode.value);
    }
    if (exchangeRate.present) {
      map['exchangeRate'] = Variable<double>(exchangeRate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (exchangeRateCurrency.present) {
      map['exchangeRateCurrency'] = Variable<String>(
        exchangeRateCurrency.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('exchangeRate: $exchangeRate, ')
          ..write('source: $source, ')
          ..write('exchangeRateCurrency: $exchangeRateCurrency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class UserSettings extends Table with TableInfo<UserSettings, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UserSettings(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<SettingKey, String> settingKey =
      GeneratedColumn<String>(
        'settingKey',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<SettingKey>(UserSettings.$convertersettingKey);
  static const VerificationMeta _settingValueMeta = const VerificationMeta(
    'settingValue',
  );
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
    'settingValue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'userSettings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('settingValue')) {
      context.handle(
        _settingValueMeta,
        settingValue.isAcceptableOrUnknown(
          data['settingValue']!,
          _settingValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      settingKey: UserSettings.$convertersettingKey.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}settingKey'],
        )!,
      ),
      settingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settingValue'],
      ),
    );
  }

  @override
  UserSettings createAlias(String alias) {
    return UserSettings(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SettingKey, String, String> $convertersettingKey =
      const EnumNameConverter<SettingKey>(SettingKey.values);
  @override
  bool get dontWriteConstraints => true;
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final SettingKey settingKey;
  final String? settingValue;
  const UserSetting({required this.settingKey, this.settingValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['settingKey'] = Variable<String>(
        UserSettings.$convertersettingKey.toSql(settingKey),
      );
    }
    if (!nullToAbsent || settingValue != null) {
      map['settingValue'] = Variable<String>(settingValue);
    }
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      settingKey: Value(settingKey),
      settingValue: settingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(settingValue),
    );
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      settingKey: UserSettings.$convertersettingKey.fromJson(
        serializer.fromJson<String>(json['settingKey']),
      ),
      settingValue: serializer.fromJson<String?>(json['settingValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingKey': serializer.toJson<String>(
        UserSettings.$convertersettingKey.toJson(settingKey),
      ),
      'settingValue': serializer.toJson<String?>(settingValue),
    };
  }

  UserSetting copyWith({
    SettingKey? settingKey,
    Value<String?> settingValue = const Value.absent(),
  }) => UserSetting(
    settingKey: settingKey ?? this.settingKey,
    settingValue: settingValue.present ? settingValue.value : this.settingValue,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      settingKey: data.settingKey.present
          ? data.settingKey.value
          : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<SettingKey> settingKey;
  final Value<String?> settingValue;
  final Value<int> rowid;
  const UserSettingsCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    required SettingKey settingKey,
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : settingKey = Value(settingKey);
  static Insertable<UserSetting> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'settingKey': settingKey,
      if (settingValue != null) 'settingValue': settingValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserSettingsCompanion copyWith({
    Value<SettingKey>? settingKey,
    Value<String?>? settingValue,
    Value<int>? rowid,
  }) {
    return UserSettingsCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['settingKey'] = Variable<String>(
        UserSettings.$convertersettingKey.toSql(settingKey.value),
      );
    }
    if (settingValue.present) {
      map['settingValue'] = Variable<String>(settingValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppData extends Table with TableInfo<AppData, AppDataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppData(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<AppDataKey, String> appDataKey =
      GeneratedColumn<String>(
        'appDataKey',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<AppDataKey>(AppData.$converterappDataKey);
  static const VerificationMeta _appDataValueMeta = const VerificationMeta(
    'appDataValue',
  );
  late final GeneratedColumn<String> appDataValue = GeneratedColumn<String>(
    'appDataValue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [appDataKey, appDataValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appData';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppDataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('appDataValue')) {
      context.handle(
        _appDataValueMeta,
        appDataValue.isAcceptableOrUnknown(
          data['appDataValue']!,
          _appDataValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {appDataKey};
  @override
  AppDataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppDataData(
      appDataKey: AppData.$converterappDataKey.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}appDataKey'],
        )!,
      ),
      appDataValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appDataValue'],
      ),
    );
  }

  @override
  AppData createAlias(String alias) {
    return AppData(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AppDataKey, String, String> $converterappDataKey =
      const EnumNameConverter<AppDataKey>(AppDataKey.values);
  @override
  bool get dontWriteConstraints => true;
}

class AppDataData extends DataClass implements Insertable<AppDataData> {
  final AppDataKey appDataKey;
  final String? appDataValue;
  const AppDataData({required this.appDataKey, this.appDataValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['appDataKey'] = Variable<String>(
        AppData.$converterappDataKey.toSql(appDataKey),
      );
    }
    if (!nullToAbsent || appDataValue != null) {
      map['appDataValue'] = Variable<String>(appDataValue);
    }
    return map;
  }

  AppDataCompanion toCompanion(bool nullToAbsent) {
    return AppDataCompanion(
      appDataKey: Value(appDataKey),
      appDataValue: appDataValue == null && nullToAbsent
          ? const Value.absent()
          : Value(appDataValue),
    );
  }

  factory AppDataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppDataData(
      appDataKey: AppData.$converterappDataKey.fromJson(
        serializer.fromJson<String>(json['appDataKey']),
      ),
      appDataValue: serializer.fromJson<String?>(json['appDataValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'appDataKey': serializer.toJson<String>(
        AppData.$converterappDataKey.toJson(appDataKey),
      ),
      'appDataValue': serializer.toJson<String?>(appDataValue),
    };
  }

  AppDataData copyWith({
    AppDataKey? appDataKey,
    Value<String?> appDataValue = const Value.absent(),
  }) => AppDataData(
    appDataKey: appDataKey ?? this.appDataKey,
    appDataValue: appDataValue.present ? appDataValue.value : this.appDataValue,
  );
  AppDataData copyWithCompanion(AppDataCompanion data) {
    return AppDataData(
      appDataKey: data.appDataKey.present
          ? data.appDataKey.value
          : this.appDataKey,
      appDataValue: data.appDataValue.present
          ? data.appDataValue.value
          : this.appDataValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppDataData(')
          ..write('appDataKey: $appDataKey, ')
          ..write('appDataValue: $appDataValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(appDataKey, appDataValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppDataData &&
          other.appDataKey == this.appDataKey &&
          other.appDataValue == this.appDataValue);
}

class AppDataCompanion extends UpdateCompanion<AppDataData> {
  final Value<AppDataKey> appDataKey;
  final Value<String?> appDataValue;
  final Value<int> rowid;
  const AppDataCompanion({
    this.appDataKey = const Value.absent(),
    this.appDataValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppDataCompanion.insert({
    required AppDataKey appDataKey,
    this.appDataValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : appDataKey = Value(appDataKey);
  static Insertable<AppDataData> custom({
    Expression<String>? appDataKey,
    Expression<String>? appDataValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (appDataKey != null) 'appDataKey': appDataKey,
      if (appDataValue != null) 'appDataValue': appDataValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppDataCompanion copyWith({
    Value<AppDataKey>? appDataKey,
    Value<String?>? appDataValue,
    Value<int>? rowid,
  }) {
    return AppDataCompanion(
      appDataKey: appDataKey ?? this.appDataKey,
      appDataValue: appDataValue ?? this.appDataValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (appDataKey.present) {
      map['appDataKey'] = Variable<String>(
        AppData.$converterappDataKey.toSql(appDataKey.value),
      );
    }
    if (appDataValue.present) {
      map['appDataValue'] = Variable<String>(appDataValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppDataCompanion(')
          ..write('appDataKey: $appDataKey, ')
          ..write('appDataValue: $appDataValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PendingImports extends Table
    with TableInfo<PendingImports, PendingImportInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PendingImports(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'accountId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES accounts(id)ON DELETE SET NULL',
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyIdMeta = const VerificationMeta(
    'currencyId',
  );
  late final GeneratedColumn<String> currencyId = GeneratedColumn<String>(
    'currencyId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (type IN (\'E\', \'I\', \'T\'))',
  );
  static const VerificationMeta _counterpartyNameMeta = const VerificationMeta(
    'counterpartyName',
  );
  late final GeneratedColumn<String> counterpartyName = GeneratedColumn<String>(
    'counterpartyName',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _bankRefMeta = const VerificationMeta(
    'bankRef',
  );
  late final GeneratedColumn<String> bankRef = GeneratedColumn<String>(
    'bankRef',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'rawText',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (channel IN (\'sms\', \'notification\', \'api\', \'receiptImage\', \'voice\', \'ai\'))',
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0.0',
    defaultValue: const CustomExpression('0.0'),
  );
  static const VerificationMeta _proposedCategoryIdMeta =
      const VerificationMeta('proposedCategoryId');
  late final GeneratedColumn<String> proposedCategoryId =
      GeneratedColumn<String>(
        'proposedCategoryId',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'REFERENCES categories(id)ON DELETE SET NULL',
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'pending\' CHECK (status IN (\'pending\', \'confirmed\', \'rejected\', \'duplicate\'))',
    defaultValue: const CustomExpression('\'pending\''),
  );
  static const VerificationMeta _createdTransactionIdMeta =
      const VerificationMeta('createdTransactionId');
  late final GeneratedColumn<String> createdTransactionId =
      GeneratedColumn<String>(
        'createdTransactionId',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'REFERENCES transactions(id)ON DELETE SET NULL',
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT CURRENT_TIMESTAMP',
    defaultValue: const CustomExpression('CURRENT_TIMESTAMP'),
  );
  static const VerificationMeta _receivingAccountIdMeta =
      const VerificationMeta('receivingAccountId');
  late final GeneratedColumn<String> receivingAccountId =
      GeneratedColumn<String>(
        'receivingAccountId',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'REFERENCES accounts(id)ON DELETE SET NULL',
      );
  static const VerificationMeta _valueInDestinyMeta = const VerificationMeta(
    'valueInDestiny',
  );
  late final GeneratedColumn<double> valueInDestiny = GeneratedColumn<double>(
    'valueInDestiny',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    amount,
    currencyId,
    date,
    type,
    counterpartyName,
    bankRef,
    rawText,
    channel,
    sender,
    confidence,
    proposedCategoryId,
    status,
    createdTransactionId,
    createdAt,
    receivingAccountId,
    valueInDestiny,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pendingImports';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingImportInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('accountId')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['accountId']!, _accountIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currencyId')) {
      context.handle(
        _currencyIdMeta,
        currencyId.isAcceptableOrUnknown(data['currencyId']!, _currencyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('counterpartyName')) {
      context.handle(
        _counterpartyNameMeta,
        counterpartyName.isAcceptableOrUnknown(
          data['counterpartyName']!,
          _counterpartyNameMeta,
        ),
      );
    }
    if (data.containsKey('bankRef')) {
      context.handle(
        _bankRefMeta,
        bankRef.isAcceptableOrUnknown(data['bankRef']!, _bankRefMeta),
      );
    }
    if (data.containsKey('rawText')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['rawText']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('proposedCategoryId')) {
      context.handle(
        _proposedCategoryIdMeta,
        proposedCategoryId.isAcceptableOrUnknown(
          data['proposedCategoryId']!,
          _proposedCategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('createdTransactionId')) {
      context.handle(
        _createdTransactionIdMeta,
        createdTransactionId.isAcceptableOrUnknown(
          data['createdTransactionId']!,
          _createdTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    }
    if (data.containsKey('receivingAccountId')) {
      context.handle(
        _receivingAccountIdMeta,
        receivingAccountId.isAcceptableOrUnknown(
          data['receivingAccountId']!,
          _receivingAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('valueInDestiny')) {
      context.handle(
        _valueInDestinyMeta,
        valueInDestiny.isAcceptableOrUnknown(
          data['valueInDestiny']!,
          _valueInDestinyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingImportInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingImportInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accountId'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      currencyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currencyId'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      counterpartyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counterpartyName'],
      ),
      bankRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bankRef'],
      ),
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rawText'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      proposedCategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposedCategoryId'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdTransactionId'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
      receivingAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receivingAccountId'],
      ),
      valueInDestiny: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valueInDestiny'],
      ),
    );
  }

  @override
  PendingImports createAlias(String alias) {
    return PendingImports(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PendingImportInDB extends DataClass
    implements Insertable<PendingImportInDB> {
  final String id;

  /// Account that this import should be associated with (resolved by the bank profile)
  final String? accountId;

  /// Monetary amount captured from the SMS/notification
  final double amount;

  /// Currency code (e.g. 'VES', 'USD')
  final String currencyId;

  /// Date/time when the transaction occurred
  final DateTime date;

  /// Transaction type: 'E' = expense, 'I' = income
  final String type;

  /// Name or identifier of the counterparty (phone number, merchant, etc.)
  final String? counterpartyName;

  /// Bank reference number for deduplication across channels
  final String? bankRef;

  /// Original raw text from the SMS or notification
  final String rawText;

  /// Capture channel, see CaptureChannel
  final String channel;

  /// Sender identifier (SMS number or package name)
  final String? sender;

  /// Parser confidence score (0.0 to 1.0)
  final double confidence;

  /// Suggested category (resolved by profile or auto-categorizer)
  final String? proposedCategoryId;

  /// Proposal status: pending (awaiting review), confirmed, rejected, or duplicate
  final String status;

  /// ID of the transaction created when the proposal is confirmed
  final String? createdTransactionId;

  /// Timestamp when this pending import was created
  final DateTime createdAt;

  /// (Transfer only) Destination account for transfer proposals
  final String? receivingAccountId;

  /// (Transfer only) Amount arriving at destination (net of fees)
  final double? valueInDestiny;
  const PendingImportInDB({
    required this.id,
    this.accountId,
    required this.amount,
    required this.currencyId,
    required this.date,
    required this.type,
    this.counterpartyName,
    this.bankRef,
    required this.rawText,
    required this.channel,
    this.sender,
    required this.confidence,
    this.proposedCategoryId,
    required this.status,
    this.createdTransactionId,
    required this.createdAt,
    this.receivingAccountId,
    this.valueInDestiny,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountId != null) {
      map['accountId'] = Variable<String>(accountId);
    }
    map['amount'] = Variable<double>(amount);
    map['currencyId'] = Variable<String>(currencyId);
    map['date'] = Variable<DateTime>(date);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || counterpartyName != null) {
      map['counterpartyName'] = Variable<String>(counterpartyName);
    }
    if (!nullToAbsent || bankRef != null) {
      map['bankRef'] = Variable<String>(bankRef);
    }
    map['rawText'] = Variable<String>(rawText);
    map['channel'] = Variable<String>(channel);
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    map['confidence'] = Variable<double>(confidence);
    if (!nullToAbsent || proposedCategoryId != null) {
      map['proposedCategoryId'] = Variable<String>(proposedCategoryId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || createdTransactionId != null) {
      map['createdTransactionId'] = Variable<String>(createdTransactionId);
    }
    map['createdAt'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || receivingAccountId != null) {
      map['receivingAccountId'] = Variable<String>(receivingAccountId);
    }
    if (!nullToAbsent || valueInDestiny != null) {
      map['valueInDestiny'] = Variable<double>(valueInDestiny);
    }
    return map;
  }

  PendingImportsCompanion toCompanion(bool nullToAbsent) {
    return PendingImportsCompanion(
      id: Value(id),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      amount: Value(amount),
      currencyId: Value(currencyId),
      date: Value(date),
      type: Value(type),
      counterpartyName: counterpartyName == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyName),
      bankRef: bankRef == null && nullToAbsent
          ? const Value.absent()
          : Value(bankRef),
      rawText: Value(rawText),
      channel: Value(channel),
      sender: sender == null && nullToAbsent
          ? const Value.absent()
          : Value(sender),
      confidence: Value(confidence),
      proposedCategoryId: proposedCategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(proposedCategoryId),
      status: Value(status),
      createdTransactionId: createdTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(createdTransactionId),
      createdAt: Value(createdAt),
      receivingAccountId: receivingAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(receivingAccountId),
      valueInDestiny: valueInDestiny == null && nullToAbsent
          ? const Value.absent()
          : Value(valueInDestiny),
    );
  }

  factory PendingImportInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingImportInDB(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      amount: serializer.fromJson<double>(json['amount']),
      currencyId: serializer.fromJson<String>(json['currencyId']),
      date: serializer.fromJson<DateTime>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      counterpartyName: serializer.fromJson<String?>(json['counterpartyName']),
      bankRef: serializer.fromJson<String?>(json['bankRef']),
      rawText: serializer.fromJson<String>(json['rawText']),
      channel: serializer.fromJson<String>(json['channel']),
      sender: serializer.fromJson<String?>(json['sender']),
      confidence: serializer.fromJson<double>(json['confidence']),
      proposedCategoryId: serializer.fromJson<String?>(
        json['proposedCategoryId'],
      ),
      status: serializer.fromJson<String>(json['status']),
      createdTransactionId: serializer.fromJson<String?>(
        json['createdTransactionId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      receivingAccountId: serializer.fromJson<String?>(
        json['receivingAccountId'],
      ),
      valueInDestiny: serializer.fromJson<double?>(json['valueInDestiny']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String?>(accountId),
      'amount': serializer.toJson<double>(amount),
      'currencyId': serializer.toJson<String>(currencyId),
      'date': serializer.toJson<DateTime>(date),
      'type': serializer.toJson<String>(type),
      'counterpartyName': serializer.toJson<String?>(counterpartyName),
      'bankRef': serializer.toJson<String?>(bankRef),
      'rawText': serializer.toJson<String>(rawText),
      'channel': serializer.toJson<String>(channel),
      'sender': serializer.toJson<String?>(sender),
      'confidence': serializer.toJson<double>(confidence),
      'proposedCategoryId': serializer.toJson<String?>(proposedCategoryId),
      'status': serializer.toJson<String>(status),
      'createdTransactionId': serializer.toJson<String?>(createdTransactionId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'receivingAccountId': serializer.toJson<String?>(receivingAccountId),
      'valueInDestiny': serializer.toJson<double?>(valueInDestiny),
    };
  }

  PendingImportInDB copyWith({
    String? id,
    Value<String?> accountId = const Value.absent(),
    double? amount,
    String? currencyId,
    DateTime? date,
    String? type,
    Value<String?> counterpartyName = const Value.absent(),
    Value<String?> bankRef = const Value.absent(),
    String? rawText,
    String? channel,
    Value<String?> sender = const Value.absent(),
    double? confidence,
    Value<String?> proposedCategoryId = const Value.absent(),
    String? status,
    Value<String?> createdTransactionId = const Value.absent(),
    DateTime? createdAt,
    Value<String?> receivingAccountId = const Value.absent(),
    Value<double?> valueInDestiny = const Value.absent(),
  }) => PendingImportInDB(
    id: id ?? this.id,
    accountId: accountId.present ? accountId.value : this.accountId,
    amount: amount ?? this.amount,
    currencyId: currencyId ?? this.currencyId,
    date: date ?? this.date,
    type: type ?? this.type,
    counterpartyName: counterpartyName.present
        ? counterpartyName.value
        : this.counterpartyName,
    bankRef: bankRef.present ? bankRef.value : this.bankRef,
    rawText: rawText ?? this.rawText,
    channel: channel ?? this.channel,
    sender: sender.present ? sender.value : this.sender,
    confidence: confidence ?? this.confidence,
    proposedCategoryId: proposedCategoryId.present
        ? proposedCategoryId.value
        : this.proposedCategoryId,
    status: status ?? this.status,
    createdTransactionId: createdTransactionId.present
        ? createdTransactionId.value
        : this.createdTransactionId,
    createdAt: createdAt ?? this.createdAt,
    receivingAccountId: receivingAccountId.present
        ? receivingAccountId.value
        : this.receivingAccountId,
    valueInDestiny: valueInDestiny.present
        ? valueInDestiny.value
        : this.valueInDestiny,
  );
  PendingImportInDB copyWithCompanion(PendingImportsCompanion data) {
    return PendingImportInDB(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currencyId: data.currencyId.present
          ? data.currencyId.value
          : this.currencyId,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      counterpartyName: data.counterpartyName.present
          ? data.counterpartyName.value
          : this.counterpartyName,
      bankRef: data.bankRef.present ? data.bankRef.value : this.bankRef,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      channel: data.channel.present ? data.channel.value : this.channel,
      sender: data.sender.present ? data.sender.value : this.sender,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      proposedCategoryId: data.proposedCategoryId.present
          ? data.proposedCategoryId.value
          : this.proposedCategoryId,
      status: data.status.present ? data.status.value : this.status,
      createdTransactionId: data.createdTransactionId.present
          ? data.createdTransactionId.value
          : this.createdTransactionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      receivingAccountId: data.receivingAccountId.present
          ? data.receivingAccountId.value
          : this.receivingAccountId,
      valueInDestiny: data.valueInDestiny.present
          ? data.valueInDestiny.value
          : this.valueInDestiny,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingImportInDB(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount, ')
          ..write('currencyId: $currencyId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('bankRef: $bankRef, ')
          ..write('rawText: $rawText, ')
          ..write('channel: $channel, ')
          ..write('sender: $sender, ')
          ..write('confidence: $confidence, ')
          ..write('proposedCategoryId: $proposedCategoryId, ')
          ..write('status: $status, ')
          ..write('createdTransactionId: $createdTransactionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivingAccountId: $receivingAccountId, ')
          ..write('valueInDestiny: $valueInDestiny')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    amount,
    currencyId,
    date,
    type,
    counterpartyName,
    bankRef,
    rawText,
    channel,
    sender,
    confidence,
    proposedCategoryId,
    status,
    createdTransactionId,
    createdAt,
    receivingAccountId,
    valueInDestiny,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingImportInDB &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.amount == this.amount &&
          other.currencyId == this.currencyId &&
          other.date == this.date &&
          other.type == this.type &&
          other.counterpartyName == this.counterpartyName &&
          other.bankRef == this.bankRef &&
          other.rawText == this.rawText &&
          other.channel == this.channel &&
          other.sender == this.sender &&
          other.confidence == this.confidence &&
          other.proposedCategoryId == this.proposedCategoryId &&
          other.status == this.status &&
          other.createdTransactionId == this.createdTransactionId &&
          other.createdAt == this.createdAt &&
          other.receivingAccountId == this.receivingAccountId &&
          other.valueInDestiny == this.valueInDestiny);
}

class PendingImportsCompanion extends UpdateCompanion<PendingImportInDB> {
  final Value<String> id;
  final Value<String?> accountId;
  final Value<double> amount;
  final Value<String> currencyId;
  final Value<DateTime> date;
  final Value<String> type;
  final Value<String?> counterpartyName;
  final Value<String?> bankRef;
  final Value<String> rawText;
  final Value<String> channel;
  final Value<String?> sender;
  final Value<double> confidence;
  final Value<String?> proposedCategoryId;
  final Value<String> status;
  final Value<String?> createdTransactionId;
  final Value<DateTime> createdAt;
  final Value<String?> receivingAccountId;
  final Value<double?> valueInDestiny;
  final Value<int> rowid;
  const PendingImportsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currencyId = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.counterpartyName = const Value.absent(),
    this.bankRef = const Value.absent(),
    this.rawText = const Value.absent(),
    this.channel = const Value.absent(),
    this.sender = const Value.absent(),
    this.confidence = const Value.absent(),
    this.proposedCategoryId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdTransactionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.receivingAccountId = const Value.absent(),
    this.valueInDestiny = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingImportsCompanion.insert({
    required String id,
    this.accountId = const Value.absent(),
    required double amount,
    required String currencyId,
    required DateTime date,
    required String type,
    this.counterpartyName = const Value.absent(),
    this.bankRef = const Value.absent(),
    required String rawText,
    required String channel,
    this.sender = const Value.absent(),
    this.confidence = const Value.absent(),
    this.proposedCategoryId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdTransactionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.receivingAccountId = const Value.absent(),
    this.valueInDestiny = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amount = Value(amount),
       currencyId = Value(currencyId),
       date = Value(date),
       type = Value(type),
       rawText = Value(rawText),
       channel = Value(channel);
  static Insertable<PendingImportInDB> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<double>? amount,
    Expression<String>? currencyId,
    Expression<DateTime>? date,
    Expression<String>? type,
    Expression<String>? counterpartyName,
    Expression<String>? bankRef,
    Expression<String>? rawText,
    Expression<String>? channel,
    Expression<String>? sender,
    Expression<double>? confidence,
    Expression<String>? proposedCategoryId,
    Expression<String>? status,
    Expression<String>? createdTransactionId,
    Expression<DateTime>? createdAt,
    Expression<String>? receivingAccountId,
    Expression<double>? valueInDestiny,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'accountId': accountId,
      if (amount != null) 'amount': amount,
      if (currencyId != null) 'currencyId': currencyId,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (counterpartyName != null) 'counterpartyName': counterpartyName,
      if (bankRef != null) 'bankRef': bankRef,
      if (rawText != null) 'rawText': rawText,
      if (channel != null) 'channel': channel,
      if (sender != null) 'sender': sender,
      if (confidence != null) 'confidence': confidence,
      if (proposedCategoryId != null) 'proposedCategoryId': proposedCategoryId,
      if (status != null) 'status': status,
      if (createdTransactionId != null)
        'createdTransactionId': createdTransactionId,
      if (createdAt != null) 'createdAt': createdAt,
      if (receivingAccountId != null) 'receivingAccountId': receivingAccountId,
      if (valueInDestiny != null) 'valueInDestiny': valueInDestiny,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingImportsCompanion copyWith({
    Value<String>? id,
    Value<String?>? accountId,
    Value<double>? amount,
    Value<String>? currencyId,
    Value<DateTime>? date,
    Value<String>? type,
    Value<String?>? counterpartyName,
    Value<String?>? bankRef,
    Value<String>? rawText,
    Value<String>? channel,
    Value<String?>? sender,
    Value<double>? confidence,
    Value<String?>? proposedCategoryId,
    Value<String>? status,
    Value<String?>? createdTransactionId,
    Value<DateTime>? createdAt,
    Value<String?>? receivingAccountId,
    Value<double?>? valueInDestiny,
    Value<int>? rowid,
  }) {
    return PendingImportsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      amount: amount ?? this.amount,
      currencyId: currencyId ?? this.currencyId,
      date: date ?? this.date,
      type: type ?? this.type,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      bankRef: bankRef ?? this.bankRef,
      rawText: rawText ?? this.rawText,
      channel: channel ?? this.channel,
      sender: sender ?? this.sender,
      confidence: confidence ?? this.confidence,
      proposedCategoryId: proposedCategoryId ?? this.proposedCategoryId,
      status: status ?? this.status,
      createdTransactionId: createdTransactionId ?? this.createdTransactionId,
      createdAt: createdAt ?? this.createdAt,
      receivingAccountId: receivingAccountId ?? this.receivingAccountId,
      valueInDestiny: valueInDestiny ?? this.valueInDestiny,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['accountId'] = Variable<String>(accountId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currencyId.present) {
      map['currencyId'] = Variable<String>(currencyId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (counterpartyName.present) {
      map['counterpartyName'] = Variable<String>(counterpartyName.value);
    }
    if (bankRef.present) {
      map['bankRef'] = Variable<String>(bankRef.value);
    }
    if (rawText.present) {
      map['rawText'] = Variable<String>(rawText.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (proposedCategoryId.present) {
      map['proposedCategoryId'] = Variable<String>(proposedCategoryId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdTransactionId.present) {
      map['createdTransactionId'] = Variable<String>(
        createdTransactionId.value,
      );
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    if (receivingAccountId.present) {
      map['receivingAccountId'] = Variable<String>(receivingAccountId.value);
    }
    if (valueInDestiny.present) {
      map['valueInDestiny'] = Variable<double>(valueInDestiny.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingImportsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('amount: $amount, ')
          ..write('currencyId: $currencyId, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('bankRef: $bankRef, ')
          ..write('rawText: $rawText, ')
          ..write('channel: $channel, ')
          ..write('sender: $sender, ')
          ..write('confidence: $confidence, ')
          ..write('proposedCategoryId: $proposedCategoryId, ')
          ..write('status: $status, ')
          ..write('createdTransactionId: $createdTransactionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('receivingAccountId: $receivingAccountId, ')
          ..write('valueInDestiny: $valueInDestiny, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Attachments extends Table with TableInfo<Attachments, AttachmentInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Attachments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerTypeMeta = const VerificationMeta(
    'ownerType',
  );
  late final GeneratedColumn<String> ownerType = GeneratedColumn<String>(
    'ownerType',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (ownerType IN (\'transaction\', \'userProfile\', \'account\', \'budget\'))',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'ownerId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'localPath',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mimeType',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'sizeBytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT CURRENT_TIMESTAMP',
    defaultValue: const CustomExpression('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerType,
    ownerId,
    localPath,
    mimeType,
    sizeBytes,
    role,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ownerType')) {
      context.handle(
        _ownerTypeMeta,
        ownerType.isAcceptableOrUnknown(data['ownerType']!, _ownerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTypeMeta);
    }
    if (data.containsKey('ownerId')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['ownerId']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('localPath')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['localPath']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mimeType')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mimeType']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('sizeBytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['sizeBytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttachmentInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ownerType'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ownerId'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}localPath'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mimeType'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sizeBytes'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
    );
  }

  @override
  Attachments createAlias(String alias) {
    return Attachments(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AttachmentInDB extends DataClass implements Insertable<AttachmentInDB> {
  final String id;

  /// Logical owner type of this attachment (polymorphic ownership)
  final String ownerType;

  /// Owner identifier in the corresponding domain
  final String ownerId;

  /// Path relative to ApplicationDocumentsDirectory
  final String localPath;

  /// MIME type, e.g. image/jpeg
  final String mimeType;

  /// Size in bytes of the persisted file
  final int sizeBytes;

  /// Optional role discriminator, e.g. receipt, avatar
  final String? role;
  final DateTime createdAt;
  const AttachmentInDB({
    required this.id,
    required this.ownerType,
    required this.ownerId,
    required this.localPath,
    required this.mimeType,
    required this.sizeBytes,
    this.role,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ownerType'] = Variable<String>(ownerType);
    map['ownerId'] = Variable<String>(ownerId);
    map['localPath'] = Variable<String>(localPath);
    map['mimeType'] = Variable<String>(mimeType);
    map['sizeBytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    map['createdAt'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      ownerType: Value(ownerType),
      ownerId: Value(ownerId),
      localPath: Value(localPath),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      createdAt: Value(createdAt),
    );
  }

  factory AttachmentInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentInDB(
      id: serializer.fromJson<String>(json['id']),
      ownerType: serializer.fromJson<String>(json['ownerType']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      role: serializer.fromJson<String?>(json['role']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerType': serializer.toJson<String>(ownerType),
      'ownerId': serializer.toJson<String>(ownerId),
      'localPath': serializer.toJson<String>(localPath),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'role': serializer.toJson<String?>(role),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttachmentInDB copyWith({
    String? id,
    String? ownerType,
    String? ownerId,
    String? localPath,
    String? mimeType,
    int? sizeBytes,
    Value<String?> role = const Value.absent(),
    DateTime? createdAt,
  }) => AttachmentInDB(
    id: id ?? this.id,
    ownerType: ownerType ?? this.ownerType,
    ownerId: ownerId ?? this.ownerId,
    localPath: localPath ?? this.localPath,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    role: role.present ? role.value : this.role,
    createdAt: createdAt ?? this.createdAt,
  );
  AttachmentInDB copyWithCompanion(AttachmentsCompanion data) {
    return AttachmentInDB(
      id: data.id.present ? data.id.value : this.id,
      ownerType: data.ownerType.present ? data.ownerType.value : this.ownerType,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentInDB(')
          ..write('id: $id, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerType,
    ownerId,
    localPath,
    mimeType,
    sizeBytes,
    role,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentInDB &&
          other.id == this.id &&
          other.ownerType == this.ownerType &&
          other.ownerId == this.ownerId &&
          other.localPath == this.localPath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.role == this.role &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<AttachmentInDB> {
  final Value<String> id;
  final Value<String> ownerType;
  final Value<String> ownerId;
  final Value<String> localPath;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String?> role;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.ownerType = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String ownerType,
    required String ownerId,
    required String localPath,
    required String mimeType,
    required int sizeBytes,
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerType = Value(ownerType),
       ownerId = Value(ownerId),
       localPath = Value(localPath),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes);
  static Insertable<AttachmentInDB> custom({
    Expression<String>? id,
    Expression<String>? ownerType,
    Expression<String>? ownerId,
    Expression<String>? localPath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? role,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerType != null) 'ownerType': ownerType,
      if (ownerId != null) 'ownerId': ownerId,
      if (localPath != null) 'localPath': localPath,
      if (mimeType != null) 'mimeType': mimeType,
      if (sizeBytes != null) 'sizeBytes': sizeBytes,
      if (role != null) 'role': role,
      if (createdAt != null) 'createdAt': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerType,
    Value<String>? ownerId,
    Value<String>? localPath,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String?>? role,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      localPath: localPath ?? this.localPath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerType.present) {
      map['ownerType'] = Variable<String>(ownerType.value);
    }
    if (ownerId.present) {
      map['ownerId'] = Variable<String>(ownerId.value);
    }
    if (localPath.present) {
      map['localPath'] = Variable<String>(localPath.value);
    }
    if (mimeType.present) {
      map['mimeType'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['sizeBytes'] = Variable<int>(sizeBytes.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class StatementImportBatches extends Table
    with TableInfo<StatementImportBatches, StatementImportBatchInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  StatementImportBatches(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'accountId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES accounts(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdsMeta = const VerificationMeta(
    'transactionIds',
  );
  late final GeneratedColumn<String> transactionIds = GeneratedColumn<String>(
    'transactionIds',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    createdAt,
    mode,
    transactionIds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statementImportBatches';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatementImportBatchInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('accountId')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['accountId']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('transactionIds')) {
      context.handle(
        _transactionIdsMeta,
        transactionIds.isAcceptableOrUnknown(
          data['transactionIds']!,
          _transactionIdsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StatementImportBatchInDB map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatementImportBatchInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accountId'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      transactionIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transactionIds'],
      )!,
    );
  }

  @override
  StatementImportBatches createAlias(String alias) {
    return StatementImportBatches(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class StatementImportBatchInDB extends DataClass
    implements Insertable<StatementImportBatchInDB> {
  final String id;
  final String accountId;
  final DateTime createdAt;
  final String mode;
  final String transactionIds;
  const StatementImportBatchInDB({
    required this.id,
    required this.accountId,
    required this.createdAt,
    required this.mode,
    required this.transactionIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['accountId'] = Variable<String>(accountId);
    map['createdAt'] = Variable<DateTime>(createdAt);
    map['mode'] = Variable<String>(mode);
    map['transactionIds'] = Variable<String>(transactionIds);
    return map;
  }

  StatementImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return StatementImportBatchesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      createdAt: Value(createdAt),
      mode: Value(mode),
      transactionIds: Value(transactionIds),
    );
  }

  factory StatementImportBatchInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatementImportBatchInDB(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      mode: serializer.fromJson<String>(json['mode']),
      transactionIds: serializer.fromJson<String>(json['transactionIds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'mode': serializer.toJson<String>(mode),
      'transactionIds': serializer.toJson<String>(transactionIds),
    };
  }

  StatementImportBatchInDB copyWith({
    String? id,
    String? accountId,
    DateTime? createdAt,
    String? mode,
    String? transactionIds,
  }) => StatementImportBatchInDB(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    createdAt: createdAt ?? this.createdAt,
    mode: mode ?? this.mode,
    transactionIds: transactionIds ?? this.transactionIds,
  );
  StatementImportBatchInDB copyWithCompanion(
    StatementImportBatchesCompanion data,
  ) {
    return StatementImportBatchInDB(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      transactionIds: data.transactionIds.present
          ? data.transactionIds.value
          : this.transactionIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatementImportBatchInDB(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('createdAt: $createdAt, ')
          ..write('mode: $mode, ')
          ..write('transactionIds: $transactionIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, accountId, createdAt, mode, transactionIds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementImportBatchInDB &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.createdAt == this.createdAt &&
          other.mode == this.mode &&
          other.transactionIds == this.transactionIds);
}

class StatementImportBatchesCompanion
    extends UpdateCompanion<StatementImportBatchInDB> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<DateTime> createdAt;
  final Value<String> mode;
  final Value<String> transactionIds;
  final Value<int> rowid;
  const StatementImportBatchesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.transactionIds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StatementImportBatchesCompanion.insert({
    required String id,
    required String accountId,
    required DateTime createdAt,
    required String mode,
    required String transactionIds,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       createdAt = Value(createdAt),
       mode = Value(mode),
       transactionIds = Value(transactionIds);
  static Insertable<StatementImportBatchInDB> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<DateTime>? createdAt,
    Expression<String>? mode,
    Expression<String>? transactionIds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'accountId': accountId,
      if (createdAt != null) 'createdAt': createdAt,
      if (mode != null) 'mode': mode,
      if (transactionIds != null) 'transactionIds': transactionIds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StatementImportBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<DateTime>? createdAt,
    Value<String>? mode,
    Value<String>? transactionIds,
    Value<int>? rowid,
  }) {
    return StatementImportBatchesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      createdAt: createdAt ?? this.createdAt,
      mode: mode ?? this.mode,
      transactionIds: transactionIds ?? this.transactionIds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['accountId'] = Variable<String>(accountId.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (transactionIds.present) {
      map['transactionIds'] = Variable<String>(transactionIds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('createdAt: $createdAt, ')
          ..write('mode: $mode, ')
          ..write('transactionIds: $transactionIds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BalanceCorrections extends Table
    with TableInfo<BalanceCorrections, BalanceCorrectionInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BalanceCorrections(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _accountIDMeta = const VerificationMeta(
    'accountID',
  );
  late final GeneratedColumn<String> accountID = GeneratedColumn<String>(
    'accountID',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES accounts(id)ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, accountID, date, balance];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balanceCorrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<BalanceCorrectionInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('accountID')) {
      context.handle(
        _accountIDMeta,
        accountID.isAcceptableOrUnknown(data['accountID']!, _accountIDMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIDMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    } else if (isInserting) {
      context.missing(_balanceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BalanceCorrectionInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceCorrectionInDB(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountID: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accountID'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}balance'],
      )!,
    );
  }

  @override
  BalanceCorrections createAlias(String alias) {
    return BalanceCorrections(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class BalanceCorrectionInDB extends DataClass
    implements Insertable<BalanceCorrectionInDB> {
  final String id;
  final String accountID;
  final DateTime date;

  /// In the currency of the account
  final double balance;
  const BalanceCorrectionInDB({
    required this.id,
    required this.accountID,
    required this.date,
    required this.balance,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['accountID'] = Variable<String>(accountID);
    map['date'] = Variable<DateTime>(date);
    map['balance'] = Variable<double>(balance);
    return map;
  }

  BalanceCorrectionsCompanion toCompanion(bool nullToAbsent) {
    return BalanceCorrectionsCompanion(
      id: Value(id),
      accountID: Value(accountID),
      date: Value(date),
      balance: Value(balance),
    );
  }

  factory BalanceCorrectionInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceCorrectionInDB(
      id: serializer.fromJson<String>(json['id']),
      accountID: serializer.fromJson<String>(json['accountID']),
      date: serializer.fromJson<DateTime>(json['date']),
      balance: serializer.fromJson<double>(json['balance']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountID': serializer.toJson<String>(accountID),
      'date': serializer.toJson<DateTime>(date),
      'balance': serializer.toJson<double>(balance),
    };
  }

  BalanceCorrectionInDB copyWith({
    String? id,
    String? accountID,
    DateTime? date,
    double? balance,
  }) => BalanceCorrectionInDB(
    id: id ?? this.id,
    accountID: accountID ?? this.accountID,
    date: date ?? this.date,
    balance: balance ?? this.balance,
  );
  BalanceCorrectionInDB copyWithCompanion(BalanceCorrectionsCompanion data) {
    return BalanceCorrectionInDB(
      id: data.id.present ? data.id.value : this.id,
      accountID: data.accountID.present ? data.accountID.value : this.accountID,
      date: data.date.present ? data.date.value : this.date,
      balance: data.balance.present ? data.balance.value : this.balance,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceCorrectionInDB(')
          ..write('id: $id, ')
          ..write('accountID: $accountID, ')
          ..write('date: $date, ')
          ..write('balance: $balance')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, accountID, date, balance);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceCorrectionInDB &&
          other.id == this.id &&
          other.accountID == this.accountID &&
          other.date == this.date &&
          other.balance == this.balance);
}

class BalanceCorrectionsCompanion
    extends UpdateCompanion<BalanceCorrectionInDB> {
  final Value<String> id;
  final Value<String> accountID;
  final Value<DateTime> date;
  final Value<double> balance;
  final Value<int> rowid;
  const BalanceCorrectionsCompanion({
    this.id = const Value.absent(),
    this.accountID = const Value.absent(),
    this.date = const Value.absent(),
    this.balance = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BalanceCorrectionsCompanion.insert({
    required String id,
    required String accountID,
    required DateTime date,
    required double balance,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountID = Value(accountID),
       date = Value(date),
       balance = Value(balance);
  static Insertable<BalanceCorrectionInDB> custom({
    Expression<String>? id,
    Expression<String>? accountID,
    Expression<DateTime>? date,
    Expression<double>? balance,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountID != null) 'accountID': accountID,
      if (date != null) 'date': date,
      if (balance != null) 'balance': balance,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BalanceCorrectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountID,
    Value<DateTime>? date,
    Value<double>? balance,
    Value<int>? rowid,
  }) {
    return BalanceCorrectionsCompanion(
      id: id ?? this.id,
      accountID: accountID ?? this.accountID,
      date: date ?? this.date,
      balance: balance ?? this.balance,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountID.present) {
      map['accountID'] = Variable<String>(accountID.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceCorrectionsCompanion(')
          ..write('id: $id, ')
          ..write('accountID: $accountID, ')
          ..write('date: $date, ')
          ..write('balance: $balance, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SyncPending extends Table with TableInfo<SyncPending, SyncPendingInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SyncPending(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'docId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [seq, collection, docId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'syncPending';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncPendingInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('docId')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['docId']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {collection, docId},
  ];
  @override
  SyncPendingInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPendingInDB(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}docId'],
      )!,
    );
  }

  @override
  SyncPending createAlias(String alias) {
    return SyncPending(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(collection, docId)'];
  @override
  bool get dontWriteConstraints => true;
}

class SyncPendingInDB extends DataClass implements Insertable<SyncPendingInDB> {
  /// Changes every time that the document does, and it is never reused
  final int seq;
  final String collection;
  final String docId;
  const SyncPendingInDB({
    required this.seq,
    required this.collection,
    required this.docId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['collection'] = Variable<String>(collection);
    map['docId'] = Variable<String>(docId);
    return map;
  }

  SyncPendingCompanion toCompanion(bool nullToAbsent) {
    return SyncPendingCompanion(
      seq: Value(seq),
      collection: Value(collection),
      docId: Value(docId),
    );
  }

  factory SyncPendingInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPendingInDB(
      seq: serializer.fromJson<int>(json['seq']),
      collection: serializer.fromJson<String>(json['collection']),
      docId: serializer.fromJson<String>(json['docId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'collection': serializer.toJson<String>(collection),
      'docId': serializer.toJson<String>(docId),
    };
  }

  SyncPendingInDB copyWith({int? seq, String? collection, String? docId}) =>
      SyncPendingInDB(
        seq: seq ?? this.seq,
        collection: collection ?? this.collection,
        docId: docId ?? this.docId,
      );
  SyncPendingInDB copyWithCompanion(SyncPendingCompanion data) {
    return SyncPendingInDB(
      seq: data.seq.present ? data.seq.value : this.seq,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      docId: data.docId.present ? data.docId.value : this.docId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncPendingInDB(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('docId: $docId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, collection, docId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncPendingInDB &&
          other.seq == this.seq &&
          other.collection == this.collection &&
          other.docId == this.docId);
}

class SyncPendingCompanion extends UpdateCompanion<SyncPendingInDB> {
  final Value<int> seq;
  final Value<String> collection;
  final Value<String> docId;
  const SyncPendingCompanion({
    this.seq = const Value.absent(),
    this.collection = const Value.absent(),
    this.docId = const Value.absent(),
  });
  SyncPendingCompanion.insert({
    this.seq = const Value.absent(),
    required String collection,
    required String docId,
  }) : collection = Value(collection),
       docId = Value(docId);
  static Insertable<SyncPendingInDB> custom({
    Expression<int>? seq,
    Expression<String>? collection,
    Expression<String>? docId,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (collection != null) 'collection': collection,
      if (docId != null) 'docId': docId,
    });
  }

  SyncPendingCompanion copyWith({
    Value<int>? seq,
    Value<String>? collection,
    Value<String>? docId,
  }) {
    return SyncPendingCompanion(
      seq: seq ?? this.seq,
      collection: collection ?? this.collection,
      docId: docId ?? this.docId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (docId.present) {
      map['docId'] = Variable<String>(docId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPendingCompanion(')
          ..write('seq: $seq, ')
          ..write('collection: $collection, ')
          ..write('docId: $docId')
          ..write(')'))
        .toString();
  }
}

class SyncAliases extends Table with TableInfo<SyncAliases, SyncAliasInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SyncAliases(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remoteId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'localId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [collection, remoteId, localId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'syncAliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncAliasInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('remoteId')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remoteId']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('localId')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['localId']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, remoteId};
  @override
  SyncAliasInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncAliasInDB(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remoteId'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}localId'],
      )!,
    );
  }

  @override
  SyncAliases createAlias(String alias) {
    return SyncAliases(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(collection, remoteId)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SyncAliasInDB extends DataClass implements Insertable<SyncAliasInDB> {
  final String collection;
  final String remoteId;
  final String localId;
  const SyncAliasInDB({
    required this.collection,
    required this.remoteId,
    required this.localId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['remoteId'] = Variable<String>(remoteId);
    map['localId'] = Variable<String>(localId);
    return map;
  }

  SyncAliasesCompanion toCompanion(bool nullToAbsent) {
    return SyncAliasesCompanion(
      collection: Value(collection),
      remoteId: Value(remoteId),
      localId: Value(localId),
    );
  }

  factory SyncAliasInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncAliasInDB(
      collection: serializer.fromJson<String>(json['collection']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      localId: serializer.fromJson<String>(json['localId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'remoteId': serializer.toJson<String>(remoteId),
      'localId': serializer.toJson<String>(localId),
    };
  }

  SyncAliasInDB copyWith({
    String? collection,
    String? remoteId,
    String? localId,
  }) => SyncAliasInDB(
    collection: collection ?? this.collection,
    remoteId: remoteId ?? this.remoteId,
    localId: localId ?? this.localId,
  );
  SyncAliasInDB copyWithCompanion(SyncAliasesCompanion data) {
    return SyncAliasInDB(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      localId: data.localId.present ? data.localId.value : this.localId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncAliasInDB(')
          ..write('collection: $collection, ')
          ..write('remoteId: $remoteId, ')
          ..write('localId: $localId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collection, remoteId, localId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncAliasInDB &&
          other.collection == this.collection &&
          other.remoteId == this.remoteId &&
          other.localId == this.localId);
}

class SyncAliasesCompanion extends UpdateCompanion<SyncAliasInDB> {
  final Value<String> collection;
  final Value<String> remoteId;
  final Value<String> localId;
  final Value<int> rowid;
  const SyncAliasesCompanion({
    this.collection = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.localId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncAliasesCompanion.insert({
    required String collection,
    required String remoteId,
    required String localId,
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       remoteId = Value(remoteId),
       localId = Value(localId);
  static Insertable<SyncAliasInDB> custom({
    Expression<String>? collection,
    Expression<String>? remoteId,
    Expression<String>? localId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (remoteId != null) 'remoteId': remoteId,
      if (localId != null) 'localId': localId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncAliasesCompanion copyWith({
    Value<String>? collection,
    Value<String>? remoteId,
    Value<String>? localId,
    Value<int>? rowid,
  }) {
    return SyncAliasesCompanion(
      collection: collection ?? this.collection,
      remoteId: remoteId ?? this.remoteId,
      localId: localId ?? this.localId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (remoteId.present) {
      map['remoteId'] = Variable<String>(remoteId.value);
    }
    if (localId.present) {
      map['localId'] = Variable<String>(localId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncAliasesCompanion(')
          ..write('collection: $collection, ')
          ..write('remoteId: $remoteId, ')
          ..write('localId: $localId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SyncSkipped extends Table with TableInfo<SyncSkipped, SyncSkippedInDB> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SyncSkipped(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'docId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isAppliedMeta = const VerificationMeta(
    'isApplied',
  );
  late final GeneratedColumn<bool> isApplied = GeneratedColumn<bool>(
    'isApplied',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    collection,
    docId,
    data,
    updatedAt,
    isApplied,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'syncSkipped';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncSkippedInDB> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('docId')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['docId']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('isApplied')) {
      context.handle(
        _isAppliedMeta,
        isApplied.isAcceptableOrUnknown(data['isApplied']!, _isAppliedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collection, docId};
  @override
  SyncSkippedInDB map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncSkippedInDB(
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}docId'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      isApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isApplied'],
      )!,
    );
  }

  @override
  SyncSkipped createAlias(String alias) {
    return SyncSkipped(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(collection, docId)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class SyncSkippedInDB extends DataClass implements Insertable<SyncSkippedInDB> {
  final String collection;
  final String docId;

  /// The document, in JSON
  final String data;

  /// Microseconds since the epoch, in the clock of the server
  final int updatedAt;

  /// Whether it was saved, but without something that it refers to
  final bool isApplied;
  const SyncSkippedInDB({
    required this.collection,
    required this.docId,
    required this.data,
    required this.updatedAt,
    required this.isApplied,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection'] = Variable<String>(collection);
    map['docId'] = Variable<String>(docId);
    map['data'] = Variable<String>(data);
    map['updatedAt'] = Variable<int>(updatedAt);
    map['isApplied'] = Variable<bool>(isApplied);
    return map;
  }

  SyncSkippedCompanion toCompanion(bool nullToAbsent) {
    return SyncSkippedCompanion(
      collection: Value(collection),
      docId: Value(docId),
      data: Value(data),
      updatedAt: Value(updatedAt),
      isApplied: Value(isApplied),
    );
  }

  factory SyncSkippedInDB.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncSkippedInDB(
      collection: serializer.fromJson<String>(json['collection']),
      docId: serializer.fromJson<String>(json['docId']),
      data: serializer.fromJson<String>(json['data']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      isApplied: serializer.fromJson<bool>(json['isApplied']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collection': serializer.toJson<String>(collection),
      'docId': serializer.toJson<String>(docId),
      'data': serializer.toJson<String>(data),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'isApplied': serializer.toJson<bool>(isApplied),
    };
  }

  SyncSkippedInDB copyWith({
    String? collection,
    String? docId,
    String? data,
    int? updatedAt,
    bool? isApplied,
  }) => SyncSkippedInDB(
    collection: collection ?? this.collection,
    docId: docId ?? this.docId,
    data: data ?? this.data,
    updatedAt: updatedAt ?? this.updatedAt,
    isApplied: isApplied ?? this.isApplied,
  );
  SyncSkippedInDB copyWithCompanion(SyncSkippedCompanion data) {
    return SyncSkippedInDB(
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      docId: data.docId.present ? data.docId.value : this.docId,
      data: data.data.present ? data.data.value : this.data,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isApplied: data.isApplied.present ? data.isApplied.value : this.isApplied,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncSkippedInDB(')
          ..write('collection: $collection, ')
          ..write('docId: $docId, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isApplied: $isApplied')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(collection, docId, data, updatedAt, isApplied);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncSkippedInDB &&
          other.collection == this.collection &&
          other.docId == this.docId &&
          other.data == this.data &&
          other.updatedAt == this.updatedAt &&
          other.isApplied == this.isApplied);
}

class SyncSkippedCompanion extends UpdateCompanion<SyncSkippedInDB> {
  final Value<String> collection;
  final Value<String> docId;
  final Value<String> data;
  final Value<int> updatedAt;
  final Value<bool> isApplied;
  final Value<int> rowid;
  const SyncSkippedCompanion({
    this.collection = const Value.absent(),
    this.docId = const Value.absent(),
    this.data = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isApplied = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncSkippedCompanion.insert({
    required String collection,
    required String docId,
    required String data,
    required int updatedAt,
    this.isApplied = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : collection = Value(collection),
       docId = Value(docId),
       data = Value(data),
       updatedAt = Value(updatedAt);
  static Insertable<SyncSkippedInDB> custom({
    Expression<String>? collection,
    Expression<String>? docId,
    Expression<String>? data,
    Expression<int>? updatedAt,
    Expression<bool>? isApplied,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collection != null) 'collection': collection,
      if (docId != null) 'docId': docId,
      if (data != null) 'data': data,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (isApplied != null) 'isApplied': isApplied,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncSkippedCompanion copyWith({
    Value<String>? collection,
    Value<String>? docId,
    Value<String>? data,
    Value<int>? updatedAt,
    Value<bool>? isApplied,
    Value<int>? rowid,
  }) {
    return SyncSkippedCompanion(
      collection: collection ?? this.collection,
      docId: docId ?? this.docId,
      data: data ?? this.data,
      updatedAt: updatedAt ?? this.updatedAt,
      isApplied: isApplied ?? this.isApplied,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (docId.present) {
      map['docId'] = Variable<String>(docId.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (isApplied.present) {
      map['isApplied'] = Variable<bool>(isApplied.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncSkippedCompanion(')
          ..write('collection: $collection, ')
          ..write('docId: $docId, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isApplied: $isApplied, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDB extends GeneratedDatabase {
  _$AppDB(QueryExecutor e) : super(e);
  $AppDBManager get managers => $AppDBManager(this);
  late final Currencies currencies = Currencies(this);
  late final Accounts accounts = Accounts(this);
  late final Debts debts = Debts(this);
  late final Categories categories = Categories(this);
  late final Users users = Users(this);
  late final Transactions transactions = Transactions(this);
  late final Tags tags = Tags(this);
  late final TransactionTags transactionTags = TransactionTags(this);
  late final TransactionFilterSets transactionFilterSets =
      TransactionFilterSets(this);
  late final Budgets budgets = Budgets(this);
  late final Goals goals = Goals(this);
  late final SavedFilters savedFilters = SavedFilters(this);
  late final ExchangeRates exchangeRates = ExchangeRates(this);
  late final Index idxExchangeRatesCurrency = Index(
    'idx_exchange_rates_currency',
    'CREATE INDEX IF NOT EXISTS idx_exchange_rates_currency ON exchangeRates (currencyCode, date)',
  );
  late final Index idxTransactionsDate = Index(
    'idx_transactions_date',
    'CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions (date)',
  );
  late final Index idxTransactionsAccount = Index(
    'idx_transactions_account',
    'CREATE INDEX IF NOT EXISTS idx_transactions_account ON transactions (accountID, date)',
  );
  late final Index idxTransactionsReceivingAccount = Index(
    'idx_transactions_receiving_account',
    'CREATE INDEX IF NOT EXISTS idx_transactions_receiving_account ON transactions (receivingAccountID, date)',
  );
  late final Index idxTransactionsCategory = Index(
    'idx_transactions_category',
    'CREATE INDEX IF NOT EXISTS idx_transactions_category ON transactions (categoryID, date)',
  );
  late final Index idxTransactionsDebt = Index(
    'idx_transactions_debt',
    'CREATE INDEX IF NOT EXISTS idx_transactions_debt ON transactions (debtId)',
  );
  late final Index idxTransactionTagsUnique = Index(
    'idx_transaction_tags_unique',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_transaction_tags_unique ON transactionTags (transactionID, tagID)',
  );
  late final Index idxTransactionTagsTag = Index(
    'idx_transaction_tags_tag',
    'CREATE INDEX IF NOT EXISTS idx_transaction_tags_tag ON transactionTags (tagID)',
  );
  late final UserSettings userSettings = UserSettings(this);
  late final AppData appData = AppData(this);
  late final PendingImports pendingImports = PendingImports(this);
  late final Index idxPendingImportsBankrefAccountUnique = Index(
    'idx_pending_imports_bankref_account_unique',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_pending_imports_bankref_account_unique ON pendingImports (bankRef, accountId) WHERE bankRef IS NOT NULL',
  );
  late final Attachments attachments = Attachments(this);
  late final Index idxAttachmentsOwner = Index(
    'idx_attachments_owner',
    'CREATE INDEX IF NOT EXISTS idx_attachments_owner ON attachments (ownerType, ownerId)',
  );
  late final StatementImportBatches statementImportBatches =
      StatementImportBatches(this);
  late final Index idxSibAccount = Index(
    'idx_sib_account',
    'CREATE INDEX IF NOT EXISTS idx_sib_account ON statementImportBatches (accountId)',
  );
  late final Index idxSibCreated = Index(
    'idx_sib_created',
    'CREATE INDEX IF NOT EXISTS idx_sib_created ON statementImportBatches (createdAt)',
  );
  late final BalanceCorrections balanceCorrections = BalanceCorrections(this);
  late final Index idxBalanceCorrectionsAccount = Index(
    'idx_balance_corrections_account',
    'CREATE INDEX IF NOT EXISTS idx_balance_corrections_account ON balanceCorrections (accountID, date)',
  );
  late final SyncPending syncPending = SyncPending(this);
  late final SyncAliases syncAliases = SyncAliases(this);
  late final SyncSkipped syncSkipped = SyncSkipped(this);
  late final Trigger syncAccountsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_accounts_insert AFTER INSERT ON accounts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'accounts\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'accounts\', NEW.id);END',
    'sync_accounts_insert',
  );
  late final Trigger syncAccountsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_accounts_update AFTER UPDATE ON accounts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'accounts\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'accounts\', NEW.id);END',
    'sync_accounts_update',
  );
  late final Trigger syncAccountsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_accounts_delete AFTER DELETE ON accounts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'accounts\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'accounts\', OLD.id);END',
    'sync_accounts_delete',
  );
  late final Trigger syncCategoriesInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_categories_insert AFTER INSERT ON categories WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'categories\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'categories\', NEW.id);END',
    'sync_categories_insert',
  );
  late final Trigger syncCategoriesUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_categories_update AFTER UPDATE ON categories WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'categories\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'categories\', NEW.id);END',
    'sync_categories_update',
  );
  late final Trigger syncCategoriesDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_categories_delete AFTER DELETE ON categories WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'categories\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'categories\', OLD.id);END',
    'sync_categories_delete',
  );
  late final Trigger syncTagsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_tags_insert AFTER INSERT ON tags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'tags\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'tags\', NEW.id);END',
    'sync_tags_insert',
  );
  late final Trigger syncTagsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_tags_update AFTER UPDATE ON tags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'tags\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'tags\', NEW.id);END',
    'sync_tags_update',
  );
  late final Trigger syncTagsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_tags_delete AFTER DELETE ON tags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'tags\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'tags\', OLD.id);END',
    'sync_tags_delete',
  );
  late final Trigger syncDebtsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_debts_insert AFTER INSERT ON debts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'debts\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'debts\', NEW.id);END',
    'sync_debts_insert',
  );
  late final Trigger syncDebtsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_debts_update AFTER UPDATE ON debts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'debts\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'debts\', NEW.id);END',
    'sync_debts_update',
  );
  late final Trigger syncDebtsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_debts_delete AFTER DELETE ON debts WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'debts\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'debts\', OLD.id);END',
    'sync_debts_delete',
  );
  late final Trigger syncBalanceCorrectionsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_insert AFTER INSERT ON balanceCorrections WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'balanceCorrections\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'balanceCorrections\', NEW.id);END',
    'sync_balanceCorrections_insert',
  );
  late final Trigger syncBalanceCorrectionsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_update AFTER UPDATE ON balanceCorrections WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'balanceCorrections\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'balanceCorrections\', NEW.id);END',
    'sync_balanceCorrections_update',
  );
  late final Trigger syncBalanceCorrectionsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_balanceCorrections_delete AFTER DELETE ON balanceCorrections WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'balanceCorrections\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'balanceCorrections\', OLD.id);END',
    'sync_balanceCorrections_delete',
  );
  late final Trigger syncTransactionsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactions_insert AFTER INSERT ON transactions WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactions\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'transactions\', NEW.id);END',
    'sync_transactions_insert',
  );
  late final Trigger syncTransactionsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactions_update AFTER UPDATE ON transactions WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactions\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'transactions\', NEW.id);END',
    'sync_transactions_update',
  );
  late final Trigger syncTransactionsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactions_delete AFTER DELETE ON transactions WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactions\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'transactions\', OLD.id);END',
    'sync_transactions_delete',
  );
  late final Trigger syncTransactionTagsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactionTags_insert AFTER INSERT ON transactionTags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactionTags\' AND docId = NEW.transactionID || \'_\' || NEW.tagID;INSERT INTO syncPending (collection, docId) VALUES (\'transactionTags\', NEW.transactionID || \'_\' || NEW.tagID);END',
    'sync_transactionTags_insert',
  );
  late final Trigger syncTransactionTagsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactionTags_update AFTER UPDATE ON transactionTags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactionTags\' AND docId = NEW.transactionID || \'_\' || NEW.tagID;INSERT INTO syncPending (collection, docId) VALUES (\'transactionTags\', NEW.transactionID || \'_\' || NEW.tagID);END',
    'sync_transactionTags_update',
  );
  late final Trigger syncTransactionTagsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactionTags_delete AFTER DELETE ON transactionTags WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'transactionTags\' AND docId = OLD.transactionID || \'_\' || OLD.tagID;INSERT INTO syncPending (collection, docId) VALUES (\'transactionTags\', OLD.transactionID || \'_\' || OLD.tagID);END',
    'sync_transactionTags_delete',
  );
  late final Trigger syncBudgetsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_budgets_insert AFTER INSERT ON budgets WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'budgets\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'budgets\', NEW.id);END',
    'sync_budgets_insert',
  );
  late final Trigger syncBudgetsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_budgets_update AFTER UPDATE ON budgets WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'budgets\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'budgets\', NEW.id);END',
    'sync_budgets_update',
  );
  late final Trigger syncBudgetsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_budgets_delete AFTER DELETE ON budgets WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'budgets\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'budgets\', OLD.id);END',
    'sync_budgets_delete',
  );
  late final Trigger syncGoalsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_goals_insert AFTER INSERT ON goals WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'goals\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'goals\', NEW.id);END',
    'sync_goals_insert',
  );
  late final Trigger syncGoalsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_goals_update AFTER UPDATE ON goals WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'goals\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'goals\', NEW.id);END',
    'sync_goals_update',
  );
  late final Trigger syncGoalsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_goals_delete AFTER DELETE ON goals WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'goals\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'goals\', OLD.id);END',
    'sync_goals_delete',
  );
  late final Trigger syncSavedFiltersInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_savedFilters_insert AFTER INSERT ON savedFilters WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'savedFilters\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'savedFilters\', NEW.id);END',
    'sync_savedFilters_insert',
  );
  late final Trigger syncSavedFiltersUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_savedFilters_update AFTER UPDATE ON savedFilters WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'savedFilters\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'savedFilters\', NEW.id);END',
    'sync_savedFilters_update',
  );
  late final Trigger syncSavedFiltersDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_savedFilters_delete AFTER DELETE ON savedFilters WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'savedFilters\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'savedFilters\', OLD.id);END',
    'sync_savedFilters_delete',
  );
  late final Trigger syncExchangeRatesInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_insert AFTER INSERT ON exchangeRates WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'exchangeRates\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'exchangeRates\', NEW.id);END',
    'sync_exchangeRates_insert',
  );
  late final Trigger syncExchangeRatesUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_update AFTER UPDATE ON exchangeRates WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'exchangeRates\' AND docId = NEW.id;INSERT INTO syncPending (collection, docId) VALUES (\'exchangeRates\', NEW.id);END',
    'sync_exchangeRates_update',
  );
  late final Trigger syncExchangeRatesDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_exchangeRates_delete AFTER DELETE ON exchangeRates WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'exchangeRates\' AND docId = OLD.id;INSERT INTO syncPending (collection, docId) VALUES (\'exchangeRates\', OLD.id);END',
    'sync_exchangeRates_delete',
  );
  late final Trigger syncCurrenciesInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_currencies_insert AFTER INSERT ON currencies WHEN NEW.isDefault = 0 AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'currencies\' AND docId = NEW.code;INSERT INTO syncPending (collection, docId) VALUES (\'currencies\', NEW.code);END',
    'sync_currencies_insert',
  );
  late final Trigger syncCurrenciesUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_currencies_update AFTER UPDATE ON currencies WHEN NEW.isDefault = 0 AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'currencies\' AND docId = NEW.code;INSERT INTO syncPending (collection, docId) VALUES (\'currencies\', NEW.code);END',
    'sync_currencies_update',
  );
  late final Trigger syncCurrenciesDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_currencies_delete AFTER DELETE ON currencies WHEN OLD.isDefault = 0 AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'currencies\' AND docId = OLD.code;INSERT INTO syncPending (collection, docId) VALUES (\'currencies\', OLD.code);END',
    'sync_currencies_delete',
  );
  late final Trigger syncUserSettingsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_userSettings_insert AFTER INSERT ON userSettings WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'userSettings\' AND docId = NEW.settingKey;INSERT INTO syncPending (collection, docId) VALUES (\'userSettings\', NEW.settingKey);END',
    'sync_userSettings_insert',
  );
  late final Trigger syncUserSettingsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_userSettings_update AFTER UPDATE ON userSettings WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'userSettings\' AND docId = NEW.settingKey;INSERT INTO syncPending (collection, docId) VALUES (\'userSettings\', NEW.settingKey);END',
    'sync_userSettings_update',
  );
  late final Trigger syncUserSettingsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_userSettings_delete AFTER DELETE ON userSettings WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'userSettings\' AND docId = OLD.settingKey;INSERT INTO syncPending (collection, docId) VALUES (\'userSettings\', OLD.settingKey);END',
    'sync_userSettings_delete',
  );
  late final Trigger syncAttachmentsInsert = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_attachments_insert AFTER INSERT ON attachments WHEN NEW.ownerType = \'userProfile\' AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'profile\' AND docId = \'avatar\';INSERT INTO syncPending (collection, docId) VALUES (\'profile\', \'avatar\');END',
    'sync_attachments_insert',
  );
  late final Trigger syncAttachmentsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_attachments_update AFTER UPDATE ON attachments WHEN NEW.ownerType = \'userProfile\' AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'profile\' AND docId = \'avatar\';INSERT INTO syncPending (collection, docId) VALUES (\'profile\', \'avatar\');END',
    'sync_attachments_update',
  );
  late final Trigger syncAttachmentsDelete = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_attachments_delete AFTER DELETE ON attachments WHEN OLD.ownerType = \'userProfile\' AND NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'profile\' AND docId = \'avatar\';INSERT INTO syncPending (collection, docId) VALUES (\'profile\', \'avatar\');END',
    'sync_attachments_delete',
  );
  late final Trigger syncTransactionFilterSetsUpdate = Trigger(
    'CREATE TRIGGER IF NOT EXISTS sync_transactionFilterSets_update AFTER UPDATE ON transactionFilterSets WHEN NOT EXISTS (SELECT 1 FROM appData WHERE appDataKey = \'syncApplying\') BEGIN DELETE FROM syncPending WHERE collection = \'budgets\' AND docId IN (SELECT id FROM budgets WHERE filterID = NEW.id);INSERT INTO syncPending (collection, docId) SELECT \'budgets\', id FROM budgets WHERE filterID = NEW.id;DELETE FROM syncPending WHERE collection = \'goals\' AND docId IN (SELECT id FROM goals WHERE filterID = NEW.id);INSERT INTO syncPending (collection, docId) SELECT \'goals\', id FROM goals WHERE filterID = NEW.id;DELETE FROM syncPending WHERE collection = \'savedFilters\' AND docId IN (SELECT id FROM savedFilters WHERE filterID = NEW.id);INSERT INTO syncPending (collection, docId) SELECT \'savedFilters\', id FROM savedFilters WHERE filterID = NEW.id;END',
    'sync_transactionFilterSets_update',
  );
  Selectable<Account> getAccountsWithFullData({
    GetAccountsWithFullData$predicate? predicate,
    GetAccountsWithFullData$orderBy? orderBy,
    required GetAccountsWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.accounts, 'a'),
            alias(this.currencies, 'currency'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.accounts, 'a'),
            alias(this.currencies, 'currency'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(alias(this.accounts, 'a'), alias(this.currencies, 'currency')),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT a.*,"currency"."code" AS "nested_0.code", "currency"."symbol" AS "nested_0.symbol", "currency"."name" AS "nested_0.name", "currency"."decimalPlaces" AS "nested_0.decimalPlaces", "currency"."isDefault" AS "nested_0.isDefault", "currency"."type" AS "nested_0.type" FROM accounts AS a INNER JOIN currencies AS currency ON a.currencyId = currency.code WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        accounts,
        currencies,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => Account(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        iniValue: row.read<double>('iniValue'),
        date: row.read<DateTime>('date'),
        type: Accounts.$convertertype.fromSql(row.read<String>('type')),
        displayOrder: row.read<int>('displayOrder'),
        iconId: row.read<String>('iconId'),
        currency: await currencies.mapFromRow(row, tablePrefix: 'nested_0'),
        closingDate: row.readNullable<DateTime>('closingDate'),
        trackedSince: row.readNullable<DateTime>('trackedSince'),
        description: row.readNullable<String>('description'),
        iban: row.readNullable<String>('iban'),
        swift: row.readNullable<String>('swift'),
        color: row.readNullable<String>('color'),
      ),
    );
  }

  Selectable<Debt> getDebtsWithFullData({
    GetDebtsWithFullData$predicate? predicate,
    GetDebtsWithFullData$orderBy? orderBy,
    required GetDebtsWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.debts, 'd'),
            alias(this.currencies, 'currency'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.debts, 'd'),
            alias(this.currencies, 'currency'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(alias(this.debts, 'd'), alias(this.currencies, 'currency')),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT d.*,"currency"."code" AS "nested_0.code", "currency"."symbol" AS "nested_0.symbol", "currency"."name" AS "nested_0.name", "currency"."decimalPlaces" AS "nested_0.decimalPlaces", "currency"."isDefault" AS "nested_0.isDefault", "currency"."type" AS "nested_0.type" FROM debts AS d INNER JOIN currencies AS currency ON d.currencyId = currency.code WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        debts,
        currencies,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => Debt(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        startDate: row.read<DateTime>('startDate'),
        currency: await currencies.mapFromRow(row, tablePrefix: 'nested_0'),
        iconId: row.read<String>('iconId'),
        initialAmount: row.read<double>('initialAmount'),
        type: Debts.$convertertype.fromSql(row.read<int>('type')),
        endDate: row.readNullable<DateTime>('endDate'),
      ),
    );
  }

  Selectable<MoneyTransaction> getTransactionsWithFullData({
    GetTransactionsWithFullData$predicate? predicate,
    GetTransactionsWithFullData$orderBy? orderBy,
    required GetTransactionsWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.transactions, 't'),
            alias(this.accounts, 'a'),
            alias(this.currencies, 'accountCurrency'),
            alias(this.accounts, 'ra'),
            alias(this.currencies, 'receivingAccountCurrency'),
            alias(this.categories, 'c'),
            alias(this.categories, 'pc'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.transactions, 't'),
            alias(this.accounts, 'a'),
            alias(this.currencies, 'accountCurrency'),
            alias(this.accounts, 'ra'),
            alias(this.currencies, 'receivingAccountCurrency'),
            alias(this.categories, 'c'),
            alias(this.categories, 'pc'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(
        alias(this.transactions, 't'),
        alias(this.accounts, 'a'),
        alias(this.currencies, 'accountCurrency'),
        alias(this.accounts, 'ra'),
        alias(this.currencies, 'receivingAccountCurrency'),
        alias(this.categories, 'c'),
        alias(this.categories, 'pc'),
      ),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT t.*,"a"."id" AS "nested_0.id", "a"."name" AS "nested_0.name", "a"."iniValue" AS "nested_0.iniValue", "a"."date" AS "nested_0.date", "a"."description" AS "nested_0.description", "a"."type" AS "nested_0.type", "a"."iconId" AS "nested_0.iconId", "a"."displayOrder" AS "nested_0.displayOrder", "a"."color" AS "nested_0.color", "a"."closingDate" AS "nested_0.closingDate", "a"."trackedSince" AS "nested_0.trackedSince", "a"."currencyId" AS "nested_0.currencyId", "a"."iban" AS "nested_0.iban", "a"."swift" AS "nested_0.swift","accountCurrency"."code" AS "nested_1.code", "accountCurrency"."symbol" AS "nested_1.symbol", "accountCurrency"."name" AS "nested_1.name", "accountCurrency"."decimalPlaces" AS "nested_1.decimalPlaces", "accountCurrency"."isDefault" AS "nested_1.isDefault", "accountCurrency"."type" AS "nested_1.type","receivingAccountCurrency"."code" AS "nested_2.code", "receivingAccountCurrency"."symbol" AS "nested_2.symbol", "receivingAccountCurrency"."name" AS "nested_2.name", "receivingAccountCurrency"."decimalPlaces" AS "nested_2.decimalPlaces", "receivingAccountCurrency"."isDefault" AS "nested_2.isDefault", "receivingAccountCurrency"."type" AS "nested_2.type","ra"."id" AS "nested_3.id", "ra"."name" AS "nested_3.name", "ra"."iniValue" AS "nested_3.iniValue", "ra"."date" AS "nested_3.date", "ra"."description" AS "nested_3.description", "ra"."type" AS "nested_3.type", "ra"."iconId" AS "nested_3.iconId", "ra"."displayOrder" AS "nested_3.displayOrder", "ra"."color" AS "nested_3.color", "ra"."closingDate" AS "nested_3.closingDate", "ra"."trackedSince" AS "nested_3.trackedSince", "ra"."currencyId" AS "nested_3.currencyId", "ra"."iban" AS "nested_3.iban", "ra"."swift" AS "nested_3.swift","c"."id" AS "nested_4.id", "c"."name" AS "nested_4.name", "c"."iconId" AS "nested_4.iconId", "c"."color" AS "nested_4.color", "c"."displayOrder" AS "nested_4.displayOrder", "c"."type" AS "nested_4.type", "c"."parentCategoryID" AS "nested_4.parentCategoryID","pc"."id" AS "nested_5.id", "pc"."name" AS "nested_5.name", "pc"."iconId" AS "nested_5.iconId", "pc"."color" AS "nested_5.color", "pc"."displayOrder" AS "nested_5.displayOrder", "pc"."type" AS "nested_5.type", "pc"."parentCategoryID" AS "nested_5.parentCategoryID", t.id AS "\$n_0" FROM transactions AS t INNER JOIN accounts AS a ON t.accountID = a.id INNER JOIN currencies AS accountCurrency ON a.currencyId = accountCurrency.code LEFT JOIN accounts AS ra ON t.receivingAccountID = ra.id LEFT JOIN currencies AS receivingAccountCurrency ON ra.currencyId = receivingAccountCurrency.code LEFT JOIN categories AS c ON t.categoryID = c.id LEFT JOIN categories AS pc ON c.parentCategoryID = pc.id WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        transactionTags,
        tags,
        transactions,
        accounts,
        currencies,
        categories,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => MoneyTransaction(
        id: row.read<String>('id'),
        date: row.read<DateTime>('date'),
        value: row.read<double>('value'),
        isHidden: row.read<bool>('isHidden'),
        type: Transactions.$convertertype.fromSql(row.read<String>('type')),
        notes: row.readNullable<String>('notes'),
        title: row.readNullable<String>('title'),
        status: NullAwareTypeConverter.wrapFromSql(
          Transactions.$converterstatus,
          row.readNullable<String>('status'),
        ),
        valueInDestiny: row.readNullable<double>('valueInDestiny'),
        locAddress: row.readNullable<String>('locAddress'),
        locLatitude: row.readNullable<double>('locLatitude'),
        locLongitude: row.readNullable<double>('locLongitude'),
        exchangeRateApplied: row.readNullable<double>('exchangeRateApplied'),
        exchangeRateSource: row.readNullable<String>('exchangeRateSource'),
        exchangeRateCurrency: row.readNullable<String>('exchangeRateCurrency'),
        fixedValue: row.readNullable<double>('fixedValue'),
        fixedCurrency: row.readNullable<String>('fixedCurrency'),
        fixedRateSource: row.readNullable<String>('fixedRateSource'),
        debtId: row.readNullable<String>('debtId'),
        createdBy: row.readNullable<String>('createdBy'),
        modifiedBy: row.readNullable<String>('modifiedBy'),
        createdAt: row.read<DateTime>('createdAt'),
        modifiedAt: row.readNullable<DateTime>('modifiedAt'),
        account: await accounts.mapFromRow(row, tablePrefix: 'nested_0'),
        receivingAccount: await accounts.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_3',
        ),
        accountCurrency: await currencies.mapFromRow(
          row,
          tablePrefix: 'nested_1',
        ),
        receivingAccountCurrency: await currencies.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_2',
        ),
        category: await categories.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_4',
        ),
        parentCategory: await categories.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_5',
        ),
        tags: await customSelect(
          'SELECT tags.* FROM transactionTags INNER JOIN tags ON transactionTags.tagID = tags.id WHERE transactionTags.transactionID = ?1',
          variables: [Variable<String>(row.read('\$n_0'))],
          readsFrom: {transactionTags, tags, transactions},
        ).asyncMap(tags.mapFromRow).get(),
        endDate: row.readNullable<DateTime>('endDate'),
        intervalEach: row.readNullable<int>('intervalEach'),
        intervalPeriod: NullAwareTypeConverter.wrapFromSql(
          Transactions.$converterintervalPeriod,
          row.readNullable<String>('intervalPeriod'),
        ),
        remainingTransactions: row.readNullable<int>('remainingTransactions'),
      ),
    );
  }

  Selectable<CountTransactionsResult> countTransactions({
    CountTransactions$originCounts? originCounts,
    CountTransactions$destinyCounts? destinyCounts,
    CountTransactions$predicate? predicate,
  }) {
    var $arrayStartIndex = 1;
    final generatedoriginCounts = $write(
      originCounts?.call(
            alias(this.transactions, 't'),
            alias(this.accounts, 'a'),
            alias(this.currencies, 'accountCurrency'),
            alias(this.accounts, 'ra'),
            alias(this.currencies, 'receivingAccountCurrency'),
            alias(this.categories, 'c'),
            alias(this.categories, 'pc'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedoriginCounts.amountOfVariables;
    final generateddestinyCounts = $write(
      destinyCounts?.call(
            alias(this.transactions, 't'),
            alias(this.accounts, 'a'),
            alias(this.currencies, 'accountCurrency'),
            alias(this.accounts, 'ra'),
            alias(this.currencies, 'receivingAccountCurrency'),
            alias(this.categories, 'c'),
            alias(this.categories, 'pc'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generateddestinyCounts.amountOfVariables;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.transactions, 't'),
            alias(this.accounts, 'a'),
            alias(this.currencies, 'accountCurrency'),
            alias(this.accounts, 'ra'),
            alias(this.currencies, 'receivingAccountCurrency'),
            alias(this.categories, 'c'),
            alias(this.categories, 'pc'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    return customSelect(
      'SELECT a.currencyId AS currencyId, COALESCE(ra.currencyId, a.currencyId) AS destinyCurrencyId, COUNT(*) AS transactionsNumber, COALESCE(SUM(CASE WHEN t.type <> \'T\' THEN t.value WHEN ${generatedoriginCounts.sql} THEN -t.value ELSE 0 END), 0) AS sumInOrigin, COALESCE(SUM(CASE WHEN t.type <> \'T\' OR NOT ${generateddestinyCounts.sql} THEN 0 WHEN t.valueInDestiny IS NOT NULL THEN t.valueInDestiny WHEN ra.currencyId = a.currencyId THEN t.value ELSE t.value * t.exchangeRateApplied END), 0) AS sumInDestiny FROM transactions AS t INNER JOIN accounts AS a ON t.accountID = a.id INNER JOIN currencies AS accountCurrency ON a.currencyId = accountCurrency.code LEFT JOIN accounts AS ra ON t.receivingAccountID = ra.id LEFT JOIN currencies AS receivingAccountCurrency ON ra.currencyId = receivingAccountCurrency.code LEFT JOIN categories AS c ON t.categoryID = c.id LEFT JOIN categories AS pc ON c.parentCategoryID = pc.id WHERE ${generatedpredicate.sql} GROUP BY a.currencyId, COALESCE(ra.currencyId, a.currencyId)',
      variables: [
        ...generatedoriginCounts.introducedVariables,
        ...generateddestinyCounts.introducedVariables,
        ...generatedpredicate.introducedVariables,
      ],
      readsFrom: {
        accounts,
        transactions,
        currencies,
        categories,
        ...generatedoriginCounts.watchedTables,
        ...generateddestinyCounts.watchedTables,
        ...generatedpredicate.watchedTables,
      },
    ).map(
      (QueryRow row) => CountTransactionsResult(
        currencyId: row.read<String>('currencyId'),
        destinyCurrencyId: row.read<String>('destinyCurrencyId'),
        transactionsNumber: row.read<int>('transactionsNumber'),
        sumInOrigin: row.read<double>('sumInOrigin'),
        sumInDestiny: row.read<double>('sumInDestiny'),
      ),
    );
  }

  Selectable<Category> getCategoriesWithFullData({
    GetCategoriesWithFullData$predicate? predicate,
    GetCategoriesWithFullData$orderBy? orderBy,
    required double limit,
  }) {
    var $arrayStartIndex = 2;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.categories, 'a'),
            alias(this.categories, 'parentCategory'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.categories, 'a'),
            alias(this.categories, 'parentCategory'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    return customSelect(
      'SELECT a.*,"parentCategory"."id" AS "nested_0.id", "parentCategory"."name" AS "nested_0.name", "parentCategory"."iconId" AS "nested_0.iconId", "parentCategory"."color" AS "nested_0.color", "parentCategory"."displayOrder" AS "nested_0.displayOrder", "parentCategory"."type" AS "nested_0.type", "parentCategory"."parentCategoryID" AS "nested_0.parentCategoryID" FROM categories AS a LEFT JOIN categories AS parentCategory ON a.parentCategoryID = parentCategory.id WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} LIMIT ?1',
      variables: [
        Variable<double>(limit),
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
      ],
      readsFrom: {
        categories,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => Category(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        iconId: row.read<String>('iconId'),
        displayOrder: row.read<int>('displayOrder'),
        color: row.readNullable<String>('color'),
        type: NullAwareTypeConverter.wrapFromSql(
          Categories.$convertertype,
          row.readNullable<String>('type'),
        ),
        parentCategory: await categories.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_0',
        ),
      ),
    );
  }

  Selectable<Budget> getBudgetsWithFullData({
    GetBudgetsWithFullData$predicate? predicate,
    GetBudgetsWithFullData$orderBy? orderBy,
    required GetBudgetsWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.budgets, 'b'),
            alias(this.transactionFilterSets, 'trFilters'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.budgets, 'b'),
            alias(this.transactionFilterSets, 'trFilters'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(
        alias(this.budgets, 'b'),
        alias(this.transactionFilterSets, 'trFilters'),
      ),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT b.*,"trFilters"."id" AS "nested_0.id", "trFilters"."accountsIDs" AS "nested_0.accountsIDs", "trFilters"."categoriesIds" AS "nested_0.categoriesIds", "trFilters"."status" AS "nested_0.status", "trFilters"."minDate" AS "nested_0.minDate", "trFilters"."maxDate" AS "nested_0.maxDate", "trFilters"."searchValue" AS "nested_0.searchValue", "trFilters"."transactionTypes" AS "nested_0.transactionTypes", "trFilters"."minValue" AS "nested_0.minValue", "trFilters"."maxValue" AS "nested_0.maxValue", "trFilters"."tagsIDs" AS "nested_0.tagsIDs" FROM budgets AS b INNER JOIN transactionFilterSets AS trFilters ON b.filterID = trFilters.id WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        budgets,
        transactionFilterSets,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => Budget(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        limitAmount: row.read<double>('limitAmount'),
        trFilters: await transactionFilterSets.mapFromRow(
          row,
          tablePrefix: 'nested_0',
        ),
        intervalPeriod: NullAwareTypeConverter.wrapFromSql(
          Budgets.$converterintervalPeriod,
          row.readNullable<String>('intervalPeriod'),
        ),
        startDate: row.readNullable<DateTime>('startDate'),
        endDate: row.readNullable<DateTime>('endDate'),
      ),
    );
  }

  Selectable<Goal> getGoalsWithFullData({
    GetGoalsWithFullData$predicate? predicate,
    GetGoalsWithFullData$orderBy? orderBy,
    required GetGoalsWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.goals, 'g'),
            alias(this.transactionFilterSets, 'trFilters'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.goals, 'g'),
            alias(this.transactionFilterSets, 'trFilters'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(
        alias(this.goals, 'g'),
        alias(this.transactionFilterSets, 'trFilters'),
      ),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT g.*,"trFilters"."id" AS "nested_0.id", "trFilters"."accountsIDs" AS "nested_0.accountsIDs", "trFilters"."categoriesIds" AS "nested_0.categoriesIds", "trFilters"."status" AS "nested_0.status", "trFilters"."minDate" AS "nested_0.minDate", "trFilters"."maxDate" AS "nested_0.maxDate", "trFilters"."searchValue" AS "nested_0.searchValue", "trFilters"."transactionTypes" AS "nested_0.transactionTypes", "trFilters"."minValue" AS "nested_0.minValue", "trFilters"."maxValue" AS "nested_0.maxValue", "trFilters"."tagsIDs" AS "nested_0.tagsIDs" FROM goals AS g INNER JOIN transactionFilterSets AS trFilters ON g.filterID = trFilters.id WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        goals,
        transactionFilterSets,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => Goal(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        amount: row.read<double>('amount'),
        initialAmount: row.read<double>('initialAmount'),
        startDate: row.read<DateTime>('startDate'),
        endDate: row.readNullable<DateTime>('endDate'),
        type: Goals.$convertertype.fromSql(row.read<int>('type')),
        trFilters: await transactionFilterSets.mapFromRow(
          row,
          tablePrefix: 'nested_0',
        ),
      ),
    );
  }

  Selectable<SavedFilter> getSavedFiltersWithFullData({
    GetSavedFiltersWithFullData$predicate? predicate,
    GetSavedFiltersWithFullData$orderBy? orderBy,
    required GetSavedFiltersWithFullData$limit limit,
  }) {
    var $arrayStartIndex = 1;
    final generatedpredicate = $write(
      predicate?.call(
            alias(this.savedFilters, 'sf'),
            alias(this.transactionFilterSets, 'filterSet'),
          ) ??
          const CustomExpression('(TRUE)'),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedpredicate.amountOfVariables;
    final generatedorderBy = $write(
      orderBy?.call(
            alias(this.savedFilters, 'sf'),
            alias(this.transactionFilterSets, 'filterSet'),
          ) ??
          const OrderBy.nothing(),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedorderBy.amountOfVariables;
    final generatedlimit = $write(
      limit(
        alias(this.savedFilters, 'sf'),
        alias(this.transactionFilterSets, 'filterSet'),
      ),
      hasMultipleTables: true,
      startIndex: $arrayStartIndex,
    );
    $arrayStartIndex += generatedlimit.amountOfVariables;
    return customSelect(
      'SELECT sf.*,"filterSet"."id" AS "nested_0.id", "filterSet"."accountsIDs" AS "nested_0.accountsIDs", "filterSet"."categoriesIds" AS "nested_0.categoriesIds", "filterSet"."status" AS "nested_0.status", "filterSet"."minDate" AS "nested_0.minDate", "filterSet"."maxDate" AS "nested_0.maxDate", "filterSet"."searchValue" AS "nested_0.searchValue", "filterSet"."transactionTypes" AS "nested_0.transactionTypes", "filterSet"."minValue" AS "nested_0.minValue", "filterSet"."maxValue" AS "nested_0.maxValue", "filterSet"."tagsIDs" AS "nested_0.tagsIDs" FROM savedFilters AS sf INNER JOIN transactionFilterSets AS filterSet ON sf.filterID = filterSet.id WHERE ${generatedpredicate.sql} ${generatedorderBy.sql} ${generatedlimit.sql}',
      variables: [
        ...generatedpredicate.introducedVariables,
        ...generatedorderBy.introducedVariables,
        ...generatedlimit.introducedVariables,
      ],
      readsFrom: {
        savedFilters,
        transactionFilterSets,
        ...generatedpredicate.watchedTables,
        ...generatedorderBy.watchedTables,
        ...generatedlimit.watchedTables,
      },
    ).asyncMap(
      (QueryRow row) async => SavedFilter(
        id: row.read<String>('id'),
        name: row.read<String>('name'),
        filterSet: await transactionFilterSets.mapFromRow(
          row,
          tablePrefix: 'nested_0',
        ),
        displayOrder: row.read<int>('displayOrder'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    currencies,
    accounts,
    debts,
    categories,
    users,
    transactions,
    tags,
    transactionTags,
    transactionFilterSets,
    budgets,
    goals,
    savedFilters,
    exchangeRates,
    idxExchangeRatesCurrency,
    idxTransactionsDate,
    idxTransactionsAccount,
    idxTransactionsReceivingAccount,
    idxTransactionsCategory,
    idxTransactionsDebt,
    idxTransactionTagsUnique,
    idxTransactionTagsTag,
    userSettings,
    appData,
    pendingImports,
    idxPendingImportsBankrefAccountUnique,
    attachments,
    idxAttachmentsOwner,
    statementImportBatches,
    idxSibAccount,
    idxSibCreated,
    balanceCorrections,
    idxBalanceCorrectionsAccount,
    syncPending,
    syncAliases,
    syncSkipped,
    syncAccountsInsert,
    syncAccountsUpdate,
    syncAccountsDelete,
    syncCategoriesInsert,
    syncCategoriesUpdate,
    syncCategoriesDelete,
    syncTagsInsert,
    syncTagsUpdate,
    syncTagsDelete,
    syncDebtsInsert,
    syncDebtsUpdate,
    syncDebtsDelete,
    syncBalanceCorrectionsInsert,
    syncBalanceCorrectionsUpdate,
    syncBalanceCorrectionsDelete,
    syncTransactionsInsert,
    syncTransactionsUpdate,
    syncTransactionsDelete,
    syncTransactionTagsInsert,
    syncTransactionTagsUpdate,
    syncTransactionTagsDelete,
    syncBudgetsInsert,
    syncBudgetsUpdate,
    syncBudgetsDelete,
    syncGoalsInsert,
    syncGoalsUpdate,
    syncGoalsDelete,
    syncSavedFiltersInsert,
    syncSavedFiltersUpdate,
    syncSavedFiltersDelete,
    syncExchangeRatesInsert,
    syncExchangeRatesUpdate,
    syncExchangeRatesDelete,
    syncCurrenciesInsert,
    syncCurrenciesUpdate,
    syncCurrenciesDelete,
    syncUserSettingsInsert,
    syncUserSettingsUpdate,
    syncUserSettingsDelete,
    syncAttachmentsInsert,
    syncAttachmentsUpdate,
    syncAttachmentsDelete,
    syncTransactionFilterSetsUpdate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('accounts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('accounts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('debts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('debts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactionTags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactionTags', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactionTags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('transactionTags', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('budgets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('budgets', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('goals', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('savedFilters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('savedFilters', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exchangeRates', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('exchangeRates', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pendingImports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pendingImports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pendingImports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pendingImports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statementImportBatches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('balanceCorrections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('balanceCorrections', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'balanceCorrections',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'balanceCorrections',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'balanceCorrections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionTags',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionTags',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionTags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budgets',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budgets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budgets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'savedFilters',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'savedFilters',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'savedFilters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exchangeRates',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exchangeRates',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exchangeRates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'currencies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'userSettings',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'userSettings',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'userSettings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attachments',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attachments',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attachments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactionFilterSets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('syncPending', kind: UpdateKind.delete),
        TableUpdate('syncPending', kind: UpdateKind.insert),
      ],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $CurrenciesCreateCompanionBuilder =
    CurrenciesCompanion Function({
      required String code,
      required String symbol,
      required String name,
      required int decimalPlaces,
      required bool isDefault,
      required int type,
      Value<int> rowid,
    });
typedef $CurrenciesUpdateCompanionBuilder =
    CurrenciesCompanion Function({
      Value<String> code,
      Value<String> symbol,
      Value<String> name,
      Value<int> decimalPlaces,
      Value<bool> isDefault,
      Value<int> type,
      Value<int> rowid,
    });

final class $CurrenciesReferences
    extends BaseReferences<_$AppDB, Currencies, CurrencyInDB> {
  $CurrenciesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Accounts, List<AccountInDB>> _accountsRefsTable(
    _$AppDB db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: $_aliasNameGenerator(db.currencies.code, db.accounts.currencyId),
  );

  $AccountsProcessedTableManager get accountsRefs {
    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.currencyId.code.sqlEquals($_itemColumn<String>('code')!));

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Debts, List<DebtInDB>> _debtsRefsTable(
    _$AppDB db,
  ) => MultiTypedResultKey.fromTable(
    db.debts,
    aliasName: $_aliasNameGenerator(db.currencies.code, db.debts.currencyId),
  );

  $DebtsProcessedTableManager get debtsRefs {
    final manager = $DebtsTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.currencyId.code.sqlEquals($_itemColumn<String>('code')!));

    final cache = $_typedResult.readTableOrNull(_debtsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ExchangeRates, List<ExchangeRateInDB>>
  _exchangeRatesRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.exchangeRates,
    aliasName: $_aliasNameGenerator(
      db.currencies.code,
      db.exchangeRates.currencyCode,
    ),
  );

  $ExchangeRatesProcessedTableManager get exchangeRatesRefs {
    final manager = $ExchangeRatesTableManager($_db, $_db.exchangeRates).filter(
      (f) => f.currencyCode.code.sqlEquals($_itemColumn<String>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_exchangeRatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CurrenciesFilterComposer extends Composer<_$AppDB, Currencies> {
  $CurrenciesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decimalPlaces => $composableBuilder(
    column: $table.decimalPlaces,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountsRefs(
    Expression<bool> Function($AccountsFilterComposer f) f,
  ) {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.currencyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> debtsRefs(
    Expression<bool> Function($DebtsFilterComposer f) f,
  ) {
    final $DebtsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.currencyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtsFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> exchangeRatesRefs(
    Expression<bool> Function($ExchangeRatesFilterComposer f) f,
  ) {
    final $ExchangeRatesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.exchangeRates,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExchangeRatesFilterComposer(
            $db: $db,
            $table: $db.exchangeRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CurrenciesOrderingComposer extends Composer<_$AppDB, Currencies> {
  $CurrenciesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decimalPlaces => $composableBuilder(
    column: $table.decimalPlaces,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CurrenciesAnnotationComposer extends Composer<_$AppDB, Currencies> {
  $CurrenciesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get decimalPlaces => $composableBuilder(
    column: $table.decimalPlaces,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($AccountsAnnotationComposer a) f,
  ) {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.currencyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> debtsRefs<T extends Object>(
    Expression<T> Function($DebtsAnnotationComposer a) f,
  ) {
    final $DebtsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.currencyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtsAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> exchangeRatesRefs<T extends Object>(
    Expression<T> Function($ExchangeRatesAnnotationComposer a) f,
  ) {
    final $ExchangeRatesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.exchangeRates,
      getReferencedColumn: (t) => t.currencyCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ExchangeRatesAnnotationComposer(
            $db: $db,
            $table: $db.exchangeRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CurrenciesTableManager
    extends
        RootTableManager<
          _$AppDB,
          Currencies,
          CurrencyInDB,
          $CurrenciesFilterComposer,
          $CurrenciesOrderingComposer,
          $CurrenciesAnnotationComposer,
          $CurrenciesCreateCompanionBuilder,
          $CurrenciesUpdateCompanionBuilder,
          (CurrencyInDB, $CurrenciesReferences),
          CurrencyInDB,
          PrefetchHooks Function({
            bool accountsRefs,
            bool debtsRefs,
            bool exchangeRatesRefs,
          })
        > {
  $CurrenciesTableManager(_$AppDB db, Currencies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CurrenciesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CurrenciesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CurrenciesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> decimalPlaces = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CurrenciesCompanion(
                code: code,
                symbol: symbol,
                name: name,
                decimalPlaces: decimalPlaces,
                isDefault: isDefault,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String symbol,
                required String name,
                required int decimalPlaces,
                required bool isDefault,
                required int type,
                Value<int> rowid = const Value.absent(),
              }) => CurrenciesCompanion.insert(
                code: code,
                symbol: symbol,
                name: name,
                decimalPlaces: decimalPlaces,
                isDefault: isDefault,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $CurrenciesReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountsRefs = false,
                debtsRefs = false,
                exchangeRatesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsRefs) db.accounts,
                    if (debtsRefs) db.debts,
                    if (exchangeRatesRefs) db.exchangeRates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountsRefs)
                        await $_getPrefetchedData<
                          CurrencyInDB,
                          Currencies,
                          AccountInDB
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._accountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CurrenciesReferences(db, table, p0).accountsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyId == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (debtsRefs)
                        await $_getPrefetchedData<
                          CurrencyInDB,
                          Currencies,
                          DebtInDB
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._debtsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CurrenciesReferences(db, table, p0).debtsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyId == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (exchangeRatesRefs)
                        await $_getPrefetchedData<
                          CurrencyInDB,
                          Currencies,
                          ExchangeRateInDB
                        >(
                          currentTable: table,
                          referencedTable: $CurrenciesReferences
                              ._exchangeRatesRefsTable(db),
                          managerFromTypedResult: (p0) => $CurrenciesReferences(
                            db,
                            table,
                            p0,
                          ).exchangeRatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currencyCode == item.code,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CurrenciesProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Currencies,
      CurrencyInDB,
      $CurrenciesFilterComposer,
      $CurrenciesOrderingComposer,
      $CurrenciesAnnotationComposer,
      $CurrenciesCreateCompanionBuilder,
      $CurrenciesUpdateCompanionBuilder,
      (CurrencyInDB, $CurrenciesReferences),
      CurrencyInDB,
      PrefetchHooks Function({
        bool accountsRefs,
        bool debtsRefs,
        bool exchangeRatesRefs,
      })
    >;
typedef $AccountsCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      required String name,
      required double iniValue,
      required DateTime date,
      Value<String?> description,
      required AccountType type,
      required String iconId,
      required int displayOrder,
      Value<String?> color,
      Value<DateTime?> closingDate,
      Value<DateTime?> trackedSince,
      required String currencyId,
      Value<String?> iban,
      Value<String?> swift,
      Value<int> rowid,
    });
typedef $AccountsUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> iniValue,
      Value<DateTime> date,
      Value<String?> description,
      Value<AccountType> type,
      Value<String> iconId,
      Value<int> displayOrder,
      Value<String?> color,
      Value<DateTime?> closingDate,
      Value<DateTime?> trackedSince,
      Value<String> currencyId,
      Value<String?> iban,
      Value<String?> swift,
      Value<int> rowid,
    });

final class $AccountsReferences
    extends BaseReferences<_$AppDB, Accounts, AccountInDB> {
  $AccountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyIdTable(_$AppDB db) => db.currencies.createAlias(
    $_aliasNameGenerator(db.accounts.currencyId, db.currencies.code),
  );

  $CurrenciesProcessedTableManager get currencyId {
    final $_column = $_itemColumn<String>('currencyId')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    StatementImportBatches,
    List<StatementImportBatchInDB>
  >
  _statementImportBatchesRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.statementImportBatches,
    aliasName: $_aliasNameGenerator(
      db.accounts.id,
      db.statementImportBatches.accountId,
    ),
  );

  $StatementImportBatchesProcessedTableManager get statementImportBatchesRefs {
    final manager = $StatementImportBatchesTableManager(
      $_db,
      $_db.statementImportBatches,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _statementImportBatchesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<BalanceCorrections, List<BalanceCorrectionInDB>>
  _balanceCorrectionsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.balanceCorrections,
    aliasName: $_aliasNameGenerator(
      db.accounts.id,
      db.balanceCorrections.accountID,
    ),
  );

  $BalanceCorrectionsProcessedTableManager get balanceCorrectionsRefs {
    final manager = $BalanceCorrectionsTableManager(
      $_db,
      $_db.balanceCorrections,
    ).filter((f) => f.accountID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _balanceCorrectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $AccountsFilterComposer extends Composer<_$AppDB, Accounts> {
  $AccountsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get iniValue => $composableBuilder(
    column: $table.iniValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountType, AccountType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get closingDate => $composableBuilder(
    column: $table.closingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get trackedSince => $composableBuilder(
    column: $table.trackedSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iban => $composableBuilder(
    column: $table.iban,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get swift => $composableBuilder(
    column: $table.swift,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyId {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> statementImportBatchesRefs(
    Expression<bool> Function($StatementImportBatchesFilterComposer f) f,
  ) {
    final $StatementImportBatchesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementImportBatches,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StatementImportBatchesFilterComposer(
            $db: $db,
            $table: $db.statementImportBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> balanceCorrectionsRefs(
    Expression<bool> Function($BalanceCorrectionsFilterComposer f) f,
  ) {
    final $BalanceCorrectionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.balanceCorrections,
      getReferencedColumn: (t) => t.accountID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BalanceCorrectionsFilterComposer(
            $db: $db,
            $table: $db.balanceCorrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AccountsOrderingComposer extends Composer<_$AppDB, Accounts> {
  $AccountsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get iniValue => $composableBuilder(
    column: $table.iniValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get closingDate => $composableBuilder(
    column: $table.closingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get trackedSince => $composableBuilder(
    column: $table.trackedSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iban => $composableBuilder(
    column: $table.iban,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get swift => $composableBuilder(
    column: $table.swift,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyId {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsAnnotationComposer extends Composer<_$AppDB, Accounts> {
  $AccountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get iniValue =>
      $composableBuilder(column: $table.iniValue, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<AccountType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get iconId =>
      $composableBuilder(column: $table.iconId, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get closingDate => $composableBuilder(
    column: $table.closingDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get trackedSince => $composableBuilder(
    column: $table.trackedSince,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iban =>
      $composableBuilder(column: $table.iban, builder: (column) => column);

  GeneratedColumn<String> get swift =>
      $composableBuilder(column: $table.swift, builder: (column) => column);

  $CurrenciesAnnotationComposer get currencyId {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> statementImportBatchesRefs<T extends Object>(
    Expression<T> Function($StatementImportBatchesAnnotationComposer a) f,
  ) {
    final $StatementImportBatchesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementImportBatches,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $StatementImportBatchesAnnotationComposer(
            $db: $db,
            $table: $db.statementImportBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> balanceCorrectionsRefs<T extends Object>(
    Expression<T> Function($BalanceCorrectionsAnnotationComposer a) f,
  ) {
    final $BalanceCorrectionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.balanceCorrections,
      getReferencedColumn: (t) => t.accountID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BalanceCorrectionsAnnotationComposer(
            $db: $db,
            $table: $db.balanceCorrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $AccountsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Accounts,
          AccountInDB,
          $AccountsFilterComposer,
          $AccountsOrderingComposer,
          $AccountsAnnotationComposer,
          $AccountsCreateCompanionBuilder,
          $AccountsUpdateCompanionBuilder,
          (AccountInDB, $AccountsReferences),
          AccountInDB,
          PrefetchHooks Function({
            bool currencyId,
            bool statementImportBatchesRefs,
            bool balanceCorrectionsRefs,
          })
        > {
  $AccountsTableManager(_$AppDB db, Accounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> iniValue = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<AccountType> type = const Value.absent(),
                Value<String> iconId = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<DateTime?> closingDate = const Value.absent(),
                Value<DateTime?> trackedSince = const Value.absent(),
                Value<String> currencyId = const Value.absent(),
                Value<String?> iban = const Value.absent(),
                Value<String?> swift = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                iniValue: iniValue,
                date: date,
                description: description,
                type: type,
                iconId: iconId,
                displayOrder: displayOrder,
                color: color,
                closingDate: closingDate,
                trackedSince: trackedSince,
                currencyId: currencyId,
                iban: iban,
                swift: swift,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double iniValue,
                required DateTime date,
                Value<String?> description = const Value.absent(),
                required AccountType type,
                required String iconId,
                required int displayOrder,
                Value<String?> color = const Value.absent(),
                Value<DateTime?> closingDate = const Value.absent(),
                Value<DateTime?> trackedSince = const Value.absent(),
                required String currencyId,
                Value<String?> iban = const Value.absent(),
                Value<String?> swift = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                iniValue: iniValue,
                date: date,
                description: description,
                type: type,
                iconId: iconId,
                displayOrder: displayOrder,
                color: color,
                closingDate: closingDate,
                trackedSince: trackedSince,
                currencyId: currencyId,
                iban: iban,
                swift: swift,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable(table), $AccountsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                currencyId = false,
                statementImportBatchesRefs = false,
                balanceCorrectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statementImportBatchesRefs) db.statementImportBatches,
                    if (balanceCorrectionsRefs) db.balanceCorrections,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (currencyId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.currencyId,
                                    referencedTable: $AccountsReferences
                                        ._currencyIdTable(db),
                                    referencedColumn: $AccountsReferences
                                        ._currencyIdTable(db)
                                        .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (statementImportBatchesRefs)
                        await $_getPrefetchedData<
                          AccountInDB,
                          Accounts,
                          StatementImportBatchInDB
                        >(
                          currentTable: table,
                          referencedTable: $AccountsReferences
                              ._statementImportBatchesRefsTable(db),
                          managerFromTypedResult: (p0) => $AccountsReferences(
                            db,
                            table,
                            p0,
                          ).statementImportBatchesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.accountId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (balanceCorrectionsRefs)
                        await $_getPrefetchedData<
                          AccountInDB,
                          Accounts,
                          BalanceCorrectionInDB
                        >(
                          currentTable: table,
                          referencedTable: $AccountsReferences
                              ._balanceCorrectionsRefsTable(db),
                          managerFromTypedResult: (p0) => $AccountsReferences(
                            db,
                            table,
                            p0,
                          ).balanceCorrectionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.accountID == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $AccountsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Accounts,
      AccountInDB,
      $AccountsFilterComposer,
      $AccountsOrderingComposer,
      $AccountsAnnotationComposer,
      $AccountsCreateCompanionBuilder,
      $AccountsUpdateCompanionBuilder,
      (AccountInDB, $AccountsReferences),
      AccountInDB,
      PrefetchHooks Function({
        bool currencyId,
        bool statementImportBatchesRefs,
        bool balanceCorrectionsRefs,
      })
    >;
typedef $DebtsCreateCompanionBuilder =
    DebtsCompanion Function({
      required String id,
      required String name,
      required DebtDirection type,
      required String iconId,
      required String currencyId,
      Value<double> initialAmount,
      required DateTime startDate,
      Value<DateTime?> endDate,
      Value<int> rowid,
    });
typedef $DebtsUpdateCompanionBuilder =
    DebtsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DebtDirection> type,
      Value<String> iconId,
      Value<String> currencyId,
      Value<double> initialAmount,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<int> rowid,
    });

final class $DebtsReferences extends BaseReferences<_$AppDB, Debts, DebtInDB> {
  $DebtsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyIdTable(_$AppDB db) => db.currencies.createAlias(
    $_aliasNameGenerator(db.debts.currencyId, db.currencies.code),
  );

  $CurrenciesProcessedTableManager get currencyId {
    final $_column = $_itemColumn<String>('currencyId')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<Transactions, List<TransactionInDB>>
  _transactionsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: $_aliasNameGenerator(db.debts.id, db.transactions.debtId),
  );

  $TransactionsProcessedTableManager get transactionsRefs {
    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.debtId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $DebtsFilterComposer extends Composer<_$AppDB, Debts> {
  $DebtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DebtDirection, DebtDirection, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyId {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionsRefs(
    Expression<bool> Function($TransactionsFilterComposer f) f,
  ) {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.debtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $DebtsOrderingComposer extends Composer<_$AppDB, Debts> {
  $DebtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyId {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DebtsAnnotationComposer extends Composer<_$AppDB, Debts> {
  $DebtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DebtDirection, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get iconId =>
      $composableBuilder(column: $table.iconId, builder: (column) => column);

  GeneratedColumn<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  $CurrenciesAnnotationComposer get currencyId {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyId,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($TransactionsAnnotationComposer a) f,
  ) {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.debtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $DebtsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Debts,
          DebtInDB,
          $DebtsFilterComposer,
          $DebtsOrderingComposer,
          $DebtsAnnotationComposer,
          $DebtsCreateCompanionBuilder,
          $DebtsUpdateCompanionBuilder,
          (DebtInDB, $DebtsReferences),
          DebtInDB,
          PrefetchHooks Function({bool currencyId, bool transactionsRefs})
        > {
  $DebtsTableManager(_$AppDB db, Debts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DebtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DebtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DebtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DebtDirection> type = const Value.absent(),
                Value<String> iconId = const Value.absent(),
                Value<String> currencyId = const Value.absent(),
                Value<double> initialAmount = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                name: name,
                type: type,
                iconId: iconId,
                currencyId: currencyId,
                initialAmount: initialAmount,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DebtDirection type,
                required String iconId,
                required String currencyId,
                Value<double> initialAmount = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                name: name,
                type: type,
                iconId: iconId,
                currencyId: currencyId,
                initialAmount: initialAmount,
                startDate: startDate,
                endDate: endDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), $DebtsReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback:
              ({currencyId = false, transactionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (currencyId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.currencyId,
                                    referencedTable: $DebtsReferences
                                        ._currencyIdTable(db),
                                    referencedColumn: $DebtsReferences
                                        ._currencyIdTable(db)
                                        .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedData<
                          DebtInDB,
                          Debts,
                          TransactionInDB
                        >(
                          currentTable: table,
                          referencedTable: $DebtsReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $DebtsReferences(db, table, p0).transactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.debtId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $DebtsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Debts,
      DebtInDB,
      $DebtsFilterComposer,
      $DebtsOrderingComposer,
      $DebtsAnnotationComposer,
      $DebtsCreateCompanionBuilder,
      $DebtsUpdateCompanionBuilder,
      (DebtInDB, $DebtsReferences),
      DebtInDB,
      PrefetchHooks Function({bool currencyId, bool transactionsRefs})
    >;
typedef $CategoriesCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      required String iconId,
      Value<String?> color,
      required int displayOrder,
      Value<CategoryType?> type,
      Value<String?> parentCategoryID,
      Value<int> rowid,
    });
typedef $CategoriesUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconId,
      Value<String?> color,
      Value<int> displayOrder,
      Value<CategoryType?> type,
      Value<String?> parentCategoryID,
      Value<int> rowid,
    });

final class $CategoriesReferences
    extends BaseReferences<_$AppDB, Categories, CategoryInDB> {
  $CategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Transactions, List<TransactionInDB>>
  _transactionsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: $_aliasNameGenerator(
      db.categories.id,
      db.transactions.categoryID,
    ),
  );

  $TransactionsProcessedTableManager get transactionsRefs {
    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.categoryID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PendingImports, List<PendingImportInDB>>
  _pendingImportsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.pendingImports,
    aliasName: $_aliasNameGenerator(
      db.categories.id,
      db.pendingImports.proposedCategoryId,
    ),
  );

  $PendingImportsProcessedTableManager get pendingImportsRefs {
    final manager = $PendingImportsTableManager($_db, $_db.pendingImports)
        .filter(
          (f) => f.proposedCategoryId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_pendingImportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CategoriesFilterComposer extends Composer<_$AppDB, Categories> {
  $CategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoryType?, CategoryType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get parentCategoryID => $composableBuilder(
    column: $table.parentCategoryID,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($TransactionsFilterComposer f) f,
  ) {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.categoryID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingImportsRefs(
    Expression<bool> Function($PendingImportsFilterComposer f) f,
  ) {
    final $PendingImportsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingImports,
      getReferencedColumn: (t) => t.proposedCategoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingImportsFilterComposer(
            $db: $db,
            $table: $db.pendingImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesOrderingComposer extends Composer<_$AppDB, Categories> {
  $CategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconId => $composableBuilder(
    column: $table.iconId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentCategoryID => $composableBuilder(
    column: $table.parentCategoryID,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CategoriesAnnotationComposer extends Composer<_$AppDB, Categories> {
  $CategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconId =>
      $composableBuilder(column: $table.iconId, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CategoryType?, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get parentCategoryID => $composableBuilder(
    column: $table.parentCategoryID,
    builder: (column) => column,
  );

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($TransactionsAnnotationComposer a) f,
  ) {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.categoryID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pendingImportsRefs<T extends Object>(
    Expression<T> Function($PendingImportsAnnotationComposer a) f,
  ) {
    final $PendingImportsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingImports,
      getReferencedColumn: (t) => t.proposedCategoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingImportsAnnotationComposer(
            $db: $db,
            $table: $db.pendingImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$AppDB,
          Categories,
          CategoryInDB,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (CategoryInDB, $CategoriesReferences),
          CategoryInDB,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool pendingImportsRefs,
          })
        > {
  $CategoriesTableManager(_$AppDB db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconId = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<CategoryType?> type = const Value.absent(),
                Value<String?> parentCategoryID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                iconId: iconId,
                color: color,
                displayOrder: displayOrder,
                type: type,
                parentCategoryID: parentCategoryID,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconId,
                Value<String?> color = const Value.absent(),
                required int displayOrder,
                Value<CategoryType?> type = const Value.absent(),
                Value<String?> parentCategoryID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                iconId: iconId,
                color: color,
                displayOrder: displayOrder,
                type: type,
                parentCategoryID: parentCategoryID,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $CategoriesReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({transactionsRefs = false, pendingImportsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (pendingImportsRefs) db.pendingImports,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedData<
                          CategoryInDB,
                          Categories,
                          TransactionInDB
                        >(
                          currentTable: table,
                          referencedTable: $CategoriesReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) => $CategoriesReferences(
                            db,
                            table,
                            p0,
                          ).transactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryID == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pendingImportsRefs)
                        await $_getPrefetchedData<
                          CategoryInDB,
                          Categories,
                          PendingImportInDB
                        >(
                          currentTable: table,
                          referencedTable: $CategoriesReferences
                              ._pendingImportsRefsTable(db),
                          managerFromTypedResult: (p0) => $CategoriesReferences(
                            db,
                            table,
                            p0,
                          ).pendingImportsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.proposedCategoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Categories,
      CategoryInDB,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (CategoryInDB, $CategoriesReferences),
      CategoryInDB,
      PrefetchHooks Function({bool transactionsRefs, bool pendingImportsRefs})
    >;
typedef $UsersCreateCompanionBuilder =
    UsersCompanion Function({
      required String id,
      required String email,
      Value<String?> displayName,
      Value<String> role,
      required DateTime createdAt,
      Value<DateTime?> lastLogin,
      Value<int> rowid,
    });
typedef $UsersUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<String> id,
      Value<String> email,
      Value<String?> displayName,
      Value<String> role,
      Value<DateTime> createdAt,
      Value<DateTime?> lastLogin,
      Value<int> rowid,
    });

class $UsersFilterComposer extends Composer<_$AppDB, Users> {
  $UsersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastLogin => $composableBuilder(
    column: $table.lastLogin,
    builder: (column) => ColumnFilters(column),
  );
}

class $UsersOrderingComposer extends Composer<_$AppDB, Users> {
  $UsersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastLogin => $composableBuilder(
    column: $table.lastLogin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UsersAnnotationComposer extends Composer<_$AppDB, Users> {
  $UsersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastLogin =>
      $composableBuilder(column: $table.lastLogin, builder: (column) => column);
}

class $UsersTableManager
    extends
        RootTableManager<
          _$AppDB,
          Users,
          UserInDB,
          $UsersFilterComposer,
          $UsersOrderingComposer,
          $UsersAnnotationComposer,
          $UsersCreateCompanionBuilder,
          $UsersUpdateCompanionBuilder,
          (UserInDB, BaseReferences<_$AppDB, Users, UserInDB>),
          UserInDB,
          PrefetchHooks Function()
        > {
  $UsersTableManager(_$AppDB db, Users table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UsersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UsersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UsersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastLogin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                email: email,
                displayName: displayName,
                role: role,
                createdAt: createdAt,
                lastLogin: lastLogin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                Value<String?> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> lastLogin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                email: email,
                displayName: displayName,
                role: role,
                createdAt: createdAt,
                lastLogin: lastLogin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UsersProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Users,
      UserInDB,
      $UsersFilterComposer,
      $UsersOrderingComposer,
      $UsersAnnotationComposer,
      $UsersCreateCompanionBuilder,
      $UsersUpdateCompanionBuilder,
      (UserInDB, BaseReferences<_$AppDB, Users, UserInDB>),
      UserInDB,
      PrefetchHooks Function()
    >;
typedef $TransactionsCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required DateTime date,
      required String accountID,
      required double value,
      Value<String?> title,
      Value<String?> notes,
      required TransactionType type,
      Value<TransactionStatus?> status,
      Value<String?> categoryID,
      Value<String?> debtId,
      Value<double?> valueInDestiny,
      Value<String?> receivingAccountID,
      Value<bool> isHidden,
      Value<double?> exchangeRateApplied,
      Value<String?> exchangeRateSource,
      Value<String?> exchangeRateCurrency,
      Value<double?> fixedValue,
      Value<String?> fixedCurrency,
      Value<String?> fixedRateSource,
      Value<String?> createdBy,
      Value<String?> modifiedBy,
      Value<DateTime> createdAt,
      Value<DateTime?> modifiedAt,
      Value<double?> locLatitude,
      Value<double?> locLongitude,
      Value<String?> locAddress,
      Value<Periodicity?> intervalPeriod,
      Value<int?> intervalEach,
      Value<DateTime?> endDate,
      Value<int?> remainingTransactions,
      Value<int> rowid,
    });
typedef $TransactionsUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<DateTime> date,
      Value<String> accountID,
      Value<double> value,
      Value<String?> title,
      Value<String?> notes,
      Value<TransactionType> type,
      Value<TransactionStatus?> status,
      Value<String?> categoryID,
      Value<String?> debtId,
      Value<double?> valueInDestiny,
      Value<String?> receivingAccountID,
      Value<bool> isHidden,
      Value<double?> exchangeRateApplied,
      Value<String?> exchangeRateSource,
      Value<String?> exchangeRateCurrency,
      Value<double?> fixedValue,
      Value<String?> fixedCurrency,
      Value<String?> fixedRateSource,
      Value<String?> createdBy,
      Value<String?> modifiedBy,
      Value<DateTime> createdAt,
      Value<DateTime?> modifiedAt,
      Value<double?> locLatitude,
      Value<double?> locLongitude,
      Value<String?> locAddress,
      Value<Periodicity?> intervalPeriod,
      Value<int?> intervalEach,
      Value<DateTime?> endDate,
      Value<int?> remainingTransactions,
      Value<int> rowid,
    });

final class $TransactionsReferences
    extends BaseReferences<_$AppDB, Transactions, TransactionInDB> {
  $TransactionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Accounts _accountIDTable(_$AppDB db) => db.accounts.createAlias(
    $_aliasNameGenerator(db.transactions.accountID, db.accounts.id),
  );

  $AccountsProcessedTableManager get accountID {
    final $_column = $_itemColumn<String>('accountID')!;

    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Categories _categoryIDTable(_$AppDB db) => db.categories.createAlias(
    $_aliasNameGenerator(db.transactions.categoryID, db.categories.id),
  );

  $CategoriesProcessedTableManager? get categoryID {
    final $_column = $_itemColumn<String>('categoryID');
    if ($_column == null) return null;
    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Debts _debtIdTable(_$AppDB db) => db.debts.createAlias(
    $_aliasNameGenerator(db.transactions.debtId, db.debts.id),
  );

  $DebtsProcessedTableManager? get debtId {
    final $_column = $_itemColumn<String>('debtId');
    if ($_column == null) return null;
    final manager = $DebtsTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_debtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Accounts _receivingAccountIDTable(_$AppDB db) =>
      db.accounts.createAlias(
        $_aliasNameGenerator(
          db.transactions.receivingAccountID,
          db.accounts.id,
        ),
      );

  $AccountsProcessedTableManager? get receivingAccountID {
    final $_column = $_itemColumn<String>('receivingAccountID');
    if ($_column == null) return null;
    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receivingAccountIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Users _createdByTable(_$AppDB db) => db.users.createAlias(
    $_aliasNameGenerator(db.transactions.createdBy, db.users.id),
  );

  $UsersProcessedTableManager? get createdBy {
    final $_column = $_itemColumn<String>('createdBy');
    if ($_column == null) return null;
    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_createdByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Users _modifiedByTable(_$AppDB db) => db.users.createAlias(
    $_aliasNameGenerator(db.transactions.modifiedBy, db.users.id),
  );

  $UsersProcessedTableManager? get modifiedBy {
    final $_column = $_itemColumn<String>('modifiedBy');
    if ($_column == null) return null;
    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_modifiedByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<TransactionTags, List<TransactionTag>>
  _transactionTagsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.transactionTags,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.transactionTags.transactionID,
    ),
  );

  $TransactionTagsProcessedTableManager get transactionTagsRefs {
    final manager = $TransactionTagsTableManager(
      $_db,
      $_db.transactionTags,
    ).filter((f) => f.transactionID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PendingImports, List<PendingImportInDB>>
  _pendingImportsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.pendingImports,
    aliasName: $_aliasNameGenerator(
      db.transactions.id,
      db.pendingImports.createdTransactionId,
    ),
  );

  $PendingImportsProcessedTableManager get pendingImportsRefs {
    final manager = $PendingImportsTableManager($_db, $_db.pendingImports)
        .filter(
          (f) =>
              f.createdTransactionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_pendingImportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TransactionsFilterComposer extends Composer<_$AppDB, Transactions> {
  $TransactionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionType, TransactionType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionStatus?, TransactionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exchangeRateApplied => $composableBuilder(
    column: $table.exchangeRateApplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exchangeRateSource => $composableBuilder(
    column: $table.exchangeRateSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fixedValue => $composableBuilder(
    column: $table.fixedValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixedCurrency => $composableBuilder(
    column: $table.fixedCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixedRateSource => $composableBuilder(
    column: $table.fixedRateSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locLatitude => $composableBuilder(
    column: $table.locLatitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get locLongitude => $composableBuilder(
    column: $table.locLongitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locAddress => $composableBuilder(
    column: $table.locAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Periodicity?, Periodicity, String>
  get intervalPeriod => $composableBuilder(
    column: $table.intervalPeriod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get intervalEach => $composableBuilder(
    column: $table.intervalEach,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingTransactions => $composableBuilder(
    column: $table.remainingTransactions,
    builder: (column) => ColumnFilters(column),
  );

  $AccountsFilterComposer get accountID {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesFilterComposer get categoryID {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryID,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $DebtsFilterComposer get debtId {
    final $DebtsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtsFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsFilterComposer get receivingAccountID {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersFilterComposer get createdBy {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersFilterComposer get modifiedBy {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modifiedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionTagsRefs(
    Expression<bool> Function($TransactionTagsFilterComposer f) f,
  ) {
    final $TransactionTagsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionTags,
      getReferencedColumn: (t) => t.transactionID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionTagsFilterComposer(
            $db: $db,
            $table: $db.transactionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingImportsRefs(
    Expression<bool> Function($PendingImportsFilterComposer f) f,
  ) {
    final $PendingImportsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingImports,
      getReferencedColumn: (t) => t.createdTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingImportsFilterComposer(
            $db: $db,
            $table: $db.pendingImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionsOrderingComposer extends Composer<_$AppDB, Transactions> {
  $TransactionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exchangeRateApplied => $composableBuilder(
    column: $table.exchangeRateApplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exchangeRateSource => $composableBuilder(
    column: $table.exchangeRateSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fixedValue => $composableBuilder(
    column: $table.fixedValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixedCurrency => $composableBuilder(
    column: $table.fixedCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixedRateSource => $composableBuilder(
    column: $table.fixedRateSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locLatitude => $composableBuilder(
    column: $table.locLatitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get locLongitude => $composableBuilder(
    column: $table.locLongitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locAddress => $composableBuilder(
    column: $table.locAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalPeriod => $composableBuilder(
    column: $table.intervalPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalEach => $composableBuilder(
    column: $table.intervalEach,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingTransactions => $composableBuilder(
    column: $table.remainingTransactions,
    builder: (column) => ColumnOrderings(column),
  );

  $AccountsOrderingComposer get accountID {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesOrderingComposer get categoryID {
    final $CategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryID,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $DebtsOrderingComposer get debtId {
    final $DebtsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtsOrderingComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsOrderingComposer get receivingAccountID {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersOrderingComposer get createdBy {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersOrderingComposer get modifiedBy {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modifiedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsAnnotationComposer extends Composer<_$AppDB, Transactions> {
  $TransactionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionStatus?, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<double> get exchangeRateApplied => $composableBuilder(
    column: $table.exchangeRateApplied,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exchangeRateSource => $composableBuilder(
    column: $table.exchangeRateSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fixedValue => $composableBuilder(
    column: $table.fixedValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fixedCurrency => $composableBuilder(
    column: $table.fixedCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fixedRateSource => $composableBuilder(
    column: $table.fixedRateSource,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locLatitude => $composableBuilder(
    column: $table.locLatitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get locLongitude => $composableBuilder(
    column: $table.locLongitude,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locAddress => $composableBuilder(
    column: $table.locAddress,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Periodicity?, String> get intervalPeriod =>
      $composableBuilder(
        column: $table.intervalPeriod,
        builder: (column) => column,
      );

  GeneratedColumn<int> get intervalEach => $composableBuilder(
    column: $table.intervalEach,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get remainingTransactions => $composableBuilder(
    column: $table.remainingTransactions,
    builder: (column) => column,
  );

  $AccountsAnnotationComposer get accountID {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesAnnotationComposer get categoryID {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryID,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $DebtsAnnotationComposer get debtId {
    final $DebtsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DebtsAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsAnnotationComposer get receivingAccountID {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersAnnotationComposer get createdBy {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $UsersAnnotationComposer get modifiedBy {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modifiedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transactionTagsRefs<T extends Object>(
    Expression<T> Function($TransactionTagsAnnotationComposer a) f,
  ) {
    final $TransactionTagsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionTags,
      getReferencedColumn: (t) => t.transactionID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionTagsAnnotationComposer(
            $db: $db,
            $table: $db.transactionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pendingImportsRefs<T extends Object>(
    Expression<T> Function($PendingImportsAnnotationComposer a) f,
  ) {
    final $PendingImportsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingImports,
      getReferencedColumn: (t) => t.createdTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PendingImportsAnnotationComposer(
            $db: $db,
            $table: $db.pendingImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Transactions,
          TransactionInDB,
          $TransactionsFilterComposer,
          $TransactionsOrderingComposer,
          $TransactionsAnnotationComposer,
          $TransactionsCreateCompanionBuilder,
          $TransactionsUpdateCompanionBuilder,
          (TransactionInDB, $TransactionsReferences),
          TransactionInDB,
          PrefetchHooks Function({
            bool accountID,
            bool categoryID,
            bool debtId,
            bool receivingAccountID,
            bool createdBy,
            bool modifiedBy,
            bool transactionTagsRefs,
            bool pendingImportsRefs,
          })
        > {
  $TransactionsTableManager(_$AppDB db, Transactions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> accountID = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<TransactionType> type = const Value.absent(),
                Value<TransactionStatus?> status = const Value.absent(),
                Value<String?> categoryID = const Value.absent(),
                Value<String?> debtId = const Value.absent(),
                Value<double?> valueInDestiny = const Value.absent(),
                Value<String?> receivingAccountID = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<double?> exchangeRateApplied = const Value.absent(),
                Value<String?> exchangeRateSource = const Value.absent(),
                Value<String?> exchangeRateCurrency = const Value.absent(),
                Value<double?> fixedValue = const Value.absent(),
                Value<String?> fixedCurrency = const Value.absent(),
                Value<String?> fixedRateSource = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<double?> locLatitude = const Value.absent(),
                Value<double?> locLongitude = const Value.absent(),
                Value<String?> locAddress = const Value.absent(),
                Value<Periodicity?> intervalPeriod = const Value.absent(),
                Value<int?> intervalEach = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<int?> remainingTransactions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                date: date,
                accountID: accountID,
                value: value,
                title: title,
                notes: notes,
                type: type,
                status: status,
                categoryID: categoryID,
                debtId: debtId,
                valueInDestiny: valueInDestiny,
                receivingAccountID: receivingAccountID,
                isHidden: isHidden,
                exchangeRateApplied: exchangeRateApplied,
                exchangeRateSource: exchangeRateSource,
                exchangeRateCurrency: exchangeRateCurrency,
                fixedValue: fixedValue,
                fixedCurrency: fixedCurrency,
                fixedRateSource: fixedRateSource,
                createdBy: createdBy,
                modifiedBy: modifiedBy,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                locLatitude: locLatitude,
                locLongitude: locLongitude,
                locAddress: locAddress,
                intervalPeriod: intervalPeriod,
                intervalEach: intervalEach,
                endDate: endDate,
                remainingTransactions: remainingTransactions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime date,
                required String accountID,
                required double value,
                Value<String?> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required TransactionType type,
                Value<TransactionStatus?> status = const Value.absent(),
                Value<String?> categoryID = const Value.absent(),
                Value<String?> debtId = const Value.absent(),
                Value<double?> valueInDestiny = const Value.absent(),
                Value<String?> receivingAccountID = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<double?> exchangeRateApplied = const Value.absent(),
                Value<String?> exchangeRateSource = const Value.absent(),
                Value<String?> exchangeRateCurrency = const Value.absent(),
                Value<double?> fixedValue = const Value.absent(),
                Value<String?> fixedCurrency = const Value.absent(),
                Value<String?> fixedRateSource = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> modifiedBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<double?> locLatitude = const Value.absent(),
                Value<double?> locLongitude = const Value.absent(),
                Value<String?> locAddress = const Value.absent(),
                Value<Periodicity?> intervalPeriod = const Value.absent(),
                Value<int?> intervalEach = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<int?> remainingTransactions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                date: date,
                accountID: accountID,
                value: value,
                title: title,
                notes: notes,
                type: type,
                status: status,
                categoryID: categoryID,
                debtId: debtId,
                valueInDestiny: valueInDestiny,
                receivingAccountID: receivingAccountID,
                isHidden: isHidden,
                exchangeRateApplied: exchangeRateApplied,
                exchangeRateSource: exchangeRateSource,
                exchangeRateCurrency: exchangeRateCurrency,
                fixedValue: fixedValue,
                fixedCurrency: fixedCurrency,
                fixedRateSource: fixedRateSource,
                createdBy: createdBy,
                modifiedBy: modifiedBy,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                locLatitude: locLatitude,
                locLongitude: locLongitude,
                locAddress: locAddress,
                intervalPeriod: intervalPeriod,
                intervalEach: intervalEach,
                endDate: endDate,
                remainingTransactions: remainingTransactions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $TransactionsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountID = false,
                categoryID = false,
                debtId = false,
                receivingAccountID = false,
                createdBy = false,
                modifiedBy = false,
                transactionTagsRefs = false,
                pendingImportsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionTagsRefs) db.transactionTags,
                    if (pendingImportsRefs) db.pendingImports,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountID) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.accountID,
                                    referencedTable: $TransactionsReferences
                                        ._accountIDTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._accountIDTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (categoryID) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryID,
                                    referencedTable: $TransactionsReferences
                                        ._categoryIDTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._categoryIDTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (debtId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.debtId,
                                    referencedTable: $TransactionsReferences
                                        ._debtIdTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._debtIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (receivingAccountID) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.receivingAccountID,
                                    referencedTable: $TransactionsReferences
                                        ._receivingAccountIDTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._receivingAccountIDTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (createdBy) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.createdBy,
                                    referencedTable: $TransactionsReferences
                                        ._createdByTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._createdByTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (modifiedBy) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.modifiedBy,
                                    referencedTable: $TransactionsReferences
                                        ._modifiedByTable(db),
                                    referencedColumn: $TransactionsReferences
                                        ._modifiedByTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionTagsRefs)
                        await $_getPrefetchedData<
                          TransactionInDB,
                          Transactions,
                          TransactionTag
                        >(
                          currentTable: table,
                          referencedTable: $TransactionsReferences
                              ._transactionTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TransactionsReferences(
                                db,
                                table,
                                p0,
                              ).transactionTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.transactionID == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pendingImportsRefs)
                        await $_getPrefetchedData<
                          TransactionInDB,
                          Transactions,
                          PendingImportInDB
                        >(
                          currentTable: table,
                          referencedTable: $TransactionsReferences
                              ._pendingImportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TransactionsReferences(
                                db,
                                table,
                                p0,
                              ).pendingImportsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.createdTransactionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $TransactionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Transactions,
      TransactionInDB,
      $TransactionsFilterComposer,
      $TransactionsOrderingComposer,
      $TransactionsAnnotationComposer,
      $TransactionsCreateCompanionBuilder,
      $TransactionsUpdateCompanionBuilder,
      (TransactionInDB, $TransactionsReferences),
      TransactionInDB,
      PrefetchHooks Function({
        bool accountID,
        bool categoryID,
        bool debtId,
        bool receivingAccountID,
        bool createdBy,
        bool modifiedBy,
        bool transactionTagsRefs,
        bool pendingImportsRefs,
      })
    >;
typedef $TagsCreateCompanionBuilder =
    TagsCompanion Function({
      required String id,
      required String name,
      required String color,
      required int displayOrder,
      Value<String?> description,
      Value<int> rowid,
    });
typedef $TagsUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> color,
      Value<int> displayOrder,
      Value<String?> description,
      Value<int> rowid,
    });

final class $TagsReferences extends BaseReferences<_$AppDB, Tags, TagInDB> {
  $TagsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<TransactionTags, List<TransactionTag>>
  _transactionTagsRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.transactionTags,
    aliasName: $_aliasNameGenerator(db.tags.id, db.transactionTags.tagID),
  );

  $TransactionTagsProcessedTableManager get transactionTagsRefs {
    final manager = $TransactionTagsTableManager(
      $_db,
      $_db.transactionTags,
    ).filter((f) => f.tagID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TagsFilterComposer extends Composer<_$AppDB, Tags> {
  $TagsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionTagsRefs(
    Expression<bool> Function($TransactionTagsFilterComposer f) f,
  ) {
    final $TransactionTagsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionTags,
      getReferencedColumn: (t) => t.tagID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionTagsFilterComposer(
            $db: $db,
            $table: $db.transactionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TagsOrderingComposer extends Composer<_$AppDB, Tags> {
  $TagsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TagsAnnotationComposer extends Composer<_$AppDB, Tags> {
  $TagsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  Expression<T> transactionTagsRefs<T extends Object>(
    Expression<T> Function($TransactionTagsAnnotationComposer a) f,
  ) {
    final $TransactionTagsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionTags,
      getReferencedColumn: (t) => t.tagID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionTagsAnnotationComposer(
            $db: $db,
            $table: $db.transactionTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TagsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Tags,
          TagInDB,
          $TagsFilterComposer,
          $TagsOrderingComposer,
          $TagsAnnotationComposer,
          $TagsCreateCompanionBuilder,
          $TagsUpdateCompanionBuilder,
          (TagInDB, $TagsReferences),
          TagInDB,
          PrefetchHooks Function({bool transactionTagsRefs})
        > {
  $TagsTableManager(_$AppDB db, Tags table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TagsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TagsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TagsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                color: color,
                displayOrder: displayOrder,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String color,
                required int displayOrder,
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                color: color,
                displayOrder: displayOrder,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), $TagsReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({transactionTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionTagsRefs) db.transactionTags,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionTagsRefs)
                    await $_getPrefetchedData<TagInDB, Tags, TransactionTag>(
                      currentTable: table,
                      referencedTable: $TagsReferences
                          ._transactionTagsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $TagsReferences(db, table, p0).transactionTagsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.tagID == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $TagsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Tags,
      TagInDB,
      $TagsFilterComposer,
      $TagsOrderingComposer,
      $TagsAnnotationComposer,
      $TagsCreateCompanionBuilder,
      $TagsUpdateCompanionBuilder,
      (TagInDB, $TagsReferences),
      TagInDB,
      PrefetchHooks Function({bool transactionTagsRefs})
    >;
typedef $TransactionTagsCreateCompanionBuilder =
    TransactionTagsCompanion Function({
      required String transactionID,
      required String tagID,
      Value<int> rowid,
    });
typedef $TransactionTagsUpdateCompanionBuilder =
    TransactionTagsCompanion Function({
      Value<String> transactionID,
      Value<String> tagID,
      Value<int> rowid,
    });

final class $TransactionTagsReferences
    extends BaseReferences<_$AppDB, TransactionTags, TransactionTag> {
  $TransactionTagsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Transactions _transactionIDTable(_$AppDB db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(
          db.transactionTags.transactionID,
          db.transactions.id,
        ),
      );

  $TransactionsProcessedTableManager get transactionID {
    final $_column = $_itemColumn<String>('transactionID')!;

    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_transactionIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Tags _tagIDTable(_$AppDB db) => db.tags.createAlias(
    $_aliasNameGenerator(db.transactionTags.tagID, db.tags.id),
  );

  $TagsProcessedTableManager get tagID {
    final $_column = $_itemColumn<String>('tagID')!;

    final manager = $TagsTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $TransactionTagsFilterComposer
    extends Composer<_$AppDB, TransactionTags> {
  $TransactionTagsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $TransactionsFilterComposer get transactionID {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionID,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagsFilterComposer get tagID {
    final $TagsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagID,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagsFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionTagsOrderingComposer
    extends Composer<_$AppDB, TransactionTags> {
  $TransactionTagsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $TransactionsOrderingComposer get transactionID {
    final $TransactionsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionID,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagsOrderingComposer get tagID {
    final $TagsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagID,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagsOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionTagsAnnotationComposer
    extends Composer<_$AppDB, TransactionTags> {
  $TransactionTagsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $TransactionsAnnotationComposer get transactionID {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.transactionID,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TagsAnnotationComposer get tagID {
    final $TagsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagID,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TagsAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionTagsTableManager
    extends
        RootTableManager<
          _$AppDB,
          TransactionTags,
          TransactionTag,
          $TransactionTagsFilterComposer,
          $TransactionTagsOrderingComposer,
          $TransactionTagsAnnotationComposer,
          $TransactionTagsCreateCompanionBuilder,
          $TransactionTagsUpdateCompanionBuilder,
          (TransactionTag, $TransactionTagsReferences),
          TransactionTag,
          PrefetchHooks Function({bool transactionID, bool tagID})
        > {
  $TransactionTagsTableManager(_$AppDB db, TransactionTags table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionTagsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionTagsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionTagsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> transactionID = const Value.absent(),
                Value<String> tagID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionTagsCompanion(
                transactionID: transactionID,
                tagID: tagID,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String transactionID,
                required String tagID,
                Value<int> rowid = const Value.absent(),
              }) => TransactionTagsCompanion.insert(
                transactionID: transactionID,
                tagID: tagID,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $TransactionTagsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionID = false, tagID = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (transactionID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.transactionID,
                                referencedTable: $TransactionTagsReferences
                                    ._transactionIDTable(db),
                                referencedColumn: $TransactionTagsReferences
                                    ._transactionIDTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagID,
                                referencedTable: $TransactionTagsReferences
                                    ._tagIDTable(db),
                                referencedColumn: $TransactionTagsReferences
                                    ._tagIDTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $TransactionTagsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      TransactionTags,
      TransactionTag,
      $TransactionTagsFilterComposer,
      $TransactionTagsOrderingComposer,
      $TransactionTagsAnnotationComposer,
      $TransactionTagsCreateCompanionBuilder,
      $TransactionTagsUpdateCompanionBuilder,
      (TransactionTag, $TransactionTagsReferences),
      TransactionTag,
      PrefetchHooks Function({bool transactionID, bool tagID})
    >;
typedef $TransactionFilterSetsCreateCompanionBuilder =
    TransactionFilterSetsCompanion Function({
      required String id,
      Value<List<String>?> accountsIDs,
      Value<List<String>?> categoriesIds,
      Value<List<TransactionStatus?>?> status,
      Value<DateTime?> minDate,
      Value<DateTime?> maxDate,
      Value<String?> searchValue,
      Value<List<TransactionType>?> transactionTypes,
      Value<double?> minValue,
      Value<double?> maxValue,
      Value<List<String?>?> tagsIDs,
      Value<int> rowid,
    });
typedef $TransactionFilterSetsUpdateCompanionBuilder =
    TransactionFilterSetsCompanion Function({
      Value<String> id,
      Value<List<String>?> accountsIDs,
      Value<List<String>?> categoriesIds,
      Value<List<TransactionStatus?>?> status,
      Value<DateTime?> minDate,
      Value<DateTime?> maxDate,
      Value<String?> searchValue,
      Value<List<TransactionType>?> transactionTypes,
      Value<double?> minValue,
      Value<double?> maxValue,
      Value<List<String?>?> tagsIDs,
      Value<int> rowid,
    });

final class $TransactionFilterSetsReferences
    extends
        BaseReferences<
          _$AppDB,
          TransactionFilterSets,
          TransactionFilterSetInDB
        > {
  $TransactionFilterSetsReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<Budgets, List<BudgetInDB>> _budgetsRefsTable(
    _$AppDB db,
  ) => MultiTypedResultKey.fromTable(
    db.budgets,
    aliasName: $_aliasNameGenerator(
      db.transactionFilterSets.id,
      db.budgets.filterID,
    ),
  );

  $BudgetsProcessedTableManager get budgetsRefs {
    final manager = $BudgetsTableManager(
      $_db,
      $_db.budgets,
    ).filter((f) => f.filterID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Goals, List<GoalInDB>> _goalsRefsTable(
    _$AppDB db,
  ) => MultiTypedResultKey.fromTable(
    db.goals,
    aliasName: $_aliasNameGenerator(
      db.transactionFilterSets.id,
      db.goals.filterID,
    ),
  );

  $GoalsProcessedTableManager get goalsRefs {
    final manager = $GoalsTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.filterID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<SavedFilters, List<SavedFilterInDB>>
  _savedFiltersRefsTable(_$AppDB db) => MultiTypedResultKey.fromTable(
    db.savedFilters,
    aliasName: $_aliasNameGenerator(
      db.transactionFilterSets.id,
      db.savedFilters.filterID,
    ),
  );

  $SavedFiltersProcessedTableManager get savedFiltersRefs {
    final manager = $SavedFiltersTableManager(
      $_db,
      $_db.savedFilters,
    ).filter((f) => f.filterID.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedFiltersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TransactionFilterSetsFilterComposer
    extends Composer<_$AppDB, TransactionFilterSets> {
  $TransactionFilterSetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get accountsIDs => $composableBuilder(
    column: $table.accountsIDs,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>?, List<String>, String>
  get categoriesIds => $composableBuilder(
    column: $table.categoriesIds,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<TransactionStatus?>?,
    List<TransactionStatus>?,
    String
  >
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get minDate => $composableBuilder(
    column: $table.minDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get maxDate => $composableBuilder(
    column: $table.maxDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchValue => $composableBuilder(
    column: $table.searchValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<TransactionType>?,
    List<TransactionType>,
    String
  >
  get transactionTypes => $composableBuilder(
    column: $table.transactionTypes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get minValue => $composableBuilder(
    column: $table.minValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String?>?, List<String>?, String>
  get tagsIDs => $composableBuilder(
    column: $table.tagsIDs,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> budgetsRefs(
    Expression<bool> Function($BudgetsFilterComposer f) f,
  ) {
    final $BudgetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BudgetsFilterComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalsRefs(
    Expression<bool> Function($GoalsFilterComposer f) f,
  ) {
    final $GoalsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $GoalsFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedFiltersRefs(
    Expression<bool> Function($SavedFiltersFilterComposer f) f,
  ) {
    final $SavedFiltersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedFilters,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SavedFiltersFilterComposer(
            $db: $db,
            $table: $db.savedFilters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionFilterSetsOrderingComposer
    extends Composer<_$AppDB, TransactionFilterSets> {
  $TransactionFilterSetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountsIDs => $composableBuilder(
    column: $table.accountsIDs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriesIds => $composableBuilder(
    column: $table.categoriesIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get minDate => $composableBuilder(
    column: $table.minDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get maxDate => $composableBuilder(
    column: $table.maxDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchValue => $composableBuilder(
    column: $table.searchValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionTypes => $composableBuilder(
    column: $table.transactionTypes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minValue => $composableBuilder(
    column: $table.minValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsIDs => $composableBuilder(
    column: $table.tagsIDs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransactionFilterSetsAnnotationComposer
    extends Composer<_$AppDB, TransactionFilterSets> {
  $TransactionFilterSetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>?, String> get accountsIDs =>
      $composableBuilder(
        column: $table.accountsIDs,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>?, String> get categoriesIds =>
      $composableBuilder(
        column: $table.categoriesIds,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<TransactionStatus?>?, String>
  get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get minDate =>
      $composableBuilder(column: $table.minDate, builder: (column) => column);

  GeneratedColumn<DateTime> get maxDate =>
      $composableBuilder(column: $table.maxDate, builder: (column) => column);

  GeneratedColumn<String> get searchValue => $composableBuilder(
    column: $table.searchValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<TransactionType>?, String>
  get transactionTypes => $composableBuilder(
    column: $table.transactionTypes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minValue =>
      $composableBuilder(column: $table.minValue, builder: (column) => column);

  GeneratedColumn<double> get maxValue =>
      $composableBuilder(column: $table.maxValue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String?>?, String> get tagsIDs =>
      $composableBuilder(column: $table.tagsIDs, builder: (column) => column);

  Expression<T> budgetsRefs<T extends Object>(
    Expression<T> Function($BudgetsAnnotationComposer a) f,
  ) {
    final $BudgetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BudgetsAnnotationComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalsRefs<T extends Object>(
    Expression<T> Function($GoalsAnnotationComposer a) f,
  ) {
    final $GoalsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $GoalsAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedFiltersRefs<T extends Object>(
    Expression<T> Function($SavedFiltersAnnotationComposer a) f,
  ) {
    final $SavedFiltersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedFilters,
      getReferencedColumn: (t) => t.filterID,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SavedFiltersAnnotationComposer(
            $db: $db,
            $table: $db.savedFilters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionFilterSetsTableManager
    extends
        RootTableManager<
          _$AppDB,
          TransactionFilterSets,
          TransactionFilterSetInDB,
          $TransactionFilterSetsFilterComposer,
          $TransactionFilterSetsOrderingComposer,
          $TransactionFilterSetsAnnotationComposer,
          $TransactionFilterSetsCreateCompanionBuilder,
          $TransactionFilterSetsUpdateCompanionBuilder,
          (TransactionFilterSetInDB, $TransactionFilterSetsReferences),
          TransactionFilterSetInDB,
          PrefetchHooks Function({
            bool budgetsRefs,
            bool goalsRefs,
            bool savedFiltersRefs,
          })
        > {
  $TransactionFilterSetsTableManager(_$AppDB db, TransactionFilterSets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionFilterSetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionFilterSetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionFilterSetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<List<String>?> accountsIDs = const Value.absent(),
                Value<List<String>?> categoriesIds = const Value.absent(),
                Value<List<TransactionStatus?>?> status = const Value.absent(),
                Value<DateTime?> minDate = const Value.absent(),
                Value<DateTime?> maxDate = const Value.absent(),
                Value<String?> searchValue = const Value.absent(),
                Value<List<TransactionType>?> transactionTypes =
                    const Value.absent(),
                Value<double?> minValue = const Value.absent(),
                Value<double?> maxValue = const Value.absent(),
                Value<List<String?>?> tagsIDs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionFilterSetsCompanion(
                id: id,
                accountsIDs: accountsIDs,
                categoriesIds: categoriesIds,
                status: status,
                minDate: minDate,
                maxDate: maxDate,
                searchValue: searchValue,
                transactionTypes: transactionTypes,
                minValue: minValue,
                maxValue: maxValue,
                tagsIDs: tagsIDs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<List<String>?> accountsIDs = const Value.absent(),
                Value<List<String>?> categoriesIds = const Value.absent(),
                Value<List<TransactionStatus?>?> status = const Value.absent(),
                Value<DateTime?> minDate = const Value.absent(),
                Value<DateTime?> maxDate = const Value.absent(),
                Value<String?> searchValue = const Value.absent(),
                Value<List<TransactionType>?> transactionTypes =
                    const Value.absent(),
                Value<double?> minValue = const Value.absent(),
                Value<double?> maxValue = const Value.absent(),
                Value<List<String?>?> tagsIDs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionFilterSetsCompanion.insert(
                id: id,
                accountsIDs: accountsIDs,
                categoriesIds: categoriesIds,
                status: status,
                minDate: minDate,
                maxDate: maxDate,
                searchValue: searchValue,
                transactionTypes: transactionTypes,
                minValue: minValue,
                maxValue: maxValue,
                tagsIDs: tagsIDs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $TransactionFilterSetsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                budgetsRefs = false,
                goalsRefs = false,
                savedFiltersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (budgetsRefs) db.budgets,
                    if (goalsRefs) db.goals,
                    if (savedFiltersRefs) db.savedFilters,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (budgetsRefs)
                        await $_getPrefetchedData<
                          TransactionFilterSetInDB,
                          TransactionFilterSets,
                          BudgetInDB
                        >(
                          currentTable: table,
                          referencedTable: $TransactionFilterSetsReferences
                              ._budgetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TransactionFilterSetsReferences(
                                db,
                                table,
                                p0,
                              ).budgetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.filterID == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (goalsRefs)
                        await $_getPrefetchedData<
                          TransactionFilterSetInDB,
                          TransactionFilterSets,
                          GoalInDB
                        >(
                          currentTable: table,
                          referencedTable: $TransactionFilterSetsReferences
                              ._goalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TransactionFilterSetsReferences(
                                db,
                                table,
                                p0,
                              ).goalsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.filterID == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (savedFiltersRefs)
                        await $_getPrefetchedData<
                          TransactionFilterSetInDB,
                          TransactionFilterSets,
                          SavedFilterInDB
                        >(
                          currentTable: table,
                          referencedTable: $TransactionFilterSetsReferences
                              ._savedFiltersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TransactionFilterSetsReferences(
                                db,
                                table,
                                p0,
                              ).savedFiltersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.filterID == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $TransactionFilterSetsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      TransactionFilterSets,
      TransactionFilterSetInDB,
      $TransactionFilterSetsFilterComposer,
      $TransactionFilterSetsOrderingComposer,
      $TransactionFilterSetsAnnotationComposer,
      $TransactionFilterSetsCreateCompanionBuilder,
      $TransactionFilterSetsUpdateCompanionBuilder,
      (TransactionFilterSetInDB, $TransactionFilterSetsReferences),
      TransactionFilterSetInDB,
      PrefetchHooks Function({
        bool budgetsRefs,
        bool goalsRefs,
        bool savedFiltersRefs,
      })
    >;
typedef $BudgetsCreateCompanionBuilder =
    BudgetsCompanion Function({
      required String id,
      required String name,
      required double limitAmount,
      Value<Periodicity?> intervalPeriod,
      Value<DateTime?> startDate,
      Value<DateTime?> endDate,
      required String filterID,
      Value<int> rowid,
    });
typedef $BudgetsUpdateCompanionBuilder =
    BudgetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> limitAmount,
      Value<Periodicity?> intervalPeriod,
      Value<DateTime?> startDate,
      Value<DateTime?> endDate,
      Value<String> filterID,
      Value<int> rowid,
    });

final class $BudgetsReferences
    extends BaseReferences<_$AppDB, Budgets, BudgetInDB> {
  $BudgetsReferences(super.$_db, super.$_table, super.$_typedResult);

  static TransactionFilterSets _filterIDTable(_$AppDB db) =>
      db.transactionFilterSets.createAlias(
        $_aliasNameGenerator(db.budgets.filterID, db.transactionFilterSets.id),
      );

  $TransactionFilterSetsProcessedTableManager get filterID {
    final $_column = $_itemColumn<String>('filterID')!;

    final manager = $TransactionFilterSetsTableManager(
      $_db,
      $_db.transactionFilterSets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_filterIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BudgetsFilterComposer extends Composer<_$AppDB, Budgets> {
  $BudgetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Periodicity?, Periodicity, String>
  get intervalPeriod => $composableBuilder(
    column: $table.intervalPeriod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  $TransactionFilterSetsFilterComposer get filterID {
    final $TransactionFilterSetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsFilterComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetsOrderingComposer extends Composer<_$AppDB, Budgets> {
  $BudgetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intervalPeriod => $composableBuilder(
    column: $table.intervalPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  $TransactionFilterSetsOrderingComposer get filterID {
    final $TransactionFilterSetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsOrderingComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetsAnnotationComposer extends Composer<_$AppDB, Budgets> {
  $BudgetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get limitAmount => $composableBuilder(
    column: $table.limitAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Periodicity?, String> get intervalPeriod =>
      $composableBuilder(
        column: $table.intervalPeriod,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  $TransactionFilterSetsAnnotationComposer get filterID {
    final $TransactionFilterSetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsAnnotationComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Budgets,
          BudgetInDB,
          $BudgetsFilterComposer,
          $BudgetsOrderingComposer,
          $BudgetsAnnotationComposer,
          $BudgetsCreateCompanionBuilder,
          $BudgetsUpdateCompanionBuilder,
          (BudgetInDB, $BudgetsReferences),
          BudgetInDB,
          PrefetchHooks Function({bool filterID})
        > {
  $BudgetsTableManager(_$AppDB db, Budgets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BudgetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BudgetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BudgetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> limitAmount = const Value.absent(),
                Value<Periodicity?> intervalPeriod = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<String> filterID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                name: name,
                limitAmount: limitAmount,
                intervalPeriod: intervalPeriod,
                startDate: startDate,
                endDate: endDate,
                filterID: filterID,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double limitAmount,
                Value<Periodicity?> intervalPeriod = const Value.absent(),
                Value<DateTime?> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                required String filterID,
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion.insert(
                id: id,
                name: name,
                limitAmount: limitAmount,
                intervalPeriod: intervalPeriod,
                startDate: startDate,
                endDate: endDate,
                filterID: filterID,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable(table), $BudgetsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({filterID = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (filterID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.filterID,
                                referencedTable: $BudgetsReferences
                                    ._filterIDTable(db),
                                referencedColumn: $BudgetsReferences
                                    ._filterIDTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $BudgetsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Budgets,
      BudgetInDB,
      $BudgetsFilterComposer,
      $BudgetsOrderingComposer,
      $BudgetsAnnotationComposer,
      $BudgetsCreateCompanionBuilder,
      $BudgetsUpdateCompanionBuilder,
      (BudgetInDB, $BudgetsReferences),
      BudgetInDB,
      PrefetchHooks Function({bool filterID})
    >;
typedef $GoalsCreateCompanionBuilder =
    GoalsCompanion Function({
      required String id,
      required String name,
      required double amount,
      Value<double> initialAmount,
      required DateTime startDate,
      Value<DateTime?> endDate,
      required GoalType type,
      required String filterID,
      Value<int> rowid,
    });
typedef $GoalsUpdateCompanionBuilder =
    GoalsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double> amount,
      Value<double> initialAmount,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<GoalType> type,
      Value<String> filterID,
      Value<int> rowid,
    });

final class $GoalsReferences extends BaseReferences<_$AppDB, Goals, GoalInDB> {
  $GoalsReferences(super.$_db, super.$_table, super.$_typedResult);

  static TransactionFilterSets _filterIDTable(_$AppDB db) =>
      db.transactionFilterSets.createAlias(
        $_aliasNameGenerator(db.goals.filterID, db.transactionFilterSets.id),
      );

  $TransactionFilterSetsProcessedTableManager get filterID {
    final $_column = $_itemColumn<String>('filterID')!;

    final manager = $TransactionFilterSetsTableManager(
      $_db,
      $_db.transactionFilterSets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_filterIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $GoalsFilterComposer extends Composer<_$AppDB, Goals> {
  $GoalsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalType, GoalType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $TransactionFilterSetsFilterComposer get filterID {
    final $TransactionFilterSetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsFilterComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsOrderingComposer extends Composer<_$AppDB, Goals> {
  $GoalsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  $TransactionFilterSetsOrderingComposer get filterID {
    final $TransactionFilterSetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsOrderingComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsAnnotationComposer extends Composer<_$AppDB, Goals> {
  $GoalsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get initialAmount => $composableBuilder(
    column: $table.initialAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  $TransactionFilterSetsAnnotationComposer get filterID {
    final $TransactionFilterSetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsAnnotationComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $GoalsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Goals,
          GoalInDB,
          $GoalsFilterComposer,
          $GoalsOrderingComposer,
          $GoalsAnnotationComposer,
          $GoalsCreateCompanionBuilder,
          $GoalsUpdateCompanionBuilder,
          (GoalInDB, $GoalsReferences),
          GoalInDB,
          PrefetchHooks Function({bool filterID})
        > {
  $GoalsTableManager(_$AppDB db, Goals table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $GoalsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $GoalsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $GoalsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double> initialAmount = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<GoalType> type = const Value.absent(),
                Value<String> filterID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                name: name,
                amount: amount,
                initialAmount: initialAmount,
                startDate: startDate,
                endDate: endDate,
                type: type,
                filterID: filterID,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required double amount,
                Value<double> initialAmount = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                required GoalType type,
                required String filterID,
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                name: name,
                amount: amount,
                initialAmount: initialAmount,
                startDate: startDate,
                endDate: endDate,
                type: type,
                filterID: filterID,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), $GoalsReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({filterID = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (filterID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.filterID,
                                referencedTable: $GoalsReferences
                                    ._filterIDTable(db),
                                referencedColumn: $GoalsReferences
                                    ._filterIDTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $GoalsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Goals,
      GoalInDB,
      $GoalsFilterComposer,
      $GoalsOrderingComposer,
      $GoalsAnnotationComposer,
      $GoalsCreateCompanionBuilder,
      $GoalsUpdateCompanionBuilder,
      (GoalInDB, $GoalsReferences),
      GoalInDB,
      PrefetchHooks Function({bool filterID})
    >;
typedef $SavedFiltersCreateCompanionBuilder =
    SavedFiltersCompanion Function({
      required String id,
      required String name,
      required int displayOrder,
      required String filterID,
      Value<int> rowid,
    });
typedef $SavedFiltersUpdateCompanionBuilder =
    SavedFiltersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> displayOrder,
      Value<String> filterID,
      Value<int> rowid,
    });

final class $SavedFiltersReferences
    extends BaseReferences<_$AppDB, SavedFilters, SavedFilterInDB> {
  $SavedFiltersReferences(super.$_db, super.$_table, super.$_typedResult);

  static TransactionFilterSets _filterIDTable(_$AppDB db) =>
      db.transactionFilterSets.createAlias(
        $_aliasNameGenerator(
          db.savedFilters.filterID,
          db.transactionFilterSets.id,
        ),
      );

  $TransactionFilterSetsProcessedTableManager get filterID {
    final $_column = $_itemColumn<String>('filterID')!;

    final manager = $TransactionFilterSetsTableManager(
      $_db,
      $_db.transactionFilterSets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_filterIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SavedFiltersFilterComposer extends Composer<_$AppDB, SavedFilters> {
  $SavedFiltersFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  $TransactionFilterSetsFilterComposer get filterID {
    final $TransactionFilterSetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsFilterComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SavedFiltersOrderingComposer extends Composer<_$AppDB, SavedFilters> {
  $SavedFiltersOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $TransactionFilterSetsOrderingComposer get filterID {
    final $TransactionFilterSetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsOrderingComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SavedFiltersAnnotationComposer extends Composer<_$AppDB, SavedFilters> {
  $SavedFiltersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  $TransactionFilterSetsAnnotationComposer get filterID {
    final $TransactionFilterSetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.filterID,
      referencedTable: $db.transactionFilterSets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionFilterSetsAnnotationComposer(
            $db: $db,
            $table: $db.transactionFilterSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SavedFiltersTableManager
    extends
        RootTableManager<
          _$AppDB,
          SavedFilters,
          SavedFilterInDB,
          $SavedFiltersFilterComposer,
          $SavedFiltersOrderingComposer,
          $SavedFiltersAnnotationComposer,
          $SavedFiltersCreateCompanionBuilder,
          $SavedFiltersUpdateCompanionBuilder,
          (SavedFilterInDB, $SavedFiltersReferences),
          SavedFilterInDB,
          PrefetchHooks Function({bool filterID})
        > {
  $SavedFiltersTableManager(_$AppDB db, SavedFilters table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SavedFiltersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SavedFiltersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SavedFiltersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<String> filterID = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion(
                id: id,
                name: name,
                displayOrder: displayOrder,
                filterID: filterID,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int displayOrder,
                required String filterID,
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion.insert(
                id: id,
                name: name,
                displayOrder: displayOrder,
                filterID: filterID,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $SavedFiltersReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({filterID = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (filterID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.filterID,
                                referencedTable: $SavedFiltersReferences
                                    ._filterIDTable(db),
                                referencedColumn: $SavedFiltersReferences
                                    ._filterIDTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SavedFiltersProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      SavedFilters,
      SavedFilterInDB,
      $SavedFiltersFilterComposer,
      $SavedFiltersOrderingComposer,
      $SavedFiltersAnnotationComposer,
      $SavedFiltersCreateCompanionBuilder,
      $SavedFiltersUpdateCompanionBuilder,
      (SavedFilterInDB, $SavedFiltersReferences),
      SavedFilterInDB,
      PrefetchHooks Function({bool filterID})
    >;
typedef $ExchangeRatesCreateCompanionBuilder =
    ExchangeRatesCompanion Function({
      required String id,
      required DateTime date,
      required String currencyCode,
      required double exchangeRate,
      Value<String?> source,
      Value<String?> exchangeRateCurrency,
      Value<int> rowid,
    });
typedef $ExchangeRatesUpdateCompanionBuilder =
    ExchangeRatesCompanion Function({
      Value<String> id,
      Value<DateTime> date,
      Value<String> currencyCode,
      Value<double> exchangeRate,
      Value<String?> source,
      Value<String?> exchangeRateCurrency,
      Value<int> rowid,
    });

final class $ExchangeRatesReferences
    extends BaseReferences<_$AppDB, ExchangeRates, ExchangeRateInDB> {
  $ExchangeRatesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Currencies _currencyCodeTable(_$AppDB db) => db.currencies.createAlias(
    $_aliasNameGenerator(db.exchangeRates.currencyCode, db.currencies.code),
  );

  $CurrenciesProcessedTableManager get currencyCode {
    final $_column = $_itemColumn<String>('currencyCode')!;

    final manager = $CurrenciesTableManager(
      $_db,
      $_db.currencies,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currencyCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ExchangeRatesFilterComposer extends Composer<_$AppDB, ExchangeRates> {
  $ExchangeRatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exchangeRate => $composableBuilder(
    column: $table.exchangeRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => ColumnFilters(column),
  );

  $CurrenciesFilterComposer get currencyCode {
    final $CurrenciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesFilterComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ExchangeRatesOrderingComposer extends Composer<_$AppDB, ExchangeRates> {
  $ExchangeRatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exchangeRate => $composableBuilder(
    column: $table.exchangeRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  $CurrenciesOrderingComposer get currencyCode {
    final $CurrenciesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesOrderingComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ExchangeRatesAnnotationComposer
    extends Composer<_$AppDB, ExchangeRates> {
  $ExchangeRatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get exchangeRate => $composableBuilder(
    column: $table.exchangeRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get exchangeRateCurrency => $composableBuilder(
    column: $table.exchangeRateCurrency,
    builder: (column) => column,
  );

  $CurrenciesAnnotationComposer get currencyCode {
    final $CurrenciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currencyCode,
      referencedTable: $db.currencies,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CurrenciesAnnotationComposer(
            $db: $db,
            $table: $db.currencies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ExchangeRatesTableManager
    extends
        RootTableManager<
          _$AppDB,
          ExchangeRates,
          ExchangeRateInDB,
          $ExchangeRatesFilterComposer,
          $ExchangeRatesOrderingComposer,
          $ExchangeRatesAnnotationComposer,
          $ExchangeRatesCreateCompanionBuilder,
          $ExchangeRatesUpdateCompanionBuilder,
          (ExchangeRateInDB, $ExchangeRatesReferences),
          ExchangeRateInDB,
          PrefetchHooks Function({bool currencyCode})
        > {
  $ExchangeRatesTableManager(_$AppDB db, ExchangeRates table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ExchangeRatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ExchangeRatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ExchangeRatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<double> exchangeRate = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> exchangeRateCurrency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion(
                id: id,
                date: date,
                currencyCode: currencyCode,
                exchangeRate: exchangeRate,
                source: source,
                exchangeRateCurrency: exchangeRateCurrency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime date,
                required String currencyCode,
                required double exchangeRate,
                Value<String?> source = const Value.absent(),
                Value<String?> exchangeRateCurrency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExchangeRatesCompanion.insert(
                id: id,
                date: date,
                currencyCode: currencyCode,
                exchangeRate: exchangeRate,
                source: source,
                exchangeRateCurrency: exchangeRateCurrency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $ExchangeRatesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currencyCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currencyCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currencyCode,
                                referencedTable: $ExchangeRatesReferences
                                    ._currencyCodeTable(db),
                                referencedColumn: $ExchangeRatesReferences
                                    ._currencyCodeTable(db)
                                    .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ExchangeRatesProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      ExchangeRates,
      ExchangeRateInDB,
      $ExchangeRatesFilterComposer,
      $ExchangeRatesOrderingComposer,
      $ExchangeRatesAnnotationComposer,
      $ExchangeRatesCreateCompanionBuilder,
      $ExchangeRatesUpdateCompanionBuilder,
      (ExchangeRateInDB, $ExchangeRatesReferences),
      ExchangeRateInDB,
      PrefetchHooks Function({bool currencyCode})
    >;
typedef $UserSettingsCreateCompanionBuilder =
    UserSettingsCompanion Function({
      required SettingKey settingKey,
      Value<String?> settingValue,
      Value<int> rowid,
    });
typedef $UserSettingsUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<SettingKey> settingKey,
      Value<String?> settingValue,
      Value<int> rowid,
    });

class $UserSettingsFilterComposer extends Composer<_$AppDB, UserSettings> {
  $UserSettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<SettingKey, SettingKey, String>
  get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $UserSettingsOrderingComposer extends Composer<_$AppDB, UserSettings> {
  $UserSettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UserSettingsAnnotationComposer extends Composer<_$AppDB, UserSettings> {
  $UserSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<SettingKey, String> get settingKey =>
      $composableBuilder(
        column: $table.settingKey,
        builder: (column) => column,
      );

  GeneratedColumn<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => column,
  );
}

class $UserSettingsTableManager
    extends
        RootTableManager<
          _$AppDB,
          UserSettings,
          UserSetting,
          $UserSettingsFilterComposer,
          $UserSettingsOrderingComposer,
          $UserSettingsAnnotationComposer,
          $UserSettingsCreateCompanionBuilder,
          $UserSettingsUpdateCompanionBuilder,
          (UserSetting, BaseReferences<_$AppDB, UserSettings, UserSetting>),
          UserSetting,
          PrefetchHooks Function()
        > {
  $UserSettingsTableManager(_$AppDB db, UserSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UserSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UserSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UserSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<SettingKey> settingKey = const Value.absent(),
                Value<String?> settingValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required SettingKey settingKey,
                Value<String?> settingValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $UserSettingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      UserSettings,
      UserSetting,
      $UserSettingsFilterComposer,
      $UserSettingsOrderingComposer,
      $UserSettingsAnnotationComposer,
      $UserSettingsCreateCompanionBuilder,
      $UserSettingsUpdateCompanionBuilder,
      (UserSetting, BaseReferences<_$AppDB, UserSettings, UserSetting>),
      UserSetting,
      PrefetchHooks Function()
    >;
typedef $AppDataCreateCompanionBuilder =
    AppDataCompanion Function({
      required AppDataKey appDataKey,
      Value<String?> appDataValue,
      Value<int> rowid,
    });
typedef $AppDataUpdateCompanionBuilder =
    AppDataCompanion Function({
      Value<AppDataKey> appDataKey,
      Value<String?> appDataValue,
      Value<int> rowid,
    });

class $AppDataFilterComposer extends Composer<_$AppDB, AppData> {
  $AppDataFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<AppDataKey, AppDataKey, String>
  get appDataKey => $composableBuilder(
    column: $table.appDataKey,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get appDataValue => $composableBuilder(
    column: $table.appDataValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppDataOrderingComposer extends Composer<_$AppDB, AppData> {
  $AppDataOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get appDataKey => $composableBuilder(
    column: $table.appDataKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appDataValue => $composableBuilder(
    column: $table.appDataValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppDataAnnotationComposer extends Composer<_$AppDB, AppData> {
  $AppDataAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<AppDataKey, String> get appDataKey =>
      $composableBuilder(
        column: $table.appDataKey,
        builder: (column) => column,
      );

  GeneratedColumn<String> get appDataValue => $composableBuilder(
    column: $table.appDataValue,
    builder: (column) => column,
  );
}

class $AppDataTableManager
    extends
        RootTableManager<
          _$AppDB,
          AppData,
          AppDataData,
          $AppDataFilterComposer,
          $AppDataOrderingComposer,
          $AppDataAnnotationComposer,
          $AppDataCreateCompanionBuilder,
          $AppDataUpdateCompanionBuilder,
          (AppDataData, BaseReferences<_$AppDB, AppData, AppDataData>),
          AppDataData,
          PrefetchHooks Function()
        > {
  $AppDataTableManager(_$AppDB db, AppData table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppDataFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppDataOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppDataAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<AppDataKey> appDataKey = const Value.absent(),
                Value<String?> appDataValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppDataCompanion(
                appDataKey: appDataKey,
                appDataValue: appDataValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required AppDataKey appDataKey,
                Value<String?> appDataValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppDataCompanion.insert(
                appDataKey: appDataKey,
                appDataValue: appDataValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AppDataProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      AppData,
      AppDataData,
      $AppDataFilterComposer,
      $AppDataOrderingComposer,
      $AppDataAnnotationComposer,
      $AppDataCreateCompanionBuilder,
      $AppDataUpdateCompanionBuilder,
      (AppDataData, BaseReferences<_$AppDB, AppData, AppDataData>),
      AppDataData,
      PrefetchHooks Function()
    >;
typedef $PendingImportsCreateCompanionBuilder =
    PendingImportsCompanion Function({
      required String id,
      Value<String?> accountId,
      required double amount,
      required String currencyId,
      required DateTime date,
      required String type,
      Value<String?> counterpartyName,
      Value<String?> bankRef,
      required String rawText,
      required String channel,
      Value<String?> sender,
      Value<double> confidence,
      Value<String?> proposedCategoryId,
      Value<String> status,
      Value<String?> createdTransactionId,
      Value<DateTime> createdAt,
      Value<String?> receivingAccountId,
      Value<double?> valueInDestiny,
      Value<int> rowid,
    });
typedef $PendingImportsUpdateCompanionBuilder =
    PendingImportsCompanion Function({
      Value<String> id,
      Value<String?> accountId,
      Value<double> amount,
      Value<String> currencyId,
      Value<DateTime> date,
      Value<String> type,
      Value<String?> counterpartyName,
      Value<String?> bankRef,
      Value<String> rawText,
      Value<String> channel,
      Value<String?> sender,
      Value<double> confidence,
      Value<String?> proposedCategoryId,
      Value<String> status,
      Value<String?> createdTransactionId,
      Value<DateTime> createdAt,
      Value<String?> receivingAccountId,
      Value<double?> valueInDestiny,
      Value<int> rowid,
    });

final class $PendingImportsReferences
    extends BaseReferences<_$AppDB, PendingImports, PendingImportInDB> {
  $PendingImportsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Accounts _accountIdTable(_$AppDB db) => db.accounts.createAlias(
    $_aliasNameGenerator(db.pendingImports.accountId, db.accounts.id),
  );

  $AccountsProcessedTableManager? get accountId {
    final $_column = $_itemColumn<String>('accountId');
    if ($_column == null) return null;
    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Categories _proposedCategoryIdTable(_$AppDB db) =>
      db.categories.createAlias(
        $_aliasNameGenerator(
          db.pendingImports.proposedCategoryId,
          db.categories.id,
        ),
      );

  $CategoriesProcessedTableManager? get proposedCategoryId {
    final $_column = $_itemColumn<String>('proposedCategoryId');
    if ($_column == null) return null;
    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_proposedCategoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Transactions _createdTransactionIdTable(_$AppDB db) =>
      db.transactions.createAlias(
        $_aliasNameGenerator(
          db.pendingImports.createdTransactionId,
          db.transactions.id,
        ),
      );

  $TransactionsProcessedTableManager? get createdTransactionId {
    final $_column = $_itemColumn<String>('createdTransactionId');
    if ($_column == null) return null;
    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _createdTransactionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Accounts _receivingAccountIdTable(_$AppDB db) =>
      db.accounts.createAlias(
        $_aliasNameGenerator(
          db.pendingImports.receivingAccountId,
          db.accounts.id,
        ),
      );

  $AccountsProcessedTableManager? get receivingAccountId {
    final $_column = $_itemColumn<String>('receivingAccountId');
    if ($_column == null) return null;
    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receivingAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PendingImportsFilterComposer extends Composer<_$AppDB, PendingImports> {
  $PendingImportsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyId => $composableBuilder(
    column: $table.currencyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankRef => $composableBuilder(
    column: $table.bankRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => ColumnFilters(column),
  );

  $AccountsFilterComposer get accountId {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesFilterComposer get proposedCategoryId {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proposedCategoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionsFilterComposer get createdTransactionId {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsFilterComposer get receivingAccountId {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingImportsOrderingComposer
    extends Composer<_$AppDB, PendingImports> {
  $PendingImportsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyId => $composableBuilder(
    column: $table.currencyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankRef => $composableBuilder(
    column: $table.bankRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => ColumnOrderings(column),
  );

  $AccountsOrderingComposer get accountId {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesOrderingComposer get proposedCategoryId {
    final $CategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proposedCategoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionsOrderingComposer get createdTransactionId {
    final $TransactionsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsOrderingComposer get receivingAccountId {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingImportsAnnotationComposer
    extends Composer<_$AppDB, PendingImports> {
  $PendingImportsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currencyId => $composableBuilder(
    column: $table.currencyId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get counterpartyName => $composableBuilder(
    column: $table.counterpartyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bankRef =>
      $composableBuilder(column: $table.bankRef, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<double> get valueInDestiny => $composableBuilder(
    column: $table.valueInDestiny,
    builder: (column) => column,
  );

  $AccountsAnnotationComposer get accountId {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesAnnotationComposer get proposedCategoryId {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.proposedCategoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionsAnnotationComposer get createdTransactionId {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.createdTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $AccountsAnnotationComposer get receivingAccountId {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivingAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PendingImportsTableManager
    extends
        RootTableManager<
          _$AppDB,
          PendingImports,
          PendingImportInDB,
          $PendingImportsFilterComposer,
          $PendingImportsOrderingComposer,
          $PendingImportsAnnotationComposer,
          $PendingImportsCreateCompanionBuilder,
          $PendingImportsUpdateCompanionBuilder,
          (PendingImportInDB, $PendingImportsReferences),
          PendingImportInDB,
          PrefetchHooks Function({
            bool accountId,
            bool proposedCategoryId,
            bool createdTransactionId,
            bool receivingAccountId,
          })
        > {
  $PendingImportsTableManager(_$AppDB db, PendingImports table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PendingImportsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PendingImportsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PendingImportsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> currencyId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> counterpartyName = const Value.absent(),
                Value<String?> bankRef = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> proposedCategoryId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> createdTransactionId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> receivingAccountId = const Value.absent(),
                Value<double?> valueInDestiny = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingImportsCompanion(
                id: id,
                accountId: accountId,
                amount: amount,
                currencyId: currencyId,
                date: date,
                type: type,
                counterpartyName: counterpartyName,
                bankRef: bankRef,
                rawText: rawText,
                channel: channel,
                sender: sender,
                confidence: confidence,
                proposedCategoryId: proposedCategoryId,
                status: status,
                createdTransactionId: createdTransactionId,
                createdAt: createdAt,
                receivingAccountId: receivingAccountId,
                valueInDestiny: valueInDestiny,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> accountId = const Value.absent(),
                required double amount,
                required String currencyId,
                required DateTime date,
                required String type,
                Value<String?> counterpartyName = const Value.absent(),
                Value<String?> bankRef = const Value.absent(),
                required String rawText,
                required String channel,
                Value<String?> sender = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> proposedCategoryId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> createdTransactionId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> receivingAccountId = const Value.absent(),
                Value<double?> valueInDestiny = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingImportsCompanion.insert(
                id: id,
                accountId: accountId,
                amount: amount,
                currencyId: currencyId,
                date: date,
                type: type,
                counterpartyName: counterpartyName,
                bankRef: bankRef,
                rawText: rawText,
                channel: channel,
                sender: sender,
                confidence: confidence,
                proposedCategoryId: proposedCategoryId,
                status: status,
                createdTransactionId: createdTransactionId,
                createdAt: createdAt,
                receivingAccountId: receivingAccountId,
                valueInDestiny: valueInDestiny,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $PendingImportsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountId = false,
                proposedCategoryId = false,
                createdTransactionId = false,
                receivingAccountId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.accountId,
                                    referencedTable: $PendingImportsReferences
                                        ._accountIdTable(db),
                                    referencedColumn: $PendingImportsReferences
                                        ._accountIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (proposedCategoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.proposedCategoryId,
                                    referencedTable: $PendingImportsReferences
                                        ._proposedCategoryIdTable(db),
                                    referencedColumn: $PendingImportsReferences
                                        ._proposedCategoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (createdTransactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.createdTransactionId,
                                    referencedTable: $PendingImportsReferences
                                        ._createdTransactionIdTable(db),
                                    referencedColumn: $PendingImportsReferences
                                        ._createdTransactionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (receivingAccountId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.receivingAccountId,
                                    referencedTable: $PendingImportsReferences
                                        ._receivingAccountIdTable(db),
                                    referencedColumn: $PendingImportsReferences
                                        ._receivingAccountIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $PendingImportsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      PendingImports,
      PendingImportInDB,
      $PendingImportsFilterComposer,
      $PendingImportsOrderingComposer,
      $PendingImportsAnnotationComposer,
      $PendingImportsCreateCompanionBuilder,
      $PendingImportsUpdateCompanionBuilder,
      (PendingImportInDB, $PendingImportsReferences),
      PendingImportInDB,
      PrefetchHooks Function({
        bool accountId,
        bool proposedCategoryId,
        bool createdTransactionId,
        bool receivingAccountId,
      })
    >;
typedef $AttachmentsCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String ownerType,
      required String ownerId,
      required String localPath,
      required String mimeType,
      required int sizeBytes,
      Value<String?> role,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $AttachmentsUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> ownerType,
      Value<String> ownerId,
      Value<String> localPath,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String?> role,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $AttachmentsFilterComposer extends Composer<_$AppDB, Attachments> {
  $AttachmentsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AttachmentsOrderingComposer extends Composer<_$AppDB, Attachments> {
  $AttachmentsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AttachmentsAnnotationComposer extends Composer<_$AppDB, Attachments> {
  $AttachmentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerType =>
      $composableBuilder(column: $table.ownerType, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $AttachmentsTableManager
    extends
        RootTableManager<
          _$AppDB,
          Attachments,
          AttachmentInDB,
          $AttachmentsFilterComposer,
          $AttachmentsOrderingComposer,
          $AttachmentsAnnotationComposer,
          $AttachmentsCreateCompanionBuilder,
          $AttachmentsUpdateCompanionBuilder,
          (
            AttachmentInDB,
            BaseReferences<_$AppDB, Attachments, AttachmentInDB>,
          ),
          AttachmentInDB,
          PrefetchHooks Function()
        > {
  $AttachmentsTableManager(_$AppDB db, Attachments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AttachmentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AttachmentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AttachmentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerType = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                ownerType: ownerType,
                ownerId: ownerId,
                localPath: localPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerType,
                required String ownerId,
                required String localPath,
                required String mimeType,
                required int sizeBytes,
                Value<String?> role = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                ownerType: ownerType,
                ownerId: ownerId,
                localPath: localPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                role: role,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AttachmentsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      Attachments,
      AttachmentInDB,
      $AttachmentsFilterComposer,
      $AttachmentsOrderingComposer,
      $AttachmentsAnnotationComposer,
      $AttachmentsCreateCompanionBuilder,
      $AttachmentsUpdateCompanionBuilder,
      (AttachmentInDB, BaseReferences<_$AppDB, Attachments, AttachmentInDB>),
      AttachmentInDB,
      PrefetchHooks Function()
    >;
typedef $StatementImportBatchesCreateCompanionBuilder =
    StatementImportBatchesCompanion Function({
      required String id,
      required String accountId,
      required DateTime createdAt,
      required String mode,
      required String transactionIds,
      Value<int> rowid,
    });
typedef $StatementImportBatchesUpdateCompanionBuilder =
    StatementImportBatchesCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<DateTime> createdAt,
      Value<String> mode,
      Value<String> transactionIds,
      Value<int> rowid,
    });

final class $StatementImportBatchesReferences
    extends
        BaseReferences<
          _$AppDB,
          StatementImportBatches,
          StatementImportBatchInDB
        > {
  $StatementImportBatchesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static Accounts _accountIdTable(_$AppDB db) => db.accounts.createAlias(
    $_aliasNameGenerator(db.statementImportBatches.accountId, db.accounts.id),
  );

  $AccountsProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('accountId')!;

    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $StatementImportBatchesFilterComposer
    extends Composer<_$AppDB, StatementImportBatches> {
  $StatementImportBatchesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionIds => $composableBuilder(
    column: $table.transactionIds,
    builder: (column) => ColumnFilters(column),
  );

  $AccountsFilterComposer get accountId {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatementImportBatchesOrderingComposer
    extends Composer<_$AppDB, StatementImportBatches> {
  $StatementImportBatchesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionIds => $composableBuilder(
    column: $table.transactionIds,
    builder: (column) => ColumnOrderings(column),
  );

  $AccountsOrderingComposer get accountId {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatementImportBatchesAnnotationComposer
    extends Composer<_$AppDB, StatementImportBatches> {
  $StatementImportBatchesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get transactionIds => $composableBuilder(
    column: $table.transactionIds,
    builder: (column) => column,
  );

  $AccountsAnnotationComposer get accountId {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $StatementImportBatchesTableManager
    extends
        RootTableManager<
          _$AppDB,
          StatementImportBatches,
          StatementImportBatchInDB,
          $StatementImportBatchesFilterComposer,
          $StatementImportBatchesOrderingComposer,
          $StatementImportBatchesAnnotationComposer,
          $StatementImportBatchesCreateCompanionBuilder,
          $StatementImportBatchesUpdateCompanionBuilder,
          (StatementImportBatchInDB, $StatementImportBatchesReferences),
          StatementImportBatchInDB,
          PrefetchHooks Function({bool accountId})
        > {
  $StatementImportBatchesTableManager(_$AppDB db, StatementImportBatches table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $StatementImportBatchesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $StatementImportBatchesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $StatementImportBatchesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> transactionIds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StatementImportBatchesCompanion(
                id: id,
                accountId: accountId,
                createdAt: createdAt,
                mode: mode,
                transactionIds: transactionIds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required DateTime createdAt,
                required String mode,
                required String transactionIds,
                Value<int> rowid = const Value.absent(),
              }) => StatementImportBatchesCompanion.insert(
                id: id,
                accountId: accountId,
                createdAt: createdAt,
                mode: mode,
                transactionIds: transactionIds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $StatementImportBatchesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.accountId,
                                referencedTable:
                                    $StatementImportBatchesReferences
                                        ._accountIdTable(db),
                                referencedColumn:
                                    $StatementImportBatchesReferences
                                        ._accountIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $StatementImportBatchesProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      StatementImportBatches,
      StatementImportBatchInDB,
      $StatementImportBatchesFilterComposer,
      $StatementImportBatchesOrderingComposer,
      $StatementImportBatchesAnnotationComposer,
      $StatementImportBatchesCreateCompanionBuilder,
      $StatementImportBatchesUpdateCompanionBuilder,
      (StatementImportBatchInDB, $StatementImportBatchesReferences),
      StatementImportBatchInDB,
      PrefetchHooks Function({bool accountId})
    >;
typedef $BalanceCorrectionsCreateCompanionBuilder =
    BalanceCorrectionsCompanion Function({
      required String id,
      required String accountID,
      required DateTime date,
      required double balance,
      Value<int> rowid,
    });
typedef $BalanceCorrectionsUpdateCompanionBuilder =
    BalanceCorrectionsCompanion Function({
      Value<String> id,
      Value<String> accountID,
      Value<DateTime> date,
      Value<double> balance,
      Value<int> rowid,
    });

final class $BalanceCorrectionsReferences
    extends BaseReferences<_$AppDB, BalanceCorrections, BalanceCorrectionInDB> {
  $BalanceCorrectionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Accounts _accountIDTable(_$AppDB db) => db.accounts.createAlias(
    $_aliasNameGenerator(db.balanceCorrections.accountID, db.accounts.id),
  );

  $AccountsProcessedTableManager get accountID {
    final $_column = $_itemColumn<String>('accountID')!;

    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIDTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BalanceCorrectionsFilterComposer
    extends Composer<_$AppDB, BalanceCorrections> {
  $BalanceCorrectionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  $AccountsFilterComposer get accountID {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BalanceCorrectionsOrderingComposer
    extends Composer<_$AppDB, BalanceCorrections> {
  $BalanceCorrectionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  $AccountsOrderingComposer get accountID {
    final $AccountsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BalanceCorrectionsAnnotationComposer
    extends Composer<_$AppDB, BalanceCorrections> {
  $BalanceCorrectionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  $AccountsAnnotationComposer get accountID {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountID,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BalanceCorrectionsTableManager
    extends
        RootTableManager<
          _$AppDB,
          BalanceCorrections,
          BalanceCorrectionInDB,
          $BalanceCorrectionsFilterComposer,
          $BalanceCorrectionsOrderingComposer,
          $BalanceCorrectionsAnnotationComposer,
          $BalanceCorrectionsCreateCompanionBuilder,
          $BalanceCorrectionsUpdateCompanionBuilder,
          (BalanceCorrectionInDB, $BalanceCorrectionsReferences),
          BalanceCorrectionInDB,
          PrefetchHooks Function({bool accountID})
        > {
  $BalanceCorrectionsTableManager(_$AppDB db, BalanceCorrections table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BalanceCorrectionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BalanceCorrectionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BalanceCorrectionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountID = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> balance = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BalanceCorrectionsCompanion(
                id: id,
                accountID: accountID,
                date: date,
                balance: balance,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountID,
                required DateTime date,
                required double balance,
                Value<int> rowid = const Value.absent(),
              }) => BalanceCorrectionsCompanion.insert(
                id: id,
                accountID: accountID,
                date: date,
                balance: balance,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $BalanceCorrectionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountID = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountID) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.accountID,
                                referencedTable: $BalanceCorrectionsReferences
                                    ._accountIDTable(db),
                                referencedColumn: $BalanceCorrectionsReferences
                                    ._accountIDTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $BalanceCorrectionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      BalanceCorrections,
      BalanceCorrectionInDB,
      $BalanceCorrectionsFilterComposer,
      $BalanceCorrectionsOrderingComposer,
      $BalanceCorrectionsAnnotationComposer,
      $BalanceCorrectionsCreateCompanionBuilder,
      $BalanceCorrectionsUpdateCompanionBuilder,
      (BalanceCorrectionInDB, $BalanceCorrectionsReferences),
      BalanceCorrectionInDB,
      PrefetchHooks Function({bool accountID})
    >;
typedef $SyncPendingCreateCompanionBuilder =
    SyncPendingCompanion Function({
      Value<int> seq,
      required String collection,
      required String docId,
    });
typedef $SyncPendingUpdateCompanionBuilder =
    SyncPendingCompanion Function({
      Value<int> seq,
      Value<String> collection,
      Value<String> docId,
    });

class $SyncPendingFilterComposer extends Composer<_$AppDB, SyncPending> {
  $SyncPendingFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );
}

class $SyncPendingOrderingComposer extends Composer<_$AppDB, SyncPending> {
  $SyncPendingOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SyncPendingAnnotationComposer extends Composer<_$AppDB, SyncPending> {
  $SyncPendingAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);
}

class $SyncPendingTableManager
    extends
        RootTableManager<
          _$AppDB,
          SyncPending,
          SyncPendingInDB,
          $SyncPendingFilterComposer,
          $SyncPendingOrderingComposer,
          $SyncPendingAnnotationComposer,
          $SyncPendingCreateCompanionBuilder,
          $SyncPendingUpdateCompanionBuilder,
          (
            SyncPendingInDB,
            BaseReferences<_$AppDB, SyncPending, SyncPendingInDB>,
          ),
          SyncPendingInDB,
          PrefetchHooks Function()
        > {
  $SyncPendingTableManager(_$AppDB db, SyncPending table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SyncPendingFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SyncPendingOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SyncPendingAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> docId = const Value.absent(),
              }) => SyncPendingCompanion(
                seq: seq,
                collection: collection,
                docId: docId,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String collection,
                required String docId,
              }) => SyncPendingCompanion.insert(
                seq: seq,
                collection: collection,
                docId: docId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SyncPendingProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      SyncPending,
      SyncPendingInDB,
      $SyncPendingFilterComposer,
      $SyncPendingOrderingComposer,
      $SyncPendingAnnotationComposer,
      $SyncPendingCreateCompanionBuilder,
      $SyncPendingUpdateCompanionBuilder,
      (SyncPendingInDB, BaseReferences<_$AppDB, SyncPending, SyncPendingInDB>),
      SyncPendingInDB,
      PrefetchHooks Function()
    >;
typedef $SyncAliasesCreateCompanionBuilder =
    SyncAliasesCompanion Function({
      required String collection,
      required String remoteId,
      required String localId,
      Value<int> rowid,
    });
typedef $SyncAliasesUpdateCompanionBuilder =
    SyncAliasesCompanion Function({
      Value<String> collection,
      Value<String> remoteId,
      Value<String> localId,
      Value<int> rowid,
    });

class $SyncAliasesFilterComposer extends Composer<_$AppDB, SyncAliases> {
  $SyncAliasesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );
}

class $SyncAliasesOrderingComposer extends Composer<_$AppDB, SyncAliases> {
  $SyncAliasesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SyncAliasesAnnotationComposer extends Composer<_$AppDB, SyncAliases> {
  $SyncAliasesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);
}

class $SyncAliasesTableManager
    extends
        RootTableManager<
          _$AppDB,
          SyncAliases,
          SyncAliasInDB,
          $SyncAliasesFilterComposer,
          $SyncAliasesOrderingComposer,
          $SyncAliasesAnnotationComposer,
          $SyncAliasesCreateCompanionBuilder,
          $SyncAliasesUpdateCompanionBuilder,
          (SyncAliasInDB, BaseReferences<_$AppDB, SyncAliases, SyncAliasInDB>),
          SyncAliasInDB,
          PrefetchHooks Function()
        > {
  $SyncAliasesTableManager(_$AppDB db, SyncAliases table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SyncAliasesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SyncAliasesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SyncAliasesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<String> localId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncAliasesCompanion(
                collection: collection,
                remoteId: remoteId,
                localId: localId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String remoteId,
                required String localId,
                Value<int> rowid = const Value.absent(),
              }) => SyncAliasesCompanion.insert(
                collection: collection,
                remoteId: remoteId,
                localId: localId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SyncAliasesProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      SyncAliases,
      SyncAliasInDB,
      $SyncAliasesFilterComposer,
      $SyncAliasesOrderingComposer,
      $SyncAliasesAnnotationComposer,
      $SyncAliasesCreateCompanionBuilder,
      $SyncAliasesUpdateCompanionBuilder,
      (SyncAliasInDB, BaseReferences<_$AppDB, SyncAliases, SyncAliasInDB>),
      SyncAliasInDB,
      PrefetchHooks Function()
    >;
typedef $SyncSkippedCreateCompanionBuilder =
    SyncSkippedCompanion Function({
      required String collection,
      required String docId,
      required String data,
      required int updatedAt,
      Value<bool> isApplied,
      Value<int> rowid,
    });
typedef $SyncSkippedUpdateCompanionBuilder =
    SyncSkippedCompanion Function({
      Value<String> collection,
      Value<String> docId,
      Value<String> data,
      Value<int> updatedAt,
      Value<bool> isApplied,
      Value<int> rowid,
    });

class $SyncSkippedFilterComposer extends Composer<_$AppDB, SyncSkipped> {
  $SyncSkippedFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isApplied => $composableBuilder(
    column: $table.isApplied,
    builder: (column) => ColumnFilters(column),
  );
}

class $SyncSkippedOrderingComposer extends Composer<_$AppDB, SyncSkipped> {
  $SyncSkippedOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isApplied => $composableBuilder(
    column: $table.isApplied,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SyncSkippedAnnotationComposer extends Composer<_$AppDB, SyncSkipped> {
  $SyncSkippedAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isApplied =>
      $composableBuilder(column: $table.isApplied, builder: (column) => column);
}

class $SyncSkippedTableManager
    extends
        RootTableManager<
          _$AppDB,
          SyncSkipped,
          SyncSkippedInDB,
          $SyncSkippedFilterComposer,
          $SyncSkippedOrderingComposer,
          $SyncSkippedAnnotationComposer,
          $SyncSkippedCreateCompanionBuilder,
          $SyncSkippedUpdateCompanionBuilder,
          (
            SyncSkippedInDB,
            BaseReferences<_$AppDB, SyncSkipped, SyncSkippedInDB>,
          ),
          SyncSkippedInDB,
          PrefetchHooks Function()
        > {
  $SyncSkippedTableManager(_$AppDB db, SyncSkipped table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SyncSkippedFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SyncSkippedOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SyncSkippedAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> collection = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<bool> isApplied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncSkippedCompanion(
                collection: collection,
                docId: docId,
                data: data,
                updatedAt: updatedAt,
                isApplied: isApplied,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collection,
                required String docId,
                required String data,
                required int updatedAt,
                Value<bool> isApplied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncSkippedCompanion.insert(
                collection: collection,
                docId: docId,
                data: data,
                updatedAt: updatedAt,
                isApplied: isApplied,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SyncSkippedProcessedTableManager =
    ProcessedTableManager<
      _$AppDB,
      SyncSkipped,
      SyncSkippedInDB,
      $SyncSkippedFilterComposer,
      $SyncSkippedOrderingComposer,
      $SyncSkippedAnnotationComposer,
      $SyncSkippedCreateCompanionBuilder,
      $SyncSkippedUpdateCompanionBuilder,
      (SyncSkippedInDB, BaseReferences<_$AppDB, SyncSkipped, SyncSkippedInDB>),
      SyncSkippedInDB,
      PrefetchHooks Function()
    >;

class $AppDBManager {
  final _$AppDB _db;
  $AppDBManager(this._db);
  $CurrenciesTableManager get currencies =>
      $CurrenciesTableManager(_db, _db.currencies);
  $AccountsTableManager get accounts =>
      $AccountsTableManager(_db, _db.accounts);
  $DebtsTableManager get debts => $DebtsTableManager(_db, _db.debts);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $UsersTableManager get users => $UsersTableManager(_db, _db.users);
  $TransactionsTableManager get transactions =>
      $TransactionsTableManager(_db, _db.transactions);
  $TagsTableManager get tags => $TagsTableManager(_db, _db.tags);
  $TransactionTagsTableManager get transactionTags =>
      $TransactionTagsTableManager(_db, _db.transactionTags);
  $TransactionFilterSetsTableManager get transactionFilterSets =>
      $TransactionFilterSetsTableManager(_db, _db.transactionFilterSets);
  $BudgetsTableManager get budgets => $BudgetsTableManager(_db, _db.budgets);
  $GoalsTableManager get goals => $GoalsTableManager(_db, _db.goals);
  $SavedFiltersTableManager get savedFilters =>
      $SavedFiltersTableManager(_db, _db.savedFilters);
  $ExchangeRatesTableManager get exchangeRates =>
      $ExchangeRatesTableManager(_db, _db.exchangeRates);
  $UserSettingsTableManager get userSettings =>
      $UserSettingsTableManager(_db, _db.userSettings);
  $AppDataTableManager get appData => $AppDataTableManager(_db, _db.appData);
  $PendingImportsTableManager get pendingImports =>
      $PendingImportsTableManager(_db, _db.pendingImports);
  $AttachmentsTableManager get attachments =>
      $AttachmentsTableManager(_db, _db.attachments);
  $StatementImportBatchesTableManager get statementImportBatches =>
      $StatementImportBatchesTableManager(_db, _db.statementImportBatches);
  $BalanceCorrectionsTableManager get balanceCorrections =>
      $BalanceCorrectionsTableManager(_db, _db.balanceCorrections);
  $SyncPendingTableManager get syncPending =>
      $SyncPendingTableManager(_db, _db.syncPending);
  $SyncAliasesTableManager get syncAliases =>
      $SyncAliasesTableManager(_db, _db.syncAliases);
  $SyncSkippedTableManager get syncSkipped =>
      $SyncSkippedTableManager(_db, _db.syncSkipped);
}

typedef GetAccountsWithFullData$predicate =
    Expression<bool> Function(Accounts a, Currencies currency);
typedef GetAccountsWithFullData$orderBy =
    OrderBy Function(Accounts a, Currencies currency);
typedef GetAccountsWithFullData$limit =
    Limit Function(Accounts a, Currencies currency);
typedef GetDebtsWithFullData$predicate =
    Expression<bool> Function(Debts d, Currencies currency);
typedef GetDebtsWithFullData$orderBy =
    OrderBy Function(Debts d, Currencies currency);
typedef GetDebtsWithFullData$limit =
    Limit Function(Debts d, Currencies currency);
typedef GetTransactionsWithFullData$predicate =
    Expression<bool> Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );
typedef GetTransactionsWithFullData$orderBy =
    OrderBy Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );
typedef GetTransactionsWithFullData$limit =
    Limit Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );

class CountTransactionsResult {
  final String currencyId;
  final String destinyCurrencyId;
  final int transactionsNumber;
  final double sumInOrigin;
  final double sumInDestiny;
  CountTransactionsResult({
    required this.currencyId,
    required this.destinyCurrencyId,
    required this.transactionsNumber,
    required this.sumInOrigin,
    required this.sumInDestiny,
  });
}

typedef CountTransactions$originCounts =
    Expression<bool> Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );
typedef CountTransactions$destinyCounts =
    Expression<bool> Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );
typedef CountTransactions$predicate =
    Expression<bool> Function(
      Transactions t,
      Accounts a,
      Currencies accountCurrency,
      Accounts ra,
      Currencies receivingAccountCurrency,
      Categories c,
      Categories pc,
    );
typedef GetCategoriesWithFullData$predicate =
    Expression<bool> Function(Categories a, Categories parentCategory);
typedef GetCategoriesWithFullData$orderBy =
    OrderBy Function(Categories a, Categories parentCategory);
typedef GetBudgetsWithFullData$predicate =
    Expression<bool> Function(Budgets b, TransactionFilterSets trFilters);
typedef GetBudgetsWithFullData$orderBy =
    OrderBy Function(Budgets b, TransactionFilterSets trFilters);
typedef GetBudgetsWithFullData$limit =
    Limit Function(Budgets b, TransactionFilterSets trFilters);
typedef GetGoalsWithFullData$predicate =
    Expression<bool> Function(Goals g, TransactionFilterSets trFilters);
typedef GetGoalsWithFullData$orderBy =
    OrderBy Function(Goals g, TransactionFilterSets trFilters);
typedef GetGoalsWithFullData$limit =
    Limit Function(Goals g, TransactionFilterSets trFilters);
typedef GetSavedFiltersWithFullData$predicate =
    Expression<bool> Function(SavedFilters sf, TransactionFilterSets filterSet);
typedef GetSavedFiltersWithFullData$orderBy =
    OrderBy Function(SavedFilters sf, TransactionFilterSets filterSet);
typedef GetSavedFiltersWithFullData$limit =
    Limit Function(SavedFilters sf, TransactionFilterSets filterSet);
