// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legacy_database.dart';

// ignore_for_file: type=lint
class $LegacyActiveMatchesTable extends LegacyActiveMatches
    with TableInfo<$LegacyActiveMatchesTable, LegacyActiveMatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegacyActiveMatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'active_match';
  @override
  VerificationContext validateIntegrity(
    Insertable<LegacyActiveMatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LegacyActiveMatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegacyActiveMatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LegacyActiveMatchesTable createAlias(String alias) {
    return $LegacyActiveMatchesTable(attachedDatabase, alias);
  }
}

class LegacyActiveMatchRow extends DataClass
    implements Insertable<LegacyActiveMatchRow> {
  final int id;
  final String payload;
  final String updatedAt;
  const LegacyActiveMatchRow({
    required this.id,
    required this.payload,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  LegacyActiveMatchesCompanion toCompanion(bool nullToAbsent) {
    return LegacyActiveMatchesCompanion(
      id: Value(id),
      payload: Value(payload),
      updatedAt: Value(updatedAt),
    );
  }

  factory LegacyActiveMatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegacyActiveMatchRow(
      id: serializer.fromJson<int>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  LegacyActiveMatchRow copyWith({
    int? id,
    String? payload,
    String? updatedAt,
  }) => LegacyActiveMatchRow(
    id: id ?? this.id,
    payload: payload ?? this.payload,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LegacyActiveMatchRow copyWithCompanion(LegacyActiveMatchesCompanion data) {
    return LegacyActiveMatchRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegacyActiveMatchRow(')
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
      (other is LegacyActiveMatchRow &&
          other.id == this.id &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt);
}

class LegacyActiveMatchesCompanion
    extends UpdateCompanion<LegacyActiveMatchRow> {
  final Value<int> id;
  final Value<String> payload;
  final Value<String> updatedAt;
  const LegacyActiveMatchesCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LegacyActiveMatchesCompanion.insert({
    this.id = const Value.absent(),
    required String payload,
    required String updatedAt,
  }) : payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<LegacyActiveMatchRow> custom({
    Expression<int>? id,
    Expression<String>? payload,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LegacyActiveMatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? payload,
    Value<String>? updatedAt,
  }) {
    return LegacyActiveMatchesCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegacyActiveMatchesCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$LegacyDatabase extends GeneratedDatabase {
  _$LegacyDatabase(QueryExecutor e) : super(e);
  $LegacyDatabaseManager get managers => $LegacyDatabaseManager(this);
  late final $LegacyActiveMatchesTable legacyActiveMatches =
      $LegacyActiveMatchesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [legacyActiveMatches];
}

typedef $$LegacyActiveMatchesTableCreateCompanionBuilder =
    LegacyActiveMatchesCompanion Function({
      Value<int> id,
      required String payload,
      required String updatedAt,
    });
typedef $$LegacyActiveMatchesTableUpdateCompanionBuilder =
    LegacyActiveMatchesCompanion Function({
      Value<int> id,
      Value<String> payload,
      Value<String> updatedAt,
    });

class $$LegacyActiveMatchesTableFilterComposer
    extends Composer<_$LegacyDatabase, $LegacyActiveMatchesTable> {
  $$LegacyActiveMatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LegacyActiveMatchesTableOrderingComposer
    extends Composer<_$LegacyDatabase, $LegacyActiveMatchesTable> {
  $$LegacyActiveMatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LegacyActiveMatchesTableAnnotationComposer
    extends Composer<_$LegacyDatabase, $LegacyActiveMatchesTable> {
  $$LegacyActiveMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LegacyActiveMatchesTableTableManager
    extends
        RootTableManager<
          _$LegacyDatabase,
          $LegacyActiveMatchesTable,
          LegacyActiveMatchRow,
          $$LegacyActiveMatchesTableFilterComposer,
          $$LegacyActiveMatchesTableOrderingComposer,
          $$LegacyActiveMatchesTableAnnotationComposer,
          $$LegacyActiveMatchesTableCreateCompanionBuilder,
          $$LegacyActiveMatchesTableUpdateCompanionBuilder,
          (
            LegacyActiveMatchRow,
            BaseReferences<
              _$LegacyDatabase,
              $LegacyActiveMatchesTable,
              LegacyActiveMatchRow
            >,
          ),
          LegacyActiveMatchRow,
          PrefetchHooks Function()
        > {
  $$LegacyActiveMatchesTableTableManager(
    _$LegacyDatabase db,
    $LegacyActiveMatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegacyActiveMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LegacyActiveMatchesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LegacyActiveMatchesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => LegacyActiveMatchesCompanion(
                id: id,
                payload: payload,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String payload,
                required String updatedAt,
              }) => LegacyActiveMatchesCompanion.insert(
                id: id,
                payload: payload,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LegacyActiveMatchesTable, LegacyActiveMatchRow>(
                    table,
                  ),
                  BaseReferences<
                    _$LegacyDatabase,
                    $LegacyActiveMatchesTable,
                    LegacyActiveMatchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LegacyActiveMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$LegacyDatabase,
      $LegacyActiveMatchesTable,
      LegacyActiveMatchRow,
      $$LegacyActiveMatchesTableFilterComposer,
      $$LegacyActiveMatchesTableOrderingComposer,
      $$LegacyActiveMatchesTableAnnotationComposer,
      $$LegacyActiveMatchesTableCreateCompanionBuilder,
      $$LegacyActiveMatchesTableUpdateCompanionBuilder,
      (
        LegacyActiveMatchRow,
        BaseReferences<
          _$LegacyDatabase,
          $LegacyActiveMatchesTable,
          LegacyActiveMatchRow
        >,
      ),
      LegacyActiveMatchRow,
      PrefetchHooks Function()
    >;

class $LegacyDatabaseManager {
  final _$LegacyDatabase _db;
  $LegacyDatabaseManager(this._db);
  $$LegacyActiveMatchesTableTableManager get legacyActiveMatches =>
      $$LegacyActiveMatchesTableTableManager(_db, _db.legacyActiveMatches);
}
