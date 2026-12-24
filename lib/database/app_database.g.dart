// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CustomerRecordsTable extends CustomerRecords with TableInfo<$CustomerRecordsTable, CustomerRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _temporaryMeta = const VerificationMeta('temporary');
  @override
  late final GeneratedColumn<bool> temporary = GeneratedColumn<bool>(
    'temporary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("temporary" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nonce, cipherText, temporary, expiresAt, lastUsedAt, updatedAt, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_records';
  @override
  VerificationContext validateIntegrity(Insertable<CustomerRecordRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('temporary')) {
      context.handle(_temporaryMeta, temporary.isAcceptableOrUnknown(data['temporary']!, _temporaryMeta));
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta, expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    if (data.containsKey('last_used_at')) {
      context.handle(_lastUsedAtMeta, lastUsedAt.isAcceptableOrUnknown(data['last_used_at']!, _lastUsedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRecordRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      temporary: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}temporary'])!,
      expiresAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
      lastUsedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_used_at']),
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at']),
    );
  }

  @override
  $CustomerRecordsTable createAlias(String alias) {
    return $CustomerRecordsTable(attachedDatabase, alias);
  }
}

class CustomerRecordRow extends DataClass implements Insertable<CustomerRecordRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final bool temporary;
  final DateTime? expiresAt;
  final DateTime? lastUsedAt;
  final DateTime updatedAt;

  /// When the customer was added (v5). Plain so "new customers today" can be
  /// counted while customer data is locked. Rows from v4 are backfilled.
  final DateTime? createdAt;
  const CustomerRecordRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    required this.temporary,
    this.expiresAt,
    this.lastUsedAt,
    required this.updatedAt,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    map['temporary'] = Variable<bool>(temporary);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  CustomerRecordsCompanion toCompanion(bool nullToAbsent) {
    return CustomerRecordsCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      temporary: Value(temporary),
      expiresAt: expiresAt == null && nullToAbsent ? const Value.absent() : Value(expiresAt),
      lastUsedAt: lastUsedAt == null && nullToAbsent ? const Value.absent() : Value(lastUsedAt),
      updatedAt: Value(updatedAt),
      createdAt: createdAt == null && nullToAbsent ? const Value.absent() : Value(createdAt),
    );
  }

  factory CustomerRecordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRecordRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      temporary: serializer.fromJson<bool>(json['temporary']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'temporary': serializer.toJson<bool>(temporary),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  CustomerRecordRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    bool? temporary,
    Value<DateTime?> expiresAt = const Value.absent(),
    Value<DateTime?> lastUsedAt = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> createdAt = const Value.absent(),
  }) => CustomerRecordRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    temporary: temporary ?? this.temporary,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  CustomerRecordRow copyWithCompanion(CustomerRecordsCompanion data) {
    return CustomerRecordRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      temporary: data.temporary.present ? data.temporary.value : this.temporary,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      lastUsedAt: data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRecordRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('temporary: $temporary, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    temporary,
    expiresAt,
    lastUsedAt,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRecordRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.temporary == this.temporary &&
          other.expiresAt == this.expiresAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class CustomerRecordsCompanion extends UpdateCompanion<CustomerRecordRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<bool> temporary;
  final Value<DateTime?> expiresAt;
  final Value<DateTime?> lastUsedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const CustomerRecordsCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.temporary = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerRecordsCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    this.temporary = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    required DateTime updatedAt,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       updatedAt = Value(updatedAt);
  static Insertable<CustomerRecordRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<bool>? temporary,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? lastUsedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (temporary != null) 'temporary': temporary,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerRecordsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<bool>? temporary,
    Value<DateTime?>? expiresAt,
    Value<DateTime?>? lastUsedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomerRecordsCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      temporary: temporary ?? this.temporary,
      expiresAt: expiresAt ?? this.expiresAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (temporary.present) {
      map['temporary'] = Variable<bool>(temporary.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRecordsCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('temporary: $temporary, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PortalsTable extends Portals with TableInfo<$PortalsTable, PortalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta('favorite');
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("favorite" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _openCountMeta = const VerificationMeta('openCount');
  @override
  late final GeneratedColumn<int> openCount = GeneratedColumn<int>(
    'open_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta('lastOpenedAt');
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastVerifiedOnMeta = const VerificationMeta('lastVerifiedOn');
  @override
  late final GeneratedColumn<DateTime> lastVerifiedOn = GeneratedColumn<DateTime>(
    'last_verified_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedNoteMeta = const VerificationMeta('verifiedNote');
  @override
  late final GeneratedColumn<String> verifiedNote = GeneratedColumn<String>(
    'verified_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta('builtIn');
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("built_in" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    url,
    category,
    icon,
    notes,
    favorite,
    openCount,
    lastOpenedAt,
    lastVerifiedOn,
    verifiedNote,
    builtIn,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portals';
  @override
  VerificationContext validateIntegrity(Insertable<PortalRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('favorite')) {
      context.handle(_favoriteMeta, favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta));
    }
    if (data.containsKey('open_count')) {
      context.handle(_openCountMeta, openCount.isAcceptableOrUnknown(data['open_count']!, _openCountMeta));
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(_lastOpenedAtMeta, lastOpenedAt.isAcceptableOrUnknown(data['last_opened_at']!, _lastOpenedAtMeta));
    }
    if (data.containsKey('last_verified_on')) {
      context.handle(
        _lastVerifiedOnMeta,
        lastVerifiedOn.isAcceptableOrUnknown(data['last_verified_on']!, _lastVerifiedOnMeta),
      );
    }
    if (data.containsKey('verified_note')) {
      context.handle(_verifiedNoteMeta, verifiedNote.isAcceptableOrUnknown(data['verified_note']!, _verifiedNoteMeta));
    }
    if (data.containsKey('built_in')) {
      context.handle(_builtInMeta, builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortalRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      favorite: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}favorite'])!,
      openCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}open_count'])!,
      lastOpenedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_opened_at']),
      lastVerifiedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_verified_on'],
      ),
      verifiedNote: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}verified_note'])!,
      builtIn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}built_in'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PortalsTable createAlias(String alias) {
    return $PortalsTable(attachedDatabase, alias);
  }
}

class PortalRow extends DataClass implements Insertable<PortalRow> {
  final String id;
  final String name;

  /// https:// (or http://) address opened in the default browser.
  final String url;

  /// PortalCategory.name.
  final String category;

  /// PortalIcon.name; empty for the category's icon.
  final String icon;
  final String notes;
  final bool favorite;
  final int openCount;
  final DateTime? lastOpenedAt;

  /// When someone confirmed the link is the official site, and how.
  final DateTime? lastVerifiedOn;
  final String verifiedNote;

  /// Shipped with the app (can still be edited or deleted).
  final bool builtIn;
  final DateTime updatedAt;
  const PortalRow({
    required this.id,
    required this.name,
    required this.url,
    required this.category,
    required this.icon,
    required this.notes,
    required this.favorite,
    required this.openCount,
    this.lastOpenedAt,
    this.lastVerifiedOn,
    required this.verifiedNote,
    required this.builtIn,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    map['category'] = Variable<String>(category);
    map['icon'] = Variable<String>(icon);
    map['notes'] = Variable<String>(notes);
    map['favorite'] = Variable<bool>(favorite);
    map['open_count'] = Variable<int>(openCount);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    if (!nullToAbsent || lastVerifiedOn != null) {
      map['last_verified_on'] = Variable<DateTime>(lastVerifiedOn);
    }
    map['verified_note'] = Variable<String>(verifiedNote);
    map['built_in'] = Variable<bool>(builtIn);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PortalsCompanion toCompanion(bool nullToAbsent) {
    return PortalsCompanion(
      id: Value(id),
      name: Value(name),
      url: Value(url),
      category: Value(category),
      icon: Value(icon),
      notes: Value(notes),
      favorite: Value(favorite),
      openCount: Value(openCount),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent ? const Value.absent() : Value(lastOpenedAt),
      lastVerifiedOn: lastVerifiedOn == null && nullToAbsent ? const Value.absent() : Value(lastVerifiedOn),
      verifiedNote: Value(verifiedNote),
      builtIn: Value(builtIn),
      updatedAt: Value(updatedAt),
    );
  }

  factory PortalRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortalRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      category: serializer.fromJson<String>(json['category']),
      icon: serializer.fromJson<String>(json['icon']),
      notes: serializer.fromJson<String>(json['notes']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      openCount: serializer.fromJson<int>(json['openCount']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      lastVerifiedOn: serializer.fromJson<DateTime?>(json['lastVerifiedOn']),
      verifiedNote: serializer.fromJson<String>(json['verifiedNote']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'category': serializer.toJson<String>(category),
      'icon': serializer.toJson<String>(icon),
      'notes': serializer.toJson<String>(notes),
      'favorite': serializer.toJson<bool>(favorite),
      'openCount': serializer.toJson<int>(openCount),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'lastVerifiedOn': serializer.toJson<DateTime?>(lastVerifiedOn),
      'verifiedNote': serializer.toJson<String>(verifiedNote),
      'builtIn': serializer.toJson<bool>(builtIn),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PortalRow copyWith({
    String? id,
    String? name,
    String? url,
    String? category,
    String? icon,
    String? notes,
    bool? favorite,
    int? openCount,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    Value<DateTime?> lastVerifiedOn = const Value.absent(),
    String? verifiedNote,
    bool? builtIn,
    DateTime? updatedAt,
  }) => PortalRow(
    id: id ?? this.id,
    name: name ?? this.name,
    url: url ?? this.url,
    category: category ?? this.category,
    icon: icon ?? this.icon,
    notes: notes ?? this.notes,
    favorite: favorite ?? this.favorite,
    openCount: openCount ?? this.openCount,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    lastVerifiedOn: lastVerifiedOn.present ? lastVerifiedOn.value : this.lastVerifiedOn,
    verifiedNote: verifiedNote ?? this.verifiedNote,
    builtIn: builtIn ?? this.builtIn,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PortalRow copyWithCompanion(PortalsCompanion data) {
    return PortalRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      category: data.category.present ? data.category.value : this.category,
      icon: data.icon.present ? data.icon.value : this.icon,
      notes: data.notes.present ? data.notes.value : this.notes,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      openCount: data.openCount.present ? data.openCount.value : this.openCount,
      lastOpenedAt: data.lastOpenedAt.present ? data.lastOpenedAt.value : this.lastOpenedAt,
      lastVerifiedOn: data.lastVerifiedOn.present ? data.lastVerifiedOn.value : this.lastVerifiedOn,
      verifiedNote: data.verifiedNote.present ? data.verifiedNote.value : this.verifiedNote,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortalRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('category: $category, ')
          ..write('icon: $icon, ')
          ..write('notes: $notes, ')
          ..write('favorite: $favorite, ')
          ..write('openCount: $openCount, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('lastVerifiedOn: $lastVerifiedOn, ')
          ..write('verifiedNote: $verifiedNote, ')
          ..write('builtIn: $builtIn, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    url,
    category,
    icon,
    notes,
    favorite,
    openCount,
    lastOpenedAt,
    lastVerifiedOn,
    verifiedNote,
    builtIn,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortalRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.url == this.url &&
          other.category == this.category &&
          other.icon == this.icon &&
          other.notes == this.notes &&
          other.favorite == this.favorite &&
          other.openCount == this.openCount &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.lastVerifiedOn == this.lastVerifiedOn &&
          other.verifiedNote == this.verifiedNote &&
          other.builtIn == this.builtIn &&
          other.updatedAt == this.updatedAt);
}

class PortalsCompanion extends UpdateCompanion<PortalRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> url;
  final Value<String> category;
  final Value<String> icon;
  final Value<String> notes;
  final Value<bool> favorite;
  final Value<int> openCount;
  final Value<DateTime?> lastOpenedAt;
  final Value<DateTime?> lastVerifiedOn;
  final Value<String> verifiedNote;
  final Value<bool> builtIn;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PortalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.category = const Value.absent(),
    this.icon = const Value.absent(),
    this.notes = const Value.absent(),
    this.favorite = const Value.absent(),
    this.openCount = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.lastVerifiedOn = const Value.absent(),
    this.verifiedNote = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortalsCompanion.insert({
    required String id,
    required String name,
    required String url,
    required String category,
    this.icon = const Value.absent(),
    this.notes = const Value.absent(),
    this.favorite = const Value.absent(),
    this.openCount = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.lastVerifiedOn = const Value.absent(),
    this.verifiedNote = const Value.absent(),
    this.builtIn = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       url = Value(url),
       category = Value(category),
       updatedAt = Value(updatedAt);
  static Insertable<PortalRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? url,
    Expression<String>? category,
    Expression<String>? icon,
    Expression<String>? notes,
    Expression<bool>? favorite,
    Expression<int>? openCount,
    Expression<DateTime>? lastOpenedAt,
    Expression<DateTime>? lastVerifiedOn,
    Expression<String>? verifiedNote,
    Expression<bool>? builtIn,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (category != null) 'category': category,
      if (icon != null) 'icon': icon,
      if (notes != null) 'notes': notes,
      if (favorite != null) 'favorite': favorite,
      if (openCount != null) 'open_count': openCount,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (lastVerifiedOn != null) 'last_verified_on': lastVerifiedOn,
      if (verifiedNote != null) 'verified_note': verifiedNote,
      if (builtIn != null) 'built_in': builtIn,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortalsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? url,
    Value<String>? category,
    Value<String>? icon,
    Value<String>? notes,
    Value<bool>? favorite,
    Value<int>? openCount,
    Value<DateTime?>? lastOpenedAt,
    Value<DateTime?>? lastVerifiedOn,
    Value<String>? verifiedNote,
    Value<bool>? builtIn,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PortalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      notes: notes ?? this.notes,
      favorite: favorite ?? this.favorite,
      openCount: openCount ?? this.openCount,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      lastVerifiedOn: lastVerifiedOn ?? this.lastVerifiedOn,
      verifiedNote: verifiedNote ?? this.verifiedNote,
      builtIn: builtIn ?? this.builtIn,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (openCount.present) {
      map['open_count'] = Variable<int>(openCount.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (lastVerifiedOn.present) {
      map['last_verified_on'] = Variable<DateTime>(lastVerifiedOn.value);
    }
    if (verifiedNote.present) {
      map['verified_note'] = Variable<String>(verifiedNote.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('category: $category, ')
          ..write('icon: $icon, ')
          ..write('notes: $notes, ')
          ..write('favorite: $favorite, ')
          ..write('openCount: $openCount, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('lastVerifiedOn: $lastVerifiedOn, ')
          ..write('verifiedNote: $verifiedNote, ')
          ..write('builtIn: $builtIn, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceCatalogTable extends ServiceCatalog with TableInfo<$ServiceCatalogTable, CatalogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceCatalogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portalMeta = const VerificationMeta('portal');
  @override
  late final GeneratedColumn<String> portal = GeneratedColumn<String>(
    'portal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _serviceChargePaiseMeta = const VerificationMeta('serviceChargePaise');
  @override
  late final GeneratedColumn<int> serviceChargePaise = GeneratedColumn<int>(
    'service_charge_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _governmentFeePaiseMeta = const VerificationMeta('governmentFeePaise');
  @override
  late final GeneratedColumn<int> governmentFeePaise = GeneratedColumn<int>(
    'government_fee_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _typicalDaysMeta = const VerificationMeta('typicalDays');
  @override
  late final GeneratedColumn<int> typicalDays = GeneratedColumn<int>(
    'typical_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceKindMeta = const VerificationMeta('serviceKind');
  @override
  late final GeneratedColumn<String> serviceKind = GeneratedColumn<String>(
    'service_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('application'),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _portalIdMeta = const VerificationMeta('portalId');
  @override
  late final GeneratedColumn<String> portalId = GeneratedColumn<String>(
    'portal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES portals (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _requiredDocumentsMeta = const VerificationMeta('requiredDocuments');
  @override
  late final GeneratedColumn<String> requiredDocuments = GeneratedColumn<String>(
    'required_documents',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _eligibilityMeta = const VerificationMeta('eligibility');
  @override
  late final GeneratedColumn<String> eligibility = GeneratedColumn<String>(
    'eligibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta('instructions');
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _feeNotesMeta = const VerificationMeta('feeNotes');
  @override
  late final GeneratedColumn<String> feeNotes = GeneratedColumn<String>(
    'fee_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _officialUrlMeta = const VerificationMeta('officialUrl');
  @override
  late final GeneratedColumn<String> officialUrl = GeneratedColumn<String>(
    'official_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta('sourceUrl');
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastVerifiedOnMeta = const VerificationMeta('lastVerifiedOn');
  @override
  late final GeneratedColumn<DateTime> lastVerifiedOn = GeneratedColumn<DateTime>(
    'last_verified_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    portal,
    serviceChargePaise,
    governmentFeePaise,
    typicalDays,
    archived,
    updatedAt,
    serviceKind,
    unit,
    portalId,
    requiredDocuments,
    eligibility,
    instructions,
    feeNotes,
    officialUrl,
    sourceUrl,
    lastVerifiedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_catalog';
  @override
  VerificationContext validateIntegrity(Insertable<CatalogRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('portal')) {
      context.handle(_portalMeta, portal.isAcceptableOrUnknown(data['portal']!, _portalMeta));
    }
    if (data.containsKey('service_charge_paise')) {
      context.handle(
        _serviceChargePaiseMeta,
        serviceChargePaise.isAcceptableOrUnknown(data['service_charge_paise']!, _serviceChargePaiseMeta),
      );
    }
    if (data.containsKey('government_fee_paise')) {
      context.handle(
        _governmentFeePaiseMeta,
        governmentFeePaise.isAcceptableOrUnknown(data['government_fee_paise']!, _governmentFeePaiseMeta),
      );
    }
    if (data.containsKey('typical_days')) {
      context.handle(_typicalDaysMeta, typicalDays.isAcceptableOrUnknown(data['typical_days']!, _typicalDaysMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('service_kind')) {
      context.handle(_serviceKindMeta, serviceKind.isAcceptableOrUnknown(data['service_kind']!, _serviceKindMeta));
    }
    if (data.containsKey('unit')) {
      context.handle(_unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    }
    if (data.containsKey('portal_id')) {
      context.handle(_portalIdMeta, portalId.isAcceptableOrUnknown(data['portal_id']!, _portalIdMeta));
    }
    if (data.containsKey('required_documents')) {
      context.handle(
        _requiredDocumentsMeta,
        requiredDocuments.isAcceptableOrUnknown(data['required_documents']!, _requiredDocumentsMeta),
      );
    }
    if (data.containsKey('eligibility')) {
      context.handle(_eligibilityMeta, eligibility.isAcceptableOrUnknown(data['eligibility']!, _eligibilityMeta));
    }
    if (data.containsKey('instructions')) {
      context.handle(_instructionsMeta, instructions.isAcceptableOrUnknown(data['instructions']!, _instructionsMeta));
    }
    if (data.containsKey('fee_notes')) {
      context.handle(_feeNotesMeta, feeNotes.isAcceptableOrUnknown(data['fee_notes']!, _feeNotesMeta));
    }
    if (data.containsKey('official_url')) {
      context.handle(_officialUrlMeta, officialUrl.isAcceptableOrUnknown(data['official_url']!, _officialUrlMeta));
    }
    if (data.containsKey('source_url')) {
      context.handle(_sourceUrlMeta, sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta));
    }
    if (data.containsKey('last_verified_on')) {
      context.handle(
        _lastVerifiedOnMeta,
        lastVerifiedOn.isAcceptableOrUnknown(data['last_verified_on']!, _lastVerifiedOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      portal: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}portal'])!,
      serviceChargePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_charge_paise'],
      )!,
      governmentFeePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}government_fee_paise'],
      )!,
      typicalDays: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}typical_days']),
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      serviceKind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}service_kind'])!,
      unit: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      portalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}portal_id']),
      requiredDocuments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}required_documents'],
      )!,
      eligibility: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}eligibility'])!,
      instructions: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}instructions'])!,
      feeNotes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}fee_notes'])!,
      officialUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}official_url'])!,
      sourceUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source_url'])!,
      lastVerifiedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_verified_on'],
      ),
    );
  }

  @override
  $ServiceCatalogTable createAlias(String alias) {
    return $ServiceCatalogTable(attachedDatabase, alias);
  }
}

class CatalogRow extends DataClass implements Insertable<CatalogRow> {
  final String id;
  final String name;
  final String portal;
  final int serviceChargePaise;
  final int governmentFeePaise;

  /// Typical days from submission to delivery, used to suggest the
  /// expected delivery date.
  final int? typicalDays;
  final bool archived;
  final DateTime updatedAt;

  /// ServiceKind.name: an application service or a counter service such as
  /// printing (v8).
  final String serviceKind;

  /// What the price is per, e.g. "page", "copy" (v8).
  final String unit;
  final String? portalId;

  /// One document per line.
  final String requiredDocuments;
  final String eligibility;
  final String instructions;

  /// What the official fee is and when it applies, in words.
  final String feeNotes;

  /// The service's own page on the official site.
  final String officialUrl;

  /// Where the guide information was checked.
  final String sourceUrl;
  final DateTime? lastVerifiedOn;
  const CatalogRow({
    required this.id,
    required this.name,
    required this.portal,
    required this.serviceChargePaise,
    required this.governmentFeePaise,
    this.typicalDays,
    required this.archived,
    required this.updatedAt,
    required this.serviceKind,
    required this.unit,
    this.portalId,
    required this.requiredDocuments,
    required this.eligibility,
    required this.instructions,
    required this.feeNotes,
    required this.officialUrl,
    required this.sourceUrl,
    this.lastVerifiedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['portal'] = Variable<String>(portal);
    map['service_charge_paise'] = Variable<int>(serviceChargePaise);
    map['government_fee_paise'] = Variable<int>(governmentFeePaise);
    if (!nullToAbsent || typicalDays != null) {
      map['typical_days'] = Variable<int>(typicalDays);
    }
    map['archived'] = Variable<bool>(archived);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['service_kind'] = Variable<String>(serviceKind);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || portalId != null) {
      map['portal_id'] = Variable<String>(portalId);
    }
    map['required_documents'] = Variable<String>(requiredDocuments);
    map['eligibility'] = Variable<String>(eligibility);
    map['instructions'] = Variable<String>(instructions);
    map['fee_notes'] = Variable<String>(feeNotes);
    map['official_url'] = Variable<String>(officialUrl);
    map['source_url'] = Variable<String>(sourceUrl);
    if (!nullToAbsent || lastVerifiedOn != null) {
      map['last_verified_on'] = Variable<DateTime>(lastVerifiedOn);
    }
    return map;
  }

  ServiceCatalogCompanion toCompanion(bool nullToAbsent) {
    return ServiceCatalogCompanion(
      id: Value(id),
      name: Value(name),
      portal: Value(portal),
      serviceChargePaise: Value(serviceChargePaise),
      governmentFeePaise: Value(governmentFeePaise),
      typicalDays: typicalDays == null && nullToAbsent ? const Value.absent() : Value(typicalDays),
      archived: Value(archived),
      updatedAt: Value(updatedAt),
      serviceKind: Value(serviceKind),
      unit: Value(unit),
      portalId: portalId == null && nullToAbsent ? const Value.absent() : Value(portalId),
      requiredDocuments: Value(requiredDocuments),
      eligibility: Value(eligibility),
      instructions: Value(instructions),
      feeNotes: Value(feeNotes),
      officialUrl: Value(officialUrl),
      sourceUrl: Value(sourceUrl),
      lastVerifiedOn: lastVerifiedOn == null && nullToAbsent ? const Value.absent() : Value(lastVerifiedOn),
    );
  }

  factory CatalogRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      portal: serializer.fromJson<String>(json['portal']),
      serviceChargePaise: serializer.fromJson<int>(json['serviceChargePaise']),
      governmentFeePaise: serializer.fromJson<int>(json['governmentFeePaise']),
      typicalDays: serializer.fromJson<int?>(json['typicalDays']),
      archived: serializer.fromJson<bool>(json['archived']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serviceKind: serializer.fromJson<String>(json['serviceKind']),
      unit: serializer.fromJson<String>(json['unit']),
      portalId: serializer.fromJson<String?>(json['portalId']),
      requiredDocuments: serializer.fromJson<String>(json['requiredDocuments']),
      eligibility: serializer.fromJson<String>(json['eligibility']),
      instructions: serializer.fromJson<String>(json['instructions']),
      feeNotes: serializer.fromJson<String>(json['feeNotes']),
      officialUrl: serializer.fromJson<String>(json['officialUrl']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
      lastVerifiedOn: serializer.fromJson<DateTime?>(json['lastVerifiedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'portal': serializer.toJson<String>(portal),
      'serviceChargePaise': serializer.toJson<int>(serviceChargePaise),
      'governmentFeePaise': serializer.toJson<int>(governmentFeePaise),
      'typicalDays': serializer.toJson<int?>(typicalDays),
      'archived': serializer.toJson<bool>(archived),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serviceKind': serializer.toJson<String>(serviceKind),
      'unit': serializer.toJson<String>(unit),
      'portalId': serializer.toJson<String?>(portalId),
      'requiredDocuments': serializer.toJson<String>(requiredDocuments),
      'eligibility': serializer.toJson<String>(eligibility),
      'instructions': serializer.toJson<String>(instructions),
      'feeNotes': serializer.toJson<String>(feeNotes),
      'officialUrl': serializer.toJson<String>(officialUrl),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
      'lastVerifiedOn': serializer.toJson<DateTime?>(lastVerifiedOn),
    };
  }

  CatalogRow copyWith({
    String? id,
    String? name,
    String? portal,
    int? serviceChargePaise,
    int? governmentFeePaise,
    Value<int?> typicalDays = const Value.absent(),
    bool? archived,
    DateTime? updatedAt,
    String? serviceKind,
    String? unit,
    Value<String?> portalId = const Value.absent(),
    String? requiredDocuments,
    String? eligibility,
    String? instructions,
    String? feeNotes,
    String? officialUrl,
    String? sourceUrl,
    Value<DateTime?> lastVerifiedOn = const Value.absent(),
  }) => CatalogRow(
    id: id ?? this.id,
    name: name ?? this.name,
    portal: portal ?? this.portal,
    serviceChargePaise: serviceChargePaise ?? this.serviceChargePaise,
    governmentFeePaise: governmentFeePaise ?? this.governmentFeePaise,
    typicalDays: typicalDays.present ? typicalDays.value : this.typicalDays,
    archived: archived ?? this.archived,
    updatedAt: updatedAt ?? this.updatedAt,
    serviceKind: serviceKind ?? this.serviceKind,
    unit: unit ?? this.unit,
    portalId: portalId.present ? portalId.value : this.portalId,
    requiredDocuments: requiredDocuments ?? this.requiredDocuments,
    eligibility: eligibility ?? this.eligibility,
    instructions: instructions ?? this.instructions,
    feeNotes: feeNotes ?? this.feeNotes,
    officialUrl: officialUrl ?? this.officialUrl,
    sourceUrl: sourceUrl ?? this.sourceUrl,
    lastVerifiedOn: lastVerifiedOn.present ? lastVerifiedOn.value : this.lastVerifiedOn,
  );
  CatalogRow copyWithCompanion(ServiceCatalogCompanion data) {
    return CatalogRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      portal: data.portal.present ? data.portal.value : this.portal,
      serviceChargePaise: data.serviceChargePaise.present ? data.serviceChargePaise.value : this.serviceChargePaise,
      governmentFeePaise: data.governmentFeePaise.present ? data.governmentFeePaise.value : this.governmentFeePaise,
      typicalDays: data.typicalDays.present ? data.typicalDays.value : this.typicalDays,
      archived: data.archived.present ? data.archived.value : this.archived,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serviceKind: data.serviceKind.present ? data.serviceKind.value : this.serviceKind,
      unit: data.unit.present ? data.unit.value : this.unit,
      portalId: data.portalId.present ? data.portalId.value : this.portalId,
      requiredDocuments: data.requiredDocuments.present ? data.requiredDocuments.value : this.requiredDocuments,
      eligibility: data.eligibility.present ? data.eligibility.value : this.eligibility,
      instructions: data.instructions.present ? data.instructions.value : this.instructions,
      feeNotes: data.feeNotes.present ? data.feeNotes.value : this.feeNotes,
      officialUrl: data.officialUrl.present ? data.officialUrl.value : this.officialUrl,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      lastVerifiedOn: data.lastVerifiedOn.present ? data.lastVerifiedOn.value : this.lastVerifiedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('portal: $portal, ')
          ..write('serviceChargePaise: $serviceChargePaise, ')
          ..write('governmentFeePaise: $governmentFeePaise, ')
          ..write('typicalDays: $typicalDays, ')
          ..write('archived: $archived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serviceKind: $serviceKind, ')
          ..write('unit: $unit, ')
          ..write('portalId: $portalId, ')
          ..write('requiredDocuments: $requiredDocuments, ')
          ..write('eligibility: $eligibility, ')
          ..write('instructions: $instructions, ')
          ..write('feeNotes: $feeNotes, ')
          ..write('officialUrl: $officialUrl, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('lastVerifiedOn: $lastVerifiedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    portal,
    serviceChargePaise,
    governmentFeePaise,
    typicalDays,
    archived,
    updatedAt,
    serviceKind,
    unit,
    portalId,
    requiredDocuments,
    eligibility,
    instructions,
    feeNotes,
    officialUrl,
    sourceUrl,
    lastVerifiedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.portal == this.portal &&
          other.serviceChargePaise == this.serviceChargePaise &&
          other.governmentFeePaise == this.governmentFeePaise &&
          other.typicalDays == this.typicalDays &&
          other.archived == this.archived &&
          other.updatedAt == this.updatedAt &&
          other.serviceKind == this.serviceKind &&
          other.unit == this.unit &&
          other.portalId == this.portalId &&
          other.requiredDocuments == this.requiredDocuments &&
          other.eligibility == this.eligibility &&
          other.instructions == this.instructions &&
          other.feeNotes == this.feeNotes &&
          other.officialUrl == this.officialUrl &&
          other.sourceUrl == this.sourceUrl &&
          other.lastVerifiedOn == this.lastVerifiedOn);
}

class ServiceCatalogCompanion extends UpdateCompanion<CatalogRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> portal;
  final Value<int> serviceChargePaise;
  final Value<int> governmentFeePaise;
  final Value<int?> typicalDays;
  final Value<bool> archived;
  final Value<DateTime> updatedAt;
  final Value<String> serviceKind;
  final Value<String> unit;
  final Value<String?> portalId;
  final Value<String> requiredDocuments;
  final Value<String> eligibility;
  final Value<String> instructions;
  final Value<String> feeNotes;
  final Value<String> officialUrl;
  final Value<String> sourceUrl;
  final Value<DateTime?> lastVerifiedOn;
  final Value<int> rowid;
  const ServiceCatalogCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.portal = const Value.absent(),
    this.serviceChargePaise = const Value.absent(),
    this.governmentFeePaise = const Value.absent(),
    this.typicalDays = const Value.absent(),
    this.archived = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serviceKind = const Value.absent(),
    this.unit = const Value.absent(),
    this.portalId = const Value.absent(),
    this.requiredDocuments = const Value.absent(),
    this.eligibility = const Value.absent(),
    this.instructions = const Value.absent(),
    this.feeNotes = const Value.absent(),
    this.officialUrl = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.lastVerifiedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceCatalogCompanion.insert({
    required String id,
    required String name,
    this.portal = const Value.absent(),
    this.serviceChargePaise = const Value.absent(),
    this.governmentFeePaise = const Value.absent(),
    this.typicalDays = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime updatedAt,
    this.serviceKind = const Value.absent(),
    this.unit = const Value.absent(),
    this.portalId = const Value.absent(),
    this.requiredDocuments = const Value.absent(),
    this.eligibility = const Value.absent(),
    this.instructions = const Value.absent(),
    this.feeNotes = const Value.absent(),
    this.officialUrl = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.lastVerifiedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<CatalogRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? portal,
    Expression<int>? serviceChargePaise,
    Expression<int>? governmentFeePaise,
    Expression<int>? typicalDays,
    Expression<bool>? archived,
    Expression<DateTime>? updatedAt,
    Expression<String>? serviceKind,
    Expression<String>? unit,
    Expression<String>? portalId,
    Expression<String>? requiredDocuments,
    Expression<String>? eligibility,
    Expression<String>? instructions,
    Expression<String>? feeNotes,
    Expression<String>? officialUrl,
    Expression<String>? sourceUrl,
    Expression<DateTime>? lastVerifiedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (portal != null) 'portal': portal,
      if (serviceChargePaise != null) 'service_charge_paise': serviceChargePaise,
      if (governmentFeePaise != null) 'government_fee_paise': governmentFeePaise,
      if (typicalDays != null) 'typical_days': typicalDays,
      if (archived != null) 'archived': archived,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serviceKind != null) 'service_kind': serviceKind,
      if (unit != null) 'unit': unit,
      if (portalId != null) 'portal_id': portalId,
      if (requiredDocuments != null) 'required_documents': requiredDocuments,
      if (eligibility != null) 'eligibility': eligibility,
      if (instructions != null) 'instructions': instructions,
      if (feeNotes != null) 'fee_notes': feeNotes,
      if (officialUrl != null) 'official_url': officialUrl,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (lastVerifiedOn != null) 'last_verified_on': lastVerifiedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceCatalogCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? portal,
    Value<int>? serviceChargePaise,
    Value<int>? governmentFeePaise,
    Value<int?>? typicalDays,
    Value<bool>? archived,
    Value<DateTime>? updatedAt,
    Value<String>? serviceKind,
    Value<String>? unit,
    Value<String?>? portalId,
    Value<String>? requiredDocuments,
    Value<String>? eligibility,
    Value<String>? instructions,
    Value<String>? feeNotes,
    Value<String>? officialUrl,
    Value<String>? sourceUrl,
    Value<DateTime?>? lastVerifiedOn,
    Value<int>? rowid,
  }) {
    return ServiceCatalogCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      portal: portal ?? this.portal,
      serviceChargePaise: serviceChargePaise ?? this.serviceChargePaise,
      governmentFeePaise: governmentFeePaise ?? this.governmentFeePaise,
      typicalDays: typicalDays ?? this.typicalDays,
      archived: archived ?? this.archived,
      updatedAt: updatedAt ?? this.updatedAt,
      serviceKind: serviceKind ?? this.serviceKind,
      unit: unit ?? this.unit,
      portalId: portalId ?? this.portalId,
      requiredDocuments: requiredDocuments ?? this.requiredDocuments,
      eligibility: eligibility ?? this.eligibility,
      instructions: instructions ?? this.instructions,
      feeNotes: feeNotes ?? this.feeNotes,
      officialUrl: officialUrl ?? this.officialUrl,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      lastVerifiedOn: lastVerifiedOn ?? this.lastVerifiedOn,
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
    if (portal.present) {
      map['portal'] = Variable<String>(portal.value);
    }
    if (serviceChargePaise.present) {
      map['service_charge_paise'] = Variable<int>(serviceChargePaise.value);
    }
    if (governmentFeePaise.present) {
      map['government_fee_paise'] = Variable<int>(governmentFeePaise.value);
    }
    if (typicalDays.present) {
      map['typical_days'] = Variable<int>(typicalDays.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (serviceKind.present) {
      map['service_kind'] = Variable<String>(serviceKind.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (portalId.present) {
      map['portal_id'] = Variable<String>(portalId.value);
    }
    if (requiredDocuments.present) {
      map['required_documents'] = Variable<String>(requiredDocuments.value);
    }
    if (eligibility.present) {
      map['eligibility'] = Variable<String>(eligibility.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (feeNotes.present) {
      map['fee_notes'] = Variable<String>(feeNotes.value);
    }
    if (officialUrl.present) {
      map['official_url'] = Variable<String>(officialUrl.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (lastVerifiedOn.present) {
      map['last_verified_on'] = Variable<DateTime>(lastVerifiedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceCatalogCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('portal: $portal, ')
          ..write('serviceChargePaise: $serviceChargePaise, ')
          ..write('governmentFeePaise: $governmentFeePaise, ')
          ..write('typicalDays: $typicalDays, ')
          ..write('archived: $archived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serviceKind: $serviceKind, ')
          ..write('unit: $unit, ')
          ..write('portalId: $portalId, ')
          ..write('requiredDocuments: $requiredDocuments, ')
          ..write('eligibility: $eligibility, ')
          ..write('instructions: $instructions, ')
          ..write('feeNotes: $feeNotes, ')
          ..write('officialUrl: $officialUrl, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('lastVerifiedOn: $lastVerifiedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents with TableInfo<$DocumentsTable, DocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 255),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedPathMeta = const VerificationMeta('storedPath');
  @override
  late final GeneratedColumn<String> storedPath = GeneratedColumn<String>(
    'stored_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalPathMeta = const VerificationMeta('originalPath');
  @override
  late final GeneratedColumn<String> originalPath = GeneratedColumn<String>(
    'original_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _serviceIdMeta = const VerificationMeta('serviceId');
  @override
  late final GeneratedColumn<String> serviceId = GeneratedColumn<String>(
    'service_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES service_catalog (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _docTypeMeta = const VerificationMeta('docType');
  @override
  late final GeneratedColumn<String> docType = GeneratedColumn<String>(
    'doc_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresOnMeta = const VerificationMeta('expiresOn');
  @override
  late final GeneratedColumn<DateTime> expiresOn = GeneratedColumn<DateTime>(
    'expires_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta('lastOpenedAt');
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    storedPath,
    originalPath,
    mimeType,
    sizeBytes,
    source,
    createdAt,
    customerId,
    serviceId,
    docType,
    contentHash,
    expiresOn,
    lastOpenedAt,
    note,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(Insertable<DocumentRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(_displayNameMeta, displayName.isAcceptableOrUnknown(data['display_name']!, _displayNameMeta));
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('stored_path')) {
      context.handle(_storedPathMeta, storedPath.isAcceptableOrUnknown(data['stored_path']!, _storedPathMeta));
    } else if (isInserting) {
      context.missing(_storedPathMeta);
    }
    if (data.containsKey('original_path')) {
      context.handle(_originalPathMeta, originalPath.isAcceptableOrUnknown(data['original_path']!, _originalPathMeta));
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta, mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('service_id')) {
      context.handle(_serviceIdMeta, serviceId.isAcceptableOrUnknown(data['service_id']!, _serviceIdMeta));
    }
    if (data.containsKey('doc_type')) {
      context.handle(_docTypeMeta, docType.isAcceptableOrUnknown(data['doc_type']!, _docTypeMeta));
    }
    if (data.containsKey('content_hash')) {
      context.handle(_contentHashMeta, contentHash.isAcceptableOrUnknown(data['content_hash']!, _contentHashMeta));
    }
    if (data.containsKey('expires_on')) {
      context.handle(_expiresOnMeta, expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta));
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(_lastOpenedAtMeta, lastOpenedAt.isAcceptableOrUnknown(data['last_opened_at']!, _lastOpenedAtMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      displayName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      storedPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}stored_path'])!,
      originalPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}original_path']),
      mimeType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mime_type'])!,
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      serviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}service_id']),
      docType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}doc_type'])!,
      contentHash: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}content_hash']),
      expiresOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}expires_on']),
      lastOpenedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_opened_at']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      version: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class DocumentRow extends DataClass implements Insertable<DocumentRow> {
  final String id;
  final String displayName;

  /// Path relative to the managed files folder, so the data directory can be
  /// moved or restored from backup without rewriting rows.
  final String storedPath;
  final String? originalPath;
  final String mimeType;
  final int sizeBytes;

  /// How the file entered the app: picker, drop, scanner.
  final String source;
  final DateTime createdAt;

  /// The customer's folder (documents stay, unfiled, if the customer goes).
  final String? customerId;

  /// The service it is for (PAN card, ration card…).
  final String? serviceId;

  /// DocType.name: aadhaar, pan, photo, signature, certificate…
  final String docType;

  /// SHA-256 of the current file, to find duplicates.
  final String? contentHash;

  /// When the document stops being valid (certificates, licences).
  final DateTime? expiresOn;
  final DateTime? lastOpenedAt;
  final String note;

  /// Current version number (1 for a new document).
  final int version;
  const DocumentRow({
    required this.id,
    required this.displayName,
    required this.storedPath,
    this.originalPath,
    required this.mimeType,
    required this.sizeBytes,
    required this.source,
    required this.createdAt,
    this.customerId,
    this.serviceId,
    required this.docType,
    this.contentHash,
    this.expiresOn,
    this.lastOpenedAt,
    required this.note,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['stored_path'] = Variable<String>(storedPath);
    if (!nullToAbsent || originalPath != null) {
      map['original_path'] = Variable<String>(originalPath);
    }
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || serviceId != null) {
      map['service_id'] = Variable<String>(serviceId);
    }
    map['doc_type'] = Variable<String>(docType);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<DateTime>(expiresOn);
    }
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['note'] = Variable<String>(note);
    map['version'] = Variable<int>(version);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      displayName: Value(displayName),
      storedPath: Value(storedPath),
      originalPath: originalPath == null && nullToAbsent ? const Value.absent() : Value(originalPath),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      source: Value(source),
      createdAt: Value(createdAt),
      customerId: customerId == null && nullToAbsent ? const Value.absent() : Value(customerId),
      serviceId: serviceId == null && nullToAbsent ? const Value.absent() : Value(serviceId),
      docType: Value(docType),
      contentHash: contentHash == null && nullToAbsent ? const Value.absent() : Value(contentHash),
      expiresOn: expiresOn == null && nullToAbsent ? const Value.absent() : Value(expiresOn),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent ? const Value.absent() : Value(lastOpenedAt),
      note: Value(note),
      version: Value(version),
    );
  }

  factory DocumentRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      storedPath: serializer.fromJson<String>(json['storedPath']),
      originalPath: serializer.fromJson<String?>(json['originalPath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      serviceId: serializer.fromJson<String?>(json['serviceId']),
      docType: serializer.fromJson<String>(json['docType']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      expiresOn: serializer.fromJson<DateTime?>(json['expiresOn']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      note: serializer.fromJson<String>(json['note']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'storedPath': serializer.toJson<String>(storedPath),
      'originalPath': serializer.toJson<String?>(originalPath),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'customerId': serializer.toJson<String?>(customerId),
      'serviceId': serializer.toJson<String?>(serviceId),
      'docType': serializer.toJson<String>(docType),
      'contentHash': serializer.toJson<String?>(contentHash),
      'expiresOn': serializer.toJson<DateTime?>(expiresOn),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'note': serializer.toJson<String>(note),
      'version': serializer.toJson<int>(version),
    };
  }

  DocumentRow copyWith({
    String? id,
    String? displayName,
    String? storedPath,
    Value<String?> originalPath = const Value.absent(),
    String? mimeType,
    int? sizeBytes,
    String? source,
    DateTime? createdAt,
    Value<String?> customerId = const Value.absent(),
    Value<String?> serviceId = const Value.absent(),
    String? docType,
    Value<String?> contentHash = const Value.absent(),
    Value<DateTime?> expiresOn = const Value.absent(),
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    String? note,
    int? version,
  }) => DocumentRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    storedPath: storedPath ?? this.storedPath,
    originalPath: originalPath.present ? originalPath.value : this.originalPath,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
    customerId: customerId.present ? customerId.value : this.customerId,
    serviceId: serviceId.present ? serviceId.value : this.serviceId,
    docType: docType ?? this.docType,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    note: note ?? this.note,
    version: version ?? this.version,
  );
  DocumentRow copyWithCompanion(DocumentsCompanion data) {
    return DocumentRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present ? data.displayName.value : this.displayName,
      storedPath: data.storedPath.present ? data.storedPath.value : this.storedPath,
      originalPath: data.originalPath.present ? data.originalPath.value : this.originalPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      serviceId: data.serviceId.present ? data.serviceId.value : this.serviceId,
      docType: data.docType.present ? data.docType.value : this.docType,
      contentHash: data.contentHash.present ? data.contentHash.value : this.contentHash,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      lastOpenedAt: data.lastOpenedAt.present ? data.lastOpenedAt.value : this.lastOpenedAt,
      note: data.note.present ? data.note.value : this.note,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('storedPath: $storedPath, ')
          ..write('originalPath: $originalPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('customerId: $customerId, ')
          ..write('serviceId: $serviceId, ')
          ..write('docType: $docType, ')
          ..write('contentHash: $contentHash, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('note: $note, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    storedPath,
    originalPath,
    mimeType,
    sizeBytes,
    source,
    createdAt,
    customerId,
    serviceId,
    docType,
    contentHash,
    expiresOn,
    lastOpenedAt,
    note,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.storedPath == this.storedPath &&
          other.originalPath == this.originalPath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.customerId == this.customerId &&
          other.serviceId == this.serviceId &&
          other.docType == this.docType &&
          other.contentHash == this.contentHash &&
          other.expiresOn == this.expiresOn &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.note == this.note &&
          other.version == this.version);
}

class DocumentsCompanion extends UpdateCompanion<DocumentRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> storedPath;
  final Value<String?> originalPath;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String> source;
  final Value<DateTime> createdAt;
  final Value<String?> customerId;
  final Value<String?> serviceId;
  final Value<String> docType;
  final Value<String?> contentHash;
  final Value<DateTime?> expiresOn;
  final Value<DateTime?> lastOpenedAt;
  final Value<String> note;
  final Value<int> version;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.storedPath = const Value.absent(),
    this.originalPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.customerId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.docType = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String displayName,
    required String storedPath,
    this.originalPath = const Value.absent(),
    required String mimeType,
    required int sizeBytes,
    required String source,
    required DateTime createdAt,
    this.customerId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.docType = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       storedPath = Value(storedPath),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<DocumentRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? storedPath,
    Expression<String>? originalPath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<String>? customerId,
    Expression<String>? serviceId,
    Expression<String>? docType,
    Expression<String>? contentHash,
    Expression<DateTime>? expiresOn,
    Expression<DateTime>? lastOpenedAt,
    Expression<String>? note,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (storedPath != null) 'stored_path': storedPath,
      if (originalPath != null) 'original_path': originalPath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (customerId != null) 'customer_id': customerId,
      if (serviceId != null) 'service_id': serviceId,
      if (docType != null) 'doc_type': docType,
      if (contentHash != null) 'content_hash': contentHash,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (note != null) 'note': note,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? storedPath,
    Value<String?>? originalPath,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String>? source,
    Value<DateTime>? createdAt,
    Value<String?>? customerId,
    Value<String?>? serviceId,
    Value<String>? docType,
    Value<String?>? contentHash,
    Value<DateTime?>? expiresOn,
    Value<DateTime?>? lastOpenedAt,
    Value<String>? note,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      storedPath: storedPath ?? this.storedPath,
      originalPath: originalPath ?? this.originalPath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      customerId: customerId ?? this.customerId,
      serviceId: serviceId ?? this.serviceId,
      docType: docType ?? this.docType,
      contentHash: contentHash ?? this.contentHash,
      expiresOn: expiresOn ?? this.expiresOn,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      note: note ?? this.note,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (storedPath.present) {
      map['stored_path'] = Variable<String>(storedPath.value);
    }
    if (originalPath.present) {
      map['original_path'] = Variable<String>(originalPath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (serviceId.present) {
      map['service_id'] = Variable<String>(serviceId.value);
    }
    if (docType.present) {
      map['doc_type'] = Variable<String>(docType.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<DateTime>(expiresOn.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('storedPath: $storedPath, ')
          ..write('originalPath: $originalPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('customerId: $customerId, ')
          ..write('serviceId: $serviceId, ')
          ..write('docType: $docType, ')
          ..write('contentHash: $contentHash, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('note: $note, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImagePresetsTable extends ImagePresets with TableInfo<$ImagePresetsTable, ImagePresetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImagePresetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portalMeta = const VerificationMeta('portal');
  @override
  late final GeneratedColumn<String> portal = GeneratedColumn<String>(
    'portal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta('builtIn');
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("built_in" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, portal, name, payload, builtIn, sortOrder, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'image_presets';
  @override
  VerificationContext validateIntegrity(Insertable<ImagePresetRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('portal')) {
      context.handle(_portalMeta, portal.isAcceptableOrUnknown(data['portal']!, _portalMeta));
    } else if (isInserting) {
      context.missing(_portalMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('built_in')) {
      context.handle(_builtInMeta, builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImagePresetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImagePresetRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      portal: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}portal'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      builtIn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}built_in'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ImagePresetsTable createAlias(String alias) {
    return $ImagePresetsTable(attachedDatabase, alias);
  }
}

class ImagePresetRow extends DataClass implements Insertable<ImagePresetRow> {
  final String id;
  final String portal;
  final String name;
  final String payload;
  final bool builtIn;
  final int sortOrder;
  final DateTime updatedAt;
  const ImagePresetRow({
    required this.id,
    required this.portal,
    required this.name,
    required this.payload,
    required this.builtIn,
    required this.sortOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['portal'] = Variable<String>(portal);
    map['name'] = Variable<String>(name);
    map['payload'] = Variable<String>(payload);
    map['built_in'] = Variable<bool>(builtIn);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ImagePresetsCompanion toCompanion(bool nullToAbsent) {
    return ImagePresetsCompanion(
      id: Value(id),
      portal: Value(portal),
      name: Value(name),
      payload: Value(payload),
      builtIn: Value(builtIn),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory ImagePresetRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImagePresetRow(
      id: serializer.fromJson<String>(json['id']),
      portal: serializer.fromJson<String>(json['portal']),
      name: serializer.fromJson<String>(json['name']),
      payload: serializer.fromJson<String>(json['payload']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'portal': serializer.toJson<String>(portal),
      'name': serializer.toJson<String>(name),
      'payload': serializer.toJson<String>(payload),
      'builtIn': serializer.toJson<bool>(builtIn),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ImagePresetRow copyWith({
    String? id,
    String? portal,
    String? name,
    String? payload,
    bool? builtIn,
    int? sortOrder,
    DateTime? updatedAt,
  }) => ImagePresetRow(
    id: id ?? this.id,
    portal: portal ?? this.portal,
    name: name ?? this.name,
    payload: payload ?? this.payload,
    builtIn: builtIn ?? this.builtIn,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ImagePresetRow copyWithCompanion(ImagePresetsCompanion data) {
    return ImagePresetRow(
      id: data.id.present ? data.id.value : this.id,
      portal: data.portal.present ? data.portal.value : this.portal,
      name: data.name.present ? data.name.value : this.name,
      payload: data.payload.present ? data.payload.value : this.payload,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImagePresetRow(')
          ..write('id: $id, ')
          ..write('portal: $portal, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('builtIn: $builtIn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, portal, name, payload, builtIn, sortOrder, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImagePresetRow &&
          other.id == this.id &&
          other.portal == this.portal &&
          other.name == this.name &&
          other.payload == this.payload &&
          other.builtIn == this.builtIn &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt);
}

class ImagePresetsCompanion extends UpdateCompanion<ImagePresetRow> {
  final Value<String> id;
  final Value<String> portal;
  final Value<String> name;
  final Value<String> payload;
  final Value<bool> builtIn;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ImagePresetsCompanion({
    this.id = const Value.absent(),
    this.portal = const Value.absent(),
    this.name = const Value.absent(),
    this.payload = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImagePresetsCompanion.insert({
    required String id,
    required String portal,
    required String name,
    required String payload,
    this.builtIn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       portal = Value(portal),
       name = Value(name),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<ImagePresetRow> custom({
    Expression<String>? id,
    Expression<String>? portal,
    Expression<String>? name,
    Expression<String>? payload,
    Expression<bool>? builtIn,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (portal != null) 'portal': portal,
      if (name != null) 'name': name,
      if (payload != null) 'payload': payload,
      if (builtIn != null) 'built_in': builtIn,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImagePresetsCompanion copyWith({
    Value<String>? id,
    Value<String>? portal,
    Value<String>? name,
    Value<String>? payload,
    Value<bool>? builtIn,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ImagePresetsCompanion(
      id: id ?? this.id,
      portal: portal ?? this.portal,
      name: name ?? this.name,
      payload: payload ?? this.payload,
      builtIn: builtIn ?? this.builtIn,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (portal.present) {
      map['portal'] = Variable<String>(portal.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImagePresetsCompanion(')
          ..write('id: $id, ')
          ..write('portal: $portal, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('builtIn: $builtIn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardLayoutsTable extends CardLayouts with TableInfo<$CardLayoutsTable, CardLayoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardLayoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, payload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_layouts';
  @override
  VerificationContext validateIntegrity(Insertable<CardLayoutRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardLayoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardLayoutRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CardLayoutsTable createAlias(String alias) {
    return $CardLayoutsTable(attachedDatabase, alias);
  }
}

class CardLayoutRow extends DataClass implements Insertable<CardLayoutRow> {
  final String id;
  final String name;
  final String payload;
  final DateTime updatedAt;
  const CardLayoutRow({required this.id, required this.name, required this.payload, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CardLayoutsCompanion toCompanion(bool nullToAbsent) {
    return CardLayoutsCompanion(id: Value(id), name: Value(name), payload: Value(payload), updatedAt: Value(updatedAt));
  }

  factory CardLayoutRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardLayoutRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CardLayoutRow copyWith({String? id, String? name, String? payload, DateTime? updatedAt}) => CardLayoutRow(
    id: id ?? this.id,
    name: name ?? this.name,
    payload: payload ?? this.payload,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CardLayoutRow copyWithCompanion(CardLayoutsCompanion data) {
    return CardLayoutRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardLayoutRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, payload, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardLayoutRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt);
}

class CardLayoutsCompanion extends UpdateCompanion<CardLayoutRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> payload;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CardLayoutsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardLayoutsCompanion.insert({
    required String id,
    required String name,
    required String payload,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<CardLayoutRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? payload,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardLayoutsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? payload,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CardLayoutsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardLayoutsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintCalibrationsTable extends PrintCalibrations with TableInfo<$PrintCalibrationsTable, PrintCalibrationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintCalibrationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'print_calibrations';
  @override
  VerificationContext validateIntegrity(Insertable<PrintCalibrationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrintCalibrationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrintCalibrationRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PrintCalibrationsTable createAlias(String alias) {
    return $PrintCalibrationsTable(attachedDatabase, alias);
  }
}

class PrintCalibrationRow extends DataClass implements Insertable<PrintCalibrationRow> {
  final String id;
  final String payload;
  final DateTime updatedAt;
  const PrintCalibrationRow({required this.id, required this.payload, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrintCalibrationsCompanion toCompanion(bool nullToAbsent) {
    return PrintCalibrationsCompanion(id: Value(id), payload: Value(payload), updatedAt: Value(updatedAt));
  }

  factory PrintCalibrationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrintCalibrationRow(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrintCalibrationRow copyWith({String? id, String? payload, DateTime? updatedAt}) =>
      PrintCalibrationRow(id: id ?? this.id, payload: payload ?? this.payload, updatedAt: updatedAt ?? this.updatedAt);
  PrintCalibrationRow copyWithCompanion(PrintCalibrationsCompanion data) {
    return PrintCalibrationRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrintCalibrationRow(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrintCalibrationRow &&
          other.id == this.id &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt);
}

class PrintCalibrationsCompanion extends UpdateCompanion<PrintCalibrationRow> {
  final Value<String> id;
  final Value<String> payload;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PrintCalibrationsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrintCalibrationsCompanion.insert({
    required String id,
    required String payload,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<PrintCalibrationRow> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrintCalibrationsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PrintCalibrationsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintCalibrationsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FormTemplatesTable extends FormTemplates with TableInfo<$FormTemplatesTable, FormTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FormTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, payload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'form_templates';
  @override
  VerificationContext validateIntegrity(Insertable<FormTemplateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FormTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FormTemplateRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $FormTemplatesTable createAlias(String alias) {
    return $FormTemplatesTable(attachedDatabase, alias);
  }
}

class FormTemplateRow extends DataClass implements Insertable<FormTemplateRow> {
  final String id;
  final String name;
  final String payload;
  final DateTime updatedAt;
  const FormTemplateRow({required this.id, required this.name, required this.payload, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FormTemplatesCompanion toCompanion(bool nullToAbsent) {
    return FormTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      payload: Value(payload),
      updatedAt: Value(updatedAt),
    );
  }

  factory FormTemplateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FormTemplateRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FormTemplateRow copyWith({String? id, String? name, String? payload, DateTime? updatedAt}) => FormTemplateRow(
    id: id ?? this.id,
    name: name ?? this.name,
    payload: payload ?? this.payload,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FormTemplateRow copyWithCompanion(FormTemplatesCompanion data) {
    return FormTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FormTemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, payload, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FormTemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt);
}

class FormTemplatesCompanion extends UpdateCompanion<FormTemplateRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> payload;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FormTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FormTemplatesCompanion.insert({
    required String id,
    required String name,
    required String payload,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<FormTemplateRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? payload,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FormTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? payload,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FormTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FormTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerApplicationsTable extends CustomerApplications
    with TableInfo<$CustomerApplicationsTable, ApplicationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedOnMeta = const VerificationMeta('submittedOn');
  @override
  late final GeneratedColumn<DateTime> submittedOn = GeneratedColumn<DateTime>(
    'submitted_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedOnMeta = const VerificationMeta('expectedOn');
  @override
  late final GeneratedColumn<DateTime> expectedOn = GeneratedColumn<DateTime>(
    'expected_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedOnMeta = const VerificationMeta('closedOn');
  @override
  late final GeneratedColumn<DateTime> closedOn = GeneratedColumn<DateTime>(
    'closed_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceChargePaiseMeta = const VerificationMeta('serviceChargePaise');
  @override
  late final GeneratedColumn<int> serviceChargePaise = GeneratedColumn<int>(
    'service_charge_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(serviceChargePaise).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _governmentFeePaiseMeta = const VerificationMeta('governmentFeePaise');
  @override
  late final GeneratedColumn<int> governmentFeePaise = GeneratedColumn<int>(
    'government_fee_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(governmentFeePaise).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nonce,
    cipherText,
    customerId,
    status,
    submittedOn,
    expectedOn,
    closedOn,
    serviceChargePaise,
    governmentFeePaise,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_applications';
  @override
  VerificationContext validateIntegrity(Insertable<ApplicationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('submitted_on')) {
      context.handle(_submittedOnMeta, submittedOn.isAcceptableOrUnknown(data['submitted_on']!, _submittedOnMeta));
    }
    if (data.containsKey('expected_on')) {
      context.handle(_expectedOnMeta, expectedOn.isAcceptableOrUnknown(data['expected_on']!, _expectedOnMeta));
    }
    if (data.containsKey('closed_on')) {
      context.handle(_closedOnMeta, closedOn.isAcceptableOrUnknown(data['closed_on']!, _closedOnMeta));
    }
    if (data.containsKey('service_charge_paise')) {
      context.handle(
        _serviceChargePaiseMeta,
        serviceChargePaise.isAcceptableOrUnknown(data['service_charge_paise']!, _serviceChargePaiseMeta),
      );
    }
    if (data.containsKey('government_fee_paise')) {
      context.handle(
        _governmentFeePaiseMeta,
        governmentFeePaise.isAcceptableOrUnknown(data['government_fee_paise']!, _governmentFeePaiseMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ApplicationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ApplicationRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      submittedOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}submitted_on']),
      expectedOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}expected_on']),
      closedOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}closed_on']),
      serviceChargePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_charge_paise'],
      )!,
      governmentFeePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}government_fee_paise'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CustomerApplicationsTable createAlias(String alias) {
    return $CustomerApplicationsTable(attachedDatabase, alias);
  }
}

class ApplicationRow extends DataClass implements Insertable<ApplicationRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final String customerId;

  /// ApplicationStatus.name. Authoritative over the copy in the payload.
  final String status;
  final DateTime? submittedOn;

  /// Expected delivery date (v6). Past it while still active = overdue.
  final DateTime? expectedOn;

  /// When the application reached a final or completed status (v6).
  final DateTime? closedOn;

  /// Service charge and government fee in paise (v6).
  final int serviceChargePaise;
  final int governmentFeePaise;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ApplicationRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    required this.customerId,
    required this.status,
    this.submittedOn,
    this.expectedOn,
    this.closedOn,
    required this.serviceChargePaise,
    required this.governmentFeePaise,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    map['customer_id'] = Variable<String>(customerId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || submittedOn != null) {
      map['submitted_on'] = Variable<DateTime>(submittedOn);
    }
    if (!nullToAbsent || expectedOn != null) {
      map['expected_on'] = Variable<DateTime>(expectedOn);
    }
    if (!nullToAbsent || closedOn != null) {
      map['closed_on'] = Variable<DateTime>(closedOn);
    }
    map['service_charge_paise'] = Variable<int>(serviceChargePaise);
    map['government_fee_paise'] = Variable<int>(governmentFeePaise);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomerApplicationsCompanion toCompanion(bool nullToAbsent) {
    return CustomerApplicationsCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: Value(customerId),
      status: Value(status),
      submittedOn: submittedOn == null && nullToAbsent ? const Value.absent() : Value(submittedOn),
      expectedOn: expectedOn == null && nullToAbsent ? const Value.absent() : Value(expectedOn),
      closedOn: closedOn == null && nullToAbsent ? const Value.absent() : Value(closedOn),
      serviceChargePaise: Value(serviceChargePaise),
      governmentFeePaise: Value(governmentFeePaise),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ApplicationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ApplicationRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String>(json['customerId']),
      status: serializer.fromJson<String>(json['status']),
      submittedOn: serializer.fromJson<DateTime?>(json['submittedOn']),
      expectedOn: serializer.fromJson<DateTime?>(json['expectedOn']),
      closedOn: serializer.fromJson<DateTime?>(json['closedOn']),
      serviceChargePaise: serializer.fromJson<int>(json['serviceChargePaise']),
      governmentFeePaise: serializer.fromJson<int>(json['governmentFeePaise']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String>(customerId),
      'status': serializer.toJson<String>(status),
      'submittedOn': serializer.toJson<DateTime?>(submittedOn),
      'expectedOn': serializer.toJson<DateTime?>(expectedOn),
      'closedOn': serializer.toJson<DateTime?>(closedOn),
      'serviceChargePaise': serializer.toJson<int>(serviceChargePaise),
      'governmentFeePaise': serializer.toJson<int>(governmentFeePaise),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ApplicationRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    String? customerId,
    String? status,
    Value<DateTime?> submittedOn = const Value.absent(),
    Value<DateTime?> expectedOn = const Value.absent(),
    Value<DateTime?> closedOn = const Value.absent(),
    int? serviceChargePaise,
    int? governmentFeePaise,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ApplicationRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId ?? this.customerId,
    status: status ?? this.status,
    submittedOn: submittedOn.present ? submittedOn.value : this.submittedOn,
    expectedOn: expectedOn.present ? expectedOn.value : this.expectedOn,
    closedOn: closedOn.present ? closedOn.value : this.closedOn,
    serviceChargePaise: serviceChargePaise ?? this.serviceChargePaise,
    governmentFeePaise: governmentFeePaise ?? this.governmentFeePaise,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ApplicationRow copyWithCompanion(CustomerApplicationsCompanion data) {
    return ApplicationRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      status: data.status.present ? data.status.value : this.status,
      submittedOn: data.submittedOn.present ? data.submittedOn.value : this.submittedOn,
      expectedOn: data.expectedOn.present ? data.expectedOn.value : this.expectedOn,
      closedOn: data.closedOn.present ? data.closedOn.value : this.closedOn,
      serviceChargePaise: data.serviceChargePaise.present ? data.serviceChargePaise.value : this.serviceChargePaise,
      governmentFeePaise: data.governmentFeePaise.present ? data.governmentFeePaise.value : this.governmentFeePaise,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ApplicationRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('submittedOn: $submittedOn, ')
          ..write('expectedOn: $expectedOn, ')
          ..write('closedOn: $closedOn, ')
          ..write('serviceChargePaise: $serviceChargePaise, ')
          ..write('governmentFeePaise: $governmentFeePaise, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    customerId,
    status,
    submittedOn,
    expectedOn,
    closedOn,
    serviceChargePaise,
    governmentFeePaise,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ApplicationRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.status == this.status &&
          other.submittedOn == this.submittedOn &&
          other.expectedOn == this.expectedOn &&
          other.closedOn == this.closedOn &&
          other.serviceChargePaise == this.serviceChargePaise &&
          other.governmentFeePaise == this.governmentFeePaise &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomerApplicationsCompanion extends UpdateCompanion<ApplicationRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String> customerId;
  final Value<String> status;
  final Value<DateTime?> submittedOn;
  final Value<DateTime?> expectedOn;
  final Value<DateTime?> closedOn;
  final Value<int> serviceChargePaise;
  final Value<int> governmentFeePaise;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomerApplicationsCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.status = const Value.absent(),
    this.submittedOn = const Value.absent(),
    this.expectedOn = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.serviceChargePaise = const Value.absent(),
    this.governmentFeePaise = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerApplicationsCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    required String customerId,
    required String status,
    this.submittedOn = const Value.absent(),
    this.expectedOn = const Value.absent(),
    this.closedOn = const Value.absent(),
    this.serviceChargePaise = const Value.absent(),
    this.governmentFeePaise = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       customerId = Value(customerId),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ApplicationRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<String>? status,
    Expression<DateTime>? submittedOn,
    Expression<DateTime>? expectedOn,
    Expression<DateTime>? closedOn,
    Expression<int>? serviceChargePaise,
    Expression<int>? governmentFeePaise,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (status != null) 'status': status,
      if (submittedOn != null) 'submitted_on': submittedOn,
      if (expectedOn != null) 'expected_on': expectedOn,
      if (closedOn != null) 'closed_on': closedOn,
      if (serviceChargePaise != null) 'service_charge_paise': serviceChargePaise,
      if (governmentFeePaise != null) 'government_fee_paise': governmentFeePaise,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerApplicationsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String>? customerId,
    Value<String>? status,
    Value<DateTime?>? submittedOn,
    Value<DateTime?>? expectedOn,
    Value<DateTime?>? closedOn,
    Value<int>? serviceChargePaise,
    Value<int>? governmentFeePaise,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomerApplicationsCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      submittedOn: submittedOn ?? this.submittedOn,
      expectedOn: expectedOn ?? this.expectedOn,
      closedOn: closedOn ?? this.closedOn,
      serviceChargePaise: serviceChargePaise ?? this.serviceChargePaise,
      governmentFeePaise: governmentFeePaise ?? this.governmentFeePaise,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (submittedOn.present) {
      map['submitted_on'] = Variable<DateTime>(submittedOn.value);
    }
    if (expectedOn.present) {
      map['expected_on'] = Variable<DateTime>(expectedOn.value);
    }
    if (closedOn.present) {
      map['closed_on'] = Variable<DateTime>(closedOn.value);
    }
    if (serviceChargePaise.present) {
      map['service_charge_paise'] = Variable<int>(serviceChargePaise.value);
    }
    if (governmentFeePaise.present) {
      map['government_fee_paise'] = Variable<int>(governmentFeePaise.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('status: $status, ')
          ..write('submittedOn: $submittedOn, ')
          ..write('expectedOn: $expectedOn, ')
          ..write('closedOn: $closedOn, ')
          ..write('serviceChargePaise: $serviceChargePaise, ')
          ..write('governmentFeePaise: $governmentFeePaise, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerBillsTable extends CustomerBills with TableInfo<$CustomerBillsTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerBillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta('applicationId');
  @override
  late final GeneratedColumn<String> applicationId = GeneratedColumn<String>(
    'application_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_applications (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _totalPaiseMeta = const VerificationMeta('totalPaise');
  @override
  late final GeneratedColumn<int> totalPaise = GeneratedColumn<int>(
    'total_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(totalPaise).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servicePaiseMeta = const VerificationMeta('servicePaise');
  @override
  late final GeneratedColumn<int> servicePaise = GeneratedColumn<int>(
    'service_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountPaiseMeta = const VerificationMeta('discountPaise');
  @override
  late final GeneratedColumn<int> discountPaise = GeneratedColumn<int>(
    'discount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _govtFeePaiseMeta = const VerificationMeta('govtFeePaise');
  @override
  late final GeneratedColumn<int> govtFeePaise = GeneratedColumn<int>(
    'govt_fee_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _splitKnownMeta = const VerificationMeta('splitKnown');
  @override
  late final GeneratedColumn<bool> splitKnown = GeneratedColumn<bool>(
    'split_known',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("split_known" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _billedOnMeta = const VerificationMeta('billedOn');
  @override
  late final GeneratedColumn<DateTime> billedOn = GeneratedColumn<DateTime>(
    'billed_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nonce,
    cipherText,
    customerId,
    applicationId,
    number,
    totalPaise,
    servicePaise,
    discountPaise,
    govtFeePaise,
    splitKnown,
    billedOn,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_bills';
  @override
  VerificationContext validateIntegrity(Insertable<BillRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(data['application_id']!, _applicationIdMeta),
      );
    }
    if (data.containsKey('number')) {
      context.handle(_numberMeta, number.isAcceptableOrUnknown(data['number']!, _numberMeta));
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('total_paise')) {
      context.handle(_totalPaiseMeta, totalPaise.isAcceptableOrUnknown(data['total_paise']!, _totalPaiseMeta));
    } else if (isInserting) {
      context.missing(_totalPaiseMeta);
    }
    if (data.containsKey('service_paise')) {
      context.handle(_servicePaiseMeta, servicePaise.isAcceptableOrUnknown(data['service_paise']!, _servicePaiseMeta));
    }
    if (data.containsKey('discount_paise')) {
      context.handle(
        _discountPaiseMeta,
        discountPaise.isAcceptableOrUnknown(data['discount_paise']!, _discountPaiseMeta),
      );
    }
    if (data.containsKey('govt_fee_paise')) {
      context.handle(_govtFeePaiseMeta, govtFeePaise.isAcceptableOrUnknown(data['govt_fee_paise']!, _govtFeePaiseMeta));
    }
    if (data.containsKey('split_known')) {
      context.handle(_splitKnownMeta, splitKnown.isAcceptableOrUnknown(data['split_known']!, _splitKnownMeta));
    }
    if (data.containsKey('billed_on')) {
      context.handle(_billedOnMeta, billedOn.isAcceptableOrUnknown(data['billed_on']!, _billedOnMeta));
    } else if (isInserting) {
      context.missing(_billedOnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      applicationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}application_id']),
      number: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}number'])!,
      totalPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}total_paise'])!,
      servicePaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}service_paise'])!,
      discountPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}discount_paise'])!,
      govtFeePaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}govt_fee_paise'])!,
      splitKnown: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}split_known'])!,
      billedOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}billed_on'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CustomerBillsTable createAlias(String alias) {
    return $CustomerBillsTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;

  /// Null for walk-in bills, and after the customer is deleted: bills stay
  /// in the accounts without the name (v8).
  final String? customerId;
  final String? applicationId;

  /// Sequential bill number shown to the customer (the receipt number).
  final int number;

  /// What the customer pays: service lines − discount + government fees.
  final int totalPaise;

  /// The centre's own charges before discount (revenue) (v8).
  final int servicePaise;
  final int discountPaise;

  /// Government fees collected on behalf of the department: passed on, not
  /// revenue (v8).
  final int govtFeePaise;

  /// Whether the split above (and bill_lines) has been filled in. Bills from
  /// before v8 are split once customer data is unlocked.
  final bool splitKnown;
  final DateTime billedOn;
  final DateTime createdAt;
  const BillRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    this.customerId,
    this.applicationId,
    required this.number,
    required this.totalPaise,
    required this.servicePaise,
    required this.discountPaise,
    required this.govtFeePaise,
    required this.splitKnown,
    required this.billedOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || applicationId != null) {
      map['application_id'] = Variable<String>(applicationId);
    }
    map['number'] = Variable<int>(number);
    map['total_paise'] = Variable<int>(totalPaise);
    map['service_paise'] = Variable<int>(servicePaise);
    map['discount_paise'] = Variable<int>(discountPaise);
    map['govt_fee_paise'] = Variable<int>(govtFeePaise);
    map['split_known'] = Variable<bool>(splitKnown);
    map['billed_on'] = Variable<DateTime>(billedOn);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomerBillsCompanion toCompanion(bool nullToAbsent) {
    return CustomerBillsCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: customerId == null && nullToAbsent ? const Value.absent() : Value(customerId),
      applicationId: applicationId == null && nullToAbsent ? const Value.absent() : Value(applicationId),
      number: Value(number),
      totalPaise: Value(totalPaise),
      servicePaise: Value(servicePaise),
      discountPaise: Value(discountPaise),
      govtFeePaise: Value(govtFeePaise),
      splitKnown: Value(splitKnown),
      billedOn: Value(billedOn),
      createdAt: Value(createdAt),
    );
  }

  factory BillRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      applicationId: serializer.fromJson<String?>(json['applicationId']),
      number: serializer.fromJson<int>(json['number']),
      totalPaise: serializer.fromJson<int>(json['totalPaise']),
      servicePaise: serializer.fromJson<int>(json['servicePaise']),
      discountPaise: serializer.fromJson<int>(json['discountPaise']),
      govtFeePaise: serializer.fromJson<int>(json['govtFeePaise']),
      splitKnown: serializer.fromJson<bool>(json['splitKnown']),
      billedOn: serializer.fromJson<DateTime>(json['billedOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String?>(customerId),
      'applicationId': serializer.toJson<String?>(applicationId),
      'number': serializer.toJson<int>(number),
      'totalPaise': serializer.toJson<int>(totalPaise),
      'servicePaise': serializer.toJson<int>(servicePaise),
      'discountPaise': serializer.toJson<int>(discountPaise),
      'govtFeePaise': serializer.toJson<int>(govtFeePaise),
      'splitKnown': serializer.toJson<bool>(splitKnown),
      'billedOn': serializer.toJson<DateTime>(billedOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BillRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    Value<String?> customerId = const Value.absent(),
    Value<String?> applicationId = const Value.absent(),
    int? number,
    int? totalPaise,
    int? servicePaise,
    int? discountPaise,
    int? govtFeePaise,
    bool? splitKnown,
    DateTime? billedOn,
    DateTime? createdAt,
  }) => BillRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId.present ? customerId.value : this.customerId,
    applicationId: applicationId.present ? applicationId.value : this.applicationId,
    number: number ?? this.number,
    totalPaise: totalPaise ?? this.totalPaise,
    servicePaise: servicePaise ?? this.servicePaise,
    discountPaise: discountPaise ?? this.discountPaise,
    govtFeePaise: govtFeePaise ?? this.govtFeePaise,
    splitKnown: splitKnown ?? this.splitKnown,
    billedOn: billedOn ?? this.billedOn,
    createdAt: createdAt ?? this.createdAt,
  );
  BillRow copyWithCompanion(CustomerBillsCompanion data) {
    return BillRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      applicationId: data.applicationId.present ? data.applicationId.value : this.applicationId,
      number: data.number.present ? data.number.value : this.number,
      totalPaise: data.totalPaise.present ? data.totalPaise.value : this.totalPaise,
      servicePaise: data.servicePaise.present ? data.servicePaise.value : this.servicePaise,
      discountPaise: data.discountPaise.present ? data.discountPaise.value : this.discountPaise,
      govtFeePaise: data.govtFeePaise.present ? data.govtFeePaise.value : this.govtFeePaise,
      splitKnown: data.splitKnown.present ? data.splitKnown.value : this.splitKnown,
      billedOn: data.billedOn.present ? data.billedOn.value : this.billedOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('applicationId: $applicationId, ')
          ..write('number: $number, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('servicePaise: $servicePaise, ')
          ..write('discountPaise: $discountPaise, ')
          ..write('govtFeePaise: $govtFeePaise, ')
          ..write('splitKnown: $splitKnown, ')
          ..write('billedOn: $billedOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    customerId,
    applicationId,
    number,
    totalPaise,
    servicePaise,
    discountPaise,
    govtFeePaise,
    splitKnown,
    billedOn,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.applicationId == this.applicationId &&
          other.number == this.number &&
          other.totalPaise == this.totalPaise &&
          other.servicePaise == this.servicePaise &&
          other.discountPaise == this.discountPaise &&
          other.govtFeePaise == this.govtFeePaise &&
          other.splitKnown == this.splitKnown &&
          other.billedOn == this.billedOn &&
          other.createdAt == this.createdAt);
}

class CustomerBillsCompanion extends UpdateCompanion<BillRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String?> customerId;
  final Value<String?> applicationId;
  final Value<int> number;
  final Value<int> totalPaise;
  final Value<int> servicePaise;
  final Value<int> discountPaise;
  final Value<int> govtFeePaise;
  final Value<bool> splitKnown;
  final Value<DateTime> billedOn;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CustomerBillsCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.number = const Value.absent(),
    this.totalPaise = const Value.absent(),
    this.servicePaise = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.govtFeePaise = const Value.absent(),
    this.splitKnown = const Value.absent(),
    this.billedOn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerBillsCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    this.customerId = const Value.absent(),
    this.applicationId = const Value.absent(),
    required int number,
    required int totalPaise,
    this.servicePaise = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.govtFeePaise = const Value.absent(),
    this.splitKnown = const Value.absent(),
    required DateTime billedOn,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       number = Value(number),
       totalPaise = Value(totalPaise),
       billedOn = Value(billedOn),
       createdAt = Value(createdAt);
  static Insertable<BillRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<String>? applicationId,
    Expression<int>? number,
    Expression<int>? totalPaise,
    Expression<int>? servicePaise,
    Expression<int>? discountPaise,
    Expression<int>? govtFeePaise,
    Expression<bool>? splitKnown,
    Expression<DateTime>? billedOn,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (applicationId != null) 'application_id': applicationId,
      if (number != null) 'number': number,
      if (totalPaise != null) 'total_paise': totalPaise,
      if (servicePaise != null) 'service_paise': servicePaise,
      if (discountPaise != null) 'discount_paise': discountPaise,
      if (govtFeePaise != null) 'govt_fee_paise': govtFeePaise,
      if (splitKnown != null) 'split_known': splitKnown,
      if (billedOn != null) 'billed_on': billedOn,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerBillsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String?>? customerId,
    Value<String?>? applicationId,
    Value<int>? number,
    Value<int>? totalPaise,
    Value<int>? servicePaise,
    Value<int>? discountPaise,
    Value<int>? govtFeePaise,
    Value<bool>? splitKnown,
    Value<DateTime>? billedOn,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomerBillsCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      applicationId: applicationId ?? this.applicationId,
      number: number ?? this.number,
      totalPaise: totalPaise ?? this.totalPaise,
      servicePaise: servicePaise ?? this.servicePaise,
      discountPaise: discountPaise ?? this.discountPaise,
      govtFeePaise: govtFeePaise ?? this.govtFeePaise,
      splitKnown: splitKnown ?? this.splitKnown,
      billedOn: billedOn ?? this.billedOn,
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
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<String>(applicationId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (totalPaise.present) {
      map['total_paise'] = Variable<int>(totalPaise.value);
    }
    if (servicePaise.present) {
      map['service_paise'] = Variable<int>(servicePaise.value);
    }
    if (discountPaise.present) {
      map['discount_paise'] = Variable<int>(discountPaise.value);
    }
    if (govtFeePaise.present) {
      map['govt_fee_paise'] = Variable<int>(govtFeePaise.value);
    }
    if (splitKnown.present) {
      map['split_known'] = Variable<bool>(splitKnown.value);
    }
    if (billedOn.present) {
      map['billed_on'] = Variable<DateTime>(billedOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerBillsCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('applicationId: $applicationId, ')
          ..write('number: $number, ')
          ..write('totalPaise: $totalPaise, ')
          ..write('servicePaise: $servicePaise, ')
          ..write('discountPaise: $discountPaise, ')
          ..write('govtFeePaise: $govtFeePaise, ')
          ..write('splitKnown: $splitKnown, ')
          ..write('billedOn: $billedOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerPaymentsTable extends CustomerPayments with TableInfo<$CustomerPaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_bills (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(amountPaise).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta('receivedAt');
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nonce, cipherText, customerId, billId, amountPaise, method, receivedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_payments';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(_billIdMeta, billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta));
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(_amountPaiseMeta, amountPaise.isAcceptableOrUnknown(data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta, method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(_receivedAtMeta, receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta));
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      billId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}bill_id'])!,
      amountPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      method: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      receivedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}received_at'])!,
    );
  }

  @override
  $CustomerPaymentsTable createAlias(String alias) {
    return $CustomerPaymentsTable(attachedDatabase, alias);
  }
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final String? customerId;
  final String billId;
  final int amountPaise;

  /// PaymentMethod.name.
  final String method;
  final DateTime receivedAt;
  const PaymentRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    this.customerId,
    required this.billId,
    required this.amountPaise,
    required this.method,
    required this.receivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['bill_id'] = Variable<String>(billId);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['method'] = Variable<String>(method);
    map['received_at'] = Variable<DateTime>(receivedAt);
    return map;
  }

  CustomerPaymentsCompanion toCompanion(bool nullToAbsent) {
    return CustomerPaymentsCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: customerId == null && nullToAbsent ? const Value.absent() : Value(customerId),
      billId: Value(billId),
      amountPaise: Value(amountPaise),
      method: Value(method),
      receivedAt: Value(receivedAt),
    );
  }

  factory PaymentRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      billId: serializer.fromJson<String>(json['billId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      method: serializer.fromJson<String>(json['method']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String?>(customerId),
      'billId': serializer.toJson<String>(billId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'method': serializer.toJson<String>(method),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
    };
  }

  PaymentRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    Value<String?> customerId = const Value.absent(),
    String? billId,
    int? amountPaise,
    String? method,
    DateTime? receivedAt,
  }) => PaymentRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId.present ? customerId.value : this.customerId,
    billId: billId ?? this.billId,
    amountPaise: amountPaise ?? this.amountPaise,
    method: method ?? this.method,
    receivedAt: receivedAt ?? this.receivedAt,
  );
  PaymentRow copyWithCompanion(CustomerPaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      billId: data.billId.present ? data.billId.value : this.billId,
      amountPaise: data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      method: data.method.present ? data.method.value : this.method,
      receivedAt: data.receivedAt.present ? data.receivedAt.value : this.receivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('billId: $billId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('receivedAt: $receivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    customerId,
    billId,
    amountPaise,
    method,
    receivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.billId == this.billId &&
          other.amountPaise == this.amountPaise &&
          other.method == this.method &&
          other.receivedAt == this.receivedAt);
}

class CustomerPaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String?> customerId;
  final Value<String> billId;
  final Value<int> amountPaise;
  final Value<String> method;
  final Value<DateTime> receivedAt;
  final Value<int> rowid;
  const CustomerPaymentsCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.billId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.method = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerPaymentsCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    this.customerId = const Value.absent(),
    required String billId,
    required int amountPaise,
    required String method,
    required DateTime receivedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       billId = Value(billId),
       amountPaise = Value(amountPaise),
       method = Value(method),
       receivedAt = Value(receivedAt);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<String>? billId,
    Expression<int>? amountPaise,
    Expression<String>? method,
    Expression<DateTime>? receivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (billId != null) 'bill_id': billId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (method != null) 'method': method,
      if (receivedAt != null) 'received_at': receivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerPaymentsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String?>? customerId,
    Value<String>? billId,
    Value<int>? amountPaise,
    Value<String>? method,
    Value<DateTime>? receivedAt,
    Value<int>? rowid,
  }) {
    return CustomerPaymentsCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      billId: billId ?? this.billId,
      amountPaise: amountPaise ?? this.amountPaise,
      method: method ?? this.method,
      receivedAt: receivedAt ?? this.receivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('billId: $billId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerNotesTable extends CustomerNotes with TableInfo<$CustomerNotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nonce, cipherText, customerId, pinned, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_notes';
  @override
  VerificationContext validateIntegrity(Insertable<NoteRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta, pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      pinned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CustomerNotesTable createAlias(String alias) {
    return $CustomerNotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final String customerId;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  const NoteRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    required this.customerId,
    required this.pinned,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    map['customer_id'] = Variable<String>(customerId);
    map['pinned'] = Variable<bool>(pinned);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomerNotesCompanion toCompanion(bool nullToAbsent) {
    return CustomerNotesCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: Value(customerId),
      pinned: Value(pinned),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String>(json['customerId']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String>(customerId),
      'pinned': serializer.toJson<bool>(pinned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NoteRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    String? customerId,
    bool? pinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => NoteRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId ?? this.customerId,
    pinned: pinned ?? this.pinned,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteRow copyWithCompanion(CustomerNotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    customerId,
    pinned,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.pinned == this.pinned &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomerNotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String> customerId;
  final Value<bool> pinned;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomerNotesCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.pinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerNotesCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    required String customerId,
    this.pinned = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       customerId = Value(customerId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NoteRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<bool>? pinned,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (pinned != null) 'pinned': pinned,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerNotesCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String>? customerId,
    Value<bool>? pinned,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomerNotesCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerNotesCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerFilesTable extends CustomerFiles with TableInfo<$CustomerFilesTable, CustomerFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nonce, cipherText, customerId, kind, sizeBytes, addedAt, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_files';
  @override
  VerificationContext validateIntegrity(Insertable<CustomerFileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta, addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta, expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerFileRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      addedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
      expiresAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at']),
    );
  }

  @override
  $CustomerFilesTable createAlias(String alias) {
    return $CustomerFilesTable(attachedDatabase, alias);
  }
}

class CustomerFileRow extends DataClass implements Insertable<CustomerFileRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final String customerId;

  /// CustomerFileKind.name (image, pdf, other) — for icons without decrypting.
  final String kind;
  final int sizeBytes;
  final DateTime addedAt;

  /// Deleted by cleanup after this time, when set.
  final DateTime? expiresAt;
  const CustomerFileRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    required this.customerId,
    required this.kind,
    required this.sizeBytes,
    required this.addedAt,
    this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    map['customer_id'] = Variable<String>(customerId);
    map['kind'] = Variable<String>(kind);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    return map;
  }

  CustomerFilesCompanion toCompanion(bool nullToAbsent) {
    return CustomerFilesCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: Value(customerId),
      kind: Value(kind),
      sizeBytes: Value(sizeBytes),
      addedAt: Value(addedAt),
      expiresAt: expiresAt == null && nullToAbsent ? const Value.absent() : Value(expiresAt),
    );
  }

  factory CustomerFileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerFileRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String>(json['customerId']),
      kind: serializer.fromJson<String>(json['kind']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String>(customerId),
      'kind': serializer.toJson<String>(kind),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
    };
  }

  CustomerFileRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    String? customerId,
    String? kind,
    int? sizeBytes,
    DateTime? addedAt,
    Value<DateTime?> expiresAt = const Value.absent(),
  }) => CustomerFileRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId ?? this.customerId,
    kind: kind ?? this.kind,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    addedAt: addedAt ?? this.addedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
  );
  CustomerFileRow copyWithCompanion(CustomerFilesCompanion data) {
    return CustomerFileRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerFileRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('addedAt: $addedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    customerId,
    kind,
    sizeBytes,
    addedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerFileRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.kind == this.kind &&
          other.sizeBytes == this.sizeBytes &&
          other.addedAt == this.addedAt &&
          other.expiresAt == this.expiresAt);
}

class CustomerFilesCompanion extends UpdateCompanion<CustomerFileRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String> customerId;
  final Value<String> kind;
  final Value<int> sizeBytes;
  final Value<DateTime> addedAt;
  final Value<DateTime?> expiresAt;
  final Value<int> rowid;
  const CustomerFilesCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerFilesCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    required String customerId,
    required String kind,
    required int sizeBytes,
    required DateTime addedAt,
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       customerId = Value(customerId),
       kind = Value(kind),
       sizeBytes = Value(sizeBytes),
       addedAt = Value(addedAt);
  static Insertable<CustomerFileRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<String>? kind,
    Expression<int>? sizeBytes,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (kind != null) 'kind': kind,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (addedAt != null) 'added_at': addedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerFilesCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String>? customerId,
    Value<String>? kind,
    Value<int>? sizeBytes,
    Value<DateTime>? addedAt,
    Value<DateTime?>? expiresAt,
    Value<int>? rowid,
  }) {
    return CustomerFilesCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      kind: kind ?? this.kind,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      addedAt: addedAt ?? this.addedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerFilesCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('addedAt: $addedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerEventsTable extends CustomerEvents with TableInfo<$CustomerEventsTable, CustomerEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nonce, cipherText, customerId, kind, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_events';
  @override
  VerificationContext validateIntegrity(Insertable<CustomerEventRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    } else if (isInserting) {
      context.missing(_nonceMeta);
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    } else if (isInserting) {
      context.missing(_cipherTextMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerEventRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce'])!,
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $CustomerEventsTable createAlias(String alias) {
    return $CustomerEventsTable(attachedDatabase, alias);
  }
}

class CustomerEventRow extends DataClass implements Insertable<CustomerEventRow> {
  final String id;
  final Uint8List nonce;
  final Uint8List cipherText;
  final String customerId;

  /// CustomerEventKind.name.
  final String kind;
  final DateTime at;
  const CustomerEventRow({
    required this.id,
    required this.nonce,
    required this.cipherText,
    required this.customerId,
    required this.kind,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nonce'] = Variable<Uint8List>(nonce);
    map['cipher_text'] = Variable<Uint8List>(cipherText);
    map['customer_id'] = Variable<String>(customerId);
    map['kind'] = Variable<String>(kind);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  CustomerEventsCompanion toCompanion(bool nullToAbsent) {
    return CustomerEventsCompanion(
      id: Value(id),
      nonce: Value(nonce),
      cipherText: Value(cipherText),
      customerId: Value(customerId),
      kind: Value(kind),
      at: Value(at),
    );
  }

  factory CustomerEventRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerEventRow(
      id: serializer.fromJson<String>(json['id']),
      nonce: serializer.fromJson<Uint8List>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List>(json['cipherText']),
      customerId: serializer.fromJson<String>(json['customerId']),
      kind: serializer.fromJson<String>(json['kind']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nonce': serializer.toJson<Uint8List>(nonce),
      'cipherText': serializer.toJson<Uint8List>(cipherText),
      'customerId': serializer.toJson<String>(customerId),
      'kind': serializer.toJson<String>(kind),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  CustomerEventRow copyWith({
    String? id,
    Uint8List? nonce,
    Uint8List? cipherText,
    String? customerId,
    String? kind,
    DateTime? at,
  }) => CustomerEventRow(
    id: id ?? this.id,
    nonce: nonce ?? this.nonce,
    cipherText: cipherText ?? this.cipherText,
    customerId: customerId ?? this.customerId,
    kind: kind ?? this.kind,
    at: at ?? this.at,
  );
  CustomerEventRow copyWithCompanion(CustomerEventsCompanion data) {
    return CustomerEventRow(
      id: data.id.present ? data.id.value : this.id,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerEventRow(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, $driftBlobEquality.hash(nonce), $driftBlobEquality.hash(cipherText), customerId, kind, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerEventRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.customerId == this.customerId &&
          other.kind == this.kind &&
          other.at == this.at);
}

class CustomerEventsCompanion extends UpdateCompanion<CustomerEventRow> {
  final Value<String> id;
  final Value<Uint8List> nonce;
  final Value<Uint8List> cipherText;
  final Value<String> customerId;
  final Value<String> kind;
  final Value<DateTime> at;
  final Value<int> rowid;
  const CustomerEventsCompanion({
    this.id = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.customerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerEventsCompanion.insert({
    required String id,
    required Uint8List nonce,
    required Uint8List cipherText,
    required String customerId,
    required String kind,
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nonce = Value(nonce),
       cipherText = Value(cipherText),
       customerId = Value(customerId),
       kind = Value(kind),
       at = Value(at);
  static Insertable<CustomerEventRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<String>? customerId,
    Expression<String>? kind,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (customerId != null) 'customer_id': customerId,
      if (kind != null) 'kind': kind,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerEventsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? nonce,
    Value<Uint8List>? cipherText,
    Value<String>? customerId,
    Value<String>? kind,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return CustomerEventsCompanion(
      id: id ?? this.id,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
      customerId: customerId ?? this.customerId,
      kind: kind ?? this.kind,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerEventsCompanion(')
          ..write('id: $id, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('customerId: $customerId, ')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccessLogTable extends AccessLog with TableInfo<$AccessLogTable, AccessLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccessLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, action, detail];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'access_log';
  @override
  VerificationContext validateIntegrity(Insertable<AccessLogRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta, action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(_detailMeta, detail.isAcceptableOrUnknown(data['detail']!, _detailMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccessLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccessLogRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      action: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      detail: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}detail'])!,
    );
  }

  @override
  $AccessLogTable createAlias(String alias) {
    return $AccessLogTable(attachedDatabase, alias);
  }
}

class AccessLogRow extends DataClass implements Insertable<AccessLogRow> {
  final int id;
  final DateTime at;

  /// AccessAction.name.
  final String action;

  /// Counts and outcomes only, e.g. "3 applications, 1 bill".
  final String detail;
  const AccessLogRow({required this.id, required this.at, required this.action, required this.detail});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['action'] = Variable<String>(action);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  AccessLogCompanion toCompanion(bool nullToAbsent) {
    return AccessLogCompanion(id: Value(id), at: Value(at), action: Value(action), detail: Value(detail));
  }

  factory AccessLogRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccessLogRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      action: serializer.fromJson<String>(json['action']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'action': serializer.toJson<String>(action),
      'detail': serializer.toJson<String>(detail),
    };
  }

  AccessLogRow copyWith({int? id, DateTime? at, String? action, String? detail}) =>
      AccessLogRow(id: id ?? this.id, at: at ?? this.at, action: action ?? this.action, detail: detail ?? this.detail);
  AccessLogRow copyWithCompanion(AccessLogCompanion data) {
    return AccessLogRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccessLogRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, action, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccessLogRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.action == this.action &&
          other.detail == this.detail);
}

class AccessLogCompanion extends UpdateCompanion<AccessLogRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> action;
  final Value<String> detail;
  const AccessLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.detail = const Value.absent(),
  });
  AccessLogCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String action,
    this.detail = const Value.absent(),
  }) : at = Value(at),
       action = Value(action);
  static Insertable<AccessLogRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? action,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (detail != null) 'detail': detail,
    });
  }

  AccessLogCompanion copyWith({Value<int>? id, Value<DateTime>? at, Value<String>? action, Value<String>? detail}) {
    return AccessLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      action: action ?? this.action,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccessLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $CustomerRemindersTable extends CustomerReminders with TableInfo<$CustomerRemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_records (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _applicationIdMeta = const VerificationMeta('applicationId');
  @override
  late final GeneratedColumn<String> applicationId = GeneratedColumn<String>(
    'application_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_applications (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<DateTime> doneAt = GeneratedColumn<DateTime>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta('notifiedAt');
  @override
  late final GeneratedColumn<DateTime> notifiedAt = GeneratedColumn<DateTime>(
    'notified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nonceMeta = const VerificationMeta('nonce');
  @override
  late final GeneratedColumn<Uint8List> nonce = GeneratedColumn<Uint8List>(
    'nonce',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cipherTextMeta = const VerificationMeta('cipherText');
  @override
  late final GeneratedColumn<Uint8List> cipherText = GeneratedColumn<Uint8List>(
    'cipher_text',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    applicationId,
    dueAt,
    doneAt,
    notifiedAt,
    nonce,
    cipherText,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_reminders';
  @override
  VerificationContext validateIntegrity(Insertable<ReminderRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('application_id')) {
      context.handle(
        _applicationIdMeta,
        applicationId.isAcceptableOrUnknown(data['application_id']!, _applicationIdMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(_dueAtMeta, dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta));
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('done_at')) {
      context.handle(_doneAtMeta, doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta));
    }
    if (data.containsKey('notified_at')) {
      context.handle(_notifiedAtMeta, notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta));
    }
    if (data.containsKey('nonce')) {
      context.handle(_nonceMeta, nonce.isAcceptableOrUnknown(data['nonce']!, _nonceMeta));
    }
    if (data.containsKey('cipher_text')) {
      context.handle(_cipherTextMeta, cipherText.isAcceptableOrUnknown(data['cipher_text']!, _cipherTextMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      applicationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}application_id']),
      dueAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}due_at'])!,
      doneAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}done_at']),
      notifiedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}notified_at']),
      nonce: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}nonce']),
      cipherText: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}cipher_text']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CustomerRemindersTable createAlias(String alias) {
    return $CustomerRemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final String id;
  final String customerId;
  final String? applicationId;
  final DateTime dueAt;
  final DateTime? doneAt;

  /// When an in-app notification was shown for it, so it is shown once.
  final DateTime? notifiedAt;
  final Uint8List? nonce;
  final Uint8List? cipherText;
  final DateTime createdAt;
  const ReminderRow({
    required this.id,
    required this.customerId,
    this.applicationId,
    required this.dueAt,
    this.doneAt,
    this.notifiedAt,
    this.nonce,
    this.cipherText,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_id'] = Variable<String>(customerId);
    if (!nullToAbsent || applicationId != null) {
      map['application_id'] = Variable<String>(applicationId);
    }
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<DateTime>(doneAt);
    }
    if (!nullToAbsent || notifiedAt != null) {
      map['notified_at'] = Variable<DateTime>(notifiedAt);
    }
    if (!nullToAbsent || nonce != null) {
      map['nonce'] = Variable<Uint8List>(nonce);
    }
    if (!nullToAbsent || cipherText != null) {
      map['cipher_text'] = Variable<Uint8List>(cipherText);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomerRemindersCompanion toCompanion(bool nullToAbsent) {
    return CustomerRemindersCompanion(
      id: Value(id),
      customerId: Value(customerId),
      applicationId: applicationId == null && nullToAbsent ? const Value.absent() : Value(applicationId),
      dueAt: Value(dueAt),
      doneAt: doneAt == null && nullToAbsent ? const Value.absent() : Value(doneAt),
      notifiedAt: notifiedAt == null && nullToAbsent ? const Value.absent() : Value(notifiedAt),
      nonce: nonce == null && nullToAbsent ? const Value.absent() : Value(nonce),
      cipherText: cipherText == null && nullToAbsent ? const Value.absent() : Value(cipherText),
      createdAt: Value(createdAt),
    );
  }

  factory ReminderRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String>(json['customerId']),
      applicationId: serializer.fromJson<String?>(json['applicationId']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      doneAt: serializer.fromJson<DateTime?>(json['doneAt']),
      notifiedAt: serializer.fromJson<DateTime?>(json['notifiedAt']),
      nonce: serializer.fromJson<Uint8List?>(json['nonce']),
      cipherText: serializer.fromJson<Uint8List?>(json['cipherText']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String>(customerId),
      'applicationId': serializer.toJson<String?>(applicationId),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'doneAt': serializer.toJson<DateTime?>(doneAt),
      'notifiedAt': serializer.toJson<DateTime?>(notifiedAt),
      'nonce': serializer.toJson<Uint8List?>(nonce),
      'cipherText': serializer.toJson<Uint8List?>(cipherText),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReminderRow copyWith({
    String? id,
    String? customerId,
    Value<String?> applicationId = const Value.absent(),
    DateTime? dueAt,
    Value<DateTime?> doneAt = const Value.absent(),
    Value<DateTime?> notifiedAt = const Value.absent(),
    Value<Uint8List?> nonce = const Value.absent(),
    Value<Uint8List?> cipherText = const Value.absent(),
    DateTime? createdAt,
  }) => ReminderRow(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    applicationId: applicationId.present ? applicationId.value : this.applicationId,
    dueAt: dueAt ?? this.dueAt,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
    notifiedAt: notifiedAt.present ? notifiedAt.value : this.notifiedAt,
    nonce: nonce.present ? nonce.value : this.nonce,
    cipherText: cipherText.present ? cipherText.value : this.cipherText,
    createdAt: createdAt ?? this.createdAt,
  );
  ReminderRow copyWithCompanion(CustomerRemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      applicationId: data.applicationId.present ? data.applicationId.value : this.applicationId,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      notifiedAt: data.notifiedAt.present ? data.notifiedAt.value : this.notifiedAt,
      nonce: data.nonce.present ? data.nonce.value : this.nonce,
      cipherText: data.cipherText.present ? data.cipherText.value : this.cipherText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('applicationId: $applicationId, ')
          ..write('dueAt: $dueAt, ')
          ..write('doneAt: $doneAt, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    applicationId,
    dueAt,
    doneAt,
    notifiedAt,
    $driftBlobEquality.hash(nonce),
    $driftBlobEquality.hash(cipherText),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.applicationId == this.applicationId &&
          other.dueAt == this.dueAt &&
          other.doneAt == this.doneAt &&
          other.notifiedAt == this.notifiedAt &&
          $driftBlobEquality.equals(other.nonce, this.nonce) &&
          $driftBlobEquality.equals(other.cipherText, this.cipherText) &&
          other.createdAt == this.createdAt);
}

class CustomerRemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> id;
  final Value<String> customerId;
  final Value<String?> applicationId;
  final Value<DateTime> dueAt;
  final Value<DateTime?> doneAt;
  final Value<DateTime?> notifiedAt;
  final Value<Uint8List?> nonce;
  final Value<Uint8List?> cipherText;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CustomerRemindersCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.applicationId = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerRemindersCompanion.insert({
    required String id,
    required String customerId,
    this.applicationId = const Value.absent(),
    required DateTime dueAt,
    this.doneAt = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.nonce = const Value.absent(),
    this.cipherText = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerId = Value(customerId),
       dueAt = Value(dueAt),
       createdAt = Value(createdAt);
  static Insertable<ReminderRow> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? applicationId,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? doneAt,
    Expression<DateTime>? notifiedAt,
    Expression<Uint8List>? nonce,
    Expression<Uint8List>? cipherText,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (applicationId != null) 'application_id': applicationId,
      if (dueAt != null) 'due_at': dueAt,
      if (doneAt != null) 'done_at': doneAt,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (nonce != null) 'nonce': nonce,
      if (cipherText != null) 'cipher_text': cipherText,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerRemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? customerId,
    Value<String?>? applicationId,
    Value<DateTime>? dueAt,
    Value<DateTime?>? doneAt,
    Value<DateTime?>? notifiedAt,
    Value<Uint8List?>? nonce,
    Value<Uint8List?>? cipherText,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomerRemindersCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      applicationId: applicationId ?? this.applicationId,
      dueAt: dueAt ?? this.dueAt,
      doneAt: doneAt ?? this.doneAt,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      nonce: nonce ?? this.nonce,
      cipherText: cipherText ?? this.cipherText,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (applicationId.present) {
      map['application_id'] = Variable<String>(applicationId.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<DateTime>(doneAt.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<DateTime>(notifiedAt.value);
    }
    if (nonce.present) {
      map['nonce'] = Variable<Uint8List>(nonce.value);
    }
    if (cipherText.present) {
      map['cipher_text'] = Variable<Uint8List>(cipherText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRemindersCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('applicationId: $applicationId, ')
          ..write('dueAt: $dueAt, ')
          ..write('doneAt: $doneAt, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('nonce: $nonce, ')
          ..write('cipherText: $cipherText, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillLinesTable extends BillLines with TableInfo<$BillLinesTable, BillLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES customer_bills (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _serviceIdMeta = const VerificationMeta('serviceId');
  @override
  late final GeneratedColumn<String> serviceId = GeneratedColumn<String>(
    'service_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unitPaiseMeta = const VerificationMeta('unitPaise');
  @override
  late final GeneratedColumn<int> unitPaise = GeneratedColumn<int>(
    'unit_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, billId, serviceId, kind, quantity, unitPaise, amountPaise];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_lines';
  @override
  VerificationContext validateIntegrity(Insertable<BillLineRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(_billIdMeta, billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta));
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('service_id')) {
      context.handle(_serviceIdMeta, serviceId.isAcceptableOrUnknown(data['service_id']!, _serviceIdMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta, quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    }
    if (data.containsKey('unit_paise')) {
      context.handle(_unitPaiseMeta, unitPaise.isAcceptableOrUnknown(data['unit_paise']!, _unitPaiseMeta));
    } else if (isInserting) {
      context.missing(_unitPaiseMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(_amountPaiseMeta, amountPaise.isAcceptableOrUnknown(data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillLineRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      billId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}bill_id'])!,
      serviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}service_id']),
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      quantity: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      unitPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}unit_paise'])!,
      amountPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
    );
  }

  @override
  $BillLinesTable createAlias(String alias) {
    return $BillLinesTable(attachedDatabase, alias);
  }
}

class BillLineRow extends DataClass implements Insertable<BillLineRow> {
  final int id;
  final String billId;

  /// service_catalog id, or null for a free-text line.
  final String? serviceId;

  /// BillLineKind.name: service (revenue) or govtFee (pass-through).
  final String kind;
  final int quantity;
  final int unitPaise;
  final int amountPaise;
  const BillLineRow({
    required this.id,
    required this.billId,
    this.serviceId,
    required this.kind,
    required this.quantity,
    required this.unitPaise,
    required this.amountPaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<String>(billId);
    if (!nullToAbsent || serviceId != null) {
      map['service_id'] = Variable<String>(serviceId);
    }
    map['kind'] = Variable<String>(kind);
    map['quantity'] = Variable<int>(quantity);
    map['unit_paise'] = Variable<int>(unitPaise);
    map['amount_paise'] = Variable<int>(amountPaise);
    return map;
  }

  BillLinesCompanion toCompanion(bool nullToAbsent) {
    return BillLinesCompanion(
      id: Value(id),
      billId: Value(billId),
      serviceId: serviceId == null && nullToAbsent ? const Value.absent() : Value(serviceId),
      kind: Value(kind),
      quantity: Value(quantity),
      unitPaise: Value(unitPaise),
      amountPaise: Value(amountPaise),
    );
  }

  factory BillLineRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillLineRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<String>(json['billId']),
      serviceId: serializer.fromJson<String?>(json['serviceId']),
      kind: serializer.fromJson<String>(json['kind']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPaise: serializer.fromJson<int>(json['unitPaise']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<String>(billId),
      'serviceId': serializer.toJson<String?>(serviceId),
      'kind': serializer.toJson<String>(kind),
      'quantity': serializer.toJson<int>(quantity),
      'unitPaise': serializer.toJson<int>(unitPaise),
      'amountPaise': serializer.toJson<int>(amountPaise),
    };
  }

  BillLineRow copyWith({
    int? id,
    String? billId,
    Value<String?> serviceId = const Value.absent(),
    String? kind,
    int? quantity,
    int? unitPaise,
    int? amountPaise,
  }) => BillLineRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    serviceId: serviceId.present ? serviceId.value : this.serviceId,
    kind: kind ?? this.kind,
    quantity: quantity ?? this.quantity,
    unitPaise: unitPaise ?? this.unitPaise,
    amountPaise: amountPaise ?? this.amountPaise,
  );
  BillLineRow copyWithCompanion(BillLinesCompanion data) {
    return BillLineRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      serviceId: data.serviceId.present ? data.serviceId.value : this.serviceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPaise: data.unitPaise.present ? data.unitPaise.value : this.unitPaise,
      amountPaise: data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillLineRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('serviceId: $serviceId, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('unitPaise: $unitPaise, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, billId, serviceId, kind, quantity, unitPaise, amountPaise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillLineRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.serviceId == this.serviceId &&
          other.kind == this.kind &&
          other.quantity == this.quantity &&
          other.unitPaise == this.unitPaise &&
          other.amountPaise == this.amountPaise);
}

class BillLinesCompanion extends UpdateCompanion<BillLineRow> {
  final Value<int> id;
  final Value<String> billId;
  final Value<String?> serviceId;
  final Value<String> kind;
  final Value<int> quantity;
  final Value<int> unitPaise;
  final Value<int> amountPaise;
  const BillLinesCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPaise = const Value.absent(),
    this.amountPaise = const Value.absent(),
  });
  BillLinesCompanion.insert({
    this.id = const Value.absent(),
    required String billId,
    this.serviceId = const Value.absent(),
    required String kind,
    this.quantity = const Value.absent(),
    required int unitPaise,
    required int amountPaise,
  }) : billId = Value(billId),
       kind = Value(kind),
       unitPaise = Value(unitPaise),
       amountPaise = Value(amountPaise);
  static Insertable<BillLineRow> custom({
    Expression<int>? id,
    Expression<String>? billId,
    Expression<String>? serviceId,
    Expression<String>? kind,
    Expression<int>? quantity,
    Expression<int>? unitPaise,
    Expression<int>? amountPaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (serviceId != null) 'service_id': serviceId,
      if (kind != null) 'kind': kind,
      if (quantity != null) 'quantity': quantity,
      if (unitPaise != null) 'unit_paise': unitPaise,
      if (amountPaise != null) 'amount_paise': amountPaise,
    });
  }

  BillLinesCompanion copyWith({
    Value<int>? id,
    Value<String>? billId,
    Value<String?>? serviceId,
    Value<String>? kind,
    Value<int>? quantity,
    Value<int>? unitPaise,
    Value<int>? amountPaise,
  }) {
    return BillLinesCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      serviceId: serviceId ?? this.serviceId,
      kind: kind ?? this.kind,
      quantity: quantity ?? this.quantity,
      unitPaise: unitPaise ?? this.unitPaise,
      amountPaise: amountPaise ?? this.amountPaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (serviceId.present) {
      map['service_id'] = Variable<String>(serviceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPaise.present) {
      map['unit_paise'] = Variable<int>(unitPaise.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillLinesCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('serviceId: $serviceId, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('unitPaise: $unitPaise, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }
}

class $WalletAccountsTable extends WalletAccounts with TableInfo<$WalletAccountsTable, WalletAccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkedMethodsMeta = const VerificationMeta('linkedMethods');
  @override
  late final GeneratedColumn<String> linkedMethods = GeneratedColumn<String>(
    'linked_methods',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _portalIdMeta = const VerificationMeta('portalId');
  @override
  late final GeneratedColumn<String> portalId = GeneratedColumn<String>(
    'portal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES portals (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _openingPaiseMeta = const VerificationMeta('openingPaise');
  @override
  late final GeneratedColumn<int> openingPaise = GeneratedColumn<int>(
    'opening_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta('openedOn');
  @override
  late final GeneratedColumn<DateTime> openedOn = GeneratedColumn<DateTime>(
    'opened_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta('builtIn');
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("built_in" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    linkedMethods,
    portalId,
    openingPaise,
    openedOn,
    notes,
    archived,
    sortOrder,
    builtIn,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_accounts';
  @override
  VerificationContext validateIntegrity(Insertable<WalletAccountRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('linked_methods')) {
      context.handle(
        _linkedMethodsMeta,
        linkedMethods.isAcceptableOrUnknown(data['linked_methods']!, _linkedMethodsMeta),
      );
    }
    if (data.containsKey('portal_id')) {
      context.handle(_portalIdMeta, portalId.isAcceptableOrUnknown(data['portal_id']!, _portalIdMeta));
    }
    if (data.containsKey('opening_paise')) {
      context.handle(_openingPaiseMeta, openingPaise.isAcceptableOrUnknown(data['opening_paise']!, _openingPaiseMeta));
    }
    if (data.containsKey('opened_on')) {
      context.handle(_openedOnMeta, openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta));
    } else if (isInserting) {
      context.missing(_openedOnMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(_notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta, archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('built_in')) {
      context.handle(_builtInMeta, builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletAccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletAccountRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      linkedMethods: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}linked_methods'])!,
      portalId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}portal_id']),
      openingPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}opening_paise'])!,
      openedOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}opened_on'])!,
      notes: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
      archived: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      builtIn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}built_in'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $WalletAccountsTable createAlias(String alias) {
    return $WalletAccountsTable(attachedDatabase, alias);
  }
}

class WalletAccountRow extends DataClass implements Insertable<WalletAccountRow> {
  final String id;
  final String name;

  /// WalletKind.name.
  final String kind;

  /// PaymentMethod names, comma-separated (v10; v9 had one `linked_method`):
  /// billing payments received and expenses paid these ways count in this
  /// account automatically, e.g. "bank,upi" when UPI lands in the bank. Each
  /// mode belongs to at most one active account (checked when saving).
  final String linkedMethods;

  /// Portal opened to check the balance (never read automatically).
  final String? portalId;
  final int openingPaise;

  /// Movements from this instant on count towards the balance.
  final DateTime openedOn;
  final String notes;
  final bool archived;
  final int sortOrder;
  final bool builtIn;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WalletAccountRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.linkedMethods,
    this.portalId,
    required this.openingPaise,
    required this.openedOn,
    required this.notes,
    required this.archived,
    required this.sortOrder,
    required this.builtIn,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['linked_methods'] = Variable<String>(linkedMethods);
    if (!nullToAbsent || portalId != null) {
      map['portal_id'] = Variable<String>(portalId);
    }
    map['opening_paise'] = Variable<int>(openingPaise);
    map['opened_on'] = Variable<DateTime>(openedOn);
    map['notes'] = Variable<String>(notes);
    map['archived'] = Variable<bool>(archived);
    map['sort_order'] = Variable<int>(sortOrder);
    map['built_in'] = Variable<bool>(builtIn);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WalletAccountsCompanion toCompanion(bool nullToAbsent) {
    return WalletAccountsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      linkedMethods: Value(linkedMethods),
      portalId: portalId == null && nullToAbsent ? const Value.absent() : Value(portalId),
      openingPaise: Value(openingPaise),
      openedOn: Value(openedOn),
      notes: Value(notes),
      archived: Value(archived),
      sortOrder: Value(sortOrder),
      builtIn: Value(builtIn),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WalletAccountRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletAccountRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      linkedMethods: serializer.fromJson<String>(json['linkedMethods']),
      portalId: serializer.fromJson<String?>(json['portalId']),
      openingPaise: serializer.fromJson<int>(json['openingPaise']),
      openedOn: serializer.fromJson<DateTime>(json['openedOn']),
      notes: serializer.fromJson<String>(json['notes']),
      archived: serializer.fromJson<bool>(json['archived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'linkedMethods': serializer.toJson<String>(linkedMethods),
      'portalId': serializer.toJson<String?>(portalId),
      'openingPaise': serializer.toJson<int>(openingPaise),
      'openedOn': serializer.toJson<DateTime>(openedOn),
      'notes': serializer.toJson<String>(notes),
      'archived': serializer.toJson<bool>(archived),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'builtIn': serializer.toJson<bool>(builtIn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WalletAccountRow copyWith({
    String? id,
    String? name,
    String? kind,
    String? linkedMethods,
    Value<String?> portalId = const Value.absent(),
    int? openingPaise,
    DateTime? openedOn,
    String? notes,
    bool? archived,
    int? sortOrder,
    bool? builtIn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WalletAccountRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    linkedMethods: linkedMethods ?? this.linkedMethods,
    portalId: portalId.present ? portalId.value : this.portalId,
    openingPaise: openingPaise ?? this.openingPaise,
    openedOn: openedOn ?? this.openedOn,
    notes: notes ?? this.notes,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
    builtIn: builtIn ?? this.builtIn,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WalletAccountRow copyWithCompanion(WalletAccountsCompanion data) {
    return WalletAccountRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      linkedMethods: data.linkedMethods.present ? data.linkedMethods.value : this.linkedMethods,
      portalId: data.portalId.present ? data.portalId.value : this.portalId,
      openingPaise: data.openingPaise.present ? data.openingPaise.value : this.openingPaise,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      notes: data.notes.present ? data.notes.value : this.notes,
      archived: data.archived.present ? data.archived.value : this.archived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletAccountRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('linkedMethods: $linkedMethods, ')
          ..write('portalId: $portalId, ')
          ..write('openingPaise: $openingPaise, ')
          ..write('openedOn: $openedOn, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('builtIn: $builtIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    linkedMethods,
    portalId,
    openingPaise,
    openedOn,
    notes,
    archived,
    sortOrder,
    builtIn,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletAccountRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.linkedMethods == this.linkedMethods &&
          other.portalId == this.portalId &&
          other.openingPaise == this.openingPaise &&
          other.openedOn == this.openedOn &&
          other.notes == this.notes &&
          other.archived == this.archived &&
          other.sortOrder == this.sortOrder &&
          other.builtIn == this.builtIn &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WalletAccountsCompanion extends UpdateCompanion<WalletAccountRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> linkedMethods;
  final Value<String?> portalId;
  final Value<int> openingPaise;
  final Value<DateTime> openedOn;
  final Value<String> notes;
  final Value<bool> archived;
  final Value<int> sortOrder;
  final Value<bool> builtIn;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WalletAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.linkedMethods = const Value.absent(),
    this.portalId = const Value.absent(),
    this.openingPaise = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletAccountsCompanion.insert({
    required String id,
    required String name,
    required String kind,
    this.linkedMethods = const Value.absent(),
    this.portalId = const Value.absent(),
    this.openingPaise = const Value.absent(),
    required DateTime openedOn,
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.builtIn = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       openedOn = Value(openedOn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WalletAccountRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? linkedMethods,
    Expression<String>? portalId,
    Expression<int>? openingPaise,
    Expression<DateTime>? openedOn,
    Expression<String>? notes,
    Expression<bool>? archived,
    Expression<int>? sortOrder,
    Expression<bool>? builtIn,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (linkedMethods != null) 'linked_methods': linkedMethods,
      if (portalId != null) 'portal_id': portalId,
      if (openingPaise != null) 'opening_paise': openingPaise,
      if (openedOn != null) 'opened_on': openedOn,
      if (notes != null) 'notes': notes,
      if (archived != null) 'archived': archived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (builtIn != null) 'built_in': builtIn,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? linkedMethods,
    Value<String?>? portalId,
    Value<int>? openingPaise,
    Value<DateTime>? openedOn,
    Value<String>? notes,
    Value<bool>? archived,
    Value<int>? sortOrder,
    Value<bool>? builtIn,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WalletAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      linkedMethods: linkedMethods ?? this.linkedMethods,
      portalId: portalId ?? this.portalId,
      openingPaise: openingPaise ?? this.openingPaise,
      openedOn: openedOn ?? this.openedOn,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      sortOrder: sortOrder ?? this.sortOrder,
      builtIn: builtIn ?? this.builtIn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (linkedMethods.present) {
      map['linked_methods'] = Variable<String>(linkedMethods.value);
    }
    if (portalId.present) {
      map['portal_id'] = Variable<String>(portalId.value);
    }
    if (openingPaise.present) {
      map['opening_paise'] = Variable<int>(openingPaise.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<DateTime>(openedOn.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('linkedMethods: $linkedMethods, ')
          ..write('portalId: $portalId, ')
          ..write('openingPaise: $openingPaise, ')
          ..write('openedOn: $openedOn, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('builtIn: $builtIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spentOnMeta = const VerificationMeta('spentOn');
  @override
  late final GeneratedColumn<DateTime> spentOn = GeneratedColumn<DateTime>(
    'spent_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    check: () => ComparableExpr(amountPaise).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES wallet_accounts (id) ON DELETE SET NULL'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, spentOn, amountPaise, method, category, note, createdAt, toAccountId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(Insertable<ExpenseRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('spent_on')) {
      context.handle(_spentOnMeta, spentOn.isAcceptableOrUnknown(data['spent_on']!, _spentOnMeta));
    } else if (isInserting) {
      context.missing(_spentOnMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(_amountPaiseMeta, amountPaise.isAcceptableOrUnknown(data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta, method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(_toAccountIdMeta, toAccountId.isAcceptableOrUnknown(data['to_account_id']!, _toAccountIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      spentOn: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}spent_on'])!,
      amountPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      method: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      toAccountId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}to_account_id']),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final String id;
  final DateTime spentOn;
  final int amountPaise;

  /// PaymentMethod.name the money left by (cash drawer, UPI, bank…).
  final String method;

  /// ExpenseCategory.name.
  final String category;
  final String note;
  final DateTime createdAt;

  /// Wallet top-ups and bank deposits (v9): the account the money went into.
  final String? toAccountId;
  const ExpenseRow({
    required this.id,
    required this.spentOn,
    required this.amountPaise,
    required this.method,
    required this.category,
    required this.note,
    required this.createdAt,
    this.toAccountId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['spent_on'] = Variable<DateTime>(spentOn);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['method'] = Variable<String>(method);
    map['category'] = Variable<String>(category);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      spentOn: Value(spentOn),
      amountPaise: Value(amountPaise),
      method: Value(method),
      category: Value(category),
      note: Value(note),
      createdAt: Value(createdAt),
      toAccountId: toAccountId == null && nullToAbsent ? const Value.absent() : Value(toAccountId),
    );
  }

  factory ExpenseRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<String>(json['id']),
      spentOn: serializer.fromJson<DateTime>(json['spentOn']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      method: serializer.fromJson<String>(json['method']),
      category: serializer.fromJson<String>(json['category']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'spentOn': serializer.toJson<DateTime>(spentOn),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'method': serializer.toJson<String>(method),
      'category': serializer.toJson<String>(category),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'toAccountId': serializer.toJson<String?>(toAccountId),
    };
  }

  ExpenseRow copyWith({
    String? id,
    DateTime? spentOn,
    int? amountPaise,
    String? method,
    String? category,
    String? note,
    DateTime? createdAt,
    Value<String?> toAccountId = const Value.absent(),
  }) => ExpenseRow(
    id: id ?? this.id,
    spentOn: spentOn ?? this.spentOn,
    amountPaise: amountPaise ?? this.amountPaise,
    method: method ?? this.method,
    category: category ?? this.category,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
  );
  ExpenseRow copyWithCompanion(ExpensesCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      spentOn: data.spentOn.present ? data.spentOn.value : this.spentOn,
      amountPaise: data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      method: data.method.present ? data.method.value : this.method,
      category: data.category.present ? data.category.value : this.category,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      toAccountId: data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('spentOn: $spentOn, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('toAccountId: $toAccountId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, spentOn, amountPaise, method, category, note, createdAt, toAccountId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.spentOn == this.spentOn &&
          other.amountPaise == this.amountPaise &&
          other.method == this.method &&
          other.category == this.category &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.toAccountId == this.toAccountId);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<String> id;
  final Value<DateTime> spentOn;
  final Value<int> amountPaise;
  final Value<String> method;
  final Value<String> category;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<String?> toAccountId;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.spentOn = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.method = const Value.absent(),
    this.category = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required DateTime spentOn,
    required int amountPaise,
    required String method,
    required String category,
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.toAccountId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       spentOn = Value(spentOn),
       amountPaise = Value(amountPaise),
       method = Value(method),
       category = Value(category),
       createdAt = Value(createdAt);
  static Insertable<ExpenseRow> custom({
    Expression<String>? id,
    Expression<DateTime>? spentOn,
    Expression<int>? amountPaise,
    Expression<String>? method,
    Expression<String>? category,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<String>? toAccountId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spentOn != null) 'spent_on': spentOn,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (method != null) 'method': method,
      if (category != null) 'category': category,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? spentOn,
    Value<int>? amountPaise,
    Value<String>? method,
    Value<String>? category,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<String?>? toAccountId,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      spentOn: spentOn ?? this.spentOn,
      amountPaise: amountPaise ?? this.amountPaise,
      method: method ?? this.method,
      category: category ?? this.category,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      toAccountId: toAccountId ?? this.toAccountId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (spentOn.present) {
      map['spent_on'] = Variable<DateTime>(spentOn.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('spentOn: $spentOn, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('method: $method, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashbookDaysTable extends CashbookDays with TableInfo<$CashbookDaysTable, CashbookDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashbookDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingPaiseMeta = const VerificationMeta('openingPaise');
  @override
  late final GeneratedColumn<int> openingPaise = GeneratedColumn<int>(
    'opening_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countedClosingPaiseMeta = const VerificationMeta('countedClosingPaise');
  @override
  late final GeneratedColumn<int> countedClosingPaise = GeneratedColumn<int>(
    'counted_closing_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta('closedAt');
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [day, openingPaise, countedClosingPaise, closedAt, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cashbook_days';
  @override
  VerificationContext validateIntegrity(Insertable<CashbookDayRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('opening_paise')) {
      context.handle(_openingPaiseMeta, openingPaise.isAcceptableOrUnknown(data['opening_paise']!, _openingPaiseMeta));
    } else if (isInserting) {
      context.missing(_openingPaiseMeta);
    }
    if (data.containsKey('counted_closing_paise')) {
      context.handle(
        _countedClosingPaiseMeta,
        countedClosingPaise.isAcceptableOrUnknown(data['counted_closing_paise']!, _countedClosingPaiseMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(_closedAtMeta, closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  CashbookDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashbookDayRow(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      openingPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}opening_paise'])!,
      countedClosingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_closing_paise'],
      ),
      closedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}closed_at']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
    );
  }

  @override
  $CashbookDaysTable createAlias(String alias) {
    return $CashbookDaysTable(attachedDatabase, alias);
  }
}

class CashbookDayRow extends DataClass implements Insertable<CashbookDayRow> {
  /// yyyy-mm-dd.
  final String day;
  final int openingPaise;
  final int? countedClosingPaise;
  final DateTime? closedAt;
  final String note;
  const CashbookDayRow({
    required this.day,
    required this.openingPaise,
    this.countedClosingPaise,
    this.closedAt,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['opening_paise'] = Variable<int>(openingPaise);
    if (!nullToAbsent || countedClosingPaise != null) {
      map['counted_closing_paise'] = Variable<int>(countedClosingPaise);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    map['note'] = Variable<String>(note);
    return map;
  }

  CashbookDaysCompanion toCompanion(bool nullToAbsent) {
    return CashbookDaysCompanion(
      day: Value(day),
      openingPaise: Value(openingPaise),
      countedClosingPaise: countedClosingPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(countedClosingPaise),
      closedAt: closedAt == null && nullToAbsent ? const Value.absent() : Value(closedAt),
      note: Value(note),
    );
  }

  factory CashbookDayRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashbookDayRow(
      day: serializer.fromJson<String>(json['day']),
      openingPaise: serializer.fromJson<int>(json['openingPaise']),
      countedClosingPaise: serializer.fromJson<int?>(json['countedClosingPaise']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'openingPaise': serializer.toJson<int>(openingPaise),
      'countedClosingPaise': serializer.toJson<int?>(countedClosingPaise),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'note': serializer.toJson<String>(note),
    };
  }

  CashbookDayRow copyWith({
    String? day,
    int? openingPaise,
    Value<int?> countedClosingPaise = const Value.absent(),
    Value<DateTime?> closedAt = const Value.absent(),
    String? note,
  }) => CashbookDayRow(
    day: day ?? this.day,
    openingPaise: openingPaise ?? this.openingPaise,
    countedClosingPaise: countedClosingPaise.present ? countedClosingPaise.value : this.countedClosingPaise,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    note: note ?? this.note,
  );
  CashbookDayRow copyWithCompanion(CashbookDaysCompanion data) {
    return CashbookDayRow(
      day: data.day.present ? data.day.value : this.day,
      openingPaise: data.openingPaise.present ? data.openingPaise.value : this.openingPaise,
      countedClosingPaise: data.countedClosingPaise.present ? data.countedClosingPaise.value : this.countedClosingPaise,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashbookDayRow(')
          ..write('day: $day, ')
          ..write('openingPaise: $openingPaise, ')
          ..write('countedClosingPaise: $countedClosingPaise, ')
          ..write('closedAt: $closedAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, openingPaise, countedClosingPaise, closedAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashbookDayRow &&
          other.day == this.day &&
          other.openingPaise == this.openingPaise &&
          other.countedClosingPaise == this.countedClosingPaise &&
          other.closedAt == this.closedAt &&
          other.note == this.note);
}

class CashbookDaysCompanion extends UpdateCompanion<CashbookDayRow> {
  final Value<String> day;
  final Value<int> openingPaise;
  final Value<int?> countedClosingPaise;
  final Value<DateTime?> closedAt;
  final Value<String> note;
  final Value<int> rowid;
  const CashbookDaysCompanion({
    this.day = const Value.absent(),
    this.openingPaise = const Value.absent(),
    this.countedClosingPaise = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashbookDaysCompanion.insert({
    required String day,
    required int openingPaise,
    this.countedClosingPaise = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       openingPaise = Value(openingPaise);
  static Insertable<CashbookDayRow> custom({
    Expression<String>? day,
    Expression<int>? openingPaise,
    Expression<int>? countedClosingPaise,
    Expression<DateTime>? closedAt,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (openingPaise != null) 'opening_paise': openingPaise,
      if (countedClosingPaise != null) 'counted_closing_paise': countedClosingPaise,
      if (closedAt != null) 'closed_at': closedAt,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashbookDaysCompanion copyWith({
    Value<String>? day,
    Value<int>? openingPaise,
    Value<int?>? countedClosingPaise,
    Value<DateTime?>? closedAt,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return CashbookDaysCompanion(
      day: day ?? this.day,
      openingPaise: openingPaise ?? this.openingPaise,
      countedClosingPaise: countedClosingPaise ?? this.countedClosingPaise,
      closedAt: closedAt ?? this.closedAt,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (openingPaise.present) {
      map['opening_paise'] = Variable<int>(openingPaise.value);
    }
    if (countedClosingPaise.present) {
      map['counted_closing_paise'] = Variable<int>(countedClosingPaise.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashbookDaysCompanion(')
          ..write('day: $day, ')
          ..write('openingPaise: $openingPaise, ')
          ..write('countedClosingPaise: $countedClosingPaise, ')
          ..write('closedAt: $closedAt, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WalletEntriesTable extends WalletEntries with TableInfo<$WalletEntriesTable, WalletEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES wallet_accounts (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta('toAccountId');
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES wallet_accounts (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta('purpose');
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    check: () => BooleanExpressionOperators(amountPaise.equals(0)).not(),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta('reference');
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    toAccountId,
    kind,
    purpose,
    amountPaise,
    at,
    reference,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_entries';
  @override
  VerificationContext validateIntegrity(Insertable<WalletEntryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta, accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(_toAccountIdMeta, toAccountId.isAcceptableOrUnknown(data['to_account_id']!, _toAccountIdMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(_purposeMeta, purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta));
    }
    if (data.containsKey('amount_paise')) {
      context.handle(_amountPaiseMeta, amountPaise.isAcceptableOrUnknown(data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(_referenceMeta, reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletEntryRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      accountId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      toAccountId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}to_account_id']),
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      purpose: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}purpose'])!,
      amountPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      reference: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reference'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $WalletEntriesTable createAlias(String alias) {
    return $WalletEntriesTable(attachedDatabase, alias);
  }
}

class WalletEntryRow extends DataClass implements Insertable<WalletEntryRow> {
  final String id;
  final String accountId;

  /// Transfers only: the receiving account.
  final String? toAccountId;

  /// WalletEntryKind.name: deposit, withdrawal, transfer, adjustment.
  final String kind;

  /// WalletPurpose.name.
  final String purpose;

  /// Positive, except adjustments, which carry their sign.
  final int amountPaise;
  final DateTime at;

  /// Transaction id / UTR from the portal or bank.
  final String reference;
  final String note;
  final DateTime createdAt;
  const WalletEntryRow({
    required this.id,
    required this.accountId,
    this.toAccountId,
    required this.kind,
    required this.purpose,
    required this.amountPaise,
    required this.at,
    required this.reference,
    required this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    map['kind'] = Variable<String>(kind);
    map['purpose'] = Variable<String>(purpose);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['at'] = Variable<DateTime>(at);
    map['reference'] = Variable<String>(reference);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WalletEntriesCompanion toCompanion(bool nullToAbsent) {
    return WalletEntriesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent ? const Value.absent() : Value(toAccountId),
      kind: Value(kind),
      purpose: Value(purpose),
      amountPaise: Value(amountPaise),
      at: Value(at),
      reference: Value(reference),
      note: Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory WalletEntryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletEntryRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
      kind: serializer.fromJson<String>(json['kind']),
      purpose: serializer.fromJson<String>(json['purpose']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      at: serializer.fromJson<DateTime>(json['at']),
      reference: serializer.fromJson<String>(json['reference']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'toAccountId': serializer.toJson<String?>(toAccountId),
      'kind': serializer.toJson<String>(kind),
      'purpose': serializer.toJson<String>(purpose),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'at': serializer.toJson<DateTime>(at),
      'reference': serializer.toJson<String>(reference),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WalletEntryRow copyWith({
    String? id,
    String? accountId,
    Value<String?> toAccountId = const Value.absent(),
    String? kind,
    String? purpose,
    int? amountPaise,
    DateTime? at,
    String? reference,
    String? note,
    DateTime? createdAt,
  }) => WalletEntryRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    kind: kind ?? this.kind,
    purpose: purpose ?? this.purpose,
    amountPaise: amountPaise ?? this.amountPaise,
    at: at ?? this.at,
    reference: reference ?? this.reference,
    note: note ?? this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  WalletEntryRow copyWithCompanion(WalletEntriesCompanion data) {
    return WalletEntryRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId: data.toAccountId.present ? data.toAccountId.value : this.toAccountId,
      kind: data.kind.present ? data.kind.value : this.kind,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      amountPaise: data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      at: data.at.present ? data.at.value : this.at,
      reference: data.reference.present ? data.reference.value : this.reference,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletEntryRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('kind: $kind, ')
          ..write('purpose: $purpose, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('at: $at, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, accountId, toAccountId, kind, purpose, amountPaise, at, reference, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletEntryRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.kind == this.kind &&
          other.purpose == this.purpose &&
          other.amountPaise == this.amountPaise &&
          other.at == this.at &&
          other.reference == this.reference &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class WalletEntriesCompanion extends UpdateCompanion<WalletEntryRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String?> toAccountId;
  final Value<String> kind;
  final Value<String> purpose;
  final Value<int> amountPaise;
  final Value<DateTime> at;
  final Value<String> reference;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WalletEntriesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.kind = const Value.absent(),
    this.purpose = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.at = const Value.absent(),
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletEntriesCompanion.insert({
    required String id,
    required String accountId,
    this.toAccountId = const Value.absent(),
    required String kind,
    this.purpose = const Value.absent(),
    required int amountPaise,
    required DateTime at,
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       kind = Value(kind),
       amountPaise = Value(amountPaise),
       at = Value(at),
       createdAt = Value(createdAt);
  static Insertable<WalletEntryRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? toAccountId,
    Expression<String>? kind,
    Expression<String>? purpose,
    Expression<int>? amountPaise,
    Expression<DateTime>? at,
    Expression<String>? reference,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (kind != null) 'kind': kind,
      if (purpose != null) 'purpose': purpose,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (at != null) 'at': at,
      if (reference != null) 'reference': reference,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String?>? toAccountId,
    Value<String>? kind,
    Value<String>? purpose,
    Value<int>? amountPaise,
    Value<DateTime>? at,
    Value<String>? reference,
    Value<String>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WalletEntriesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      kind: kind ?? this.kind,
      purpose: purpose ?? this.purpose,
      amountPaise: amountPaise ?? this.amountPaise,
      at: at ?? this.at,
      reference: reference ?? this.reference,
      note: note ?? this.note,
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
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletEntriesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('kind: $kind, ')
          ..write('purpose: $purpose, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('at: $at, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WalletChecksTable extends WalletChecks with TableInfo<$WalletChecksTable, WalletCheckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES wallet_accounts (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookPaiseMeta = const VerificationMeta('bookPaise');
  @override
  late final GeneratedColumn<int> bookPaise = GeneratedColumn<int>(
    'book_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualPaiseMeta = const VerificationMeta('actualPaise');
  @override
  late final GeneratedColumn<int> actualPaise = GeneratedColumn<int>(
    'actual_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _adjustmentIdMeta = const VerificationMeta('adjustmentId');
  @override
  late final GeneratedColumn<String> adjustmentId = GeneratedColumn<String>(
    'adjustment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES wallet_entries (id) ON DELETE SET NULL'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, accountId, at, bookPaise, actualPaise, note, adjustmentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_checks';
  @override
  VerificationContext validateIntegrity(Insertable<WalletCheckRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta, accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('book_paise')) {
      context.handle(_bookPaiseMeta, bookPaise.isAcceptableOrUnknown(data['book_paise']!, _bookPaiseMeta));
    } else if (isInserting) {
      context.missing(_bookPaiseMeta);
    }
    if (data.containsKey('actual_paise')) {
      context.handle(_actualPaiseMeta, actualPaise.isAcceptableOrUnknown(data['actual_paise']!, _actualPaiseMeta));
    } else if (isInserting) {
      context.missing(_actualPaiseMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('adjustment_id')) {
      context.handle(_adjustmentIdMeta, adjustmentId.isAcceptableOrUnknown(data['adjustment_id']!, _adjustmentIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletCheckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletCheckRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      accountId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}account_id'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      bookPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}book_paise'])!,
      actualPaise: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}actual_paise'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      adjustmentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}adjustment_id']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $WalletChecksTable createAlias(String alias) {
    return $WalletChecksTable(attachedDatabase, alias);
  }
}

class WalletCheckRow extends DataClass implements Insertable<WalletCheckRow> {
  final String id;
  final String accountId;

  /// The moment the actual balance refers to.
  final DateTime at;
  final int bookPaise;
  final int actualPaise;
  final String note;

  /// The adjustment entry posted to make the records match, if any.
  final String? adjustmentId;
  final DateTime createdAt;
  const WalletCheckRow({
    required this.id,
    required this.accountId,
    required this.at,
    required this.bookPaise,
    required this.actualPaise,
    required this.note,
    this.adjustmentId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['at'] = Variable<DateTime>(at);
    map['book_paise'] = Variable<int>(bookPaise);
    map['actual_paise'] = Variable<int>(actualPaise);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || adjustmentId != null) {
      map['adjustment_id'] = Variable<String>(adjustmentId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WalletChecksCompanion toCompanion(bool nullToAbsent) {
    return WalletChecksCompanion(
      id: Value(id),
      accountId: Value(accountId),
      at: Value(at),
      bookPaise: Value(bookPaise),
      actualPaise: Value(actualPaise),
      note: Value(note),
      adjustmentId: adjustmentId == null && nullToAbsent ? const Value.absent() : Value(adjustmentId),
      createdAt: Value(createdAt),
    );
  }

  factory WalletCheckRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletCheckRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      at: serializer.fromJson<DateTime>(json['at']),
      bookPaise: serializer.fromJson<int>(json['bookPaise']),
      actualPaise: serializer.fromJson<int>(json['actualPaise']),
      note: serializer.fromJson<String>(json['note']),
      adjustmentId: serializer.fromJson<String?>(json['adjustmentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'at': serializer.toJson<DateTime>(at),
      'bookPaise': serializer.toJson<int>(bookPaise),
      'actualPaise': serializer.toJson<int>(actualPaise),
      'note': serializer.toJson<String>(note),
      'adjustmentId': serializer.toJson<String?>(adjustmentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WalletCheckRow copyWith({
    String? id,
    String? accountId,
    DateTime? at,
    int? bookPaise,
    int? actualPaise,
    String? note,
    Value<String?> adjustmentId = const Value.absent(),
    DateTime? createdAt,
  }) => WalletCheckRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    at: at ?? this.at,
    bookPaise: bookPaise ?? this.bookPaise,
    actualPaise: actualPaise ?? this.actualPaise,
    note: note ?? this.note,
    adjustmentId: adjustmentId.present ? adjustmentId.value : this.adjustmentId,
    createdAt: createdAt ?? this.createdAt,
  );
  WalletCheckRow copyWithCompanion(WalletChecksCompanion data) {
    return WalletCheckRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      at: data.at.present ? data.at.value : this.at,
      bookPaise: data.bookPaise.present ? data.bookPaise.value : this.bookPaise,
      actualPaise: data.actualPaise.present ? data.actualPaise.value : this.actualPaise,
      note: data.note.present ? data.note.value : this.note,
      adjustmentId: data.adjustmentId.present ? data.adjustmentId.value : this.adjustmentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletCheckRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('at: $at, ')
          ..write('bookPaise: $bookPaise, ')
          ..write('actualPaise: $actualPaise, ')
          ..write('note: $note, ')
          ..write('adjustmentId: $adjustmentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, accountId, at, bookPaise, actualPaise, note, adjustmentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletCheckRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.at == this.at &&
          other.bookPaise == this.bookPaise &&
          other.actualPaise == this.actualPaise &&
          other.note == this.note &&
          other.adjustmentId == this.adjustmentId &&
          other.createdAt == this.createdAt);
}

class WalletChecksCompanion extends UpdateCompanion<WalletCheckRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<DateTime> at;
  final Value<int> bookPaise;
  final Value<int> actualPaise;
  final Value<String> note;
  final Value<String?> adjustmentId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WalletChecksCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.at = const Value.absent(),
    this.bookPaise = const Value.absent(),
    this.actualPaise = const Value.absent(),
    this.note = const Value.absent(),
    this.adjustmentId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletChecksCompanion.insert({
    required String id,
    required String accountId,
    required DateTime at,
    required int bookPaise,
    required int actualPaise,
    this.note = const Value.absent(),
    this.adjustmentId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       at = Value(at),
       bookPaise = Value(bookPaise),
       actualPaise = Value(actualPaise),
       createdAt = Value(createdAt);
  static Insertable<WalletCheckRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<DateTime>? at,
    Expression<int>? bookPaise,
    Expression<int>? actualPaise,
    Expression<String>? note,
    Expression<String>? adjustmentId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (at != null) 'at': at,
      if (bookPaise != null) 'book_paise': bookPaise,
      if (actualPaise != null) 'actual_paise': actualPaise,
      if (note != null) 'note': note,
      if (adjustmentId != null) 'adjustment_id': adjustmentId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletChecksCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<DateTime>? at,
    Value<int>? bookPaise,
    Value<int>? actualPaise,
    Value<String>? note,
    Value<String?>? adjustmentId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WalletChecksCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      at: at ?? this.at,
      bookPaise: bookPaise ?? this.bookPaise,
      actualPaise: actualPaise ?? this.actualPaise,
      note: note ?? this.note,
      adjustmentId: adjustmentId ?? this.adjustmentId,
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
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (bookPaise.present) {
      map['book_paise'] = Variable<int>(bookPaise.value);
    }
    if (actualPaise.present) {
      map['actual_paise'] = Variable<int>(actualPaise.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (adjustmentId.present) {
      map['adjustment_id'] = Variable<String>(adjustmentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletChecksCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('at: $at, ')
          ..write('bookPaise: $bookPaise, ')
          ..write('actualPaise: $actualPaise, ')
          ..write('note: $note, ')
          ..write('adjustmentId: $adjustmentId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SnippetsTable extends Snippets with TableInfo<$SnippetsTable, SnippetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnippetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _useCountMeta = const VerificationMeta('useCount');
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
    'use_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta('builtIn');
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("built_in" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    category,
    pinned,
    useCount,
    lastUsedAt,
    sortOrder,
    builtIn,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'snippets';
  @override
  VerificationContext validateIntegrity(Insertable<SnippetRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta, pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('use_count')) {
      context.handle(_useCountMeta, useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta));
    }
    if (data.containsKey('last_used_at')) {
      context.handle(_lastUsedAtMeta, lastUsedAt.isAcceptableOrUnknown(data['last_used_at']!, _lastUsedAtMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta, sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('built_in')) {
      context.handle(_builtInMeta, builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SnippetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SnippetRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      pinned: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      useCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}use_count'])!,
      lastUsedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}last_used_at']),
      sortOrder: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      builtIn: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}built_in'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SnippetsTable createAlias(String alias) {
    return $SnippetsTable(attachedDatabase, alias);
  }
}

class SnippetRow extends DataClass implements Insertable<SnippetRow> {
  final String id;
  final String title;
  final String body;

  /// SnippetCategory.name.
  final String category;
  final bool pinned;
  final int useCount;
  final DateTime? lastUsedAt;
  final int sortOrder;
  final bool builtIn;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SnippetRow({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.pinned,
    required this.useCount,
    this.lastUsedAt,
    required this.sortOrder,
    required this.builtIn,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['category'] = Variable<String>(category);
    map['pinned'] = Variable<bool>(pinned);
    map['use_count'] = Variable<int>(useCount);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['built_in'] = Variable<bool>(builtIn);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SnippetsCompanion toCompanion(bool nullToAbsent) {
    return SnippetsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      category: Value(category),
      pinned: Value(pinned),
      useCount: Value(useCount),
      lastUsedAt: lastUsedAt == null && nullToAbsent ? const Value.absent() : Value(lastUsedAt),
      sortOrder: Value(sortOrder),
      builtIn: Value(builtIn),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SnippetRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SnippetRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      category: serializer.fromJson<String>(json['category']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      useCount: serializer.fromJson<int>(json['useCount']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'category': serializer.toJson<String>(category),
      'pinned': serializer.toJson<bool>(pinned),
      'useCount': serializer.toJson<int>(useCount),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'builtIn': serializer.toJson<bool>(builtIn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SnippetRow copyWith({
    String? id,
    String? title,
    String? body,
    String? category,
    bool? pinned,
    int? useCount,
    Value<DateTime?> lastUsedAt = const Value.absent(),
    int? sortOrder,
    bool? builtIn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SnippetRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    pinned: pinned ?? this.pinned,
    useCount: useCount ?? this.useCount,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    sortOrder: sortOrder ?? this.sortOrder,
    builtIn: builtIn ?? this.builtIn,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SnippetRow copyWithCompanion(SnippetsCompanion data) {
    return SnippetRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      category: data.category.present ? data.category.value : this.category,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      lastUsedAt: data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SnippetRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('pinned: $pinned, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('builtIn: $builtIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, body, category, pinned, useCount, lastUsedAt, sortOrder, builtIn, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SnippetRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.category == this.category &&
          other.pinned == this.pinned &&
          other.useCount == this.useCount &&
          other.lastUsedAt == this.lastUsedAt &&
          other.sortOrder == this.sortOrder &&
          other.builtIn == this.builtIn &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SnippetsCompanion extends UpdateCompanion<SnippetRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String> category;
  final Value<bool> pinned;
  final Value<int> useCount;
  final Value<DateTime?> lastUsedAt;
  final Value<int> sortOrder;
  final Value<bool> builtIn;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SnippetsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.pinned = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SnippetsCompanion.insert({
    required String id,
    required String title,
    required String body,
    required String category,
    this.pinned = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.builtIn = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       body = Value(body),
       category = Value(category),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SnippetRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? category,
    Expression<bool>? pinned,
    Expression<int>? useCount,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? sortOrder,
    Expression<bool>? builtIn,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (category != null) 'category': category,
      if (pinned != null) 'pinned': pinned,
      if (useCount != null) 'use_count': useCount,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (builtIn != null) 'built_in': builtIn,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SnippetsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String>? category,
    Value<bool>? pinned,
    Value<int>? useCount,
    Value<DateTime?>? lastUsedAt,
    Value<int>? sortOrder,
    Value<bool>? builtIn,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SnippetsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      pinned: pinned ?? this.pinned,
      useCount: useCount ?? this.useCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      builtIn: builtIn ?? this.builtIn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnippetsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('pinned: $pinned, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('builtIn: $builtIn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HindiWordsTable extends HindiWords with TableInfo<$HindiWordsTable, HindiWordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HindiWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _latinMeta = const VerificationMeta('latin');
  @override
  late final GeneratedColumn<String> latin = GeneratedColumn<String>(
    'latin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hindiMeta = const VerificationMeta('hindi');
  @override
  late final GeneratedColumn<String> hindi = GeneratedColumn<String>(
    'hindi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [latin, hindi, uses, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hindi_words';
  @override
  VerificationContext validateIntegrity(Insertable<HindiWordRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('latin')) {
      context.handle(_latinMeta, latin.isAcceptableOrUnknown(data['latin']!, _latinMeta));
    } else if (isInserting) {
      context.missing(_latinMeta);
    }
    if (data.containsKey('hindi')) {
      context.handle(_hindiMeta, hindi.isAcceptableOrUnknown(data['hindi']!, _hindiMeta));
    } else if (isInserting) {
      context.missing(_hindiMeta);
    }
    if (data.containsKey('uses')) {
      context.handle(_usesMeta, uses.isAcceptableOrUnknown(data['uses']!, _usesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {latin};
  @override
  HindiWordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HindiWordRow(
      latin: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}latin'])!,
      hindi: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hindi'])!,
      uses: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}uses'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $HindiWordsTable createAlias(String alias) {
    return $HindiWordsTable(attachedDatabase, alias);
  }
}

class HindiWordRow extends DataClass implements Insertable<HindiWordRow> {
  /// Lower-case Latin spelling as typed.
  final String latin;
  final String hindi;
  final int uses;
  final DateTime updatedAt;
  const HindiWordRow({required this.latin, required this.hindi, required this.uses, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['latin'] = Variable<String>(latin);
    map['hindi'] = Variable<String>(hindi);
    map['uses'] = Variable<int>(uses);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  HindiWordsCompanion toCompanion(bool nullToAbsent) {
    return HindiWordsCompanion(
      latin: Value(latin),
      hindi: Value(hindi),
      uses: Value(uses),
      updatedAt: Value(updatedAt),
    );
  }

  factory HindiWordRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HindiWordRow(
      latin: serializer.fromJson<String>(json['latin']),
      hindi: serializer.fromJson<String>(json['hindi']),
      uses: serializer.fromJson<int>(json['uses']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'latin': serializer.toJson<String>(latin),
      'hindi': serializer.toJson<String>(hindi),
      'uses': serializer.toJson<int>(uses),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  HindiWordRow copyWith({String? latin, String? hindi, int? uses, DateTime? updatedAt}) => HindiWordRow(
    latin: latin ?? this.latin,
    hindi: hindi ?? this.hindi,
    uses: uses ?? this.uses,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  HindiWordRow copyWithCompanion(HindiWordsCompanion data) {
    return HindiWordRow(
      latin: data.latin.present ? data.latin.value : this.latin,
      hindi: data.hindi.present ? data.hindi.value : this.hindi,
      uses: data.uses.present ? data.uses.value : this.uses,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HindiWordRow(')
          ..write('latin: $latin, ')
          ..write('hindi: $hindi, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(latin, hindi, uses, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HindiWordRow &&
          other.latin == this.latin &&
          other.hindi == this.hindi &&
          other.uses == this.uses &&
          other.updatedAt == this.updatedAt);
}

class HindiWordsCompanion extends UpdateCompanion<HindiWordRow> {
  final Value<String> latin;
  final Value<String> hindi;
  final Value<int> uses;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const HindiWordsCompanion({
    this.latin = const Value.absent(),
    this.hindi = const Value.absent(),
    this.uses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HindiWordsCompanion.insert({
    required String latin,
    required String hindi,
    this.uses = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : latin = Value(latin),
       hindi = Value(hindi),
       updatedAt = Value(updatedAt);
  static Insertable<HindiWordRow> custom({
    Expression<String>? latin,
    Expression<String>? hindi,
    Expression<int>? uses,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (latin != null) 'latin': latin,
      if (hindi != null) 'hindi': hindi,
      if (uses != null) 'uses': uses,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HindiWordsCompanion copyWith({
    Value<String>? latin,
    Value<String>? hindi,
    Value<int>? uses,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return HindiWordsCompanion(
      latin: latin ?? this.latin,
      hindi: hindi ?? this.hindi,
      uses: uses ?? this.uses,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (latin.present) {
      map['latin'] = Variable<String>(latin.value);
    }
    if (hindi.present) {
      map['hindi'] = Variable<String>(hindi.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HindiWordsCompanion(')
          ..write('latin: $latin, ')
          ..write('hindi: $hindi, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BackupHistoryTable extends BackupHistory with TableInfo<$BackupHistoryTable, BackupHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BackupHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationMeta = const VerificationMeta('destination');
  @override
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
    'destination',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _automaticMeta = const VerificationMeta('automatic');
  @override
  late final GeneratedColumn<bool> automatic = GeneratedColumn<bool>(
    'automatic',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("automatic" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _okMeta = const VerificationMeta('ok');
  @override
  late final GeneratedColumn<bool> ok = GeneratedColumn<bool>(
    'ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("ok" IN (0, 1))'),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, action, destination, automatic, path, sizeBytes, ok, message];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_history';
  @override
  VerificationContext validateIntegrity(Insertable<BackupHistoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta, action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('destination')) {
      context.handle(_destinationMeta, destination.isAcceptableOrUnknown(data['destination']!, _destinationMeta));
    } else if (isInserting) {
      context.missing(_destinationMeta);
    }
    if (data.containsKey('automatic')) {
      context.handle(_automaticMeta, automatic.isAcceptableOrUnknown(data['automatic']!, _automaticMeta));
    }
    if (data.containsKey('path')) {
      context.handle(_pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    }
    if (data.containsKey('ok')) {
      context.handle(_okMeta, ok.isAcceptableOrUnknown(data['ok']!, _okMeta));
    } else if (isInserting) {
      context.missing(_okMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta, message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupHistoryRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}at'])!,
      action: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      destination: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}destination'])!,
      automatic: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}automatic'])!,
      path: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}path'])!,
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      ok: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}ok'])!,
      message: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}message'])!,
    );
  }

  @override
  $BackupHistoryTable createAlias(String alias) {
    return $BackupHistoryTable(attachedDatabase, alias);
  }
}

class BackupHistoryRow extends DataClass implements Insertable<BackupHistoryRow> {
  final int id;
  final DateTime at;

  /// backup or restore.
  final String action;

  /// BackupDestination.name: thisComputer, folder, cloud.
  final String destination;
  final bool automatic;
  final String path;
  final int sizeBytes;
  final bool ok;

  /// Error, or a short summary such as "12 customers, 40 bills".
  final String message;
  const BackupHistoryRow({
    required this.id,
    required this.at,
    required this.action,
    required this.destination,
    required this.automatic,
    required this.path,
    required this.sizeBytes,
    required this.ok,
    required this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['action'] = Variable<String>(action);
    map['destination'] = Variable<String>(destination);
    map['automatic'] = Variable<bool>(automatic);
    map['path'] = Variable<String>(path);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['ok'] = Variable<bool>(ok);
    map['message'] = Variable<String>(message);
    return map;
  }

  BackupHistoryCompanion toCompanion(bool nullToAbsent) {
    return BackupHistoryCompanion(
      id: Value(id),
      at: Value(at),
      action: Value(action),
      destination: Value(destination),
      automatic: Value(automatic),
      path: Value(path),
      sizeBytes: Value(sizeBytes),
      ok: Value(ok),
      message: Value(message),
    );
  }

  factory BackupHistoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      action: serializer.fromJson<String>(json['action']),
      destination: serializer.fromJson<String>(json['destination']),
      automatic: serializer.fromJson<bool>(json['automatic']),
      path: serializer.fromJson<String>(json['path']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      ok: serializer.fromJson<bool>(json['ok']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'action': serializer.toJson<String>(action),
      'destination': serializer.toJson<String>(destination),
      'automatic': serializer.toJson<bool>(automatic),
      'path': serializer.toJson<String>(path),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'ok': serializer.toJson<bool>(ok),
      'message': serializer.toJson<String>(message),
    };
  }

  BackupHistoryRow copyWith({
    int? id,
    DateTime? at,
    String? action,
    String? destination,
    bool? automatic,
    String? path,
    int? sizeBytes,
    bool? ok,
    String? message,
  }) => BackupHistoryRow(
    id: id ?? this.id,
    at: at ?? this.at,
    action: action ?? this.action,
    destination: destination ?? this.destination,
    automatic: automatic ?? this.automatic,
    path: path ?? this.path,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    ok: ok ?? this.ok,
    message: message ?? this.message,
  );
  BackupHistoryRow copyWithCompanion(BackupHistoryCompanion data) {
    return BackupHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      destination: data.destination.present ? data.destination.value : this.destination,
      automatic: data.automatic.present ? data.automatic.value : this.automatic,
      path: data.path.present ? data.path.value : this.path,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      ok: data.ok.present ? data.ok.value : this.ok,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('destination: $destination, ')
          ..write('automatic: $automatic, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('ok: $ok, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, action, destination, automatic, path, sizeBytes, ok, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupHistoryRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.action == this.action &&
          other.destination == this.destination &&
          other.automatic == this.automatic &&
          other.path == this.path &&
          other.sizeBytes == this.sizeBytes &&
          other.ok == this.ok &&
          other.message == this.message);
}

class BackupHistoryCompanion extends UpdateCompanion<BackupHistoryRow> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> action;
  final Value<String> destination;
  final Value<bool> automatic;
  final Value<String> path;
  final Value<int> sizeBytes;
  final Value<bool> ok;
  final Value<String> message;
  const BackupHistoryCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.destination = const Value.absent(),
    this.automatic = const Value.absent(),
    this.path = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.ok = const Value.absent(),
    this.message = const Value.absent(),
  });
  BackupHistoryCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String action,
    required String destination,
    this.automatic = const Value.absent(),
    this.path = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required bool ok,
    this.message = const Value.absent(),
  }) : at = Value(at),
       action = Value(action),
       destination = Value(destination),
       ok = Value(ok);
  static Insertable<BackupHistoryRow> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? action,
    Expression<String>? destination,
    Expression<bool>? automatic,
    Expression<String>? path,
    Expression<int>? sizeBytes,
    Expression<bool>? ok,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (destination != null) 'destination': destination,
      if (automatic != null) 'automatic': automatic,
      if (path != null) 'path': path,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (ok != null) 'ok': ok,
      if (message != null) 'message': message,
    });
  }

  BackupHistoryCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? action,
    Value<String>? destination,
    Value<bool>? automatic,
    Value<String>? path,
    Value<int>? sizeBytes,
    Value<bool>? ok,
    Value<String>? message,
  }) {
    return BackupHistoryCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      action: action ?? this.action,
      destination: destination ?? this.destination,
      automatic: automatic ?? this.automatic,
      path: path ?? this.path,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      ok: ok ?? this.ok,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (automatic.present) {
      map['automatic'] = Variable<bool>(automatic.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (ok.present) {
      map['ok'] = Variable<bool>(ok.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupHistoryCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('destination: $destination, ')
          ..write('automatic: $automatic, ')
          ..write('path: $path, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('ok: $ok, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

class $DocumentVersionsTable extends DocumentVersions with TableInfo<$DocumentVersionsTable, DocumentVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES documents (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedPathMeta = const VerificationMeta('storedPath');
  @override
  late final GeneratedColumn<String> storedPath = GeneratedColumn<String>(
    'stored_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    version,
    storedPath,
    displayName,
    sizeBytes,
    contentHash,
    createdAt,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_versions';
  @override
  VerificationContext validateIntegrity(Insertable<DocumentVersionRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('stored_path')) {
      context.handle(_storedPathMeta, storedPath.isAcceptableOrUnknown(data['stored_path']!, _storedPathMeta));
    } else if (isInserting) {
      context.missing(_storedPathMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(_displayNameMeta, displayName.isAcceptableOrUnknown(data['display_name']!, _displayNameMeta));
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(_contentHashMeta, contentHash.isAcceptableOrUnknown(data['content_hash']!, _contentHashMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentVersionRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}document_id'])!,
      version: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      storedPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}stored_path'])!,
      displayName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      contentHash: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}content_hash']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note'])!,
    );
  }

  @override
  $DocumentVersionsTable createAlias(String alias) {
    return $DocumentVersionsTable(attachedDatabase, alias);
  }
}

class DocumentVersionRow extends DataClass implements Insertable<DocumentVersionRow> {
  final int id;
  final String documentId;
  final int version;
  final String storedPath;
  final String displayName;
  final int sizeBytes;
  final String? contentHash;
  final DateTime createdAt;

  /// Why it was replaced: "Replaced by a new file", "Edited in Photo tools"…
  final String note;
  const DocumentVersionRow({
    required this.id,
    required this.documentId,
    required this.version,
    required this.storedPath,
    required this.displayName,
    required this.sizeBytes,
    this.contentHash,
    required this.createdAt,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<String>(documentId);
    map['version'] = Variable<int>(version);
    map['stored_path'] = Variable<String>(storedPath);
    map['display_name'] = Variable<String>(displayName);
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['note'] = Variable<String>(note);
    return map;
  }

  DocumentVersionsCompanion toCompanion(bool nullToAbsent) {
    return DocumentVersionsCompanion(
      id: Value(id),
      documentId: Value(documentId),
      version: Value(version),
      storedPath: Value(storedPath),
      displayName: Value(displayName),
      sizeBytes: Value(sizeBytes),
      contentHash: contentHash == null && nullToAbsent ? const Value.absent() : Value(contentHash),
      createdAt: Value(createdAt),
      note: Value(note),
    );
  }

  factory DocumentVersionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentVersionRow(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      version: serializer.fromJson<int>(json['version']),
      storedPath: serializer.fromJson<String>(json['storedPath']),
      displayName: serializer.fromJson<String>(json['displayName']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<String>(documentId),
      'version': serializer.toJson<int>(version),
      'storedPath': serializer.toJson<String>(storedPath),
      'displayName': serializer.toJson<String>(displayName),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'contentHash': serializer.toJson<String?>(contentHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'note': serializer.toJson<String>(note),
    };
  }

  DocumentVersionRow copyWith({
    int? id,
    String? documentId,
    int? version,
    String? storedPath,
    String? displayName,
    int? sizeBytes,
    Value<String?> contentHash = const Value.absent(),
    DateTime? createdAt,
    String? note,
  }) => DocumentVersionRow(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    version: version ?? this.version,
    storedPath: storedPath ?? this.storedPath,
    displayName: displayName ?? this.displayName,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    createdAt: createdAt ?? this.createdAt,
    note: note ?? this.note,
  );
  DocumentVersionRow copyWithCompanion(DocumentVersionsCompanion data) {
    return DocumentVersionRow(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      version: data.version.present ? data.version.value : this.version,
      storedPath: data.storedPath.present ? data.storedPath.value : this.storedPath,
      displayName: data.displayName.present ? data.displayName.value : this.displayName,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      contentHash: data.contentHash.present ? data.contentHash.value : this.contentHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVersionRow(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('version: $version, ')
          ..write('storedPath: $storedPath, ')
          ..write('displayName: $displayName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('contentHash: $contentHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, documentId, version, storedPath, displayName, sizeBytes, contentHash, createdAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentVersionRow &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.version == this.version &&
          other.storedPath == this.storedPath &&
          other.displayName == this.displayName &&
          other.sizeBytes == this.sizeBytes &&
          other.contentHash == this.contentHash &&
          other.createdAt == this.createdAt &&
          other.note == this.note);
}

class DocumentVersionsCompanion extends UpdateCompanion<DocumentVersionRow> {
  final Value<int> id;
  final Value<String> documentId;
  final Value<int> version;
  final Value<String> storedPath;
  final Value<String> displayName;
  final Value<int> sizeBytes;
  final Value<String?> contentHash;
  final Value<DateTime> createdAt;
  final Value<String> note;
  const DocumentVersionsCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.version = const Value.absent(),
    this.storedPath = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.note = const Value.absent(),
  });
  DocumentVersionsCompanion.insert({
    this.id = const Value.absent(),
    required String documentId,
    required int version,
    required String storedPath,
    required String displayName,
    required int sizeBytes,
    this.contentHash = const Value.absent(),
    required DateTime createdAt,
    this.note = const Value.absent(),
  }) : documentId = Value(documentId),
       version = Value(version),
       storedPath = Value(storedPath),
       displayName = Value(displayName),
       sizeBytes = Value(sizeBytes),
       createdAt = Value(createdAt);
  static Insertable<DocumentVersionRow> custom({
    Expression<int>? id,
    Expression<String>? documentId,
    Expression<int>? version,
    Expression<String>? storedPath,
    Expression<String>? displayName,
    Expression<int>? sizeBytes,
    Expression<String>? contentHash,
    Expression<DateTime>? createdAt,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (version != null) 'version': version,
      if (storedPath != null) 'stored_path': storedPath,
      if (displayName != null) 'display_name': displayName,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (contentHash != null) 'content_hash': contentHash,
      if (createdAt != null) 'created_at': createdAt,
      if (note != null) 'note': note,
    });
  }

  DocumentVersionsCompanion copyWith({
    Value<int>? id,
    Value<String>? documentId,
    Value<int>? version,
    Value<String>? storedPath,
    Value<String>? displayName,
    Value<int>? sizeBytes,
    Value<String?>? contentHash,
    Value<DateTime>? createdAt,
    Value<String>? note,
  }) {
    return DocumentVersionsCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      version: version ?? this.version,
      storedPath: storedPath ?? this.storedPath,
      displayName: displayName ?? this.displayName,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      contentHash: contentHash ?? this.contentHash,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (storedPath.present) {
      map['stored_path'] = Variable<String>(storedPath.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVersionsCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('version: $version, ')
          ..write('storedPath: $storedPath, ')
          ..write('displayName: $displayName, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('contentHash: $contentHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $BrowserSessionTabsTable extends BrowserSessionTabs with TableInfo<$BrowserSessionTabsTable, BrowserSessionTab> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrowserSessionTabsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, position, url, title, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'browser_session_tabs';
  @override
  VerificationContext validateIntegrity(Insertable<BrowserSessionTab> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta, active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrowserSessionTab map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrowserSessionTab(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      active: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
    );
  }

  @override
  $BrowserSessionTabsTable createAlias(String alias) {
    return $BrowserSessionTabsTable(attachedDatabase, alias);
  }
}

class BrowserSessionTab extends DataClass implements Insertable<BrowserSessionTab> {
  final String id;

  /// Order in the tab strip, from 0.
  final int position;
  final String url;
  final String title;

  /// The tab that was in front.
  final bool active;
  const BrowserSessionTab({
    required this.id,
    required this.position,
    required this.url,
    required this.title,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['position'] = Variable<int>(position);
    map['url'] = Variable<String>(url);
    map['title'] = Variable<String>(title);
    map['active'] = Variable<bool>(active);
    return map;
  }

  BrowserSessionTabsCompanion toCompanion(bool nullToAbsent) {
    return BrowserSessionTabsCompanion(
      id: Value(id),
      position: Value(position),
      url: Value(url),
      title: Value(title),
      active: Value(active),
    );
  }

  factory BrowserSessionTab.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrowserSessionTab(
      id: serializer.fromJson<String>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String>(json['title']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'position': serializer.toJson<int>(position),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String>(title),
      'active': serializer.toJson<bool>(active),
    };
  }

  BrowserSessionTab copyWith({String? id, int? position, String? url, String? title, bool? active}) =>
      BrowserSessionTab(
        id: id ?? this.id,
        position: position ?? this.position,
        url: url ?? this.url,
        title: title ?? this.title,
        active: active ?? this.active,
      );
  BrowserSessionTab copyWithCompanion(BrowserSessionTabsCompanion data) {
    return BrowserSessionTab(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrowserSessionTab(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, position, url, title, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrowserSessionTab &&
          other.id == this.id &&
          other.position == this.position &&
          other.url == this.url &&
          other.title == this.title &&
          other.active == this.active);
}

class BrowserSessionTabsCompanion extends UpdateCompanion<BrowserSessionTab> {
  final Value<String> id;
  final Value<int> position;
  final Value<String> url;
  final Value<String> title;
  final Value<bool> active;
  final Value<int> rowid;
  const BrowserSessionTabsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BrowserSessionTabsCompanion.insert({
    required String id,
    required int position,
    required String url,
    this.title = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       url = Value(url);
  static Insertable<BrowserSessionTab> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<String>? url,
    Expression<String>? title,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BrowserSessionTabsCompanion copyWith({
    Value<String>? id,
    Value<int>? position,
    Value<String>? url,
    Value<String>? title,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return BrowserSessionTabsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      url: url ?? this.url,
      title: title ?? this.title,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrowserSessionTabsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BrowserBookmarksTable extends BrowserBookmarks with TableInfo<$BrowserBookmarksTable, BrowserBookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrowserBookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES browser_bookmarks (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _rootMeta = const VerificationMeta('root');
  @override
  late final GeneratedColumn<String> root = GeneratedColumn<String>(
    'root',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bar'),
  );
  static const VerificationMeta _isFolderMeta = const VerificationMeta('isFolder');
  @override
  late final GeneratedColumn<bool> isFolder = GeneratedColumn<bool>(
    'is_folder',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_folder" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, parentId, root, isFolder, title, url, position, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'browser_bookmarks';
  @override
  VerificationContext validateIntegrity(Insertable<BrowserBookmarkRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta, parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    if (data.containsKey('root')) {
      context.handle(_rootMeta, root.isAcceptableOrUnknown(data['root']!, _rootMeta));
    }
    if (data.containsKey('is_folder')) {
      context.handle(_isFolderMeta, isFolder.isAcceptableOrUnknown(data['is_folder']!, _isFolderMeta));
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrowserBookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrowserBookmarkRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      parentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}parent_id']),
      root: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}root'])!,
      isFolder: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_folder'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BrowserBookmarksTable createAlias(String alias) {
    return $BrowserBookmarksTable(attachedDatabase, alias);
  }
}

class BrowserBookmarkRow extends DataClass implements Insertable<BrowserBookmarkRow> {
  final String id;

  /// The folder it is in, or null at the top of [root].
  final String? parentId;

  /// 'bar' (shown under the toolbar) or 'other'.
  final String root;
  final bool isFolder;
  final String title;

  /// Empty for folders.
  final String url;
  final int position;
  final DateTime createdAt;
  const BrowserBookmarkRow({
    required this.id,
    this.parentId,
    required this.root,
    required this.isFolder,
    required this.title,
    required this.url,
    required this.position,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['root'] = Variable<String>(root);
    map['is_folder'] = Variable<bool>(isFolder);
    map['title'] = Variable<String>(title);
    map['url'] = Variable<String>(url);
    map['position'] = Variable<int>(position);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BrowserBookmarksCompanion toCompanion(bool nullToAbsent) {
    return BrowserBookmarksCompanion(
      id: Value(id),
      parentId: parentId == null && nullToAbsent ? const Value.absent() : Value(parentId),
      root: Value(root),
      isFolder: Value(isFolder),
      title: Value(title),
      url: Value(url),
      position: Value(position),
      createdAt: Value(createdAt),
    );
  }

  factory BrowserBookmarkRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrowserBookmarkRow(
      id: serializer.fromJson<String>(json['id']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      root: serializer.fromJson<String>(json['root']),
      isFolder: serializer.fromJson<bool>(json['isFolder']),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String>(json['url']),
      position: serializer.fromJson<int>(json['position']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentId': serializer.toJson<String?>(parentId),
      'root': serializer.toJson<String>(root),
      'isFolder': serializer.toJson<bool>(isFolder),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String>(url),
      'position': serializer.toJson<int>(position),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BrowserBookmarkRow copyWith({
    String? id,
    Value<String?> parentId = const Value.absent(),
    String? root,
    bool? isFolder,
    String? title,
    String? url,
    int? position,
    DateTime? createdAt,
  }) => BrowserBookmarkRow(
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    root: root ?? this.root,
    isFolder: isFolder ?? this.isFolder,
    title: title ?? this.title,
    url: url ?? this.url,
    position: position ?? this.position,
    createdAt: createdAt ?? this.createdAt,
  );
  BrowserBookmarkRow copyWithCompanion(BrowserBookmarksCompanion data) {
    return BrowserBookmarkRow(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      root: data.root.present ? data.root.value : this.root,
      isFolder: data.isFolder.present ? data.isFolder.value : this.isFolder,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      position: data.position.present ? data.position.value : this.position,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrowserBookmarkRow(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('root: $root, ')
          ..write('isFolder: $isFolder, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, parentId, root, isFolder, title, url, position, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrowserBookmarkRow &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.root == this.root &&
          other.isFolder == this.isFolder &&
          other.title == this.title &&
          other.url == this.url &&
          other.position == this.position &&
          other.createdAt == this.createdAt);
}

class BrowserBookmarksCompanion extends UpdateCompanion<BrowserBookmarkRow> {
  final Value<String> id;
  final Value<String?> parentId;
  final Value<String> root;
  final Value<bool> isFolder;
  final Value<String> title;
  final Value<String> url;
  final Value<int> position;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BrowserBookmarksCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.root = const Value.absent(),
    this.isFolder = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.position = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BrowserBookmarksCompanion.insert({
    required String id,
    this.parentId = const Value.absent(),
    this.root = const Value.absent(),
    this.isFolder = const Value.absent(),
    required String title,
    this.url = const Value.absent(),
    this.position = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<BrowserBookmarkRow> custom({
    Expression<String>? id,
    Expression<String>? parentId,
    Expression<String>? root,
    Expression<bool>? isFolder,
    Expression<String>? title,
    Expression<String>? url,
    Expression<int>? position,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (root != null) 'root': root,
      if (isFolder != null) 'is_folder': isFolder,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (position != null) 'position': position,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BrowserBookmarksCompanion copyWith({
    Value<String>? id,
    Value<String?>? parentId,
    Value<String>? root,
    Value<bool>? isFolder,
    Value<String>? title,
    Value<String>? url,
    Value<int>? position,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BrowserBookmarksCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      root: root ?? this.root,
      isFolder: isFolder ?? this.isFolder,
      title: title ?? this.title,
      url: url ?? this.url,
      position: position ?? this.position,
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
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (root.present) {
      map['root'] = Variable<String>(root.value);
    }
    if (isFolder.present) {
      map['is_folder'] = Variable<bool>(isFolder.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrowserBookmarksCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('root: $root, ')
          ..write('isFolder: $isFolder, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BrowserHistoryTable extends BrowserHistory with TableInfo<$BrowserHistoryTable, BrowserHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrowserHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _visitedAtMeta = const VerificationMeta('visitedAt');
  @override
  late final GeneratedColumn<DateTime> visitedAt = GeneratedColumn<DateTime>(
    'visited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, url, title, visitedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'browser_history';
  @override
  VerificationContext validateIntegrity(Insertable<BrowserHistoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('visited_at')) {
      context.handle(_visitedAtMeta, visitedAt.isAcceptableOrUnknown(data['visited_at']!, _visitedAtMeta));
    } else if (isInserting) {
      context.missing(_visitedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrowserHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrowserHistoryRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      visitedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}visited_at'])!,
    );
  }

  @override
  $BrowserHistoryTable createAlias(String alias) {
    return $BrowserHistoryTable(attachedDatabase, alias);
  }
}

class BrowserHistoryRow extends DataClass implements Insertable<BrowserHistoryRow> {
  final int id;
  final String url;
  final String title;
  final DateTime visitedAt;
  const BrowserHistoryRow({required this.id, required this.url, required this.title, required this.visitedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    map['title'] = Variable<String>(title);
    map['visited_at'] = Variable<DateTime>(visitedAt);
    return map;
  }

  BrowserHistoryCompanion toCompanion(bool nullToAbsent) {
    return BrowserHistoryCompanion(id: Value(id), url: Value(url), title: Value(title), visitedAt: Value(visitedAt));
  }

  factory BrowserHistoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrowserHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      title: serializer.fromJson<String>(json['title']),
      visitedAt: serializer.fromJson<DateTime>(json['visitedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'title': serializer.toJson<String>(title),
      'visitedAt': serializer.toJson<DateTime>(visitedAt),
    };
  }

  BrowserHistoryRow copyWith({int? id, String? url, String? title, DateTime? visitedAt}) => BrowserHistoryRow(
    id: id ?? this.id,
    url: url ?? this.url,
    title: title ?? this.title,
    visitedAt: visitedAt ?? this.visitedAt,
  );
  BrowserHistoryRow copyWithCompanion(BrowserHistoryCompanion data) {
    return BrowserHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      title: data.title.present ? data.title.value : this.title,
      visitedAt: data.visitedAt.present ? data.visitedAt.value : this.visitedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrowserHistoryRow(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('visitedAt: $visitedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, url, title, visitedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrowserHistoryRow &&
          other.id == this.id &&
          other.url == this.url &&
          other.title == this.title &&
          other.visitedAt == this.visitedAt);
}

class BrowserHistoryCompanion extends UpdateCompanion<BrowserHistoryRow> {
  final Value<int> id;
  final Value<String> url;
  final Value<String> title;
  final Value<DateTime> visitedAt;
  const BrowserHistoryCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.title = const Value.absent(),
    this.visitedAt = const Value.absent(),
  });
  BrowserHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    this.title = const Value.absent(),
    required DateTime visitedAt,
  }) : url = Value(url),
       visitedAt = Value(visitedAt);
  static Insertable<BrowserHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<String>? title,
    Expression<DateTime>? visitedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (title != null) 'title': title,
      if (visitedAt != null) 'visited_at': visitedAt,
    });
  }

  BrowserHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<String>? title,
    Value<DateTime>? visitedAt,
  }) {
    return BrowserHistoryCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      title: title ?? this.title,
      visitedAt: visitedAt ?? this.visitedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (visitedAt.present) {
      map['visited_at'] = Variable<DateTime>(visitedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrowserHistoryCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('title: $title, ')
          ..write('visitedAt: $visitedAt')
          ..write(')'))
        .toString();
  }
}

class $BrowserDownloadsTable extends BrowserDownloads with TableInfo<$BrowserDownloadsTable, BrowserDownloadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrowserDownloadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _savedPathMeta = const VerificationMeta('savedPath');
  @override
  late final GeneratedColumn<String> savedPath = GeneratedColumn<String>(
    'saved_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta('sizeBytes');
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studioMeta = const VerificationMeta('studio');
  @override
  late final GeneratedColumn<String> studio = GeneratedColumn<String>(
    'studio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta('documentId');
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fileName,
    url,
    savedPath,
    sizeBytes,
    status,
    studio,
    documentId,
    error,
    startedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'browser_downloads';
  @override
  VerificationContext validateIntegrity(Insertable<BrowserDownloadRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta, fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    }
    if (data.containsKey('saved_path')) {
      context.handle(_savedPathMeta, savedPath.isAcceptableOrUnknown(data['saved_path']!, _savedPathMeta));
    }
    if (data.containsKey('size_bytes')) {
      context.handle(_sizeBytesMeta, sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('studio')) {
      context.handle(_studioMeta, studio.isAcceptableOrUnknown(data['studio']!, _studioMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(_documentIdMeta, documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta));
    }
    if (data.containsKey('error')) {
      context.handle(_errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrowserDownloadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrowserDownloadRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      fileName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      savedPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}saved_path']),
      sizeBytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size_bytes'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      studio: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}studio']),
      documentId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}document_id']),
      error: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}error']),
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
    );
  }

  @override
  $BrowserDownloadsTable createAlias(String alias) {
    return $BrowserDownloadsTable(attachedDatabase, alias);
  }
}

class BrowserDownloadRow extends DataClass implements Insertable<BrowserDownloadRow> {
  final String id;
  final String fileName;

  /// Where it came from (empty for files the page made itself).
  final String url;
  final String? savedPath;
  final int sizeBytes;

  /// DownloadStatus.name.
  final String status;

  /// StudioResult.name, when finished.
  final String? studio;
  final String? documentId;
  final String? error;
  final DateTime startedAt;
  const BrowserDownloadRow({
    required this.id,
    required this.fileName,
    required this.url,
    this.savedPath,
    required this.sizeBytes,
    required this.status,
    this.studio,
    this.documentId,
    this.error,
    required this.startedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['url'] = Variable<String>(url);
    if (!nullToAbsent || savedPath != null) {
      map['saved_path'] = Variable<String>(savedPath);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || studio != null) {
      map['studio'] = Variable<String>(studio);
    }
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<String>(documentId);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    return map;
  }

  BrowserDownloadsCompanion toCompanion(bool nullToAbsent) {
    return BrowserDownloadsCompanion(
      id: Value(id),
      fileName: Value(fileName),
      url: Value(url),
      savedPath: savedPath == null && nullToAbsent ? const Value.absent() : Value(savedPath),
      sizeBytes: Value(sizeBytes),
      status: Value(status),
      studio: studio == null && nullToAbsent ? const Value.absent() : Value(studio),
      documentId: documentId == null && nullToAbsent ? const Value.absent() : Value(documentId),
      error: error == null && nullToAbsent ? const Value.absent() : Value(error),
      startedAt: Value(startedAt),
    );
  }

  factory BrowserDownloadRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrowserDownloadRow(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      url: serializer.fromJson<String>(json['url']),
      savedPath: serializer.fromJson<String?>(json['savedPath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      status: serializer.fromJson<String>(json['status']),
      studio: serializer.fromJson<String?>(json['studio']),
      documentId: serializer.fromJson<String?>(json['documentId']),
      error: serializer.fromJson<String?>(json['error']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'url': serializer.toJson<String>(url),
      'savedPath': serializer.toJson<String?>(savedPath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'status': serializer.toJson<String>(status),
      'studio': serializer.toJson<String?>(studio),
      'documentId': serializer.toJson<String?>(documentId),
      'error': serializer.toJson<String?>(error),
      'startedAt': serializer.toJson<DateTime>(startedAt),
    };
  }

  BrowserDownloadRow copyWith({
    String? id,
    String? fileName,
    String? url,
    Value<String?> savedPath = const Value.absent(),
    int? sizeBytes,
    String? status,
    Value<String?> studio = const Value.absent(),
    Value<String?> documentId = const Value.absent(),
    Value<String?> error = const Value.absent(),
    DateTime? startedAt,
  }) => BrowserDownloadRow(
    id: id ?? this.id,
    fileName: fileName ?? this.fileName,
    url: url ?? this.url,
    savedPath: savedPath.present ? savedPath.value : this.savedPath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    status: status ?? this.status,
    studio: studio.present ? studio.value : this.studio,
    documentId: documentId.present ? documentId.value : this.documentId,
    error: error.present ? error.value : this.error,
    startedAt: startedAt ?? this.startedAt,
  );
  BrowserDownloadRow copyWithCompanion(BrowserDownloadsCompanion data) {
    return BrowserDownloadRow(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      url: data.url.present ? data.url.value : this.url,
      savedPath: data.savedPath.present ? data.savedPath.value : this.savedPath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      status: data.status.present ? data.status.value : this.status,
      studio: data.studio.present ? data.studio.value : this.studio,
      documentId: data.documentId.present ? data.documentId.value : this.documentId,
      error: data.error.present ? data.error.value : this.error,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrowserDownloadRow(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('url: $url, ')
          ..write('savedPath: $savedPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status, ')
          ..write('studio: $studio, ')
          ..write('documentId: $documentId, ')
          ..write('error: $error, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fileName, url, savedPath, sizeBytes, status, studio, documentId, error, startedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrowserDownloadRow &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.url == this.url &&
          other.savedPath == this.savedPath &&
          other.sizeBytes == this.sizeBytes &&
          other.status == this.status &&
          other.studio == this.studio &&
          other.documentId == this.documentId &&
          other.error == this.error &&
          other.startedAt == this.startedAt);
}

class BrowserDownloadsCompanion extends UpdateCompanion<BrowserDownloadRow> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<String> url;
  final Value<String?> savedPath;
  final Value<int> sizeBytes;
  final Value<String> status;
  final Value<String?> studio;
  final Value<String?> documentId;
  final Value<String?> error;
  final Value<DateTime> startedAt;
  final Value<int> rowid;
  const BrowserDownloadsCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.url = const Value.absent(),
    this.savedPath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.studio = const Value.absent(),
    this.documentId = const Value.absent(),
    this.error = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BrowserDownloadsCompanion.insert({
    required String id,
    required String fileName,
    this.url = const Value.absent(),
    this.savedPath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required String status,
    this.studio = const Value.absent(),
    this.documentId = const Value.absent(),
    this.error = const Value.absent(),
    required DateTime startedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       status = Value(status),
       startedAt = Value(startedAt);
  static Insertable<BrowserDownloadRow> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<String>? url,
    Expression<String>? savedPath,
    Expression<int>? sizeBytes,
    Expression<String>? status,
    Expression<String>? studio,
    Expression<String>? documentId,
    Expression<String>? error,
    Expression<DateTime>? startedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (url != null) 'url': url,
      if (savedPath != null) 'saved_path': savedPath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (status != null) 'status': status,
      if (studio != null) 'studio': studio,
      if (documentId != null) 'document_id': documentId,
      if (error != null) 'error': error,
      if (startedAt != null) 'started_at': startedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BrowserDownloadsCompanion copyWith({
    Value<String>? id,
    Value<String>? fileName,
    Value<String>? url,
    Value<String?>? savedPath,
    Value<int>? sizeBytes,
    Value<String>? status,
    Value<String?>? studio,
    Value<String?>? documentId,
    Value<String?>? error,
    Value<DateTime>? startedAt,
    Value<int>? rowid,
  }) {
    return BrowserDownloadsCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      url: url ?? this.url,
      savedPath: savedPath ?? this.savedPath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      status: status ?? this.status,
      studio: studio ?? this.studio,
      documentId: documentId ?? this.documentId,
      error: error ?? this.error,
      startedAt: startedAt ?? this.startedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (savedPath.present) {
      map['saved_path'] = Variable<String>(savedPath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (studio.present) {
      map['studio'] = Variable<String>(studio.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrowserDownloadsCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('url: $url, ')
          ..write('savedPath: $savedPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('status: $status, ')
          ..write('studio: $studio, ')
          ..write('documentId: $documentId, ')
          ..write('error: $error, ')
          ..write('startedAt: $startedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CustomerRecordsTable customerRecords = $CustomerRecordsTable(this);
  late final $PortalsTable portals = $PortalsTable(this);
  late final $ServiceCatalogTable serviceCatalog = $ServiceCatalogTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $ImagePresetsTable imagePresets = $ImagePresetsTable(this);
  late final $CardLayoutsTable cardLayouts = $CardLayoutsTable(this);
  late final $PrintCalibrationsTable printCalibrations = $PrintCalibrationsTable(this);
  late final $FormTemplatesTable formTemplates = $FormTemplatesTable(this);
  late final $CustomerApplicationsTable customerApplications = $CustomerApplicationsTable(this);
  late final $CustomerBillsTable customerBills = $CustomerBillsTable(this);
  late final $CustomerPaymentsTable customerPayments = $CustomerPaymentsTable(this);
  late final $CustomerNotesTable customerNotes = $CustomerNotesTable(this);
  late final $CustomerFilesTable customerFiles = $CustomerFilesTable(this);
  late final $CustomerEventsTable customerEvents = $CustomerEventsTable(this);
  late final $AccessLogTable accessLog = $AccessLogTable(this);
  late final $CustomerRemindersTable customerReminders = $CustomerRemindersTable(this);
  late final $BillLinesTable billLines = $BillLinesTable(this);
  late final $WalletAccountsTable walletAccounts = $WalletAccountsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $CashbookDaysTable cashbookDays = $CashbookDaysTable(this);
  late final $WalletEntriesTable walletEntries = $WalletEntriesTable(this);
  late final $WalletChecksTable walletChecks = $WalletChecksTable(this);
  late final $SnippetsTable snippets = $SnippetsTable(this);
  late final $HindiWordsTable hindiWords = $HindiWordsTable(this);
  late final $BackupHistoryTable backupHistory = $BackupHistoryTable(this);
  late final $DocumentVersionsTable documentVersions = $DocumentVersionsTable(this);
  late final $BrowserSessionTabsTable browserSessionTabs = $BrowserSessionTabsTable(this);
  late final $BrowserBookmarksTable browserBookmarks = $BrowserBookmarksTable(this);
  late final $BrowserHistoryTable browserHistory = $BrowserHistoryTable(this);
  late final $BrowserDownloadsTable browserDownloads = $BrowserDownloadsTable(this);
  late final Index documentsCustomer = Index(
    'documents_customer',
    'CREATE INDEX documents_customer ON documents (customer_id)',
  );
  late final Index documentsHash = Index('documents_hash', 'CREATE INDEX documents_hash ON documents (content_hash)');
  late final Index documentsExpires = Index(
    'documents_expires',
    'CREATE INDEX documents_expires ON documents (expires_on)',
  );
  late final Index customerApplicationsCustomer = Index(
    'customer_applications_customer',
    'CREATE INDEX customer_applications_customer ON customer_applications (customer_id)',
  );
  late final Index customerApplicationsStatus = Index(
    'customer_applications_status',
    'CREATE INDEX customer_applications_status ON customer_applications (status)',
  );
  late final Index customerApplicationsExpected = Index(
    'customer_applications_expected',
    'CREATE INDEX customer_applications_expected ON customer_applications (expected_on)',
  );
  late final Index customerBillsCustomer = Index(
    'customer_bills_customer',
    'CREATE INDEX customer_bills_customer ON customer_bills (customer_id)',
  );
  late final Index customerPaymentsBill = Index(
    'customer_payments_bill',
    'CREATE INDEX customer_payments_bill ON customer_payments (bill_id)',
  );
  late final Index customerPaymentsReceived = Index(
    'customer_payments_received',
    'CREATE INDEX customer_payments_received ON customer_payments (received_at)',
  );
  late final Index customerNotesCustomer = Index(
    'customer_notes_customer',
    'CREATE INDEX customer_notes_customer ON customer_notes (customer_id)',
  );
  late final Index customerFilesCustomer = Index(
    'customer_files_customer',
    'CREATE INDEX customer_files_customer ON customer_files (customer_id)',
  );
  late final Index customerEventsCustomer = Index(
    'customer_events_customer',
    'CREATE INDEX customer_events_customer ON customer_events (customer_id, at)',
  );
  late final Index accessLogAt = Index('access_log_at', 'CREATE INDEX access_log_at ON access_log (at)');
  late final Index customerRemindersDue = Index(
    'customer_reminders_due',
    'CREATE INDEX customer_reminders_due ON customer_reminders (due_at)',
  );
  late final Index customerRemindersCustomer = Index(
    'customer_reminders_customer',
    'CREATE INDEX customer_reminders_customer ON customer_reminders (customer_id)',
  );
  late final Index billLinesBill = Index('bill_lines_bill', 'CREATE INDEX bill_lines_bill ON bill_lines (bill_id)');
  late final Index expensesSpent = Index('expenses_spent', 'CREATE INDEX expenses_spent ON expenses (spent_on)');
  late final Index walletEntriesAccount = Index(
    'wallet_entries_account',
    'CREATE INDEX wallet_entries_account ON wallet_entries (account_id, at)',
  );
  late final Index walletEntriesTo = Index(
    'wallet_entries_to',
    'CREATE INDEX wallet_entries_to ON wallet_entries (to_account_id, at)',
  );
  late final Index walletChecksAccount = Index(
    'wallet_checks_account',
    'CREATE INDEX wallet_checks_account ON wallet_checks (account_id, at)',
  );
  late final Index documentVersionsDocument = Index(
    'document_versions_document',
    'CREATE INDEX document_versions_document ON document_versions (document_id)',
  );
  late final Index browserHistoryVisited = Index(
    'browser_history_visited',
    'CREATE INDEX browser_history_visited ON browser_history (visited_at)',
  );
  late final Index browserHistoryUrl = Index(
    'browser_history_url',
    'CREATE INDEX browser_history_url ON browser_history (url)',
  );
  late final Index browserDownloadsStarted = Index(
    'browser_downloads_started',
    'CREATE INDEX browser_downloads_started ON browser_downloads (started_at)',
  );
  late final DocumentsDao documentsDao = DocumentsDao(this as AppDatabase);
  late final ImagePresetsDao imagePresetsDao = ImagePresetsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customerRecords,
    portals,
    serviceCatalog,
    documents,
    imagePresets,
    cardLayouts,
    printCalibrations,
    formTemplates,
    customerApplications,
    customerBills,
    customerPayments,
    customerNotes,
    customerFiles,
    customerEvents,
    accessLog,
    customerReminders,
    billLines,
    walletAccounts,
    expenses,
    cashbookDays,
    walletEntries,
    walletChecks,
    snippets,
    hindiWords,
    backupHistory,
    documentVersions,
    browserSessionTabs,
    browserBookmarks,
    browserHistory,
    browserDownloads,
    documentsCustomer,
    documentsHash,
    documentsExpires,
    customerApplicationsCustomer,
    customerApplicationsStatus,
    customerApplicationsExpected,
    customerBillsCustomer,
    customerPaymentsBill,
    customerPaymentsReceived,
    customerNotesCustomer,
    customerFilesCustomer,
    customerEventsCustomer,
    accessLogAt,
    customerRemindersDue,
    customerRemindersCustomer,
    billLinesBill,
    expensesSpent,
    walletEntriesAccount,
    walletEntriesTo,
    walletChecksAccount,
    documentVersionsDocument,
    browserHistoryVisited,
    browserHistoryUrl,
    browserDownloadsStarted,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('portals', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('service_catalog', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('documents', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('service_catalog', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('documents', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_applications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_bills', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_applications', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_bills', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_bills', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_files', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_records', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_applications', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('customer_reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('customer_bills', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('bill_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('portals', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('wallet_accounts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('wallet_accounts', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('expenses', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('wallet_accounts', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('wallet_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('wallet_accounts', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('wallet_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('wallet_accounts', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('wallet_checks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('wallet_entries', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('wallet_checks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('documents', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('document_versions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('browser_bookmarks', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('browser_bookmarks', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CustomerRecordsTableCreateCompanionBuilder = CustomerRecordsCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  Value<bool> temporary,
  Value<DateTime?> expiresAt,
  Value<DateTime?> lastUsedAt,
  required DateTime updatedAt,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});
typedef $$CustomerRecordsTableUpdateCompanionBuilder = CustomerRecordsCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<bool> temporary,
  Value<DateTime?> expiresAt,
  Value<DateTime?> lastUsedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});

final class $$CustomerRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $CustomerRecordsTable, CustomerRecordRow> {
  $$CustomerRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DocumentsTable, List<DocumentRow>> _documentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.documents, aliasName: 'customer_records__id__documents__customer_id');

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerApplicationsTable, List<ApplicationRow>> _customerApplicationsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.customerApplications,
    aliasName: 'customer_records__id__customer_applications__customer_id',
  );

  $$CustomerApplicationsTableProcessedTableManager get customerApplicationsRefs {
    final manager = $$CustomerApplicationsTableTableManager(
      $_db,
      $_db.customerApplications,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerApplicationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerBillsTable, List<BillRow>> _customerBillsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.customerBills, aliasName: 'customer_records__id__customer_bills__customer_id');

  $$CustomerBillsTableProcessedTableManager get customerBillsRefs {
    final manager = $$CustomerBillsTableTableManager(
      $_db,
      $_db.customerBills,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerBillsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerPaymentsTable, List<PaymentRow>> _customerPaymentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.customerPayments,
        aliasName: 'customer_records__id__customer_payments__customer_id',
      );

  $$CustomerPaymentsTableProcessedTableManager get customerPaymentsRefs {
    final manager = $$CustomerPaymentsTableTableManager(
      $_db,
      $_db.customerPayments,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerPaymentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerNotesTable, List<NoteRow>> _customerNotesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.customerNotes, aliasName: 'customer_records__id__customer_notes__customer_id');

  $$CustomerNotesTableProcessedTableManager get customerNotesRefs {
    final manager = $$CustomerNotesTableTableManager(
      $_db,
      $_db.customerNotes,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerNotesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerFilesTable, List<CustomerFileRow>> _customerFilesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.customerFiles, aliasName: 'customer_records__id__customer_files__customer_id');

  $$CustomerFilesTableProcessedTableManager get customerFilesRefs {
    final manager = $$CustomerFilesTableTableManager(
      $_db,
      $_db.customerFiles,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerFilesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerEventsTable, List<CustomerEventRow>> _customerEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.customerEvents, aliasName: 'customer_records__id__customer_events__customer_id');

  $$CustomerEventsTableProcessedTableManager get customerEventsRefs {
    final manager = $$CustomerEventsTableTableManager(
      $_db,
      $_db.customerEvents,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerEventsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerRemindersTable, List<ReminderRow>> _customerRemindersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.customerReminders,
    aliasName: 'customer_records__id__customer_reminders__customer_id',
  );

  $$CustomerRemindersTableProcessedTableManager get customerRemindersRefs {
    final manager = $$CustomerRemindersTableTableManager(
      $_db,
      $_db.customerReminders,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerRemindersRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CustomerRecordsTableFilterComposer extends Composer<_$AppDatabase, $CustomerRecordsTable> {
  $$CustomerRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get temporary =>
      $composableBuilder(column: $table.temporary, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> documentsRefs(Expression<bool> Function($$DocumentsTableFilterComposer f) f) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerApplicationsRefs(Expression<bool> Function($$CustomerApplicationsTableFilterComposer f) f) {
    final $$CustomerApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerBillsRefs(Expression<bool> Function($$CustomerBillsTableFilterComposer f) f) {
    final $$CustomerBillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableFilterComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerPaymentsRefs(Expression<bool> Function($$CustomerPaymentsTableFilterComposer f) f) {
    final $$CustomerPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerPayments,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.customerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerNotesRefs(Expression<bool> Function($$CustomerNotesTableFilterComposer f) f) {
    final $$CustomerNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerNotes,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerNotesTableFilterComposer(
            $db: $db,
            $table: $db.customerNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerFilesRefs(Expression<bool> Function($$CustomerFilesTableFilterComposer f) f) {
    final $$CustomerFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerFiles,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerFilesTableFilterComposer(
            $db: $db,
            $table: $db.customerFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerEventsRefs(Expression<bool> Function($$CustomerEventsTableFilterComposer f) f) {
    final $$CustomerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerEvents,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerEventsTableFilterComposer(
            $db: $db,
            $table: $db.customerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerRemindersRefs(Expression<bool> Function($$CustomerRemindersTableFilterComposer f) f) {
    final $$CustomerRemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerReminders,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRemindersTableFilterComposer(
            $db: $db,
            $table: $db.customerReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerRecordsTableOrderingComposer extends Composer<_$AppDatabase, $CustomerRecordsTable> {
  $$CustomerRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get temporary =>
      $composableBuilder(column: $table.temporary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomerRecordsTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerRecordsTable> {
  $$CustomerRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<bool> get temporary => $composableBuilder(column: $table.temporary, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> documentsRefs<T extends Object>(Expression<T> Function($$DocumentsTableAnnotationComposer a) f) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerApplicationsRefs<T extends Object>(
    Expression<T> Function($$CustomerApplicationsTableAnnotationComposer a) f,
  ) {
    final $$CustomerApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerBillsRefs<T extends Object>(
    Expression<T> Function($$CustomerBillsTableAnnotationComposer a) f,
  ) {
    final $$CustomerBillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerPaymentsRefs<T extends Object>(
    Expression<T> Function($$CustomerPaymentsTableAnnotationComposer a) f,
  ) {
    final $$CustomerPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerPayments,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerNotesRefs<T extends Object>(
    Expression<T> Function($$CustomerNotesTableAnnotationComposer a) f,
  ) {
    final $$CustomerNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerNotes,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.customerNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerFilesRefs<T extends Object>(
    Expression<T> Function($$CustomerFilesTableAnnotationComposer a) f,
  ) {
    final $$CustomerFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerFiles,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.customerFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerEventsRefs<T extends Object>(
    Expression<T> Function($$CustomerEventsTableAnnotationComposer a) f,
  ) {
    final $$CustomerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerEvents,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerRemindersRefs<T extends Object>(
    Expression<T> Function($$CustomerRemindersTableAnnotationComposer a) f,
  ) {
    final $$CustomerRemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerReminders,
      getReferencedColumn: (t) => t.customerId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.customerReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerRecordsTable,
          CustomerRecordRow,
          $$CustomerRecordsTableFilterComposer,
          $$CustomerRecordsTableOrderingComposer,
          $$CustomerRecordsTableAnnotationComposer,
          $$CustomerRecordsTableCreateCompanionBuilder,
          $$CustomerRecordsTableUpdateCompanionBuilder,
          (CustomerRecordRow, $$CustomerRecordsTableReferences),
          CustomerRecordRow,
          PrefetchHooks Function({
            bool documentsRefs,
            bool customerApplicationsRefs,
            bool customerBillsRefs,
            bool customerPaymentsRefs,
            bool customerNotesRefs,
            bool customerFilesRefs,
            bool customerEventsRefs,
            bool customerRemindersRefs,
          })
        > {
  $$CustomerRecordsTableTableManager(_$AppDatabase db, $CustomerRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<bool> temporary = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerRecordsCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                temporary: temporary,
                expiresAt: expiresAt,
                lastUsedAt: lastUsedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                Value<bool> temporary = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerRecordsCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                temporary: temporary,
                expiresAt: expiresAt,
                lastUsedAt: lastUsedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerRecordsTable, CustomerRecordRow>(table),
                  $$CustomerRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                documentsRefs = false,
                customerApplicationsRefs = false,
                customerBillsRefs = false,
                customerPaymentsRefs = false,
                customerNotesRefs = false,
                customerFilesRefs = false,
                customerEventsRefs = false,
                customerRemindersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (documentsRefs) db.documents,
                    if (customerApplicationsRefs) db.customerApplications,
                    if (customerBillsRefs) db.customerBills,
                    if (customerPaymentsRefs) db.customerPayments,
                    if (customerNotesRefs) db.customerNotes,
                    if (customerFilesRefs) db.customerFiles,
                    if (customerEventsRefs) db.customerEvents,
                    if (customerRemindersRefs) db.customerReminders,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (documentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          DocumentRow,
                          $DocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._documentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CustomerRecordsTableReferences(db, table, p0).documentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerApplicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          ApplicationRow,
                          $CustomerApplicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerApplicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerApplicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerBillsRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          BillRow,
                          $CustomerBillsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerBillsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerBillsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          PaymentRow,
                          $CustomerPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          NoteRow,
                          $CustomerNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          CustomerFileRow,
                          $CustomerFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerFilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          CustomerEventRow,
                          $CustomerEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                      if (customerRemindersRefs)
                        await $_getPrefetchedDataByColumns<
                          CustomerRecordRow,
                          $CustomerRecordsTable,
                          ReminderRow,
                          $CustomerRemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerRecordsTableReferences._customerRemindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerRecordsTableReferences(db, table, p0).customerRemindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'customer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CustomerRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerRecordsTable,
      CustomerRecordRow,
      $$CustomerRecordsTableFilterComposer,
      $$CustomerRecordsTableOrderingComposer,
      $$CustomerRecordsTableAnnotationComposer,
      $$CustomerRecordsTableCreateCompanionBuilder,
      $$CustomerRecordsTableUpdateCompanionBuilder,
      (CustomerRecordRow, $$CustomerRecordsTableReferences),
      CustomerRecordRow,
      PrefetchHooks Function({
        bool documentsRefs,
        bool customerApplicationsRefs,
        bool customerBillsRefs,
        bool customerPaymentsRefs,
        bool customerNotesRefs,
        bool customerFilesRefs,
        bool customerEventsRefs,
        bool customerRemindersRefs,
      })
    >;
typedef $$PortalsTableCreateCompanionBuilder = PortalsCompanion Function({
  required String id,
  required String name,
  required String url,
  required String category,
  Value<String> icon,
  Value<String> notes,
  Value<bool> favorite,
  Value<int> openCount,
  Value<DateTime?> lastOpenedAt,
  Value<DateTime?> lastVerifiedOn,
  Value<String> verifiedNote,
  Value<bool> builtIn,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$PortalsTableUpdateCompanionBuilder = PortalsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> url,
  Value<String> category,
  Value<String> icon,
  Value<String> notes,
  Value<bool> favorite,
  Value<int> openCount,
  Value<DateTime?> lastOpenedAt,
  Value<DateTime?> lastVerifiedOn,
  Value<String> verifiedNote,
  Value<bool> builtIn,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$PortalsTableReferences extends BaseReferences<_$AppDatabase, $PortalsTable, PortalRow> {
  $$PortalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ServiceCatalogTable, List<CatalogRow>> _serviceCatalogRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.serviceCatalog, aliasName: 'portals__id__service_catalog__portal_id');

  $$ServiceCatalogTableProcessedTableManager get serviceCatalogRefs {
    final manager = $$ServiceCatalogTableTableManager(
      $_db,
      $_db.serviceCatalog,
    ).filter((f) => f.portalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_serviceCatalogRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$WalletAccountsTable, List<WalletAccountRow>> _walletAccountsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.walletAccounts, aliasName: 'portals__id__wallet_accounts__portal_id');

  $$WalletAccountsTableProcessedTableManager get walletAccountsRefs {
    final manager = $$WalletAccountsTableTableManager(
      $_db,
      $_db.walletAccounts,
    ).filter((f) => f.portalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_walletAccountsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PortalsTableFilterComposer extends Composer<_$AppDatabase, $PortalsTable> {
  $$PortalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get openCount =>
      $composableBuilder(column: $table.openCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verifiedNote =>
      $composableBuilder(column: $table.verifiedNote, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> serviceCatalogRefs(Expression<bool> Function($$ServiceCatalogTableFilterComposer f) f) {
    final $$ServiceCatalogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceCatalog,
      getReferencedColumn: (t) => t.portalId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ServiceCatalogTableFilterComposer(
            $db: $db,
            $table: $db.serviceCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> walletAccountsRefs(Expression<bool> Function($$WalletAccountsTableFilterComposer f) f) {
    final $$WalletAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.portalId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableFilterComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PortalsTableOrderingComposer extends Composer<_$AppDatabase, $PortalsTable> {
  $$PortalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get openCount =>
      $composableBuilder(column: $table.openCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verifiedNote =>
      $composableBuilder(column: $table.verifiedNote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PortalsTableAnnotationComposer extends Composer<_$AppDatabase, $PortalsTable> {
  $$PortalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get icon => $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get favorite => $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<int> get openCount => $composableBuilder(column: $table.openCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => column);

  GeneratedColumn<String> get verifiedNote =>
      $composableBuilder(column: $table.verifiedNote, builder: (column) => column);

  GeneratedColumn<bool> get builtIn => $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> serviceCatalogRefs<T extends Object>(
    Expression<T> Function($$ServiceCatalogTableAnnotationComposer a) f,
  ) {
    final $$ServiceCatalogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceCatalog,
      getReferencedColumn: (t) => t.portalId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ServiceCatalogTableAnnotationComposer(
            $db: $db,
            $table: $db.serviceCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> walletAccountsRefs<T extends Object>(
    Expression<T> Function($$WalletAccountsTableAnnotationComposer a) f,
  ) {
    final $$WalletAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.portalId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PortalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PortalsTable,
          PortalRow,
          $$PortalsTableFilterComposer,
          $$PortalsTableOrderingComposer,
          $$PortalsTableAnnotationComposer,
          $$PortalsTableCreateCompanionBuilder,
          $$PortalsTableUpdateCompanionBuilder,
          (PortalRow, $$PortalsTableReferences),
          PortalRow,
          PrefetchHooks Function({bool serviceCatalogRefs, bool walletAccountsRefs})
        > {
  $$PortalsTableTableManager(_$AppDatabase db, $PortalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PortalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PortalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PortalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> openCount = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<DateTime?> lastVerifiedOn = const Value.absent(),
                Value<String> verifiedNote = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PortalsCompanion(
                id: id,
                name: name,
                url: url,
                category: category,
                icon: icon,
                notes: notes,
                favorite: favorite,
                openCount: openCount,
                lastOpenedAt: lastOpenedAt,
                lastVerifiedOn: lastVerifiedOn,
                verifiedNote: verifiedNote,
                builtIn: builtIn,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String url,
                required String category,
                Value<String> icon = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> openCount = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<DateTime?> lastVerifiedOn = const Value.absent(),
                Value<String> verifiedNote = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PortalsCompanion.insert(
                id: id,
                name: name,
                url: url,
                category: category,
                icon: icon,
                notes: notes,
                favorite: favorite,
                openCount: openCount,
                lastOpenedAt: lastOpenedAt,
                lastVerifiedOn: lastVerifiedOn,
                verifiedNote: verifiedNote,
                builtIn: builtIn,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$PortalsTable, PortalRow>(table), $$PortalsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({serviceCatalogRefs = false, walletAccountsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (serviceCatalogRefs) db.serviceCatalog,
                if (walletAccountsRefs) db.walletAccounts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (serviceCatalogRefs)
                    await $_getPrefetchedDataByColumns<PortalRow, $PortalsTable, CatalogRow, $ServiceCatalogTable>(
                      currentTable: table,
                      referencedTable: $$PortalsTableReferences._serviceCatalogRefsTable(db),
                      managerFromTypedResult: (p0) => $$PortalsTableReferences(db, table, p0).serviceCatalogRefs,
                      currentColumn: 'id',
                      referencedColumn: 'portal_id',
                      typedResults: items,
                    ),
                  if (walletAccountsRefs)
                    await $_getPrefetchedDataByColumns<
                      PortalRow,
                      $PortalsTable,
                      WalletAccountRow,
                      $WalletAccountsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PortalsTableReferences._walletAccountsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PortalsTableReferences(db, table, p0).walletAccountsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'portal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PortalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PortalsTable,
      PortalRow,
      $$PortalsTableFilterComposer,
      $$PortalsTableOrderingComposer,
      $$PortalsTableAnnotationComposer,
      $$PortalsTableCreateCompanionBuilder,
      $$PortalsTableUpdateCompanionBuilder,
      (PortalRow, $$PortalsTableReferences),
      PortalRow,
      PrefetchHooks Function({bool serviceCatalogRefs, bool walletAccountsRefs})
    >;
typedef $$ServiceCatalogTableCreateCompanionBuilder = ServiceCatalogCompanion Function({
  required String id,
  required String name,
  Value<String> portal,
  Value<int> serviceChargePaise,
  Value<int> governmentFeePaise,
  Value<int?> typicalDays,
  Value<bool> archived,
  required DateTime updatedAt,
  Value<String> serviceKind,
  Value<String> unit,
  Value<String?> portalId,
  Value<String> requiredDocuments,
  Value<String> eligibility,
  Value<String> instructions,
  Value<String> feeNotes,
  Value<String> officialUrl,
  Value<String> sourceUrl,
  Value<DateTime?> lastVerifiedOn,
  Value<int> rowid,
});
typedef $$ServiceCatalogTableUpdateCompanionBuilder = ServiceCatalogCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> portal,
  Value<int> serviceChargePaise,
  Value<int> governmentFeePaise,
  Value<int?> typicalDays,
  Value<bool> archived,
  Value<DateTime> updatedAt,
  Value<String> serviceKind,
  Value<String> unit,
  Value<String?> portalId,
  Value<String> requiredDocuments,
  Value<String> eligibility,
  Value<String> instructions,
  Value<String> feeNotes,
  Value<String> officialUrl,
  Value<String> sourceUrl,
  Value<DateTime?> lastVerifiedOn,
  Value<int> rowid,
});

final class $$ServiceCatalogTableReferences extends BaseReferences<_$AppDatabase, $ServiceCatalogTable, CatalogRow> {
  $$ServiceCatalogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PortalsTable _portalIdTable(_$AppDatabase db) =>
      db.portals.createAlias('service_catalog__portal_id__portals__id');

  $$PortalsTableProcessedTableManager? get portalId {
    final $_column = $_itemColumn<String>('portal_id');
    if ($_column == null) return null;
    final manager = $$PortalsTableTableManager($_db, $_db.portals).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_portalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$DocumentsTable, List<DocumentRow>> _documentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.documents, aliasName: 'service_catalog__id__documents__service_id');

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.serviceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ServiceCatalogTableFilterComposer extends Composer<_$AppDatabase, $ServiceCatalogTable> {
  $$ServiceCatalogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get portal =>
      $composableBuilder(column: $table.portal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get typicalDays =>
      $composableBuilder(column: $table.typicalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serviceKind =>
      $composableBuilder(column: $table.serviceKind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get requiredDocuments =>
      $composableBuilder(column: $table.requiredDocuments, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eligibility =>
      $composableBuilder(column: $table.eligibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get instructions =>
      $composableBuilder(column: $table.instructions, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get feeNotes =>
      $composableBuilder(column: $table.feeNotes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get officialUrl =>
      $composableBuilder(column: $table.officialUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => ColumnFilters(column));

  $$PortalsTableFilterComposer get portalId {
    final $$PortalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableFilterComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentsRefs(Expression<bool> Function($$DocumentsTableFilterComposer f) f) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.serviceId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServiceCatalogTableOrderingComposer extends Composer<_$AppDatabase, $ServiceCatalogTable> {
  $$ServiceCatalogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get portal =>
      $composableBuilder(column: $table.portal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get typicalDays =>
      $composableBuilder(column: $table.typicalDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceKind =>
      $composableBuilder(column: $table.serviceKind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get requiredDocuments =>
      $composableBuilder(column: $table.requiredDocuments, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eligibility =>
      $composableBuilder(column: $table.eligibility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get instructions =>
      $composableBuilder(column: $table.instructions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get feeNotes =>
      $composableBuilder(column: $table.feeNotes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get officialUrl =>
      $composableBuilder(column: $table.officialUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => ColumnOrderings(column));

  $$PortalsTableOrderingComposer get portalId {
    final $$PortalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableOrderingComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServiceCatalogTableAnnotationComposer extends Composer<_$AppDatabase, $ServiceCatalogTable> {
  $$ServiceCatalogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get portal => $composableBuilder(column: $table.portal, builder: (column) => column);

  GeneratedColumn<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => column);

  GeneratedColumn<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => column);

  GeneratedColumn<int> get typicalDays => $composableBuilder(column: $table.typicalDays, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get serviceKind =>
      $composableBuilder(column: $table.serviceKind, builder: (column) => column);

  GeneratedColumn<String> get unit => $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get requiredDocuments =>
      $composableBuilder(column: $table.requiredDocuments, builder: (column) => column);

  GeneratedColumn<String> get eligibility =>
      $composableBuilder(column: $table.eligibility, builder: (column) => column);

  GeneratedColumn<String> get instructions =>
      $composableBuilder(column: $table.instructions, builder: (column) => column);

  GeneratedColumn<String> get feeNotes => $composableBuilder(column: $table.feeNotes, builder: (column) => column);

  GeneratedColumn<String> get officialUrl =>
      $composableBuilder(column: $table.officialUrl, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl => $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get lastVerifiedOn =>
      $composableBuilder(column: $table.lastVerifiedOn, builder: (column) => column);

  $$PortalsTableAnnotationComposer get portalId {
    final $$PortalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableAnnotationComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentsRefs<T extends Object>(Expression<T> Function($$DocumentsTableAnnotationComposer a) f) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.serviceId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ServiceCatalogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServiceCatalogTable,
          CatalogRow,
          $$ServiceCatalogTableFilterComposer,
          $$ServiceCatalogTableOrderingComposer,
          $$ServiceCatalogTableAnnotationComposer,
          $$ServiceCatalogTableCreateCompanionBuilder,
          $$ServiceCatalogTableUpdateCompanionBuilder,
          (CatalogRow, $$ServiceCatalogTableReferences),
          CatalogRow,
          PrefetchHooks Function({bool portalId, bool documentsRefs})
        > {
  $$ServiceCatalogTableTableManager(_$AppDatabase db, $ServiceCatalogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ServiceCatalogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ServiceCatalogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ServiceCatalogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> portal = const Value.absent(),
                Value<int> serviceChargePaise = const Value.absent(),
                Value<int> governmentFeePaise = const Value.absent(),
                Value<int?> typicalDays = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> serviceKind = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String?> portalId = const Value.absent(),
                Value<String> requiredDocuments = const Value.absent(),
                Value<String> eligibility = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> feeNotes = const Value.absent(),
                Value<String> officialUrl = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<DateTime?> lastVerifiedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceCatalogCompanion(
                id: id,
                name: name,
                portal: portal,
                serviceChargePaise: serviceChargePaise,
                governmentFeePaise: governmentFeePaise,
                typicalDays: typicalDays,
                archived: archived,
                updatedAt: updatedAt,
                serviceKind: serviceKind,
                unit: unit,
                portalId: portalId,
                requiredDocuments: requiredDocuments,
                eligibility: eligibility,
                instructions: instructions,
                feeNotes: feeNotes,
                officialUrl: officialUrl,
                sourceUrl: sourceUrl,
                lastVerifiedOn: lastVerifiedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> portal = const Value.absent(),
                Value<int> serviceChargePaise = const Value.absent(),
                Value<int> governmentFeePaise = const Value.absent(),
                Value<int?> typicalDays = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime updatedAt,
                Value<String> serviceKind = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String?> portalId = const Value.absent(),
                Value<String> requiredDocuments = const Value.absent(),
                Value<String> eligibility = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<String> feeNotes = const Value.absent(),
                Value<String> officialUrl = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<DateTime?> lastVerifiedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceCatalogCompanion.insert(
                id: id,
                name: name,
                portal: portal,
                serviceChargePaise: serviceChargePaise,
                governmentFeePaise: governmentFeePaise,
                typicalDays: typicalDays,
                archived: archived,
                updatedAt: updatedAt,
                serviceKind: serviceKind,
                unit: unit,
                portalId: portalId,
                requiredDocuments: requiredDocuments,
                eligibility: eligibility,
                instructions: instructions,
                feeNotes: feeNotes,
                officialUrl: officialUrl,
                sourceUrl: sourceUrl,
                lastVerifiedOn: lastVerifiedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceCatalogTable, CatalogRow>(table),
                  $$ServiceCatalogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({portalId = false, documentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (documentsRefs) db.documents],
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
                    if (portalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.portalId,
                        referencedTable: $$ServiceCatalogTableReferences._portalIdTable(db),
                        referencedColumn: $$ServiceCatalogTableReferences._portalIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (documentsRefs)
                    await $_getPrefetchedDataByColumns<CatalogRow, $ServiceCatalogTable, DocumentRow, $DocumentsTable>(
                      currentTable: table,
                      referencedTable: $$ServiceCatalogTableReferences._documentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ServiceCatalogTableReferences(db, table, p0).documentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'service_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ServiceCatalogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServiceCatalogTable,
      CatalogRow,
      $$ServiceCatalogTableFilterComposer,
      $$ServiceCatalogTableOrderingComposer,
      $$ServiceCatalogTableAnnotationComposer,
      $$ServiceCatalogTableCreateCompanionBuilder,
      $$ServiceCatalogTableUpdateCompanionBuilder,
      (CatalogRow, $$ServiceCatalogTableReferences),
      CatalogRow,
      PrefetchHooks Function({bool portalId, bool documentsRefs})
    >;
typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  required String id,
  required String displayName,
  required String storedPath,
  Value<String?> originalPath,
  required String mimeType,
  required int sizeBytes,
  required String source,
  required DateTime createdAt,
  Value<String?> customerId,
  Value<String?> serviceId,
  Value<String> docType,
  Value<String?> contentHash,
  Value<DateTime?> expiresOn,
  Value<DateTime?> lastOpenedAt,
  Value<String> note,
  Value<int> version,
  Value<int> rowid,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<String> id,
  Value<String> displayName,
  Value<String> storedPath,
  Value<String?> originalPath,
  Value<String> mimeType,
  Value<int> sizeBytes,
  Value<String> source,
  Value<DateTime> createdAt,
  Value<String?> customerId,
  Value<String?> serviceId,
  Value<String> docType,
  Value<String?> contentHash,
  Value<DateTime?> expiresOn,
  Value<DateTime?> lastOpenedAt,
  Value<String> note,
  Value<int> version,
  Value<int> rowid,
});

final class $$DocumentsTableReferences extends BaseReferences<_$AppDatabase, $DocumentsTable, DocumentRow> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('documents__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ServiceCatalogTable _serviceIdTable(_$AppDatabase db) =>
      db.serviceCatalog.createAlias('documents__service_id__service_catalog__id');

  $$ServiceCatalogTableProcessedTableManager? get serviceId {
    final $_column = $_itemColumn<String>('service_id');
    if ($_column == null) return null;
    final manager = $$ServiceCatalogTableTableManager(
      $_db,
      $_db.serviceCatalog,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$DocumentVersionsTable, List<DocumentVersionRow>> _documentVersionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.documentVersions, aliasName: 'documents__id__document_versions__document_id');

  $$DocumentVersionsTableProcessedTableManager get documentVersionsRefs {
    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentVersionsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$DocumentsTableFilterComposer extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storedPath =>
      $composableBuilder(column: $table.storedPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalPath =>
      $composableBuilder(column: $table.originalPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServiceCatalogTableFilterComposer get serviceId {
    final $$ServiceCatalogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.serviceCatalog,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ServiceCatalogTableFilterComposer(
            $db: $db,
            $table: $db.serviceCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> documentVersionsRefs(Expression<bool> Function($$DocumentVersionsTableFilterComposer f) f) {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.documentId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableOrderingComposer extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storedPath =>
      $composableBuilder(column: $table.storedPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalPath =>
      $composableBuilder(column: $table.originalPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServiceCatalogTableOrderingComposer get serviceId {
    final $$ServiceCatalogTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.serviceCatalog,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ServiceCatalogTableOrderingComposer(
            $db: $db,
            $table: $db.serviceCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableAnnotationComposer extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get storedPath => $composableBuilder(column: $table.storedPath, builder: (column) => column);

  GeneratedColumn<String> get originalPath =>
      $composableBuilder(column: $table.originalPath, builder: (column) => column);

  GeneratedColumn<String> get mimeType => $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get docType => $composableBuilder(column: $table.docType, builder: (column) => column);

  GeneratedColumn<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresOn => $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt =>
      $composableBuilder(column: $table.lastOpenedAt, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ServiceCatalogTableAnnotationComposer get serviceId {
    final $$ServiceCatalogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.serviceCatalog,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ServiceCatalogTableAnnotationComposer(
            $db: $db,
            $table: $db.serviceCatalog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> documentVersionsRefs<T extends Object>(
    Expression<T> Function($$DocumentVersionsTableAnnotationComposer a) f,
  ) {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.documentId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentsTable,
          DocumentRow,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (DocumentRow, $$DocumentsTableReferences),
          DocumentRow,
          PrefetchHooks Function({bool customerId, bool serviceId, bool documentVersionsRefs})
        > {
  $$DocumentsTableTableManager(_$AppDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> storedPath = const Value.absent(),
                Value<String?> originalPath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> serviceId = const Value.absent(),
                Value<String> docType = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                displayName: displayName,
                storedPath: storedPath,
                originalPath: originalPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                source: source,
                createdAt: createdAt,
                customerId: customerId,
                serviceId: serviceId,
                docType: docType,
                contentHash: contentHash,
                expiresOn: expiresOn,
                lastOpenedAt: lastOpenedAt,
                note: note,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String storedPath,
                Value<String?> originalPath = const Value.absent(),
                required String mimeType,
                required int sizeBytes,
                required String source,
                required DateTime createdAt,
                Value<String?> customerId = const Value.absent(),
                Value<String?> serviceId = const Value.absent(),
                Value<String> docType = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                displayName: displayName,
                storedPath: storedPath,
                originalPath: originalPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                source: source,
                createdAt: createdAt,
                customerId: customerId,
                serviceId: serviceId,
                docType: docType,
                contentHash: contentHash,
                expiresOn: expiresOn,
                lastOpenedAt: lastOpenedAt,
                note: note,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$DocumentsTable, DocumentRow>(table), $$DocumentsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({customerId = false, serviceId = false, documentVersionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (documentVersionsRefs) db.documentVersions],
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$DocumentsTableReferences._customerIdTable(db),
                        referencedColumn: $$DocumentsTableReferences._customerIdTable(db).id,
                      ) as T;
                    }
                    if (serviceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.serviceId,
                        referencedTable: $$DocumentsTableReferences._serviceIdTable(db),
                        referencedColumn: $$DocumentsTableReferences._serviceIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (documentVersionsRefs)
                    await $_getPrefetchedDataByColumns<
                      DocumentRow,
                      $DocumentsTable,
                      DocumentVersionRow,
                      $DocumentVersionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DocumentsTableReferences._documentVersionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$DocumentsTableReferences(db, table, p0).documentVersionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'document_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentsTable,
      DocumentRow,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (DocumentRow, $$DocumentsTableReferences),
      DocumentRow,
      PrefetchHooks Function({bool customerId, bool serviceId, bool documentVersionsRefs})
    >;
typedef $$ImagePresetsTableCreateCompanionBuilder = ImagePresetsCompanion Function({
  required String id,
  required String portal,
  required String name,
  required String payload,
  Value<bool> builtIn,
  Value<int> sortOrder,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ImagePresetsTableUpdateCompanionBuilder = ImagePresetsCompanion Function({
  Value<String> id,
  Value<String> portal,
  Value<String> name,
  Value<String> payload,
  Value<bool> builtIn,
  Value<int> sortOrder,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$ImagePresetsTableFilterComposer extends Composer<_$AppDatabase, $ImagePresetsTable> {
  $$ImagePresetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get portal =>
      $composableBuilder(column: $table.portal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ImagePresetsTableOrderingComposer extends Composer<_$AppDatabase, $ImagePresetsTable> {
  $$ImagePresetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get portal =>
      $composableBuilder(column: $table.portal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ImagePresetsTableAnnotationComposer extends Composer<_$AppDatabase, $ImagePresetsTable> {
  $$ImagePresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get portal => $composableBuilder(column: $table.portal, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<bool> get builtIn => $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ImagePresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImagePresetsTable,
          ImagePresetRow,
          $$ImagePresetsTableFilterComposer,
          $$ImagePresetsTableOrderingComposer,
          $$ImagePresetsTableAnnotationComposer,
          $$ImagePresetsTableCreateCompanionBuilder,
          $$ImagePresetsTableUpdateCompanionBuilder,
          (ImagePresetRow, BaseReferences<_$AppDatabase, $ImagePresetsTable, ImagePresetRow>),
          ImagePresetRow,
          PrefetchHooks Function()
        > {
  $$ImagePresetsTableTableManager(_$AppDatabase db, $ImagePresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ImagePresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ImagePresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ImagePresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> portal = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImagePresetsCompanion(
                id: id,
                portal: portal,
                name: name,
                payload: payload,
                builtIn: builtIn,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String portal,
                required String name,
                required String payload,
                Value<bool> builtIn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ImagePresetsCompanion.insert(
                id: id,
                portal: portal,
                name: name,
                payload: payload,
                builtIn: builtIn,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImagePresetsTable, ImagePresetRow>(table),
                  BaseReferences<_$AppDatabase, $ImagePresetsTable, ImagePresetRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImagePresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImagePresetsTable,
      ImagePresetRow,
      $$ImagePresetsTableFilterComposer,
      $$ImagePresetsTableOrderingComposer,
      $$ImagePresetsTableAnnotationComposer,
      $$ImagePresetsTableCreateCompanionBuilder,
      $$ImagePresetsTableUpdateCompanionBuilder,
      (ImagePresetRow, BaseReferences<_$AppDatabase, $ImagePresetsTable, ImagePresetRow>),
      ImagePresetRow,
      PrefetchHooks Function()
    >;
typedef $$CardLayoutsTableCreateCompanionBuilder = CardLayoutsCompanion Function({
  required String id,
  required String name,
  required String payload,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CardLayoutsTableUpdateCompanionBuilder = CardLayoutsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> payload,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$CardLayoutsTableFilterComposer extends Composer<_$AppDatabase, $CardLayoutsTable> {
  $$CardLayoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CardLayoutsTableOrderingComposer extends Composer<_$AppDatabase, $CardLayoutsTable> {
  $$CardLayoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CardLayoutsTableAnnotationComposer extends Composer<_$AppDatabase, $CardLayoutsTable> {
  $$CardLayoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CardLayoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardLayoutsTable,
          CardLayoutRow,
          $$CardLayoutsTableFilterComposer,
          $$CardLayoutsTableOrderingComposer,
          $$CardLayoutsTableAnnotationComposer,
          $$CardLayoutsTableCreateCompanionBuilder,
          $$CardLayoutsTableUpdateCompanionBuilder,
          (CardLayoutRow, BaseReferences<_$AppDatabase, $CardLayoutsTable, CardLayoutRow>),
          CardLayoutRow,
          PrefetchHooks Function()
        > {
  $$CardLayoutsTableTableManager(_$AppDatabase db, $CardLayoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CardLayoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CardLayoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CardLayoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CardLayoutsCompanion(id: id, name: name, payload: payload, updatedAt: updatedAt, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String payload,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) => CardLayoutsCompanion.insert(id: id, name: name, payload: payload, updatedAt: updatedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardLayoutsTable, CardLayoutRow>(table),
                  BaseReferences<_$AppDatabase, $CardLayoutsTable, CardLayoutRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardLayoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardLayoutsTable,
      CardLayoutRow,
      $$CardLayoutsTableFilterComposer,
      $$CardLayoutsTableOrderingComposer,
      $$CardLayoutsTableAnnotationComposer,
      $$CardLayoutsTableCreateCompanionBuilder,
      $$CardLayoutsTableUpdateCompanionBuilder,
      (CardLayoutRow, BaseReferences<_$AppDatabase, $CardLayoutsTable, CardLayoutRow>),
      CardLayoutRow,
      PrefetchHooks Function()
    >;
typedef $$PrintCalibrationsTableCreateCompanionBuilder = PrintCalibrationsCompanion Function({
  required String id,
  required String payload,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$PrintCalibrationsTableUpdateCompanionBuilder = PrintCalibrationsCompanion Function({
  Value<String> id,
  Value<String> payload,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$PrintCalibrationsTableFilterComposer extends Composer<_$AppDatabase, $PrintCalibrationsTable> {
  $$PrintCalibrationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PrintCalibrationsTableOrderingComposer extends Composer<_$AppDatabase, $PrintCalibrationsTable> {
  $$PrintCalibrationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PrintCalibrationsTableAnnotationComposer extends Composer<_$AppDatabase, $PrintCalibrationsTable> {
  $$PrintCalibrationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrintCalibrationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintCalibrationsTable,
          PrintCalibrationRow,
          $$PrintCalibrationsTableFilterComposer,
          $$PrintCalibrationsTableOrderingComposer,
          $$PrintCalibrationsTableAnnotationComposer,
          $$PrintCalibrationsTableCreateCompanionBuilder,
          $$PrintCalibrationsTableUpdateCompanionBuilder,
          (PrintCalibrationRow, BaseReferences<_$AppDatabase, $PrintCalibrationsTable, PrintCalibrationRow>),
          PrintCalibrationRow,
          PrefetchHooks Function()
        > {
  $$PrintCalibrationsTableTableManager(_$AppDatabase db, $PrintCalibrationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PrintCalibrationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PrintCalibrationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PrintCalibrationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PrintCalibrationsCompanion(id: id, payload: payload, updatedAt: updatedAt, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String payload,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) => PrintCalibrationsCompanion.insert(id: id, payload: payload, updatedAt: updatedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintCalibrationsTable, PrintCalibrationRow>(table),
                  BaseReferences<_$AppDatabase, $PrintCalibrationsTable, PrintCalibrationRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrintCalibrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintCalibrationsTable,
      PrintCalibrationRow,
      $$PrintCalibrationsTableFilterComposer,
      $$PrintCalibrationsTableOrderingComposer,
      $$PrintCalibrationsTableAnnotationComposer,
      $$PrintCalibrationsTableCreateCompanionBuilder,
      $$PrintCalibrationsTableUpdateCompanionBuilder,
      (PrintCalibrationRow, BaseReferences<_$AppDatabase, $PrintCalibrationsTable, PrintCalibrationRow>),
      PrintCalibrationRow,
      PrefetchHooks Function()
    >;
typedef $$FormTemplatesTableCreateCompanionBuilder = FormTemplatesCompanion Function({
  required String id,
  required String name,
  required String payload,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$FormTemplatesTableUpdateCompanionBuilder = FormTemplatesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> payload,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$FormTemplatesTableFilterComposer extends Composer<_$AppDatabase, $FormTemplatesTable> {
  $$FormTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$FormTemplatesTableOrderingComposer extends Composer<_$AppDatabase, $FormTemplatesTable> {
  $$FormTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$FormTemplatesTableAnnotationComposer extends Composer<_$AppDatabase, $FormTemplatesTable> {
  $$FormTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FormTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FormTemplatesTable,
          FormTemplateRow,
          $$FormTemplatesTableFilterComposer,
          $$FormTemplatesTableOrderingComposer,
          $$FormTemplatesTableAnnotationComposer,
          $$FormTemplatesTableCreateCompanionBuilder,
          $$FormTemplatesTableUpdateCompanionBuilder,
          (FormTemplateRow, BaseReferences<_$AppDatabase, $FormTemplatesTable, FormTemplateRow>),
          FormTemplateRow,
          PrefetchHooks Function()
        > {
  $$FormTemplatesTableTableManager(_$AppDatabase db, $FormTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FormTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FormTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FormTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => FormTemplatesCompanion(id: id, name: name, payload: payload, updatedAt: updatedAt, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String payload,
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) => FormTemplatesCompanion.insert(id: id, name: name, payload: payload, updatedAt: updatedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FormTemplatesTable, FormTemplateRow>(table),
                  BaseReferences<_$AppDatabase, $FormTemplatesTable, FormTemplateRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FormTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FormTemplatesTable,
      FormTemplateRow,
      $$FormTemplatesTableFilterComposer,
      $$FormTemplatesTableOrderingComposer,
      $$FormTemplatesTableAnnotationComposer,
      $$FormTemplatesTableCreateCompanionBuilder,
      $$FormTemplatesTableUpdateCompanionBuilder,
      (FormTemplateRow, BaseReferences<_$AppDatabase, $FormTemplatesTable, FormTemplateRow>),
      FormTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$CustomerApplicationsTableCreateCompanionBuilder = CustomerApplicationsCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  required String customerId,
  required String status,
  Value<DateTime?> submittedOn,
  Value<DateTime?> expectedOn,
  Value<DateTime?> closedOn,
  Value<int> serviceChargePaise,
  Value<int> governmentFeePaise,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CustomerApplicationsTableUpdateCompanionBuilder = CustomerApplicationsCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String> customerId,
  Value<String> status,
  Value<DateTime?> submittedOn,
  Value<DateTime?> expectedOn,
  Value<DateTime?> closedOn,
  Value<int> serviceChargePaise,
  Value<int> governmentFeePaise,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CustomerApplicationsTableReferences
    extends BaseReferences<_$AppDatabase, $CustomerApplicationsTable, ApplicationRow> {
  $$CustomerApplicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_applications__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CustomerBillsTable, List<BillRow>> _customerBillsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.customerBills,
        aliasName: 'customer_applications__id__customer_bills__application_id',
      );

  $$CustomerBillsTableProcessedTableManager get customerBillsRefs {
    final manager = $$CustomerBillsTableTableManager(
      $_db,
      $_db.customerBills,
    ).filter((f) => f.applicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerBillsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CustomerRemindersTable, List<ReminderRow>> _customerRemindersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.customerReminders,
    aliasName: 'customer_applications__id__customer_reminders__application_id',
  );

  $$CustomerRemindersTableProcessedTableManager get customerRemindersRefs {
    final manager = $$CustomerRemindersTableTableManager(
      $_db,
      $_db.customerReminders,
    ).filter((f) => f.applicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerRemindersRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CustomerApplicationsTableFilterComposer extends Composer<_$AppDatabase, $CustomerApplicationsTable> {
  $$CustomerApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get submittedOn =>
      $composableBuilder(column: $table.submittedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expectedOn =>
      $composableBuilder(column: $table.expectedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get closedOn =>
      $composableBuilder(column: $table.closedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> customerBillsRefs(Expression<bool> Function($$CustomerBillsTableFilterComposer f) f) {
    final $$CustomerBillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.applicationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableFilterComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customerRemindersRefs(Expression<bool> Function($$CustomerRemindersTableFilterComposer f) f) {
    final $$CustomerRemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerReminders,
      getReferencedColumn: (t) => t.applicationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRemindersTableFilterComposer(
            $db: $db,
            $table: $db.customerReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerApplicationsTableOrderingComposer extends Composer<_$AppDatabase, $CustomerApplicationsTable> {
  $$CustomerApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get submittedOn =>
      $composableBuilder(column: $table.submittedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expectedOn =>
      $composableBuilder(column: $table.expectedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get closedOn =>
      $composableBuilder(column: $table.closedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerApplicationsTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerApplicationsTable> {
  $$CustomerApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedOn =>
      $composableBuilder(column: $table.submittedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get expectedOn =>
      $composableBuilder(column: $table.expectedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get closedOn => $composableBuilder(column: $table.closedOn, builder: (column) => column);

  GeneratedColumn<int> get serviceChargePaise =>
      $composableBuilder(column: $table.serviceChargePaise, builder: (column) => column);

  GeneratedColumn<int> get governmentFeePaise =>
      $composableBuilder(column: $table.governmentFeePaise, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> customerBillsRefs<T extends Object>(
    Expression<T> Function($$CustomerBillsTableAnnotationComposer a) f,
  ) {
    final $$CustomerBillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.applicationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customerRemindersRefs<T extends Object>(
    Expression<T> Function($$CustomerRemindersTableAnnotationComposer a) f,
  ) {
    final $$CustomerRemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerReminders,
      getReferencedColumn: (t) => t.applicationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.customerReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerApplicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerApplicationsTable,
          ApplicationRow,
          $$CustomerApplicationsTableFilterComposer,
          $$CustomerApplicationsTableOrderingComposer,
          $$CustomerApplicationsTableAnnotationComposer,
          $$CustomerApplicationsTableCreateCompanionBuilder,
          $$CustomerApplicationsTableUpdateCompanionBuilder,
          (ApplicationRow, $$CustomerApplicationsTableReferences),
          ApplicationRow,
          PrefetchHooks Function({bool customerId, bool customerBillsRefs, bool customerRemindersRefs})
        > {
  $$CustomerApplicationsTableTableManager(_$AppDatabase db, $CustomerApplicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerApplicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerApplicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> submittedOn = const Value.absent(),
                Value<DateTime?> expectedOn = const Value.absent(),
                Value<DateTime?> closedOn = const Value.absent(),
                Value<int> serviceChargePaise = const Value.absent(),
                Value<int> governmentFeePaise = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerApplicationsCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                status: status,
                submittedOn: submittedOn,
                expectedOn: expectedOn,
                closedOn: closedOn,
                serviceChargePaise: serviceChargePaise,
                governmentFeePaise: governmentFeePaise,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                required String customerId,
                required String status,
                Value<DateTime?> submittedOn = const Value.absent(),
                Value<DateTime?> expectedOn = const Value.absent(),
                Value<DateTime?> closedOn = const Value.absent(),
                Value<int> serviceChargePaise = const Value.absent(),
                Value<int> governmentFeePaise = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomerApplicationsCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                status: status,
                submittedOn: submittedOn,
                expectedOn: expectedOn,
                closedOn: closedOn,
                serviceChargePaise: serviceChargePaise,
                governmentFeePaise: governmentFeePaise,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerApplicationsTable, ApplicationRow>(table),
                  $$CustomerApplicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false, customerBillsRefs = false, customerRemindersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (customerBillsRefs) db.customerBills,
                if (customerRemindersRefs) db.customerReminders,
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerApplicationsTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerApplicationsTableReferences._customerIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (customerBillsRefs)
                    await $_getPrefetchedDataByColumns<
                      ApplicationRow,
                      $CustomerApplicationsTable,
                      BillRow,
                      $CustomerBillsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomerApplicationsTableReferences._customerBillsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomerApplicationsTableReferences(db, table, p0).customerBillsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'application_id',
                      typedResults: items,
                    ),
                  if (customerRemindersRefs)
                    await $_getPrefetchedDataByColumns<
                      ApplicationRow,
                      $CustomerApplicationsTable,
                      ReminderRow,
                      $CustomerRemindersTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomerApplicationsTableReferences._customerRemindersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomerApplicationsTableReferences(db, table, p0).customerRemindersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'application_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomerApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerApplicationsTable,
      ApplicationRow,
      $$CustomerApplicationsTableFilterComposer,
      $$CustomerApplicationsTableOrderingComposer,
      $$CustomerApplicationsTableAnnotationComposer,
      $$CustomerApplicationsTableCreateCompanionBuilder,
      $$CustomerApplicationsTableUpdateCompanionBuilder,
      (ApplicationRow, $$CustomerApplicationsTableReferences),
      ApplicationRow,
      PrefetchHooks Function({bool customerId, bool customerBillsRefs, bool customerRemindersRefs})
    >;
typedef $$CustomerBillsTableCreateCompanionBuilder = CustomerBillsCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  Value<String?> customerId,
  Value<String?> applicationId,
  required int number,
  required int totalPaise,
  Value<int> servicePaise,
  Value<int> discountPaise,
  Value<int> govtFeePaise,
  Value<bool> splitKnown,
  required DateTime billedOn,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$CustomerBillsTableUpdateCompanionBuilder = CustomerBillsCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String?> customerId,
  Value<String?> applicationId,
  Value<int> number,
  Value<int> totalPaise,
  Value<int> servicePaise,
  Value<int> discountPaise,
  Value<int> govtFeePaise,
  Value<bool> splitKnown,
  Value<DateTime> billedOn,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$CustomerBillsTableReferences extends BaseReferences<_$AppDatabase, $CustomerBillsTable, BillRow> {
  $$CustomerBillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_bills__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CustomerApplicationsTable _applicationIdTable(_$AppDatabase db) =>
      db.customerApplications.createAlias('customer_bills__application_id__customer_applications__id');

  $$CustomerApplicationsTableProcessedTableManager? get applicationId {
    final $_column = $_itemColumn<String>('application_id');
    if ($_column == null) return null;
    final manager = $$CustomerApplicationsTableTableManager(
      $_db,
      $_db.customerApplications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_applicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CustomerPaymentsTable, List<PaymentRow>> _customerPaymentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.customerPayments, aliasName: 'customer_bills__id__customer_payments__bill_id');

  $$CustomerPaymentsTableProcessedTableManager get customerPaymentsRefs {
    final manager = $$CustomerPaymentsTableTableManager(
      $_db,
      $_db.customerPayments,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customerPaymentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BillLinesTable, List<BillLineRow>> _billLinesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.billLines, aliasName: 'customer_bills__id__bill_lines__bill_id');

  $$BillLinesTableProcessedTableManager get billLinesRefs {
    final manager = $$BillLinesTableTableManager(
      $_db,
      $_db.billLines,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_billLinesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CustomerBillsTableFilterComposer extends Composer<_$AppDatabase, $CustomerBillsTable> {
  $$CustomerBillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalPaise =>
      $composableBuilder(column: $table.totalPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get servicePaise =>
      $composableBuilder(column: $table.servicePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountPaise =>
      $composableBuilder(column: $table.discountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get govtFeePaise =>
      $composableBuilder(column: $table.govtFeePaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get splitKnown =>
      $composableBuilder(column: $table.splitKnown, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get billedOn =>
      $composableBuilder(column: $table.billedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableFilterComposer get applicationId {
    final $$CustomerApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> customerPaymentsRefs(Expression<bool> Function($$CustomerPaymentsTableFilterComposer f) f) {
    final $$CustomerPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerPayments,
      getReferencedColumn: (t) => t.billId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.customerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billLinesRefs(Expression<bool> Function($$BillLinesTableFilterComposer f) f) {
    final $$BillLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billLines,
      getReferencedColumn: (t) => t.billId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BillLinesTableFilterComposer(
            $db: $db,
            $table: $db.billLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerBillsTableOrderingComposer extends Composer<_$AppDatabase, $CustomerBillsTable> {
  $$CustomerBillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalPaise =>
      $composableBuilder(column: $table.totalPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get servicePaise =>
      $composableBuilder(column: $table.servicePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountPaise =>
      $composableBuilder(column: $table.discountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get govtFeePaise =>
      $composableBuilder(column: $table.govtFeePaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get splitKnown =>
      $composableBuilder(column: $table.splitKnown, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get billedOn =>
      $composableBuilder(column: $table.billedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableOrderingComposer get applicationId {
    final $$CustomerApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerBillsTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerBillsTable> {
  $$CustomerBillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<int> get number => $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get totalPaise => $composableBuilder(column: $table.totalPaise, builder: (column) => column);

  GeneratedColumn<int> get servicePaise => $composableBuilder(column: $table.servicePaise, builder: (column) => column);

  GeneratedColumn<int> get discountPaise =>
      $composableBuilder(column: $table.discountPaise, builder: (column) => column);

  GeneratedColumn<int> get govtFeePaise => $composableBuilder(column: $table.govtFeePaise, builder: (column) => column);

  GeneratedColumn<bool> get splitKnown => $composableBuilder(column: $table.splitKnown, builder: (column) => column);

  GeneratedColumn<DateTime> get billedOn => $composableBuilder(column: $table.billedOn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableAnnotationComposer get applicationId {
    final $$CustomerApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> customerPaymentsRefs<T extends Object>(
    Expression<T> Function($$CustomerPaymentsTableAnnotationComposer a) f,
  ) {
    final $$CustomerPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customerPayments,
      getReferencedColumn: (t) => t.billId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billLinesRefs<T extends Object>(Expression<T> Function($$BillLinesTableAnnotationComposer a) f) {
    final $$BillLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billLines,
      getReferencedColumn: (t) => t.billId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BillLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.billLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomerBillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerBillsTable,
          BillRow,
          $$CustomerBillsTableFilterComposer,
          $$CustomerBillsTableOrderingComposer,
          $$CustomerBillsTableAnnotationComposer,
          $$CustomerBillsTableCreateCompanionBuilder,
          $$CustomerBillsTableUpdateCompanionBuilder,
          (BillRow, $$CustomerBillsTableReferences),
          BillRow,
          PrefetchHooks Function({bool customerId, bool applicationId, bool customerPaymentsRefs, bool billLinesRefs})
        > {
  $$CustomerBillsTableTableManager(_$AppDatabase db, $CustomerBillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerBillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerBillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerBillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> applicationId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> totalPaise = const Value.absent(),
                Value<int> servicePaise = const Value.absent(),
                Value<int> discountPaise = const Value.absent(),
                Value<int> govtFeePaise = const Value.absent(),
                Value<bool> splitKnown = const Value.absent(),
                Value<DateTime> billedOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerBillsCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                applicationId: applicationId,
                number: number,
                totalPaise: totalPaise,
                servicePaise: servicePaise,
                discountPaise: discountPaise,
                govtFeePaise: govtFeePaise,
                splitKnown: splitKnown,
                billedOn: billedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                Value<String?> customerId = const Value.absent(),
                Value<String?> applicationId = const Value.absent(),
                required int number,
                required int totalPaise,
                Value<int> servicePaise = const Value.absent(),
                Value<int> discountPaise = const Value.absent(),
                Value<int> govtFeePaise = const Value.absent(),
                Value<bool> splitKnown = const Value.absent(),
                required DateTime billedOn,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomerBillsCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                applicationId: applicationId,
                number: number,
                totalPaise: totalPaise,
                servicePaise: servicePaise,
                discountPaise: discountPaise,
                govtFeePaise: govtFeePaise,
                splitKnown: splitKnown,
                billedOn: billedOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$CustomerBillsTable, BillRow>(table), $$CustomerBillsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({customerId = false, applicationId = false, customerPaymentsRefs = false, billLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (customerPaymentsRefs) db.customerPayments,
                    if (billLinesRefs) db.billLines,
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
                        if (customerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.customerId,
                            referencedTable: $$CustomerBillsTableReferences._customerIdTable(db),
                            referencedColumn: $$CustomerBillsTableReferences._customerIdTable(db).id,
                          ) as T;
                        }
                        if (applicationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.applicationId,
                            referencedTable: $$CustomerBillsTableReferences._applicationIdTable(db),
                            referencedColumn: $$CustomerBillsTableReferences._applicationIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (customerPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          BillRow,
                          $CustomerBillsTable,
                          PaymentRow,
                          $CustomerPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CustomerBillsTableReferences._customerPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CustomerBillsTableReferences(db, table, p0).customerPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                      if (billLinesRefs)
                        await $_getPrefetchedDataByColumns<BillRow, $CustomerBillsTable, BillLineRow, $BillLinesTable>(
                          currentTable: table,
                          referencedTable: $$CustomerBillsTableReferences._billLinesRefsTable(db),
                          managerFromTypedResult: (p0) => $$CustomerBillsTableReferences(db, table, p0).billLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CustomerBillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerBillsTable,
      BillRow,
      $$CustomerBillsTableFilterComposer,
      $$CustomerBillsTableOrderingComposer,
      $$CustomerBillsTableAnnotationComposer,
      $$CustomerBillsTableCreateCompanionBuilder,
      $$CustomerBillsTableUpdateCompanionBuilder,
      (BillRow, $$CustomerBillsTableReferences),
      BillRow,
      PrefetchHooks Function({bool customerId, bool applicationId, bool customerPaymentsRefs, bool billLinesRefs})
    >;
typedef $$CustomerPaymentsTableCreateCompanionBuilder = CustomerPaymentsCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  Value<String?> customerId,
  required String billId,
  required int amountPaise,
  required String method,
  required DateTime receivedAt,
  Value<int> rowid,
});
typedef $$CustomerPaymentsTableUpdateCompanionBuilder = CustomerPaymentsCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String?> customerId,
  Value<String> billId,
  Value<int> amountPaise,
  Value<String> method,
  Value<DateTime> receivedAt,
  Value<int> rowid,
});

final class $$CustomerPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $CustomerPaymentsTable, PaymentRow> {
  $$CustomerPaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_payments__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CustomerBillsTable _billIdTable(_$AppDatabase db) =>
      db.customerBills.createAlias('customer_payments__bill_id__customer_bills__id');

  $$CustomerBillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<String>('bill_id')!;

    final manager = $$CustomerBillsTableTableManager($_db, $_db.customerBills).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CustomerPaymentsTableFilterComposer extends Composer<_$AppDatabase, $CustomerPaymentsTable> {
  $$CustomerPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerBillsTableFilterComposer get billId {
    final $$CustomerBillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableFilterComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerPaymentsTableOrderingComposer extends Composer<_$AppDatabase, $CustomerPaymentsTable> {
  $$CustomerPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerBillsTableOrderingComposer get billId {
    final $$CustomerBillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableOrderingComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerPaymentsTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerPaymentsTable> {
  $$CustomerPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<String> get method => $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt =>
      $composableBuilder(column: $table.receivedAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerBillsTableAnnotationComposer get billId {
    final $$CustomerBillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerPaymentsTable,
          PaymentRow,
          $$CustomerPaymentsTableFilterComposer,
          $$CustomerPaymentsTableOrderingComposer,
          $$CustomerPaymentsTableAnnotationComposer,
          $$CustomerPaymentsTableCreateCompanionBuilder,
          $$CustomerPaymentsTableUpdateCompanionBuilder,
          (PaymentRow, $$CustomerPaymentsTableReferences),
          PaymentRow,
          PrefetchHooks Function({bool customerId, bool billId})
        > {
  $$CustomerPaymentsTableTableManager(_$AppDatabase db, $CustomerPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> billId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerPaymentsCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                billId: billId,
                amountPaise: amountPaise,
                method: method,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                Value<String?> customerId = const Value.absent(),
                required String billId,
                required int amountPaise,
                required String method,
                required DateTime receivedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomerPaymentsCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                billId: billId,
                amountPaise: amountPaise,
                method: method,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerPaymentsTable, PaymentRow>(table),
                  $$CustomerPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false, billId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerPaymentsTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerPaymentsTableReferences._customerIdTable(db).id,
                      ) as T;
                    }
                    if (billId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.billId,
                        referencedTable: $$CustomerPaymentsTableReferences._billIdTable(db),
                        referencedColumn: $$CustomerPaymentsTableReferences._billIdTable(db).id,
                      ) as T;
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

typedef $$CustomerPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerPaymentsTable,
      PaymentRow,
      $$CustomerPaymentsTableFilterComposer,
      $$CustomerPaymentsTableOrderingComposer,
      $$CustomerPaymentsTableAnnotationComposer,
      $$CustomerPaymentsTableCreateCompanionBuilder,
      $$CustomerPaymentsTableUpdateCompanionBuilder,
      (PaymentRow, $$CustomerPaymentsTableReferences),
      PaymentRow,
      PrefetchHooks Function({bool customerId, bool billId})
    >;
typedef $$CustomerNotesTableCreateCompanionBuilder = CustomerNotesCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  required String customerId,
  Value<bool> pinned,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CustomerNotesTableUpdateCompanionBuilder = CustomerNotesCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String> customerId,
  Value<bool> pinned,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CustomerNotesTableReferences extends BaseReferences<_$AppDatabase, $CustomerNotesTable, NoteRow> {
  $$CustomerNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_notes__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CustomerNotesTableFilterComposer extends Composer<_$AppDatabase, $CustomerNotesTable> {
  $$CustomerNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerNotesTableOrderingComposer extends Composer<_$AppDatabase, $CustomerNotesTable> {
  $$CustomerNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerNotesTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerNotesTable> {
  $$CustomerNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<bool> get pinned => $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerNotesTable,
          NoteRow,
          $$CustomerNotesTableFilterComposer,
          $$CustomerNotesTableOrderingComposer,
          $$CustomerNotesTableAnnotationComposer,
          $$CustomerNotesTableCreateCompanionBuilder,
          $$CustomerNotesTableUpdateCompanionBuilder,
          (NoteRow, $$CustomerNotesTableReferences),
          NoteRow,
          PrefetchHooks Function({bool customerId})
        > {
  $$CustomerNotesTableTableManager(_$AppDatabase db, $CustomerNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerNotesCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                pinned: pinned,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                required String customerId,
                Value<bool> pinned = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomerNotesCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                pinned: pinned,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$CustomerNotesTable, NoteRow>(table), $$CustomerNotesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerNotesTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerNotesTableReferences._customerIdTable(db).id,
                      ) as T;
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

typedef $$CustomerNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerNotesTable,
      NoteRow,
      $$CustomerNotesTableFilterComposer,
      $$CustomerNotesTableOrderingComposer,
      $$CustomerNotesTableAnnotationComposer,
      $$CustomerNotesTableCreateCompanionBuilder,
      $$CustomerNotesTableUpdateCompanionBuilder,
      (NoteRow, $$CustomerNotesTableReferences),
      NoteRow,
      PrefetchHooks Function({bool customerId})
    >;
typedef $$CustomerFilesTableCreateCompanionBuilder = CustomerFilesCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  required String customerId,
  required String kind,
  required int sizeBytes,
  required DateTime addedAt,
  Value<DateTime?> expiresAt,
  Value<int> rowid,
});
typedef $$CustomerFilesTableUpdateCompanionBuilder = CustomerFilesCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String> customerId,
  Value<String> kind,
  Value<int> sizeBytes,
  Value<DateTime> addedAt,
  Value<DateTime?> expiresAt,
  Value<int> rowid,
});

final class $$CustomerFilesTableReferences extends BaseReferences<_$AppDatabase, $CustomerFilesTable, CustomerFileRow> {
  $$CustomerFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_files__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CustomerFilesTableFilterComposer extends Composer<_$AppDatabase, $CustomerFilesTable> {
  $$CustomerFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerFilesTableOrderingComposer extends Composer<_$AppDatabase, $CustomerFilesTable> {
  $$CustomerFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerFilesTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerFilesTable> {
  $$CustomerFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerFilesTable,
          CustomerFileRow,
          $$CustomerFilesTableFilterComposer,
          $$CustomerFilesTableOrderingComposer,
          $$CustomerFilesTableAnnotationComposer,
          $$CustomerFilesTableCreateCompanionBuilder,
          $$CustomerFilesTableUpdateCompanionBuilder,
          (CustomerFileRow, $$CustomerFilesTableReferences),
          CustomerFileRow,
          PrefetchHooks Function({bool customerId})
        > {
  $$CustomerFilesTableTableManager(_$AppDatabase db, $CustomerFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerFilesCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                kind: kind,
                sizeBytes: sizeBytes,
                addedAt: addedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                required String customerId,
                required String kind,
                required int sizeBytes,
                required DateTime addedAt,
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerFilesCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                kind: kind,
                sizeBytes: sizeBytes,
                addedAt: addedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerFilesTable, CustomerFileRow>(table),
                  $$CustomerFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerFilesTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerFilesTableReferences._customerIdTable(db).id,
                      ) as T;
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

typedef $$CustomerFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerFilesTable,
      CustomerFileRow,
      $$CustomerFilesTableFilterComposer,
      $$CustomerFilesTableOrderingComposer,
      $$CustomerFilesTableAnnotationComposer,
      $$CustomerFilesTableCreateCompanionBuilder,
      $$CustomerFilesTableUpdateCompanionBuilder,
      (CustomerFileRow, $$CustomerFilesTableReferences),
      CustomerFileRow,
      PrefetchHooks Function({bool customerId})
    >;
typedef $$CustomerEventsTableCreateCompanionBuilder = CustomerEventsCompanion Function({
  required String id,
  required Uint8List nonce,
  required Uint8List cipherText,
  required String customerId,
  required String kind,
  required DateTime at,
  Value<int> rowid,
});
typedef $$CustomerEventsTableUpdateCompanionBuilder = CustomerEventsCompanion Function({
  Value<String> id,
  Value<Uint8List> nonce,
  Value<Uint8List> cipherText,
  Value<String> customerId,
  Value<String> kind,
  Value<DateTime> at,
  Value<int> rowid,
});

final class $$CustomerEventsTableReferences
    extends BaseReferences<_$AppDatabase, $CustomerEventsTable, CustomerEventRow> {
  $$CustomerEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_events__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CustomerEventsTableFilterComposer extends Composer<_$AppDatabase, $CustomerEventsTable> {
  $$CustomerEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerEventsTableOrderingComposer extends Composer<_$AppDatabase, $CustomerEventsTable> {
  $$CustomerEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerEventsTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerEventsTable> {
  $$CustomerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerEventsTable,
          CustomerEventRow,
          $$CustomerEventsTableFilterComposer,
          $$CustomerEventsTableOrderingComposer,
          $$CustomerEventsTableAnnotationComposer,
          $$CustomerEventsTableCreateCompanionBuilder,
          $$CustomerEventsTableUpdateCompanionBuilder,
          (CustomerEventRow, $$CustomerEventsTableReferences),
          CustomerEventRow,
          PrefetchHooks Function({bool customerId})
        > {
  $$CustomerEventsTableTableManager(_$AppDatabase db, $CustomerEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> nonce = const Value.absent(),
                Value<Uint8List> cipherText = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerEventsCompanion(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                kind: kind,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List nonce,
                required Uint8List cipherText,
                required String customerId,
                required String kind,
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => CustomerEventsCompanion.insert(
                id: id,
                nonce: nonce,
                cipherText: cipherText,
                customerId: customerId,
                kind: kind,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerEventsTable, CustomerEventRow>(table),
                  $$CustomerEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerEventsTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerEventsTableReferences._customerIdTable(db).id,
                      ) as T;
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

typedef $$CustomerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerEventsTable,
      CustomerEventRow,
      $$CustomerEventsTableFilterComposer,
      $$CustomerEventsTableOrderingComposer,
      $$CustomerEventsTableAnnotationComposer,
      $$CustomerEventsTableCreateCompanionBuilder,
      $$CustomerEventsTableUpdateCompanionBuilder,
      (CustomerEventRow, $$CustomerEventsTableReferences),
      CustomerEventRow,
      PrefetchHooks Function({bool customerId})
    >;
typedef $$AccessLogTableCreateCompanionBuilder = AccessLogCompanion Function({
  Value<int> id,
  required DateTime at,
  required String action,
  Value<String> detail,
});
typedef $$AccessLogTableUpdateCompanionBuilder = AccessLogCompanion Function({
  Value<int> id,
  Value<DateTime> at,
  Value<String> action,
  Value<String> detail,
});

class $$AccessLogTableFilterComposer extends Composer<_$AppDatabase, $AccessLogTable> {
  $$AccessLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnFilters(column));
}

class $$AccessLogTableOrderingComposer extends Composer<_$AppDatabase, $AccessLogTable> {
  $$AccessLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => ColumnOrderings(column));
}

class $$AccessLogTableAnnotationComposer extends Composer<_$AppDatabase, $AccessLogTable> {
  $$AccessLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get action => $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get detail => $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$AccessLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccessLogTable,
          AccessLogRow,
          $$AccessLogTableFilterComposer,
          $$AccessLogTableOrderingComposer,
          $$AccessLogTableAnnotationComposer,
          $$AccessLogTableCreateCompanionBuilder,
          $$AccessLogTableUpdateCompanionBuilder,
          (AccessLogRow, BaseReferences<_$AppDatabase, $AccessLogTable, AccessLogRow>),
          AccessLogRow,
          PrefetchHooks Function()
        > {
  $$AccessLogTableTableManager(_$AppDatabase db, $AccessLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AccessLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AccessLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AccessLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> at = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String> detail = const Value.absent(),
          }) => AccessLogCompanion(id: id, at: at, action: action, detail: detail),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime at,
            required String action,
            Value<String> detail = const Value.absent(),
          }) => AccessLogCompanion.insert(id: id, at: at, action: action, detail: detail),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccessLogTable, AccessLogRow>(table),
                  BaseReferences<_$AppDatabase, $AccessLogTable, AccessLogRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccessLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccessLogTable,
      AccessLogRow,
      $$AccessLogTableFilterComposer,
      $$AccessLogTableOrderingComposer,
      $$AccessLogTableAnnotationComposer,
      $$AccessLogTableCreateCompanionBuilder,
      $$AccessLogTableUpdateCompanionBuilder,
      (AccessLogRow, BaseReferences<_$AppDatabase, $AccessLogTable, AccessLogRow>),
      AccessLogRow,
      PrefetchHooks Function()
    >;
typedef $$CustomerRemindersTableCreateCompanionBuilder = CustomerRemindersCompanion Function({
  required String id,
  required String customerId,
  Value<String?> applicationId,
  required DateTime dueAt,
  Value<DateTime?> doneAt,
  Value<DateTime?> notifiedAt,
  Value<Uint8List?> nonce,
  Value<Uint8List?> cipherText,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$CustomerRemindersTableUpdateCompanionBuilder = CustomerRemindersCompanion Function({
  Value<String> id,
  Value<String> customerId,
  Value<String?> applicationId,
  Value<DateTime> dueAt,
  Value<DateTime?> doneAt,
  Value<DateTime?> notifiedAt,
  Value<Uint8List?> nonce,
  Value<Uint8List?> cipherText,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$CustomerRemindersTableReferences
    extends BaseReferences<_$AppDatabase, $CustomerRemindersTable, ReminderRow> {
  $$CustomerRemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerRecordsTable _customerIdTable(_$AppDatabase db) =>
      db.customerRecords.createAlias('customer_reminders__customer_id__customer_records__id');

  $$CustomerRecordsTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomerRecordsTableTableManager(
      $_db,
      $_db.customerRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CustomerApplicationsTable _applicationIdTable(_$AppDatabase db) =>
      db.customerApplications.createAlias('customer_reminders__application_id__customer_applications__id');

  $$CustomerApplicationsTableProcessedTableManager? get applicationId {
    final $_column = $_itemColumn<String>('application_id');
    if ($_column == null) return null;
    final manager = $$CustomerApplicationsTableTableManager(
      $_db,
      $_db.customerApplications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_applicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CustomerRemindersTableFilterComposer extends Composer<_$AppDatabase, $CustomerRemindersTable> {
  $$CustomerRemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$CustomerRecordsTableFilterComposer get customerId {
    final $$CustomerRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableFilterComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableFilterComposer get applicationId {
    final $$CustomerApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerRemindersTableOrderingComposer extends Composer<_$AppDatabase, $CustomerRemindersTable> {
  $$CustomerRemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get nonce =>
      $composableBuilder(column: $table.nonce, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$CustomerRecordsTableOrderingComposer get customerId {
    final $$CustomerRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableOrderingComposer get applicationId {
    final $$CustomerApplicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableOrderingComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerRemindersTableAnnotationComposer extends Composer<_$AppDatabase, $CustomerRemindersTable> {
  $$CustomerRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt => $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get doneAt => $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<DateTime> get notifiedAt =>
      $composableBuilder(column: $table.notifiedAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get nonce => $composableBuilder(column: $table.nonce, builder: (column) => column);

  GeneratedColumn<Uint8List> get cipherText =>
      $composableBuilder(column: $table.cipherText, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CustomerRecordsTableAnnotationComposer get customerId {
    final $$CustomerRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customerRecords,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomerApplicationsTableAnnotationComposer get applicationId {
    final $$CustomerApplicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.applicationId,
      referencedTable: $db.customerApplications,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerApplicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomerRemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerRemindersTable,
          ReminderRow,
          $$CustomerRemindersTableFilterComposer,
          $$CustomerRemindersTableOrderingComposer,
          $$CustomerRemindersTableAnnotationComposer,
          $$CustomerRemindersTableCreateCompanionBuilder,
          $$CustomerRemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$CustomerRemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool customerId, bool applicationId})
        > {
  $$CustomerRemindersTableTableManager(_$AppDatabase db, $CustomerRemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CustomerRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CustomerRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CustomerRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String?> applicationId = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> doneAt = const Value.absent(),
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<Uint8List?> nonce = const Value.absent(),
                Value<Uint8List?> cipherText = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerRemindersCompanion(
                id: id,
                customerId: customerId,
                applicationId: applicationId,
                dueAt: dueAt,
                doneAt: doneAt,
                notifiedAt: notifiedAt,
                nonce: nonce,
                cipherText: cipherText,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerId,
                Value<String?> applicationId = const Value.absent(),
                required DateTime dueAt,
                Value<DateTime?> doneAt = const Value.absent(),
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<Uint8List?> nonce = const Value.absent(),
                Value<Uint8List?> cipherText = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomerRemindersCompanion.insert(
                id: id,
                customerId: customerId,
                applicationId: applicationId,
                dueAt: dueAt,
                doneAt: doneAt,
                notifiedAt: notifiedAt,
                nonce: nonce,
                cipherText: cipherText,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomerRemindersTable, ReminderRow>(table),
                  $$CustomerRemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({customerId = false, applicationId = false}) {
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
                    if (customerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.customerId,
                        referencedTable: $$CustomerRemindersTableReferences._customerIdTable(db),
                        referencedColumn: $$CustomerRemindersTableReferences._customerIdTable(db).id,
                      ) as T;
                    }
                    if (applicationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.applicationId,
                        referencedTable: $$CustomerRemindersTableReferences._applicationIdTable(db),
                        referencedColumn: $$CustomerRemindersTableReferences._applicationIdTable(db).id,
                      ) as T;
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

typedef $$CustomerRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerRemindersTable,
      ReminderRow,
      $$CustomerRemindersTableFilterComposer,
      $$CustomerRemindersTableOrderingComposer,
      $$CustomerRemindersTableAnnotationComposer,
      $$CustomerRemindersTableCreateCompanionBuilder,
      $$CustomerRemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$CustomerRemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool customerId, bool applicationId})
    >;
typedef $$BillLinesTableCreateCompanionBuilder = BillLinesCompanion Function({
  Value<int> id,
  required String billId,
  Value<String?> serviceId,
  required String kind,
  Value<int> quantity,
  required int unitPaise,
  required int amountPaise,
});
typedef $$BillLinesTableUpdateCompanionBuilder = BillLinesCompanion Function({
  Value<int> id,
  Value<String> billId,
  Value<String?> serviceId,
  Value<String> kind,
  Value<int> quantity,
  Value<int> unitPaise,
  Value<int> amountPaise,
});

final class $$BillLinesTableReferences extends BaseReferences<_$AppDatabase, $BillLinesTable, BillLineRow> {
  $$BillLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomerBillsTable _billIdTable(_$AppDatabase db) =>
      db.customerBills.createAlias('bill_lines__bill_id__customer_bills__id');

  $$CustomerBillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<String>('bill_id')!;

    final manager = $$CustomerBillsTableTableManager($_db, $_db.customerBills).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BillLinesTableFilterComposer extends Composer<_$AppDatabase, $BillLinesTable> {
  $$BillLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serviceId =>
      $composableBuilder(column: $table.serviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPaise =>
      $composableBuilder(column: $table.unitPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  $$CustomerBillsTableFilterComposer get billId {
    final $$CustomerBillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableFilterComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillLinesTableOrderingComposer extends Composer<_$AppDatabase, $BillLinesTable> {
  $$BillLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serviceId =>
      $composableBuilder(column: $table.serviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPaise =>
      $composableBuilder(column: $table.unitPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  $$CustomerBillsTableOrderingComposer get billId {
    final $$CustomerBillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableOrderingComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillLinesTableAnnotationComposer extends Composer<_$AppDatabase, $BillLinesTable> {
  $$BillLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serviceId => $composableBuilder(column: $table.serviceId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get quantity => $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unitPaise => $composableBuilder(column: $table.unitPaise, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(column: $table.amountPaise, builder: (column) => column);

  $$CustomerBillsTableAnnotationComposer get billId {
    final $$CustomerBillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.customerBills,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CustomerBillsTableAnnotationComposer(
            $db: $db,
            $table: $db.customerBills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillLinesTable,
          BillLineRow,
          $$BillLinesTableFilterComposer,
          $$BillLinesTableOrderingComposer,
          $$BillLinesTableAnnotationComposer,
          $$BillLinesTableCreateCompanionBuilder,
          $$BillLinesTableUpdateCompanionBuilder,
          (BillLineRow, $$BillLinesTableReferences),
          BillLineRow,
          PrefetchHooks Function({bool billId})
        > {
  $$BillLinesTableTableManager(_$AppDatabase db, $BillLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BillLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BillLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BillLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> billId = const Value.absent(),
                Value<String?> serviceId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> unitPaise = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
              }) => BillLinesCompanion(
                id: id,
                billId: billId,
                serviceId: serviceId,
                kind: kind,
                quantity: quantity,
                unitPaise: unitPaise,
                amountPaise: amountPaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String billId,
                Value<String?> serviceId = const Value.absent(),
                required String kind,
                Value<int> quantity = const Value.absent(),
                required int unitPaise,
                required int amountPaise,
              }) => BillLinesCompanion.insert(
                id: id,
                billId: billId,
                serviceId: serviceId,
                kind: kind,
                quantity: quantity,
                unitPaise: unitPaise,
                amountPaise: amountPaise,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$BillLinesTable, BillLineRow>(table), $$BillLinesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({billId = false}) {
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
                    if (billId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.billId,
                        referencedTable: $$BillLinesTableReferences._billIdTable(db),
                        referencedColumn: $$BillLinesTableReferences._billIdTable(db).id,
                      ) as T;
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

typedef $$BillLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillLinesTable,
      BillLineRow,
      $$BillLinesTableFilterComposer,
      $$BillLinesTableOrderingComposer,
      $$BillLinesTableAnnotationComposer,
      $$BillLinesTableCreateCompanionBuilder,
      $$BillLinesTableUpdateCompanionBuilder,
      (BillLineRow, $$BillLinesTableReferences),
      BillLineRow,
      PrefetchHooks Function({bool billId})
    >;
typedef $$WalletAccountsTableCreateCompanionBuilder = WalletAccountsCompanion Function({
  required String id,
  required String name,
  required String kind,
  Value<String> linkedMethods,
  Value<String?> portalId,
  Value<int> openingPaise,
  required DateTime openedOn,
  Value<String> notes,
  Value<bool> archived,
  Value<int> sortOrder,
  Value<bool> builtIn,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$WalletAccountsTableUpdateCompanionBuilder = WalletAccountsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> kind,
  Value<String> linkedMethods,
  Value<String?> portalId,
  Value<int> openingPaise,
  Value<DateTime> openedOn,
  Value<String> notes,
  Value<bool> archived,
  Value<int> sortOrder,
  Value<bool> builtIn,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$WalletAccountsTableReferences
    extends BaseReferences<_$AppDatabase, $WalletAccountsTable, WalletAccountRow> {
  $$WalletAccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PortalsTable _portalIdTable(_$AppDatabase db) =>
      db.portals.createAlias('wallet_accounts__portal_id__portals__id');

  $$PortalsTableProcessedTableManager? get portalId {
    final $_column = $_itemColumn<String>('portal_id');
    if ($_column == null) return null;
    final manager = $$PortalsTableTableManager($_db, $_db.portals).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_portalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ExpensesTable, List<ExpenseRow>> _expensesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.expenses, aliasName: 'wallet_accounts__id__expenses__to_account_id');

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.toAccountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$WalletEntriesTable, List<WalletEntryRow>> _entriesTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.walletEntries, aliasName: 'wallet_accounts__id__wallet_entries__account_id');

  $$WalletEntriesTableProcessedTableManager get entries {
    final manager = $$WalletEntriesTableTableManager(
      $_db,
      $_db.walletEntries,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$WalletEntriesTable, List<WalletEntryRow>> _incomingTransfersTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.walletEntries, aliasName: 'wallet_accounts__id__wallet_entries__to_account_id');

  $$WalletEntriesTableProcessedTableManager get incomingTransfers {
    final manager = $$WalletEntriesTableTableManager(
      $_db,
      $_db.walletEntries,
    ).filter((f) => f.toAccountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomingTransfersTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$WalletChecksTable, List<WalletCheckRow>> _walletChecksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.walletChecks, aliasName: 'wallet_accounts__id__wallet_checks__account_id');

  $$WalletChecksTableProcessedTableManager get walletChecksRefs {
    final manager = $$WalletChecksTableTableManager(
      $_db,
      $_db.walletChecks,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_walletChecksRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WalletAccountsTableFilterComposer extends Composer<_$AppDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedMethods =>
      $composableBuilder(column: $table.linkedMethods, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get openingPaise =>
      $composableBuilder(column: $table.openingPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$PortalsTableFilterComposer get portalId {
    final $$PortalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableFilterComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expensesRefs(Expression<bool> Function($$ExpensesTableFilterComposer f) f) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.toAccountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entries(Expression<bool> Function($$WalletEntriesTableFilterComposer f) f) {
    final $$WalletEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.accountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableFilterComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingTransfers(Expression<bool> Function($$WalletEntriesTableFilterComposer f) f) {
    final $$WalletEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.toAccountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableFilterComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> walletChecksRefs(Expression<bool> Function($$WalletChecksTableFilterComposer f) f) {
    final $$WalletChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletChecks,
      getReferencedColumn: (t) => t.accountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletChecksTableFilterComposer(
            $db: $db,
            $table: $db.walletChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletAccountsTableOrderingComposer extends Composer<_$AppDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedMethods =>
      $composableBuilder(column: $table.linkedMethods, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get openingPaise =>
      $composableBuilder(column: $table.openingPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$PortalsTableOrderingComposer get portalId {
    final $$PortalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableOrderingComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalletAccountsTableAnnotationComposer extends Composer<_$AppDatabase, $WalletAccountsTable> {
  $$WalletAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get linkedMethods =>
      $composableBuilder(column: $table.linkedMethods, builder: (column) => column);

  GeneratedColumn<int> get openingPaise => $composableBuilder(column: $table.openingPaise, builder: (column) => column);

  GeneratedColumn<DateTime> get openedOn => $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<String> get notes => $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get archived => $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get builtIn => $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PortalsTableAnnotationComposer get portalId {
    final $$PortalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.portalId,
      referencedTable: $db.portals,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PortalsTableAnnotationComposer(
            $db: $db,
            $table: $db.portals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> expensesRefs<T extends Object>(Expression<T> Function($$ExpensesTableAnnotationComposer a) f) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.toAccountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entries<T extends Object>(Expression<T> Function($$WalletEntriesTableAnnotationComposer a) f) {
    final $$WalletEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.accountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomingTransfers<T extends Object>(
    Expression<T> Function($$WalletEntriesTableAnnotationComposer a) f,
  ) {
    final $$WalletEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.toAccountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> walletChecksRefs<T extends Object>(Expression<T> Function($$WalletChecksTableAnnotationComposer a) f) {
    final $$WalletChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletChecks,
      getReferencedColumn: (t) => t.accountId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.walletChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WalletAccountsTable,
          WalletAccountRow,
          $$WalletAccountsTableFilterComposer,
          $$WalletAccountsTableOrderingComposer,
          $$WalletAccountsTableAnnotationComposer,
          $$WalletAccountsTableCreateCompanionBuilder,
          $$WalletAccountsTableUpdateCompanionBuilder,
          (WalletAccountRow, $$WalletAccountsTableReferences),
          WalletAccountRow,
          PrefetchHooks Function({
            bool portalId,
            bool expensesRefs,
            bool entries,
            bool incomingTransfers,
            bool walletChecksRefs,
          })
        > {
  $$WalletAccountsTableTableManager(_$AppDatabase db, $WalletAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WalletAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WalletAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WalletAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> linkedMethods = const Value.absent(),
                Value<String?> portalId = const Value.absent(),
                Value<int> openingPaise = const Value.absent(),
                Value<DateTime> openedOn = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletAccountsCompanion(
                id: id,
                name: name,
                kind: kind,
                linkedMethods: linkedMethods,
                portalId: portalId,
                openingPaise: openingPaise,
                openedOn: openedOn,
                notes: notes,
                archived: archived,
                sortOrder: sortOrder,
                builtIn: builtIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String kind,
                Value<String> linkedMethods = const Value.absent(),
                Value<String?> portalId = const Value.absent(),
                Value<int> openingPaise = const Value.absent(),
                required DateTime openedOn,
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletAccountsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                linkedMethods: linkedMethods,
                portalId: portalId,
                openingPaise: openingPaise,
                openedOn: openedOn,
                notes: notes,
                archived: archived,
                sortOrder: sortOrder,
                builtIn: builtIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalletAccountsTable, WalletAccountRow>(table),
                  $$WalletAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                portalId = false,
                expensesRefs = false,
                entries = false,
                incomingTransfers = false,
                walletChecksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expensesRefs) db.expenses,
                    if (entries) db.walletEntries,
                    if (incomingTransfers) db.walletEntries,
                    if (walletChecksRefs) db.walletChecks,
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
                        if (portalId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.portalId,
                            referencedTable: $$WalletAccountsTableReferences._portalIdTable(db),
                            referencedColumn: $$WalletAccountsTableReferences._portalIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          WalletAccountRow,
                          $WalletAccountsTable,
                          ExpenseRow,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletAccountsTableReferences._expensesRefsTable(db),
                          managerFromTypedResult: (p0) => $$WalletAccountsTableReferences(db, table, p0).expensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'to_account_id',
                          typedResults: items,
                        ),
                      if (entries)
                        await $_getPrefetchedDataByColumns<
                          WalletAccountRow,
                          $WalletAccountsTable,
                          WalletEntryRow,
                          $WalletEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletAccountsTableReferences._entriesTable(db),
                          managerFromTypedResult: (p0) => $$WalletAccountsTableReferences(db, table, p0).entries,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (incomingTransfers)
                        await $_getPrefetchedDataByColumns<
                          WalletAccountRow,
                          $WalletAccountsTable,
                          WalletEntryRow,
                          $WalletEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletAccountsTableReferences._incomingTransfersTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletAccountsTableReferences(db, table, p0).incomingTransfers,
                          currentColumn: 'id',
                          referencedColumn: 'to_account_id',
                          typedResults: items,
                        ),
                      if (walletChecksRefs)
                        await $_getPrefetchedDataByColumns<
                          WalletAccountRow,
                          $WalletAccountsTable,
                          WalletCheckRow,
                          $WalletChecksTable
                        >(
                          currentTable: table,
                          referencedTable: $$WalletAccountsTableReferences._walletChecksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WalletAccountsTableReferences(db, table, p0).walletChecksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WalletAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WalletAccountsTable,
      WalletAccountRow,
      $$WalletAccountsTableFilterComposer,
      $$WalletAccountsTableOrderingComposer,
      $$WalletAccountsTableAnnotationComposer,
      $$WalletAccountsTableCreateCompanionBuilder,
      $$WalletAccountsTableUpdateCompanionBuilder,
      (WalletAccountRow, $$WalletAccountsTableReferences),
      WalletAccountRow,
      PrefetchHooks Function({
        bool portalId,
        bool expensesRefs,
        bool entries,
        bool incomingTransfers,
        bool walletChecksRefs,
      })
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required DateTime spentOn,
  required int amountPaise,
  required String method,
  required String category,
  Value<String> note,
  required DateTime createdAt,
  Value<String?> toAccountId,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<DateTime> spentOn,
  Value<int> amountPaise,
  Value<String> method,
  Value<String> category,
  Value<String> note,
  Value<DateTime> createdAt,
  Value<String?> toAccountId,
  Value<int> rowid,
});

final class $$ExpensesTableReferences extends BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletAccountsTable _toAccountIdTable(_$AppDatabase db) =>
      db.walletAccounts.createAlias('expenses__to_account_id__wallet_accounts__id');

  $$WalletAccountsTableProcessedTableManager? get toAccountId {
    final $_column = $_itemColumn<String>('to_account_id');
    if ($_column == null) return null;
    final manager = $$WalletAccountsTableTableManager(
      $_db,
      $_db.walletAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ExpensesTableFilterComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get spentOn =>
      $composableBuilder(column: $table.spentOn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$WalletAccountsTableFilterComposer get toAccountId {
    final $$WalletAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableFilterComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get spentOn =>
      $composableBuilder(column: $table.spentOn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$WalletAccountsTableOrderingComposer get toAccountId {
    final $$WalletAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get spentOn => $composableBuilder(column: $table.spentOn, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<String> get method => $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WalletAccountsTableAnnotationComposer get toAccountId {
    final $$WalletAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          ExpenseRow,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (ExpenseRow, $$ExpensesTableReferences),
          ExpenseRow,
          PrefetchHooks Function({bool toAccountId})
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> spentOn = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                spentOn: spentOn,
                amountPaise: amountPaise,
                method: method,
                category: category,
                note: note,
                createdAt: createdAt,
                toAccountId: toAccountId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime spentOn,
                required int amountPaise,
                required String method,
                required String category,
                Value<String> note = const Value.absent(),
                required DateTime createdAt,
                Value<String?> toAccountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                spentOn: spentOn,
                amountPaise: amountPaise,
                method: method,
                category: category,
                note: note,
                createdAt: createdAt,
                toAccountId: toAccountId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$ExpensesTable, ExpenseRow>(table), $$ExpensesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({toAccountId = false}) {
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
                    if (toAccountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.toAccountId,
                        referencedTable: $$ExpensesTableReferences._toAccountIdTable(db),
                        referencedColumn: $$ExpensesTableReferences._toAccountIdTable(db).id,
                      ) as T;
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      ExpenseRow,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseRow, $$ExpensesTableReferences),
      ExpenseRow,
      PrefetchHooks Function({bool toAccountId})
    >;
typedef $$CashbookDaysTableCreateCompanionBuilder = CashbookDaysCompanion Function({
  required String day,
  required int openingPaise,
  Value<int?> countedClosingPaise,
  Value<DateTime?> closedAt,
  Value<String> note,
  Value<int> rowid,
});
typedef $$CashbookDaysTableUpdateCompanionBuilder = CashbookDaysCompanion Function({
  Value<String> day,
  Value<int> openingPaise,
  Value<int?> countedClosingPaise,
  Value<DateTime?> closedAt,
  Value<String> note,
  Value<int> rowid,
});

class $$CashbookDaysTableFilterComposer extends Composer<_$AppDatabase, $CashbookDaysTable> {
  $$CashbookDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get openingPaise =>
      $composableBuilder(column: $table.openingPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get countedClosingPaise =>
      $composableBuilder(column: $table.countedClosingPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));
}

class $$CashbookDaysTableOrderingComposer extends Composer<_$AppDatabase, $CashbookDaysTable> {
  $$CashbookDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get openingPaise =>
      $composableBuilder(column: $table.openingPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get countedClosingPaise =>
      $composableBuilder(column: $table.countedClosingPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));
}

class $$CashbookDaysTableAnnotationComposer extends Composer<_$AppDatabase, $CashbookDaysTable> {
  $$CashbookDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get openingPaise => $composableBuilder(column: $table.openingPaise, builder: (column) => column);

  GeneratedColumn<int> get countedClosingPaise =>
      $composableBuilder(column: $table.countedClosingPaise, builder: (column) => column);

  GeneratedColumn<DateTime> get closedAt => $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$CashbookDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashbookDaysTable,
          CashbookDayRow,
          $$CashbookDaysTableFilterComposer,
          $$CashbookDaysTableOrderingComposer,
          $$CashbookDaysTableAnnotationComposer,
          $$CashbookDaysTableCreateCompanionBuilder,
          $$CashbookDaysTableUpdateCompanionBuilder,
          (CashbookDayRow, BaseReferences<_$AppDatabase, $CashbookDaysTable, CashbookDayRow>),
          CashbookDayRow,
          PrefetchHooks Function()
        > {
  $$CashbookDaysTableTableManager(_$AppDatabase db, $CashbookDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CashbookDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CashbookDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$CashbookDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> openingPaise = const Value.absent(),
                Value<int?> countedClosingPaise = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashbookDaysCompanion(
                day: day,
                openingPaise: openingPaise,
                countedClosingPaise: countedClosingPaise,
                closedAt: closedAt,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int openingPaise,
                Value<int?> countedClosingPaise = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashbookDaysCompanion.insert(
                day: day,
                openingPaise: openingPaise,
                countedClosingPaise: countedClosingPaise,
                closedAt: closedAt,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashbookDaysTable, CashbookDayRow>(table),
                  BaseReferences<_$AppDatabase, $CashbookDaysTable, CashbookDayRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashbookDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashbookDaysTable,
      CashbookDayRow,
      $$CashbookDaysTableFilterComposer,
      $$CashbookDaysTableOrderingComposer,
      $$CashbookDaysTableAnnotationComposer,
      $$CashbookDaysTableCreateCompanionBuilder,
      $$CashbookDaysTableUpdateCompanionBuilder,
      (CashbookDayRow, BaseReferences<_$AppDatabase, $CashbookDaysTable, CashbookDayRow>),
      CashbookDayRow,
      PrefetchHooks Function()
    >;
typedef $$WalletEntriesTableCreateCompanionBuilder = WalletEntriesCompanion Function({
  required String id,
  required String accountId,
  Value<String?> toAccountId,
  required String kind,
  Value<String> purpose,
  required int amountPaise,
  required DateTime at,
  Value<String> reference,
  Value<String> note,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$WalletEntriesTableUpdateCompanionBuilder = WalletEntriesCompanion Function({
  Value<String> id,
  Value<String> accountId,
  Value<String?> toAccountId,
  Value<String> kind,
  Value<String> purpose,
  Value<int> amountPaise,
  Value<DateTime> at,
  Value<String> reference,
  Value<String> note,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$WalletEntriesTableReferences extends BaseReferences<_$AppDatabase, $WalletEntriesTable, WalletEntryRow> {
  $$WalletEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletAccountsTable _accountIdTable(_$AppDatabase db) =>
      db.walletAccounts.createAlias('wallet_entries__account_id__wallet_accounts__id');

  $$WalletAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$WalletAccountsTableTableManager(
      $_db,
      $_db.walletAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WalletAccountsTable _toAccountIdTable(_$AppDatabase db) =>
      db.walletAccounts.createAlias('wallet_entries__to_account_id__wallet_accounts__id');

  $$WalletAccountsTableProcessedTableManager? get toAccountId {
    final $_column = $_itemColumn<String>('to_account_id');
    if ($_column == null) return null;
    final manager = $$WalletAccountsTableTableManager(
      $_db,
      $_db.walletAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$WalletChecksTable, List<WalletCheckRow>> _walletChecksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.walletChecks, aliasName: 'wallet_entries__id__wallet_checks__adjustment_id');

  $$WalletChecksTableProcessedTableManager get walletChecksRefs {
    final manager = $$WalletChecksTableTableManager(
      $_db,
      $_db.walletChecks,
    ).filter((f) => f.adjustmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_walletChecksRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WalletEntriesTableFilterComposer extends Composer<_$AppDatabase, $WalletEntriesTable> {
  $$WalletEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$WalletAccountsTableFilterComposer get accountId {
    final $$WalletAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableFilterComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletAccountsTableFilterComposer get toAccountId {
    final $$WalletAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableFilterComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> walletChecksRefs(Expression<bool> Function($$WalletChecksTableFilterComposer f) f) {
    final $$WalletChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletChecks,
      getReferencedColumn: (t) => t.adjustmentId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletChecksTableFilterComposer(
            $db: $db,
            $table: $db.walletChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletEntriesTableOrderingComposer extends Composer<_$AppDatabase, $WalletEntriesTable> {
  $$WalletEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise =>
      $composableBuilder(column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$WalletAccountsTableOrderingComposer get accountId {
    final $$WalletAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletAccountsTableOrderingComposer get toAccountId {
    final $$WalletAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalletEntriesTableAnnotationComposer extends Composer<_$AppDatabase, $WalletEntriesTable> {
  $$WalletEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get purpose => $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get reference => $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WalletAccountsTableAnnotationComposer get accountId {
    final $$WalletAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletAccountsTableAnnotationComposer get toAccountId {
    final $$WalletAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> walletChecksRefs<T extends Object>(Expression<T> Function($$WalletChecksTableAnnotationComposer a) f) {
    final $$WalletChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.walletChecks,
      getReferencedColumn: (t) => t.adjustmentId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.walletChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WalletEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WalletEntriesTable,
          WalletEntryRow,
          $$WalletEntriesTableFilterComposer,
          $$WalletEntriesTableOrderingComposer,
          $$WalletEntriesTableAnnotationComposer,
          $$WalletEntriesTableCreateCompanionBuilder,
          $$WalletEntriesTableUpdateCompanionBuilder,
          (WalletEntryRow, $$WalletEntriesTableReferences),
          WalletEntryRow,
          PrefetchHooks Function({bool accountId, bool toAccountId, bool walletChecksRefs})
        > {
  $$WalletEntriesTableTableManager(_$AppDatabase db, $WalletEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WalletEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WalletEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WalletEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletEntriesCompanion(
                id: id,
                accountId: accountId,
                toAccountId: toAccountId,
                kind: kind,
                purpose: purpose,
                amountPaise: amountPaise,
                at: at,
                reference: reference,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                Value<String?> toAccountId = const Value.absent(),
                required String kind,
                Value<String> purpose = const Value.absent(),
                required int amountPaise,
                required DateTime at,
                Value<String> reference = const Value.absent(),
                Value<String> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletEntriesCompanion.insert(
                id: id,
                accountId: accountId,
                toAccountId: toAccountId,
                kind: kind,
                purpose: purpose,
                amountPaise: amountPaise,
                at: at,
                reference: reference,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalletEntriesTable, WalletEntryRow>(table),
                  $$WalletEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, toAccountId = false, walletChecksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (walletChecksRefs) db.walletChecks],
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
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$WalletEntriesTableReferences._accountIdTable(db),
                        referencedColumn: $$WalletEntriesTableReferences._accountIdTable(db).id,
                      ) as T;
                    }
                    if (toAccountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.toAccountId,
                        referencedTable: $$WalletEntriesTableReferences._toAccountIdTable(db),
                        referencedColumn: $$WalletEntriesTableReferences._toAccountIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (walletChecksRefs)
                    await $_getPrefetchedDataByColumns<
                      WalletEntryRow,
                      $WalletEntriesTable,
                      WalletCheckRow,
                      $WalletChecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$WalletEntriesTableReferences._walletChecksRefsTable(db),
                      managerFromTypedResult: (p0) => $$WalletEntriesTableReferences(db, table, p0).walletChecksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'adjustment_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WalletEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WalletEntriesTable,
      WalletEntryRow,
      $$WalletEntriesTableFilterComposer,
      $$WalletEntriesTableOrderingComposer,
      $$WalletEntriesTableAnnotationComposer,
      $$WalletEntriesTableCreateCompanionBuilder,
      $$WalletEntriesTableUpdateCompanionBuilder,
      (WalletEntryRow, $$WalletEntriesTableReferences),
      WalletEntryRow,
      PrefetchHooks Function({bool accountId, bool toAccountId, bool walletChecksRefs})
    >;
typedef $$WalletChecksTableCreateCompanionBuilder = WalletChecksCompanion Function({
  required String id,
  required String accountId,
  required DateTime at,
  required int bookPaise,
  required int actualPaise,
  Value<String> note,
  Value<String?> adjustmentId,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$WalletChecksTableUpdateCompanionBuilder = WalletChecksCompanion Function({
  Value<String> id,
  Value<String> accountId,
  Value<DateTime> at,
  Value<int> bookPaise,
  Value<int> actualPaise,
  Value<String> note,
  Value<String?> adjustmentId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$WalletChecksTableReferences extends BaseReferences<_$AppDatabase, $WalletChecksTable, WalletCheckRow> {
  $$WalletChecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WalletAccountsTable _accountIdTable(_$AppDatabase db) =>
      db.walletAccounts.createAlias('wallet_checks__account_id__wallet_accounts__id');

  $$WalletAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$WalletAccountsTableTableManager(
      $_db,
      $_db.walletAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WalletEntriesTable _adjustmentIdTable(_$AppDatabase db) =>
      db.walletEntries.createAlias('wallet_checks__adjustment_id__wallet_entries__id');

  $$WalletEntriesTableProcessedTableManager? get adjustmentId {
    final $_column = $_itemColumn<String>('adjustment_id');
    if ($_column == null) return null;
    final manager = $$WalletEntriesTableTableManager($_db, $_db.walletEntries).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_adjustmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$WalletChecksTableFilterComposer extends Composer<_$AppDatabase, $WalletChecksTable> {
  $$WalletChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bookPaise =>
      $composableBuilder(column: $table.bookPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualPaise =>
      $composableBuilder(column: $table.actualPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$WalletAccountsTableFilterComposer get accountId {
    final $$WalletAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableFilterComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletEntriesTableFilterComposer get adjustmentId {
    final $$WalletEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adjustmentId,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableFilterComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalletChecksTableOrderingComposer extends Composer<_$AppDatabase, $WalletChecksTable> {
  $$WalletChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bookPaise =>
      $composableBuilder(column: $table.bookPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualPaise =>
      $composableBuilder(column: $table.actualPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$WalletAccountsTableOrderingComposer get accountId {
    final $$WalletAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletEntriesTableOrderingComposer get adjustmentId {
    final $$WalletEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adjustmentId,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalletChecksTableAnnotationComposer extends Composer<_$AppDatabase, $WalletChecksTable> {
  $$WalletChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get bookPaise => $composableBuilder(column: $table.bookPaise, builder: (column) => column);

  GeneratedColumn<int> get actualPaise => $composableBuilder(column: $table.actualPaise, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WalletAccountsTableAnnotationComposer get accountId {
    final $$WalletAccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.walletAccounts,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletAccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.walletAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WalletEntriesTableAnnotationComposer get adjustmentId {
    final $$WalletEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adjustmentId,
      referencedTable: $db.walletEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$WalletEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.walletEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WalletChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WalletChecksTable,
          WalletCheckRow,
          $$WalletChecksTableFilterComposer,
          $$WalletChecksTableOrderingComposer,
          $$WalletChecksTableAnnotationComposer,
          $$WalletChecksTableCreateCompanionBuilder,
          $$WalletChecksTableUpdateCompanionBuilder,
          (WalletCheckRow, $$WalletChecksTableReferences),
          WalletCheckRow,
          PrefetchHooks Function({bool accountId, bool adjustmentId})
        > {
  $$WalletChecksTableTableManager(_$AppDatabase db, $WalletChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$WalletChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$WalletChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$WalletChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> bookPaise = const Value.absent(),
                Value<int> actualPaise = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> adjustmentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletChecksCompanion(
                id: id,
                accountId: accountId,
                at: at,
                bookPaise: bookPaise,
                actualPaise: actualPaise,
                note: note,
                adjustmentId: adjustmentId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required DateTime at,
                required int bookPaise,
                required int actualPaise,
                Value<String> note = const Value.absent(),
                Value<String?> adjustmentId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletChecksCompanion.insert(
                id: id,
                accountId: accountId,
                at: at,
                bookPaise: bookPaise,
                actualPaise: actualPaise,
                note: note,
                adjustmentId: adjustmentId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WalletChecksTable, WalletCheckRow>(table),
                  $$WalletChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, adjustmentId = false}) {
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
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$WalletChecksTableReferences._accountIdTable(db),
                        referencedColumn: $$WalletChecksTableReferences._accountIdTable(db).id,
                      ) as T;
                    }
                    if (adjustmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.adjustmentId,
                        referencedTable: $$WalletChecksTableReferences._adjustmentIdTable(db),
                        referencedColumn: $$WalletChecksTableReferences._adjustmentIdTable(db).id,
                      ) as T;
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

typedef $$WalletChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WalletChecksTable,
      WalletCheckRow,
      $$WalletChecksTableFilterComposer,
      $$WalletChecksTableOrderingComposer,
      $$WalletChecksTableAnnotationComposer,
      $$WalletChecksTableCreateCompanionBuilder,
      $$WalletChecksTableUpdateCompanionBuilder,
      (WalletCheckRow, $$WalletChecksTableReferences),
      WalletCheckRow,
      PrefetchHooks Function({bool accountId, bool adjustmentId})
    >;
typedef $$SnippetsTableCreateCompanionBuilder = SnippetsCompanion Function({
  required String id,
  required String title,
  required String body,
  required String category,
  Value<bool> pinned,
  Value<int> useCount,
  Value<DateTime?> lastUsedAt,
  Value<int> sortOrder,
  Value<bool> builtIn,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$SnippetsTableUpdateCompanionBuilder = SnippetsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> body,
  Value<String> category,
  Value<bool> pinned,
  Value<int> useCount,
  Value<DateTime?> lastUsedAt,
  Value<int> sortOrder,
  Value<bool> builtIn,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SnippetsTableFilterComposer extends Composer<_$AppDatabase, $SnippetsTable> {
  $$SnippetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SnippetsTableOrderingComposer extends Composer<_$AppDatabase, $SnippetsTable> {
  $$SnippetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SnippetsTableAnnotationComposer extends Composer<_$AppDatabase, $SnippetsTable> {
  $$SnippetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get pinned => $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get useCount => $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt =>
      $composableBuilder(column: $table.lastUsedAt, builder: (column) => column);

  GeneratedColumn<int> get sortOrder => $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get builtIn => $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SnippetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SnippetsTable,
          SnippetRow,
          $$SnippetsTableFilterComposer,
          $$SnippetsTableOrderingComposer,
          $$SnippetsTableAnnotationComposer,
          $$SnippetsTableCreateCompanionBuilder,
          $$SnippetsTableUpdateCompanionBuilder,
          (SnippetRow, BaseReferences<_$AppDatabase, $SnippetsTable, SnippetRow>),
          SnippetRow,
          PrefetchHooks Function()
        > {
  $$SnippetsTableTableManager(_$AppDatabase db, $SnippetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SnippetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SnippetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SnippetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SnippetsCompanion(
                id: id,
                title: title,
                body: body,
                category: category,
                pinned: pinned,
                useCount: useCount,
                lastUsedAt: lastUsedAt,
                sortOrder: sortOrder,
                builtIn: builtIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String body,
                required String category,
                Value<bool> pinned = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SnippetsCompanion.insert(
                id: id,
                title: title,
                body: body,
                category: category,
                pinned: pinned,
                useCount: useCount,
                lastUsedAt: lastUsedAt,
                sortOrder: sortOrder,
                builtIn: builtIn,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SnippetsTable, SnippetRow>(table),
                  BaseReferences<_$AppDatabase, $SnippetsTable, SnippetRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SnippetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SnippetsTable,
      SnippetRow,
      $$SnippetsTableFilterComposer,
      $$SnippetsTableOrderingComposer,
      $$SnippetsTableAnnotationComposer,
      $$SnippetsTableCreateCompanionBuilder,
      $$SnippetsTableUpdateCompanionBuilder,
      (SnippetRow, BaseReferences<_$AppDatabase, $SnippetsTable, SnippetRow>),
      SnippetRow,
      PrefetchHooks Function()
    >;
typedef $$HindiWordsTableCreateCompanionBuilder = HindiWordsCompanion Function({
  required String latin,
  required String hindi,
  Value<int> uses,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$HindiWordsTableUpdateCompanionBuilder = HindiWordsCompanion Function({
  Value<String> latin,
  Value<String> hindi,
  Value<int> uses,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$HindiWordsTableFilterComposer extends Composer<_$AppDatabase, $HindiWordsTable> {
  $$HindiWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get latin =>
      $composableBuilder(column: $table.latin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hindi =>
      $composableBuilder(column: $table.hindi, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get uses => $composableBuilder(column: $table.uses, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$HindiWordsTableOrderingComposer extends Composer<_$AppDatabase, $HindiWordsTable> {
  $$HindiWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get latin =>
      $composableBuilder(column: $table.latin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hindi =>
      $composableBuilder(column: $table.hindi, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$HindiWordsTableAnnotationComposer extends Composer<_$AppDatabase, $HindiWordsTable> {
  $$HindiWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get latin => $composableBuilder(column: $table.latin, builder: (column) => column);

  GeneratedColumn<String> get hindi => $composableBuilder(column: $table.hindi, builder: (column) => column);

  GeneratedColumn<int> get uses => $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$HindiWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HindiWordsTable,
          HindiWordRow,
          $$HindiWordsTableFilterComposer,
          $$HindiWordsTableOrderingComposer,
          $$HindiWordsTableAnnotationComposer,
          $$HindiWordsTableCreateCompanionBuilder,
          $$HindiWordsTableUpdateCompanionBuilder,
          (HindiWordRow, BaseReferences<_$AppDatabase, $HindiWordsTable, HindiWordRow>),
          HindiWordRow,
          PrefetchHooks Function()
        > {
  $$HindiWordsTableTableManager(_$AppDatabase db, $HindiWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HindiWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HindiWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HindiWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> latin = const Value.absent(),
            Value<String> hindi = const Value.absent(),
            Value<int> uses = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => HindiWordsCompanion(latin: latin, hindi: hindi, uses: uses, updatedAt: updatedAt, rowid: rowid),
          createCompanionCallback: ({
            required String latin,
            required String hindi,
            Value<int> uses = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) => HindiWordsCompanion.insert(latin: latin, hindi: hindi, uses: uses, updatedAt: updatedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HindiWordsTable, HindiWordRow>(table),
                  BaseReferences<_$AppDatabase, $HindiWordsTable, HindiWordRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HindiWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HindiWordsTable,
      HindiWordRow,
      $$HindiWordsTableFilterComposer,
      $$HindiWordsTableOrderingComposer,
      $$HindiWordsTableAnnotationComposer,
      $$HindiWordsTableCreateCompanionBuilder,
      $$HindiWordsTableUpdateCompanionBuilder,
      (HindiWordRow, BaseReferences<_$AppDatabase, $HindiWordsTable, HindiWordRow>),
      HindiWordRow,
      PrefetchHooks Function()
    >;
typedef $$BackupHistoryTableCreateCompanionBuilder = BackupHistoryCompanion Function({
  Value<int> id,
  required DateTime at,
  required String action,
  required String destination,
  Value<bool> automatic,
  Value<String> path,
  Value<int> sizeBytes,
  required bool ok,
  Value<String> message,
});
typedef $$BackupHistoryTableUpdateCompanionBuilder = BackupHistoryCompanion Function({
  Value<int> id,
  Value<DateTime> at,
  Value<String> action,
  Value<String> destination,
  Value<bool> automatic,
  Value<String> path,
  Value<int> sizeBytes,
  Value<bool> ok,
  Value<String> message,
});

class $$BackupHistoryTableFilterComposer extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get destination =>
      $composableBuilder(column: $table.destination, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get automatic =>
      $composableBuilder(column: $table.automatic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnFilters(column));
}

class $$BackupHistoryTableOrderingComposer extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get destination =>
      $composableBuilder(column: $table.destination, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get automatic =>
      $composableBuilder(column: $table.automatic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnOrderings(column));
}

class $$BackupHistoryTableAnnotationComposer extends Composer<_$AppDatabase, $BackupHistoryTable> {
  $$BackupHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get action => $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get destination =>
      $composableBuilder(column: $table.destination, builder: (column) => column);

  GeneratedColumn<bool> get automatic => $composableBuilder(column: $table.automatic, builder: (column) => column);

  GeneratedColumn<String> get path => $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<bool> get ok => $composableBuilder(column: $table.ok, builder: (column) => column);

  GeneratedColumn<String> get message => $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$BackupHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BackupHistoryTable,
          BackupHistoryRow,
          $$BackupHistoryTableFilterComposer,
          $$BackupHistoryTableOrderingComposer,
          $$BackupHistoryTableAnnotationComposer,
          $$BackupHistoryTableCreateCompanionBuilder,
          $$BackupHistoryTableUpdateCompanionBuilder,
          (BackupHistoryRow, BaseReferences<_$AppDatabase, $BackupHistoryTable, BackupHistoryRow>),
          BackupHistoryRow,
          PrefetchHooks Function()
        > {
  $$BackupHistoryTableTableManager(_$AppDatabase db, $BackupHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BackupHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BackupHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BackupHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> destination = const Value.absent(),
                Value<bool> automatic = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<bool> ok = const Value.absent(),
                Value<String> message = const Value.absent(),
              }) => BackupHistoryCompanion(
                id: id,
                at: at,
                action: action,
                destination: destination,
                automatic: automatic,
                path: path,
                sizeBytes: sizeBytes,
                ok: ok,
                message: message,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String action,
                required String destination,
                Value<bool> automatic = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required bool ok,
                Value<String> message = const Value.absent(),
              }) => BackupHistoryCompanion.insert(
                id: id,
                at: at,
                action: action,
                destination: destination,
                automatic: automatic,
                path: path,
                sizeBytes: sizeBytes,
                ok: ok,
                message: message,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BackupHistoryTable, BackupHistoryRow>(table),
                  BaseReferences<_$AppDatabase, $BackupHistoryTable, BackupHistoryRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BackupHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BackupHistoryTable,
      BackupHistoryRow,
      $$BackupHistoryTableFilterComposer,
      $$BackupHistoryTableOrderingComposer,
      $$BackupHistoryTableAnnotationComposer,
      $$BackupHistoryTableCreateCompanionBuilder,
      $$BackupHistoryTableUpdateCompanionBuilder,
      (BackupHistoryRow, BaseReferences<_$AppDatabase, $BackupHistoryTable, BackupHistoryRow>),
      BackupHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$DocumentVersionsTableCreateCompanionBuilder = DocumentVersionsCompanion Function({
  Value<int> id,
  required String documentId,
  required int version,
  required String storedPath,
  required String displayName,
  required int sizeBytes,
  Value<String?> contentHash,
  required DateTime createdAt,
  Value<String> note,
});
typedef $$DocumentVersionsTableUpdateCompanionBuilder = DocumentVersionsCompanion Function({
  Value<int> id,
  Value<String> documentId,
  Value<int> version,
  Value<String> storedPath,
  Value<String> displayName,
  Value<int> sizeBytes,
  Value<String?> contentHash,
  Value<DateTime> createdAt,
  Value<String> note,
});

final class $$DocumentVersionsTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentVersionsTable, DocumentVersionRow> {
  $$DocumentVersionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentsTable _documentIdTable(_$AppDatabase db) =>
      db.documents.createAlias('document_versions__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$DocumentsTableTableManager($_db, $_db.documents).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DocumentVersionsTableFilterComposer extends Composer<_$AppDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storedPath =>
      $composableBuilder(column: $table.storedPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentVersionsTableOrderingComposer extends Composer<_$AppDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storedPath =>
      $composableBuilder(column: $table.storedPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentVersionsTableAnnotationComposer extends Composer<_$AppDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get storedPath => $composableBuilder(column: $table.storedPath, builder: (column) => column);

  GeneratedColumn<String> get displayName =>
      $composableBuilder(column: $table.displayName, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get contentHash =>
      $composableBuilder(column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentVersionsTable,
          DocumentVersionRow,
          $$DocumentVersionsTableFilterComposer,
          $$DocumentVersionsTableOrderingComposer,
          $$DocumentVersionsTableAnnotationComposer,
          $$DocumentVersionsTableCreateCompanionBuilder,
          $$DocumentVersionsTableUpdateCompanionBuilder,
          (DocumentVersionRow, $$DocumentVersionsTableReferences),
          DocumentVersionRow,
          PrefetchHooks Function({bool documentId})
        > {
  $$DocumentVersionsTableTableManager(_$AppDatabase db, $DocumentVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DocumentVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DocumentVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DocumentVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> storedPath = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => DocumentVersionsCompanion(
                id: id,
                documentId: documentId,
                version: version,
                storedPath: storedPath,
                displayName: displayName,
                sizeBytes: sizeBytes,
                contentHash: contentHash,
                createdAt: createdAt,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String documentId,
                required int version,
                required String storedPath,
                required String displayName,
                required int sizeBytes,
                Value<String?> contentHash = const Value.absent(),
                required DateTime createdAt,
                Value<String> note = const Value.absent(),
              }) => DocumentVersionsCompanion.insert(
                id: id,
                documentId: documentId,
                version: version,
                storedPath: storedPath,
                displayName: displayName,
                sizeBytes: sizeBytes,
                contentHash: contentHash,
                createdAt: createdAt,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentVersionsTable, DocumentVersionRow>(table),
                  $$DocumentVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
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
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$DocumentVersionsTableReferences._documentIdTable(db),
                        referencedColumn: $$DocumentVersionsTableReferences._documentIdTable(db).id,
                      ) as T;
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

typedef $$DocumentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentVersionsTable,
      DocumentVersionRow,
      $$DocumentVersionsTableFilterComposer,
      $$DocumentVersionsTableOrderingComposer,
      $$DocumentVersionsTableAnnotationComposer,
      $$DocumentVersionsTableCreateCompanionBuilder,
      $$DocumentVersionsTableUpdateCompanionBuilder,
      (DocumentVersionRow, $$DocumentVersionsTableReferences),
      DocumentVersionRow,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$BrowserSessionTabsTableCreateCompanionBuilder = BrowserSessionTabsCompanion Function({
  required String id,
  required int position,
  required String url,
  Value<String> title,
  Value<bool> active,
  Value<int> rowid,
});
typedef $$BrowserSessionTabsTableUpdateCompanionBuilder = BrowserSessionTabsCompanion Function({
  Value<String> id,
  Value<int> position,
  Value<String> url,
  Value<String> title,
  Value<bool> active,
  Value<int> rowid,
});

class $$BrowserSessionTabsTableFilterComposer extends Composer<_$AppDatabase, $BrowserSessionTabsTable> {
  $$BrowserSessionTabsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => ColumnFilters(column));
}

class $$BrowserSessionTabsTableOrderingComposer extends Composer<_$AppDatabase, $BrowserSessionTabsTable> {
  $$BrowserSessionTabsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => ColumnOrderings(column));
}

class $$BrowserSessionTabsTableAnnotationComposer extends Composer<_$AppDatabase, $BrowserSessionTabsTable> {
  $$BrowserSessionTabsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get active => $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$BrowserSessionTabsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrowserSessionTabsTable,
          BrowserSessionTab,
          $$BrowserSessionTabsTableFilterComposer,
          $$BrowserSessionTabsTableOrderingComposer,
          $$BrowserSessionTabsTableAnnotationComposer,
          $$BrowserSessionTabsTableCreateCompanionBuilder,
          $$BrowserSessionTabsTableUpdateCompanionBuilder,
          (BrowserSessionTab, BaseReferences<_$AppDatabase, $BrowserSessionTabsTable, BrowserSessionTab>),
          BrowserSessionTab,
          PrefetchHooks Function()
        > {
  $$BrowserSessionTabsTableTableManager(_$AppDatabase db, $BrowserSessionTabsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BrowserSessionTabsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BrowserSessionTabsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BrowserSessionTabsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrowserSessionTabsCompanion(
                id: id,
                position: position,
                url: url,
                title: title,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int position,
                required String url,
                Value<String> title = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrowserSessionTabsCompanion.insert(
                id: id,
                position: position,
                url: url,
                title: title,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BrowserSessionTabsTable, BrowserSessionTab>(table),
                  BaseReferences<_$AppDatabase, $BrowserSessionTabsTable, BrowserSessionTab>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BrowserSessionTabsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrowserSessionTabsTable,
      BrowserSessionTab,
      $$BrowserSessionTabsTableFilterComposer,
      $$BrowserSessionTabsTableOrderingComposer,
      $$BrowserSessionTabsTableAnnotationComposer,
      $$BrowserSessionTabsTableCreateCompanionBuilder,
      $$BrowserSessionTabsTableUpdateCompanionBuilder,
      (BrowserSessionTab, BaseReferences<_$AppDatabase, $BrowserSessionTabsTable, BrowserSessionTab>),
      BrowserSessionTab,
      PrefetchHooks Function()
    >;
typedef $$BrowserBookmarksTableCreateCompanionBuilder = BrowserBookmarksCompanion Function({
  required String id,
  Value<String?> parentId,
  Value<String> root,
  Value<bool> isFolder,
  required String title,
  Value<String> url,
  Value<int> position,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$BrowserBookmarksTableUpdateCompanionBuilder = BrowserBookmarksCompanion Function({
  Value<String> id,
  Value<String?> parentId,
  Value<String> root,
  Value<bool> isFolder,
  Value<String> title,
  Value<String> url,
  Value<int> position,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$BrowserBookmarksTableReferences
    extends BaseReferences<_$AppDatabase, $BrowserBookmarksTable, BrowserBookmarkRow> {
  $$BrowserBookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BrowserBookmarksTable _parentIdTable(_$AppDatabase db) =>
      db.browserBookmarks.createAlias('browser_bookmarks__parent_id__browser_bookmarks__id');

  $$BrowserBookmarksTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$BrowserBookmarksTableTableManager(
      $_db,
      $_db.browserBookmarks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BrowserBookmarksTableFilterComposer extends Composer<_$AppDatabase, $BrowserBookmarksTable> {
  $$BrowserBookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get root => $composableBuilder(column: $table.root, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFolder =>
      $composableBuilder(column: $table.isFolder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BrowserBookmarksTableFilterComposer get parentId {
    final $$BrowserBookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.browserBookmarks,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BrowserBookmarksTableFilterComposer(
            $db: $db,
            $table: $db.browserBookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrowserBookmarksTableOrderingComposer extends Composer<_$AppDatabase, $BrowserBookmarksTable> {
  $$BrowserBookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get root =>
      $composableBuilder(column: $table.root, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFolder =>
      $composableBuilder(column: $table.isFolder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BrowserBookmarksTableOrderingComposer get parentId {
    final $$BrowserBookmarksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.browserBookmarks,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BrowserBookmarksTableOrderingComposer(
            $db: $db,
            $table: $db.browserBookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrowserBookmarksTableAnnotationComposer extends Composer<_$AppDatabase, $BrowserBookmarksTable> {
  $$BrowserBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get root => $composableBuilder(column: $table.root, builder: (column) => column);

  GeneratedColumn<bool> get isFolder => $composableBuilder(column: $table.isFolder, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BrowserBookmarksTableAnnotationComposer get parentId {
    final $$BrowserBookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.browserBookmarks,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BrowserBookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.browserBookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrowserBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrowserBookmarksTable,
          BrowserBookmarkRow,
          $$BrowserBookmarksTableFilterComposer,
          $$BrowserBookmarksTableOrderingComposer,
          $$BrowserBookmarksTableAnnotationComposer,
          $$BrowserBookmarksTableCreateCompanionBuilder,
          $$BrowserBookmarksTableUpdateCompanionBuilder,
          (BrowserBookmarkRow, $$BrowserBookmarksTableReferences),
          BrowserBookmarkRow,
          PrefetchHooks Function({bool parentId})
        > {
  $$BrowserBookmarksTableTableManager(_$AppDatabase db, $BrowserBookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BrowserBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BrowserBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BrowserBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> root = const Value.absent(),
                Value<bool> isFolder = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrowserBookmarksCompanion(
                id: id,
                parentId: parentId,
                root: root,
                isFolder: isFolder,
                title: title,
                url: url,
                position: position,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> parentId = const Value.absent(),
                Value<String> root = const Value.absent(),
                Value<bool> isFolder = const Value.absent(),
                required String title,
                Value<String> url = const Value.absent(),
                Value<int> position = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BrowserBookmarksCompanion.insert(
                id: id,
                parentId: parentId,
                root: root,
                isFolder: isFolder,
                title: title,
                url: url,
                position: position,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BrowserBookmarksTable, BrowserBookmarkRow>(table),
                  $$BrowserBookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({parentId = false}) {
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
                    if (parentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parentId,
                        referencedTable: $$BrowserBookmarksTableReferences._parentIdTable(db),
                        referencedColumn: $$BrowserBookmarksTableReferences._parentIdTable(db).id,
                      ) as T;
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

typedef $$BrowserBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrowserBookmarksTable,
      BrowserBookmarkRow,
      $$BrowserBookmarksTableFilterComposer,
      $$BrowserBookmarksTableOrderingComposer,
      $$BrowserBookmarksTableAnnotationComposer,
      $$BrowserBookmarksTableCreateCompanionBuilder,
      $$BrowserBookmarksTableUpdateCompanionBuilder,
      (BrowserBookmarkRow, $$BrowserBookmarksTableReferences),
      BrowserBookmarkRow,
      PrefetchHooks Function({bool parentId})
    >;
typedef $$BrowserHistoryTableCreateCompanionBuilder = BrowserHistoryCompanion Function({
  Value<int> id,
  required String url,
  Value<String> title,
  required DateTime visitedAt,
});
typedef $$BrowserHistoryTableUpdateCompanionBuilder = BrowserHistoryCompanion Function({
  Value<int> id,
  Value<String> url,
  Value<String> title,
  Value<DateTime> visitedAt,
});

class $$BrowserHistoryTableFilterComposer extends Composer<_$AppDatabase, $BrowserHistoryTable> {
  $$BrowserHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => ColumnFilters(column));
}

class $$BrowserHistoryTableOrderingComposer extends Composer<_$AppDatabase, $BrowserHistoryTable> {
  $$BrowserHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => ColumnOrderings(column));
}

class $$BrowserHistoryTableAnnotationComposer extends Composer<_$AppDatabase, $BrowserHistoryTable> {
  $$BrowserHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get visitedAt => $composableBuilder(column: $table.visitedAt, builder: (column) => column);
}

class $$BrowserHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrowserHistoryTable,
          BrowserHistoryRow,
          $$BrowserHistoryTableFilterComposer,
          $$BrowserHistoryTableOrderingComposer,
          $$BrowserHistoryTableAnnotationComposer,
          $$BrowserHistoryTableCreateCompanionBuilder,
          $$BrowserHistoryTableUpdateCompanionBuilder,
          (BrowserHistoryRow, BaseReferences<_$AppDatabase, $BrowserHistoryTable, BrowserHistoryRow>),
          BrowserHistoryRow,
          PrefetchHooks Function()
        > {
  $$BrowserHistoryTableTableManager(_$AppDatabase db, $BrowserHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BrowserHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BrowserHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BrowserHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> url = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> visitedAt = const Value.absent(),
          }) => BrowserHistoryCompanion(id: id, url: url, title: title, visitedAt: visitedAt),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String url,
            Value<String> title = const Value.absent(),
            required DateTime visitedAt,
          }) => BrowserHistoryCompanion.insert(id: id, url: url, title: title, visitedAt: visitedAt),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BrowserHistoryTable, BrowserHistoryRow>(table),
                  BaseReferences<_$AppDatabase, $BrowserHistoryTable, BrowserHistoryRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BrowserHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrowserHistoryTable,
      BrowserHistoryRow,
      $$BrowserHistoryTableFilterComposer,
      $$BrowserHistoryTableOrderingComposer,
      $$BrowserHistoryTableAnnotationComposer,
      $$BrowserHistoryTableCreateCompanionBuilder,
      $$BrowserHistoryTableUpdateCompanionBuilder,
      (BrowserHistoryRow, BaseReferences<_$AppDatabase, $BrowserHistoryTable, BrowserHistoryRow>),
      BrowserHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$BrowserDownloadsTableCreateCompanionBuilder = BrowserDownloadsCompanion Function({
  required String id,
  required String fileName,
  Value<String> url,
  Value<String?> savedPath,
  Value<int> sizeBytes,
  required String status,
  Value<String?> studio,
  Value<String?> documentId,
  Value<String?> error,
  required DateTime startedAt,
  Value<int> rowid,
});
typedef $$BrowserDownloadsTableUpdateCompanionBuilder = BrowserDownloadsCompanion Function({
  Value<String> id,
  Value<String> fileName,
  Value<String> url,
  Value<String?> savedPath,
  Value<int> sizeBytes,
  Value<String> status,
  Value<String?> studio,
  Value<String?> documentId,
  Value<String?> error,
  Value<DateTime> startedAt,
  Value<int> rowid,
});

class $$BrowserDownloadsTableFilterComposer extends Composer<_$AppDatabase, $BrowserDownloadsTable> {
  $$BrowserDownloadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get savedPath =>
      $composableBuilder(column: $table.savedPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get studio =>
      $composableBuilder(column: $table.studio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));
}

class $$BrowserDownloadsTableOrderingComposer extends Composer<_$AppDatabase, $BrowserDownloadsTable> {
  $$BrowserDownloadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get savedPath =>
      $composableBuilder(column: $table.savedPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get studio =>
      $composableBuilder(column: $table.studio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get documentId =>
      $composableBuilder(column: $table.documentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));
}

class $$BrowserDownloadsTableAnnotationComposer extends Composer<_$AppDatabase, $BrowserDownloadsTable> {
  $$BrowserDownloadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName => $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get savedPath => $composableBuilder(column: $table.savedPath, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes => $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get studio => $composableBuilder(column: $table.studio, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(column: $table.documentId, builder: (column) => column);

  GeneratedColumn<String> get error => $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);
}

class $$BrowserDownloadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrowserDownloadsTable,
          BrowserDownloadRow,
          $$BrowserDownloadsTableFilterComposer,
          $$BrowserDownloadsTableOrderingComposer,
          $$BrowserDownloadsTableAnnotationComposer,
          $$BrowserDownloadsTableCreateCompanionBuilder,
          $$BrowserDownloadsTableUpdateCompanionBuilder,
          (BrowserDownloadRow, BaseReferences<_$AppDatabase, $BrowserDownloadsTable, BrowserDownloadRow>),
          BrowserDownloadRow,
          PrefetchHooks Function()
        > {
  $$BrowserDownloadsTableTableManager(_$AppDatabase db, $BrowserDownloadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BrowserDownloadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BrowserDownloadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BrowserDownloadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String?> savedPath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> studio = const Value.absent(),
                Value<String?> documentId = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrowserDownloadsCompanion(
                id: id,
                fileName: fileName,
                url: url,
                savedPath: savedPath,
                sizeBytes: sizeBytes,
                status: status,
                studio: studio,
                documentId: documentId,
                error: error,
                startedAt: startedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fileName,
                Value<String> url = const Value.absent(),
                Value<String?> savedPath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required String status,
                Value<String?> studio = const Value.absent(),
                Value<String?> documentId = const Value.absent(),
                Value<String?> error = const Value.absent(),
                required DateTime startedAt,
                Value<int> rowid = const Value.absent(),
              }) => BrowserDownloadsCompanion.insert(
                id: id,
                fileName: fileName,
                url: url,
                savedPath: savedPath,
                sizeBytes: sizeBytes,
                status: status,
                studio: studio,
                documentId: documentId,
                error: error,
                startedAt: startedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BrowserDownloadsTable, BrowserDownloadRow>(table),
                  BaseReferences<_$AppDatabase, $BrowserDownloadsTable, BrowserDownloadRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BrowserDownloadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrowserDownloadsTable,
      BrowserDownloadRow,
      $$BrowserDownloadsTableFilterComposer,
      $$BrowserDownloadsTableOrderingComposer,
      $$BrowserDownloadsTableAnnotationComposer,
      $$BrowserDownloadsTableCreateCompanionBuilder,
      $$BrowserDownloadsTableUpdateCompanionBuilder,
      (BrowserDownloadRow, BaseReferences<_$AppDatabase, $BrowserDownloadsTable, BrowserDownloadRow>),
      BrowserDownloadRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CustomerRecordsTableTableManager get customerRecords =>
      $$CustomerRecordsTableTableManager(_db, _db.customerRecords);
  $$PortalsTableTableManager get portals => $$PortalsTableTableManager(_db, _db.portals);
  $$ServiceCatalogTableTableManager get serviceCatalog => $$ServiceCatalogTableTableManager(_db, _db.serviceCatalog);
  $$DocumentsTableTableManager get documents => $$DocumentsTableTableManager(_db, _db.documents);
  $$ImagePresetsTableTableManager get imagePresets => $$ImagePresetsTableTableManager(_db, _db.imagePresets);
  $$CardLayoutsTableTableManager get cardLayouts => $$CardLayoutsTableTableManager(_db, _db.cardLayouts);
  $$PrintCalibrationsTableTableManager get printCalibrations =>
      $$PrintCalibrationsTableTableManager(_db, _db.printCalibrations);
  $$FormTemplatesTableTableManager get formTemplates => $$FormTemplatesTableTableManager(_db, _db.formTemplates);
  $$CustomerApplicationsTableTableManager get customerApplications =>
      $$CustomerApplicationsTableTableManager(_db, _db.customerApplications);
  $$CustomerBillsTableTableManager get customerBills => $$CustomerBillsTableTableManager(_db, _db.customerBills);
  $$CustomerPaymentsTableTableManager get customerPayments =>
      $$CustomerPaymentsTableTableManager(_db, _db.customerPayments);
  $$CustomerNotesTableTableManager get customerNotes => $$CustomerNotesTableTableManager(_db, _db.customerNotes);
  $$CustomerFilesTableTableManager get customerFiles => $$CustomerFilesTableTableManager(_db, _db.customerFiles);
  $$CustomerEventsTableTableManager get customerEvents => $$CustomerEventsTableTableManager(_db, _db.customerEvents);
  $$AccessLogTableTableManager get accessLog => $$AccessLogTableTableManager(_db, _db.accessLog);
  $$CustomerRemindersTableTableManager get customerReminders =>
      $$CustomerRemindersTableTableManager(_db, _db.customerReminders);
  $$BillLinesTableTableManager get billLines => $$BillLinesTableTableManager(_db, _db.billLines);
  $$WalletAccountsTableTableManager get walletAccounts => $$WalletAccountsTableTableManager(_db, _db.walletAccounts);
  $$ExpensesTableTableManager get expenses => $$ExpensesTableTableManager(_db, _db.expenses);
  $$CashbookDaysTableTableManager get cashbookDays => $$CashbookDaysTableTableManager(_db, _db.cashbookDays);
  $$WalletEntriesTableTableManager get walletEntries => $$WalletEntriesTableTableManager(_db, _db.walletEntries);
  $$WalletChecksTableTableManager get walletChecks => $$WalletChecksTableTableManager(_db, _db.walletChecks);
  $$SnippetsTableTableManager get snippets => $$SnippetsTableTableManager(_db, _db.snippets);
  $$HindiWordsTableTableManager get hindiWords => $$HindiWordsTableTableManager(_db, _db.hindiWords);
  $$BackupHistoryTableTableManager get backupHistory => $$BackupHistoryTableTableManager(_db, _db.backupHistory);
  $$DocumentVersionsTableTableManager get documentVersions =>
      $$DocumentVersionsTableTableManager(_db, _db.documentVersions);
  $$BrowserSessionTabsTableTableManager get browserSessionTabs =>
      $$BrowserSessionTabsTableTableManager(_db, _db.browserSessionTabs);
  $$BrowserBookmarksTableTableManager get browserBookmarks =>
      $$BrowserBookmarksTableTableManager(_db, _db.browserBookmarks);
  $$BrowserHistoryTableTableManager get browserHistory => $$BrowserHistoryTableTableManager(_db, _db.browserHistory);
  $$BrowserDownloadsTableTableManager get browserDownloads =>
      $$BrowserDownloadsTableTableManager(_db, _db.browserDownloads);
}
