// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TeamsTable extends Teams with TableInfo<$TeamsTable, DbTeam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _currentNameMeta = const VerificationMeta(
    'currentName',
  );
  @override
  late final GeneratedColumn<String> currentName = GeneratedColumn<String>(
    'current_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentName,
    createdAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teams';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbTeam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_name')) {
      context.handle(
        _currentNameMeta,
        currentName.isAcceptableOrUnknown(
          data['current_name']!,
          _currentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbTeam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbTeam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $TeamsTable createAlias(String alias) {
    return $TeamsTable(attachedDatabase, alias);
  }
}

class DbTeam extends DataClass implements Insertable<DbTeam> {
  final int id;
  final String currentName;
  final int createdAt;
  final int? archivedAt;
  const DbTeam({
    required this.id,
    required this.currentName,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_name'] = Variable<String>(currentName);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  TeamsCompanion toCompanion(bool nullToAbsent) {
    return TeamsCompanion(
      id: Value(id),
      currentName: Value(currentName),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory DbTeam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbTeam(
      id: serializer.fromJson<int>(json['id']),
      currentName: serializer.fromJson<String>(json['currentName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentName': serializer.toJson<String>(currentName),
      'createdAt': serializer.toJson<int>(createdAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
    };
  }

  DbTeam copyWith({
    int? id,
    String? currentName,
    int? createdAt,
    Value<int?> archivedAt = const Value.absent(),
  }) => DbTeam(
    id: id ?? this.id,
    currentName: currentName ?? this.currentName,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  DbTeam copyWithCompanion(TeamsCompanion data) {
    return DbTeam(
      id: data.id.present ? data.id.value : this.id,
      currentName: data.currentName.present
          ? data.currentName.value
          : this.currentName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbTeam(')
          ..write('id: $id, ')
          ..write('currentName: $currentName, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, currentName, createdAt, archivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbTeam &&
          other.id == this.id &&
          other.currentName == this.currentName &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class TeamsCompanion extends UpdateCompanion<DbTeam> {
  final Value<int> id;
  final Value<String> currentName;
  final Value<int> createdAt;
  final Value<int?> archivedAt;
  const TeamsCompanion({
    this.id = const Value.absent(),
    this.currentName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
  });
  TeamsCompanion.insert({
    this.id = const Value.absent(),
    required String currentName,
    required int createdAt,
    this.archivedAt = const Value.absent(),
  }) : currentName = Value(currentName),
       createdAt = Value(createdAt);
  static Insertable<DbTeam> custom({
    Expression<int>? id,
    Expression<String>? currentName,
    Expression<int>? createdAt,
    Expression<int>? archivedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentName != null) 'current_name': currentName,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
    });
  }

  TeamsCompanion copyWith({
    Value<int>? id,
    Value<String>? currentName,
    Value<int>? createdAt,
    Value<int?>? archivedAt,
  }) {
    return TeamsCompanion(
      id: id ?? this.id,
      currentName: currentName ?? this.currentName,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentName.present) {
      map['current_name'] = Variable<String>(currentName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeamsCompanion(')
          ..write('id: $id, ')
          ..write('currentName: $currentName, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players with TableInfo<$PlayersTable, DbPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _currentNameMeta = const VerificationMeta(
    'currentName',
  );
  @override
  late final GeneratedColumn<String> currentName = GeneratedColumn<String>(
    'current_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentName,
    createdAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('current_name')) {
      context.handle(
        _currentNameMeta,
        currentName.isAcceptableOrUnknown(
          data['current_name']!,
          _currentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      currentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class DbPlayer extends DataClass implements Insertable<DbPlayer> {
  final int id;
  final String currentName;
  final int createdAt;
  final int? archivedAt;
  const DbPlayer({
    required this.id,
    required this.currentName,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['current_name'] = Variable<String>(currentName);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      currentName: Value(currentName),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory DbPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbPlayer(
      id: serializer.fromJson<int>(json['id']),
      currentName: serializer.fromJson<String>(json['currentName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'currentName': serializer.toJson<String>(currentName),
      'createdAt': serializer.toJson<int>(createdAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
    };
  }

  DbPlayer copyWith({
    int? id,
    String? currentName,
    int? createdAt,
    Value<int?> archivedAt = const Value.absent(),
  }) => DbPlayer(
    id: id ?? this.id,
    currentName: currentName ?? this.currentName,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  DbPlayer copyWithCompanion(PlayersCompanion data) {
    return DbPlayer(
      id: data.id.present ? data.id.value : this.id,
      currentName: data.currentName.present
          ? data.currentName.value
          : this.currentName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbPlayer(')
          ..write('id: $id, ')
          ..write('currentName: $currentName, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, currentName, createdAt, archivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbPlayer &&
          other.id == this.id &&
          other.currentName == this.currentName &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class PlayersCompanion extends UpdateCompanion<DbPlayer> {
  final Value<int> id;
  final Value<String> currentName;
  final Value<int> createdAt;
  final Value<int?> archivedAt;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.currentName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String currentName,
    required int createdAt,
    this.archivedAt = const Value.absent(),
  }) : currentName = Value(currentName),
       createdAt = Value(createdAt);
  static Insertable<DbPlayer> custom({
    Expression<int>? id,
    Expression<String>? currentName,
    Expression<int>? createdAt,
    Expression<int>? archivedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentName != null) 'current_name': currentName,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
    });
  }

  PlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? currentName,
    Value<int>? createdAt,
    Value<int?>? archivedAt,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      currentName: currentName ?? this.currentName,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (currentName.present) {
      map['current_name'] = Variable<String>(currentName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('currentName: $currentName, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }
}

class $TeamPlayersTable extends TeamPlayers
    with TableInfo<$TeamPlayersTable, DbTeamPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeamPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<int> teamId = GeneratedColumn<int>(
    'team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES teams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jerseyNumberMeta = const VerificationMeta(
    'jerseyNumber',
  );
  @override
  late final GeneratedColumn<int> jerseyNumber = GeneratedColumn<int>(
    'jersey_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    teamId,
    playerId,
    jerseyNumber,
    role,
    isActive,
    joinedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'team_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbTeamPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('team_id')) {
      context.handle(
        _teamIdMeta,
        teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta),
      );
    } else if (isInserting) {
      context.missing(_teamIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('jersey_number')) {
      context.handle(
        _jerseyNumberMeta,
        jerseyNumber.isAcceptableOrUnknown(
          data['jersey_number']!,
          _jerseyNumberMeta,
        ),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {teamId, playerId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {teamId, jerseyNumber},
  ];
  @override
  DbTeamPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbTeamPlayer(
      teamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      jerseyNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jersey_number'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}joined_at'],
      )!,
    );
  }

  @override
  $TeamPlayersTable createAlias(String alias) {
    return $TeamPlayersTable(attachedDatabase, alias);
  }
}

class DbTeamPlayer extends DataClass implements Insertable<DbTeamPlayer> {
  final int teamId;
  final int playerId;
  final int? jerseyNumber;
  final String? role;
  final bool isActive;
  final int joinedAt;
  const DbTeamPlayer({
    required this.teamId,
    required this.playerId,
    this.jerseyNumber,
    this.role,
    required this.isActive,
    required this.joinedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['team_id'] = Variable<int>(teamId);
    map['player_id'] = Variable<int>(playerId);
    if (!nullToAbsent || jerseyNumber != null) {
      map['jersey_number'] = Variable<int>(jerseyNumber);
    }
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['joined_at'] = Variable<int>(joinedAt);
    return map;
  }

  TeamPlayersCompanion toCompanion(bool nullToAbsent) {
    return TeamPlayersCompanion(
      teamId: Value(teamId),
      playerId: Value(playerId),
      jerseyNumber: jerseyNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(jerseyNumber),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      isActive: Value(isActive),
      joinedAt: Value(joinedAt),
    );
  }

  factory DbTeamPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbTeamPlayer(
      teamId: serializer.fromJson<int>(json['teamId']),
      playerId: serializer.fromJson<int>(json['playerId']),
      jerseyNumber: serializer.fromJson<int?>(json['jerseyNumber']),
      role: serializer.fromJson<String?>(json['role']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      joinedAt: serializer.fromJson<int>(json['joinedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'teamId': serializer.toJson<int>(teamId),
      'playerId': serializer.toJson<int>(playerId),
      'jerseyNumber': serializer.toJson<int?>(jerseyNumber),
      'role': serializer.toJson<String?>(role),
      'isActive': serializer.toJson<bool>(isActive),
      'joinedAt': serializer.toJson<int>(joinedAt),
    };
  }

  DbTeamPlayer copyWith({
    int? teamId,
    int? playerId,
    Value<int?> jerseyNumber = const Value.absent(),
    Value<String?> role = const Value.absent(),
    bool? isActive,
    int? joinedAt,
  }) => DbTeamPlayer(
    teamId: teamId ?? this.teamId,
    playerId: playerId ?? this.playerId,
    jerseyNumber: jerseyNumber.present ? jerseyNumber.value : this.jerseyNumber,
    role: role.present ? role.value : this.role,
    isActive: isActive ?? this.isActive,
    joinedAt: joinedAt ?? this.joinedAt,
  );
  DbTeamPlayer copyWithCompanion(TeamPlayersCompanion data) {
    return DbTeamPlayer(
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      jerseyNumber: data.jerseyNumber.present
          ? data.jerseyNumber.value
          : this.jerseyNumber,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbTeamPlayer(')
          ..write('teamId: $teamId, ')
          ..write('playerId: $playerId, ')
          ..write('jerseyNumber: $jerseyNumber, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('joinedAt: $joinedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(teamId, playerId, jerseyNumber, role, isActive, joinedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbTeamPlayer &&
          other.teamId == this.teamId &&
          other.playerId == this.playerId &&
          other.jerseyNumber == this.jerseyNumber &&
          other.role == this.role &&
          other.isActive == this.isActive &&
          other.joinedAt == this.joinedAt);
}

class TeamPlayersCompanion extends UpdateCompanion<DbTeamPlayer> {
  final Value<int> teamId;
  final Value<int> playerId;
  final Value<int?> jerseyNumber;
  final Value<String?> role;
  final Value<bool> isActive;
  final Value<int> joinedAt;
  final Value<int> rowid;
  const TeamPlayersCompanion({
    this.teamId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.jerseyNumber = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeamPlayersCompanion.insert({
    required int teamId,
    required int playerId,
    this.jerseyNumber = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    required int joinedAt,
    this.rowid = const Value.absent(),
  }) : teamId = Value(teamId),
       playerId = Value(playerId),
       joinedAt = Value(joinedAt);
  static Insertable<DbTeamPlayer> custom({
    Expression<int>? teamId,
    Expression<int>? playerId,
    Expression<int>? jerseyNumber,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<int>? joinedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (teamId != null) 'team_id': teamId,
      if (playerId != null) 'player_id': playerId,
      if (jerseyNumber != null) 'jersey_number': jerseyNumber,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeamPlayersCompanion copyWith({
    Value<int>? teamId,
    Value<int>? playerId,
    Value<int?>? jerseyNumber,
    Value<String?>? role,
    Value<bool>? isActive,
    Value<int>? joinedAt,
    Value<int>? rowid,
  }) {
    return TeamPlayersCompanion(
      teamId: teamId ?? this.teamId,
      playerId: playerId ?? this.playerId,
      jerseyNumber: jerseyNumber ?? this.jerseyNumber,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      joinedAt: joinedAt ?? this.joinedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (teamId.present) {
      map['team_id'] = Variable<int>(teamId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (jerseyNumber.present) {
      map['jersey_number'] = Variable<int>(jerseyNumber.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeamPlayersCompanion(')
          ..write('teamId: $teamId, ')
          ..write('playerId: $playerId, ')
          ..write('jerseyNumber: $jerseyNumber, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, DbMatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _regularSetPointsMeta = const VerificationMeta(
    'regularSetPoints',
  );
  @override
  late final GeneratedColumn<int> regularSetPoints = GeneratedColumn<int>(
    'regular_set_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(25),
  );
  static const VerificationMeta _decidingSetPointsMeta = const VerificationMeta(
    'decidingSetPoints',
  );
  @override
  late final GeneratedColumn<int> decidingSetPoints = GeneratedColumn<int>(
    'deciding_set_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  static const VerificationMeta _winByTwoMeta = const VerificationMeta(
    'winByTwo',
  );
  @override
  late final GeneratedColumn<bool> winByTwo = GeneratedColumn<bool>(
    'win_by_two',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("win_by_two" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _matchWinsRequiredMeta = const VerificationMeta(
    'matchWinsRequired',
  );
  @override
  late final GeneratedColumn<int> matchWinsRequired = GeneratedColumn<int>(
    'match_wins_required',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _maxExtraPointsMeta = const VerificationMeta(
    'maxExtraPoints',
  );
  @override
  late final GeneratedColumn<int> maxExtraPoints = GeneratedColumn<int>(
    'max_extra_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxPlayerChangesMeta = const VerificationMeta(
    'maxPlayerChanges',
  );
  @override
  late final GeneratedColumn<int> maxPlayerChanges = GeneratedColumn<int>(
    'max_player_changes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6),
  );
  static const VerificationMeta _maxTimeoutsPerSetMeta = const VerificationMeta(
    'maxTimeoutsPerSet',
  );
  @override
  late final GeneratedColumn<int> maxTimeoutsPerSet = GeneratedColumn<int>(
    'max_timeouts_per_set',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _timeoutSecondsMeta = const VerificationMeta(
    'timeoutSeconds',
  );
  @override
  late final GeneratedColumn<int> timeoutSeconds = GeneratedColumn<int>(
    'timeout_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _matchSetCountMeta = const VerificationMeta(
    'matchSetCount',
  );
  @override
  late final GeneratedColumn<int> matchSetCount = GeneratedColumn<int>(
    'match_set_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _initialKayaSetsMeta = const VerificationMeta(
    'initialKayaSets',
  );
  @override
  late final GeneratedColumn<int> initialKayaSets = GeneratedColumn<int>(
    'initial_kaya_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _initialRivalSetsMeta = const VerificationMeta(
    'initialRivalSets',
  );
  @override
  late final GeneratedColumn<int> initialRivalSets = GeneratedColumn<int>(
    'initial_rival_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    status,
    createdAt,
    startedAt,
    completedAt,
    archivedAt,
    regularSetPoints,
    decidingSetPoints,
    winByTwo,
    matchWinsRequired,
    maxExtraPoints,
    maxPlayerChanges,
    maxTimeoutsPerSet,
    timeoutSeconds,
    matchSetCount,
    initialKayaSets,
    initialRivalSets,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('regular_set_points')) {
      context.handle(
        _regularSetPointsMeta,
        regularSetPoints.isAcceptableOrUnknown(
          data['regular_set_points']!,
          _regularSetPointsMeta,
        ),
      );
    }
    if (data.containsKey('deciding_set_points')) {
      context.handle(
        _decidingSetPointsMeta,
        decidingSetPoints.isAcceptableOrUnknown(
          data['deciding_set_points']!,
          _decidingSetPointsMeta,
        ),
      );
    }
    if (data.containsKey('win_by_two')) {
      context.handle(
        _winByTwoMeta,
        winByTwo.isAcceptableOrUnknown(data['win_by_two']!, _winByTwoMeta),
      );
    }
    if (data.containsKey('match_wins_required')) {
      context.handle(
        _matchWinsRequiredMeta,
        matchWinsRequired.isAcceptableOrUnknown(
          data['match_wins_required']!,
          _matchWinsRequiredMeta,
        ),
      );
    }
    if (data.containsKey('max_extra_points')) {
      context.handle(
        _maxExtraPointsMeta,
        maxExtraPoints.isAcceptableOrUnknown(
          data['max_extra_points']!,
          _maxExtraPointsMeta,
        ),
      );
    }
    if (data.containsKey('max_player_changes')) {
      context.handle(
        _maxPlayerChangesMeta,
        maxPlayerChanges.isAcceptableOrUnknown(
          data['max_player_changes']!,
          _maxPlayerChangesMeta,
        ),
      );
    }
    if (data.containsKey('max_timeouts_per_set')) {
      context.handle(
        _maxTimeoutsPerSetMeta,
        maxTimeoutsPerSet.isAcceptableOrUnknown(
          data['max_timeouts_per_set']!,
          _maxTimeoutsPerSetMeta,
        ),
      );
    }
    if (data.containsKey('timeout_seconds')) {
      context.handle(
        _timeoutSecondsMeta,
        timeoutSeconds.isAcceptableOrUnknown(
          data['timeout_seconds']!,
          _timeoutSecondsMeta,
        ),
      );
    }
    if (data.containsKey('match_set_count')) {
      context.handle(
        _matchSetCountMeta,
        matchSetCount.isAcceptableOrUnknown(
          data['match_set_count']!,
          _matchSetCountMeta,
        ),
      );
    }
    if (data.containsKey('initial_kaya_sets')) {
      context.handle(
        _initialKayaSetsMeta,
        initialKayaSets.isAcceptableOrUnknown(
          data['initial_kaya_sets']!,
          _initialKayaSetsMeta,
        ),
      );
    }
    if (data.containsKey('initial_rival_sets')) {
      context.handle(
        _initialRivalSetsMeta,
        initialRivalSets.isAcceptableOrUnknown(
          data['initial_rival_sets']!,
          _initialRivalSetsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbMatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
      regularSetPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}regular_set_points'],
      )!,
      decidingSetPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deciding_set_points'],
      )!,
      winByTwo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}win_by_two'],
      )!,
      matchWinsRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_wins_required'],
      )!,
      maxExtraPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_extra_points'],
      ),
      maxPlayerChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_player_changes'],
      )!,
      maxTimeoutsPerSet: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_timeouts_per_set'],
      )!,
      timeoutSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timeout_seconds'],
      )!,
      matchSetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_set_count'],
      )!,
      initialKayaSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_kaya_sets'],
      )!,
      initialRivalSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_rival_sets'],
      )!,
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class DbMatch extends DataClass implements Insertable<DbMatch> {
  final int id;
  final String name;
  final String status;
  final int createdAt;
  final int? startedAt;
  final int? completedAt;
  final int? archivedAt;
  final int regularSetPoints;
  final int decidingSetPoints;
  final bool winByTwo;
  final int matchWinsRequired;
  final int? maxExtraPoints;
  final int maxPlayerChanges;
  final int maxTimeoutsPerSet;
  final int timeoutSeconds;
  final int matchSetCount;
  final int initialKayaSets;
  final int initialRivalSets;
  const DbMatch({
    required this.id,
    required this.name,
    required this.status,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.archivedAt,
    required this.regularSetPoints,
    required this.decidingSetPoints,
    required this.winByTwo,
    required this.matchWinsRequired,
    this.maxExtraPoints,
    required this.maxPlayerChanges,
    required this.maxTimeoutsPerSet,
    required this.timeoutSeconds,
    required this.matchSetCount,
    required this.initialKayaSets,
    required this.initialRivalSets,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    map['regular_set_points'] = Variable<int>(regularSetPoints);
    map['deciding_set_points'] = Variable<int>(decidingSetPoints);
    map['win_by_two'] = Variable<bool>(winByTwo);
    map['match_wins_required'] = Variable<int>(matchWinsRequired);
    if (!nullToAbsent || maxExtraPoints != null) {
      map['max_extra_points'] = Variable<int>(maxExtraPoints);
    }
    map['max_player_changes'] = Variable<int>(maxPlayerChanges);
    map['max_timeouts_per_set'] = Variable<int>(maxTimeoutsPerSet);
    map['timeout_seconds'] = Variable<int>(timeoutSeconds);
    map['match_set_count'] = Variable<int>(matchSetCount);
    map['initial_kaya_sets'] = Variable<int>(initialKayaSets);
    map['initial_rival_sets'] = Variable<int>(initialRivalSets);
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      name: Value(name),
      status: Value(status),
      createdAt: Value(createdAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      regularSetPoints: Value(regularSetPoints),
      decidingSetPoints: Value(decidingSetPoints),
      winByTwo: Value(winByTwo),
      matchWinsRequired: Value(matchWinsRequired),
      maxExtraPoints: maxExtraPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(maxExtraPoints),
      maxPlayerChanges: Value(maxPlayerChanges),
      maxTimeoutsPerSet: Value(maxTimeoutsPerSet),
      timeoutSeconds: Value(timeoutSeconds),
      matchSetCount: Value(matchSetCount),
      initialKayaSets: Value(initialKayaSets),
      initialRivalSets: Value(initialRivalSets),
    );
  }

  factory DbMatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatch(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      startedAt: serializer.fromJson<int?>(json['startedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
      regularSetPoints: serializer.fromJson<int>(json['regularSetPoints']),
      decidingSetPoints: serializer.fromJson<int>(json['decidingSetPoints']),
      winByTwo: serializer.fromJson<bool>(json['winByTwo']),
      matchWinsRequired: serializer.fromJson<int>(json['matchWinsRequired']),
      maxExtraPoints: serializer.fromJson<int?>(json['maxExtraPoints']),
      maxPlayerChanges: serializer.fromJson<int>(json['maxPlayerChanges']),
      maxTimeoutsPerSet: serializer.fromJson<int>(json['maxTimeoutsPerSet']),
      timeoutSeconds: serializer.fromJson<int>(json['timeoutSeconds']),
      matchSetCount: serializer.fromJson<int>(json['matchSetCount']),
      initialKayaSets: serializer.fromJson<int>(json['initialKayaSets']),
      initialRivalSets: serializer.fromJson<int>(json['initialRivalSets']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<int>(createdAt),
      'startedAt': serializer.toJson<int?>(startedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
      'regularSetPoints': serializer.toJson<int>(regularSetPoints),
      'decidingSetPoints': serializer.toJson<int>(decidingSetPoints),
      'winByTwo': serializer.toJson<bool>(winByTwo),
      'matchWinsRequired': serializer.toJson<int>(matchWinsRequired),
      'maxExtraPoints': serializer.toJson<int?>(maxExtraPoints),
      'maxPlayerChanges': serializer.toJson<int>(maxPlayerChanges),
      'maxTimeoutsPerSet': serializer.toJson<int>(maxTimeoutsPerSet),
      'timeoutSeconds': serializer.toJson<int>(timeoutSeconds),
      'matchSetCount': serializer.toJson<int>(matchSetCount),
      'initialKayaSets': serializer.toJson<int>(initialKayaSets),
      'initialRivalSets': serializer.toJson<int>(initialRivalSets),
    };
  }

  DbMatch copyWith({
    int? id,
    String? name,
    String? status,
    int? createdAt,
    Value<int?> startedAt = const Value.absent(),
    Value<int?> completedAt = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
    int? regularSetPoints,
    int? decidingSetPoints,
    bool? winByTwo,
    int? matchWinsRequired,
    Value<int?> maxExtraPoints = const Value.absent(),
    int? maxPlayerChanges,
    int? maxTimeoutsPerSet,
    int? timeoutSeconds,
    int? matchSetCount,
    int? initialKayaSets,
    int? initialRivalSets,
  }) => DbMatch(
    id: id ?? this.id,
    name: name ?? this.name,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    regularSetPoints: regularSetPoints ?? this.regularSetPoints,
    decidingSetPoints: decidingSetPoints ?? this.decidingSetPoints,
    winByTwo: winByTwo ?? this.winByTwo,
    matchWinsRequired: matchWinsRequired ?? this.matchWinsRequired,
    maxExtraPoints: maxExtraPoints.present
        ? maxExtraPoints.value
        : this.maxExtraPoints,
    maxPlayerChanges: maxPlayerChanges ?? this.maxPlayerChanges,
    maxTimeoutsPerSet: maxTimeoutsPerSet ?? this.maxTimeoutsPerSet,
    timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
    matchSetCount: matchSetCount ?? this.matchSetCount,
    initialKayaSets: initialKayaSets ?? this.initialKayaSets,
    initialRivalSets: initialRivalSets ?? this.initialRivalSets,
  );
  DbMatch copyWithCompanion(MatchesCompanion data) {
    return DbMatch(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      regularSetPoints: data.regularSetPoints.present
          ? data.regularSetPoints.value
          : this.regularSetPoints,
      decidingSetPoints: data.decidingSetPoints.present
          ? data.decidingSetPoints.value
          : this.decidingSetPoints,
      winByTwo: data.winByTwo.present ? data.winByTwo.value : this.winByTwo,
      matchWinsRequired: data.matchWinsRequired.present
          ? data.matchWinsRequired.value
          : this.matchWinsRequired,
      maxExtraPoints: data.maxExtraPoints.present
          ? data.maxExtraPoints.value
          : this.maxExtraPoints,
      maxPlayerChanges: data.maxPlayerChanges.present
          ? data.maxPlayerChanges.value
          : this.maxPlayerChanges,
      maxTimeoutsPerSet: data.maxTimeoutsPerSet.present
          ? data.maxTimeoutsPerSet.value
          : this.maxTimeoutsPerSet,
      timeoutSeconds: data.timeoutSeconds.present
          ? data.timeoutSeconds.value
          : this.timeoutSeconds,
      matchSetCount: data.matchSetCount.present
          ? data.matchSetCount.value
          : this.matchSetCount,
      initialKayaSets: data.initialKayaSets.present
          ? data.initialKayaSets.value
          : this.initialKayaSets,
      initialRivalSets: data.initialRivalSets.present
          ? data.initialRivalSets.value
          : this.initialRivalSets,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatch(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('regularSetPoints: $regularSetPoints, ')
          ..write('decidingSetPoints: $decidingSetPoints, ')
          ..write('winByTwo: $winByTwo, ')
          ..write('matchWinsRequired: $matchWinsRequired, ')
          ..write('maxExtraPoints: $maxExtraPoints, ')
          ..write('maxPlayerChanges: $maxPlayerChanges, ')
          ..write('maxTimeoutsPerSet: $maxTimeoutsPerSet, ')
          ..write('timeoutSeconds: $timeoutSeconds, ')
          ..write('matchSetCount: $matchSetCount, ')
          ..write('initialKayaSets: $initialKayaSets, ')
          ..write('initialRivalSets: $initialRivalSets')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    status,
    createdAt,
    startedAt,
    completedAt,
    archivedAt,
    regularSetPoints,
    decidingSetPoints,
    winByTwo,
    matchWinsRequired,
    maxExtraPoints,
    maxPlayerChanges,
    maxTimeoutsPerSet,
    timeoutSeconds,
    matchSetCount,
    initialKayaSets,
    initialRivalSets,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatch &&
          other.id == this.id &&
          other.name == this.name &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.archivedAt == this.archivedAt &&
          other.regularSetPoints == this.regularSetPoints &&
          other.decidingSetPoints == this.decidingSetPoints &&
          other.winByTwo == this.winByTwo &&
          other.matchWinsRequired == this.matchWinsRequired &&
          other.maxExtraPoints == this.maxExtraPoints &&
          other.maxPlayerChanges == this.maxPlayerChanges &&
          other.maxTimeoutsPerSet == this.maxTimeoutsPerSet &&
          other.timeoutSeconds == this.timeoutSeconds &&
          other.matchSetCount == this.matchSetCount &&
          other.initialKayaSets == this.initialKayaSets &&
          other.initialRivalSets == this.initialRivalSets);
}

class MatchesCompanion extends UpdateCompanion<DbMatch> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int?> startedAt;
  final Value<int?> completedAt;
  final Value<int?> archivedAt;
  final Value<int> regularSetPoints;
  final Value<int> decidingSetPoints;
  final Value<bool> winByTwo;
  final Value<int> matchWinsRequired;
  final Value<int?> maxExtraPoints;
  final Value<int> maxPlayerChanges;
  final Value<int> maxTimeoutsPerSet;
  final Value<int> timeoutSeconds;
  final Value<int> matchSetCount;
  final Value<int> initialKayaSets;
  final Value<int> initialRivalSets;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.regularSetPoints = const Value.absent(),
    this.decidingSetPoints = const Value.absent(),
    this.winByTwo = const Value.absent(),
    this.matchWinsRequired = const Value.absent(),
    this.maxExtraPoints = const Value.absent(),
    this.maxPlayerChanges = const Value.absent(),
    this.maxTimeoutsPerSet = const Value.absent(),
    this.timeoutSeconds = const Value.absent(),
    this.matchSetCount = const Value.absent(),
    this.initialKayaSets = const Value.absent(),
    this.initialRivalSets = const Value.absent(),
  });
  MatchesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String status,
    required int createdAt,
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.regularSetPoints = const Value.absent(),
    this.decidingSetPoints = const Value.absent(),
    this.winByTwo = const Value.absent(),
    this.matchWinsRequired = const Value.absent(),
    this.maxExtraPoints = const Value.absent(),
    this.maxPlayerChanges = const Value.absent(),
    this.maxTimeoutsPerSet = const Value.absent(),
    this.timeoutSeconds = const Value.absent(),
    this.matchSetCount = const Value.absent(),
    this.initialKayaSets = const Value.absent(),
    this.initialRivalSets = const Value.absent(),
  }) : name = Value(name),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<DbMatch> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? startedAt,
    Expression<int>? completedAt,
    Expression<int>? archivedAt,
    Expression<int>? regularSetPoints,
    Expression<int>? decidingSetPoints,
    Expression<bool>? winByTwo,
    Expression<int>? matchWinsRequired,
    Expression<int>? maxExtraPoints,
    Expression<int>? maxPlayerChanges,
    Expression<int>? maxTimeoutsPerSet,
    Expression<int>? timeoutSeconds,
    Expression<int>? matchSetCount,
    Expression<int>? initialKayaSets,
    Expression<int>? initialRivalSets,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (regularSetPoints != null) 'regular_set_points': regularSetPoints,
      if (decidingSetPoints != null) 'deciding_set_points': decidingSetPoints,
      if (winByTwo != null) 'win_by_two': winByTwo,
      if (matchWinsRequired != null) 'match_wins_required': matchWinsRequired,
      if (maxExtraPoints != null) 'max_extra_points': maxExtraPoints,
      if (maxPlayerChanges != null) 'max_player_changes': maxPlayerChanges,
      if (maxTimeoutsPerSet != null) 'max_timeouts_per_set': maxTimeoutsPerSet,
      if (timeoutSeconds != null) 'timeout_seconds': timeoutSeconds,
      if (matchSetCount != null) 'match_set_count': matchSetCount,
      if (initialKayaSets != null) 'initial_kaya_sets': initialKayaSets,
      if (initialRivalSets != null) 'initial_rival_sets': initialRivalSets,
    });
  }

  MatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int?>? startedAt,
    Value<int?>? completedAt,
    Value<int?>? archivedAt,
    Value<int>? regularSetPoints,
    Value<int>? decidingSetPoints,
    Value<bool>? winByTwo,
    Value<int>? matchWinsRequired,
    Value<int?>? maxExtraPoints,
    Value<int>? maxPlayerChanges,
    Value<int>? maxTimeoutsPerSet,
    Value<int>? timeoutSeconds,
    Value<int>? matchSetCount,
    Value<int>? initialKayaSets,
    Value<int>? initialRivalSets,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      regularSetPoints: regularSetPoints ?? this.regularSetPoints,
      decidingSetPoints: decidingSetPoints ?? this.decidingSetPoints,
      winByTwo: winByTwo ?? this.winByTwo,
      matchWinsRequired: matchWinsRequired ?? this.matchWinsRequired,
      maxExtraPoints: maxExtraPoints ?? this.maxExtraPoints,
      maxPlayerChanges: maxPlayerChanges ?? this.maxPlayerChanges,
      maxTimeoutsPerSet: maxTimeoutsPerSet ?? this.maxTimeoutsPerSet,
      timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
      matchSetCount: matchSetCount ?? this.matchSetCount,
      initialKayaSets: initialKayaSets ?? this.initialKayaSets,
      initialRivalSets: initialRivalSets ?? this.initialRivalSets,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (regularSetPoints.present) {
      map['regular_set_points'] = Variable<int>(regularSetPoints.value);
    }
    if (decidingSetPoints.present) {
      map['deciding_set_points'] = Variable<int>(decidingSetPoints.value);
    }
    if (winByTwo.present) {
      map['win_by_two'] = Variable<bool>(winByTwo.value);
    }
    if (matchWinsRequired.present) {
      map['match_wins_required'] = Variable<int>(matchWinsRequired.value);
    }
    if (maxExtraPoints.present) {
      map['max_extra_points'] = Variable<int>(maxExtraPoints.value);
    }
    if (maxPlayerChanges.present) {
      map['max_player_changes'] = Variable<int>(maxPlayerChanges.value);
    }
    if (maxTimeoutsPerSet.present) {
      map['max_timeouts_per_set'] = Variable<int>(maxTimeoutsPerSet.value);
    }
    if (timeoutSeconds.present) {
      map['timeout_seconds'] = Variable<int>(timeoutSeconds.value);
    }
    if (matchSetCount.present) {
      map['match_set_count'] = Variable<int>(matchSetCount.value);
    }
    if (initialKayaSets.present) {
      map['initial_kaya_sets'] = Variable<int>(initialKayaSets.value);
    }
    if (initialRivalSets.present) {
      map['initial_rival_sets'] = Variable<int>(initialRivalSets.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('regularSetPoints: $regularSetPoints, ')
          ..write('decidingSetPoints: $decidingSetPoints, ')
          ..write('winByTwo: $winByTwo, ')
          ..write('matchWinsRequired: $matchWinsRequired, ')
          ..write('maxExtraPoints: $maxExtraPoints, ')
          ..write('maxPlayerChanges: $maxPlayerChanges, ')
          ..write('maxTimeoutsPerSet: $maxTimeoutsPerSet, ')
          ..write('timeoutSeconds: $timeoutSeconds, ')
          ..write('matchSetCount: $matchSetCount, ')
          ..write('initialKayaSets: $initialKayaSets, ')
          ..write('initialRivalSets: $initialRivalSets')
          ..write(')'))
        .toString();
  }
}

class $MatchTeamsTable extends MatchTeams
    with TableInfo<$MatchTeamsTable, DbMatchTeam> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchTeamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<int> teamId = GeneratedColumn<int>(
    'team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES teams (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    teamId,
    side,
    nameSnapshot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_teams';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchTeam> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('team_id')) {
      context.handle(
        _teamIdMeta,
        teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta),
      );
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, side},
    {id, matchId},
  ];
  @override
  DbMatchTeam map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchTeam(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      teamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_id'],
      ),
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      )!,
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
    );
  }

  @override
  $MatchTeamsTable createAlias(String alias) {
    return $MatchTeamsTable(attachedDatabase, alias);
  }
}

class DbMatchTeam extends DataClass implements Insertable<DbMatchTeam> {
  final int id;
  final int matchId;
  final int? teamId;
  final String side;
  final String nameSnapshot;
  const DbMatchTeam({
    required this.id,
    required this.matchId,
    this.teamId,
    required this.side,
    required this.nameSnapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    if (!nullToAbsent || teamId != null) {
      map['team_id'] = Variable<int>(teamId);
    }
    map['side'] = Variable<String>(side);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    return map;
  }

  MatchTeamsCompanion toCompanion(bool nullToAbsent) {
    return MatchTeamsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      teamId: teamId == null && nullToAbsent
          ? const Value.absent()
          : Value(teamId),
      side: Value(side),
      nameSnapshot: Value(nameSnapshot),
    );
  }

  factory DbMatchTeam.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchTeam(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      teamId: serializer.fromJson<int?>(json['teamId']),
      side: serializer.fromJson<String>(json['side']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'teamId': serializer.toJson<int?>(teamId),
      'side': serializer.toJson<String>(side),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
    };
  }

  DbMatchTeam copyWith({
    int? id,
    int? matchId,
    Value<int?> teamId = const Value.absent(),
    String? side,
    String? nameSnapshot,
  }) => DbMatchTeam(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    teamId: teamId.present ? teamId.value : this.teamId,
    side: side ?? this.side,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
  );
  DbMatchTeam copyWithCompanion(MatchTeamsCompanion data) {
    return DbMatchTeam(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      side: data.side.present ? data.side.value : this.side,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchTeam(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('teamId: $teamId, ')
          ..write('side: $side, ')
          ..write('nameSnapshot: $nameSnapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, matchId, teamId, side, nameSnapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchTeam &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.teamId == this.teamId &&
          other.side == this.side &&
          other.nameSnapshot == this.nameSnapshot);
}

class MatchTeamsCompanion extends UpdateCompanion<DbMatchTeam> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int?> teamId;
  final Value<String> side;
  final Value<String> nameSnapshot;
  const MatchTeamsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.teamId = const Value.absent(),
    this.side = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
  });
  MatchTeamsCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    this.teamId = const Value.absent(),
    required String side,
    required String nameSnapshot,
  }) : matchId = Value(matchId),
       side = Value(side),
       nameSnapshot = Value(nameSnapshot);
  static Insertable<DbMatchTeam> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? teamId,
    Expression<String>? side,
    Expression<String>? nameSnapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (teamId != null) 'team_id': teamId,
      if (side != null) 'side': side,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
    });
  }

  MatchTeamsCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int?>? teamId,
    Value<String>? side,
    Value<String>? nameSnapshot,
  }) {
    return MatchTeamsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      teamId: teamId ?? this.teamId,
      side: side ?? this.side,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<int>(teamId.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchTeamsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('teamId: $teamId, ')
          ..write('side: $side, ')
          ..write('nameSnapshot: $nameSnapshot')
          ..write(')'))
        .toString();
  }
}

class $MatchPlayersTable extends MatchPlayers
    with TableInfo<$MatchPlayersTable, DbMatchPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchTeamIdMeta = const VerificationMeta(
    'matchTeamId',
  );
  @override
  late final GeneratedColumn<int> matchTeamId = GeneratedColumn<int>(
    'match_team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jerseyNumberSnapshotMeta =
      const VerificationMeta('jerseyNumberSnapshot');
  @override
  late final GeneratedColumn<int> jerseyNumberSnapshot = GeneratedColumn<int>(
    'jersey_number_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleSnapshotMeta = const VerificationMeta(
    'roleSnapshot',
  );
  @override
  late final GeneratedColumn<String> roleSnapshot = GeneratedColumn<String>(
    'role_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rosterOrderMeta = const VerificationMeta(
    'rosterOrder',
  );
  @override
  late final GeneratedColumn<int> rosterOrder = GeneratedColumn<int>(
    'roster_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isInRosterMeta = const VerificationMeta(
    'isInRoster',
  );
  @override
  late final GeneratedColumn<bool> isInRoster = GeneratedColumn<bool>(
    'is_in_roster',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_in_roster" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _startingPositionMeta = const VerificationMeta(
    'startingPosition',
  );
  @override
  late final GeneratedColumn<int> startingPosition = GeneratedColumn<int>(
    'starting_position',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    matchTeamId,
    playerId,
    nameSnapshot,
    jerseyNumberSnapshot,
    roleSnapshot,
    rosterOrder,
    isInRoster,
    startingPosition,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('match_team_id')) {
      context.handle(
        _matchTeamIdMeta,
        matchTeamId.isAcceptableOrUnknown(
          data['match_team_id']!,
          _matchTeamIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchTeamIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('jersey_number_snapshot')) {
      context.handle(
        _jerseyNumberSnapshotMeta,
        jerseyNumberSnapshot.isAcceptableOrUnknown(
          data['jersey_number_snapshot']!,
          _jerseyNumberSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('role_snapshot')) {
      context.handle(
        _roleSnapshotMeta,
        roleSnapshot.isAcceptableOrUnknown(
          data['role_snapshot']!,
          _roleSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('roster_order')) {
      context.handle(
        _rosterOrderMeta,
        rosterOrder.isAcceptableOrUnknown(
          data['roster_order']!,
          _rosterOrderMeta,
        ),
      );
    }
    if (data.containsKey('is_in_roster')) {
      context.handle(
        _isInRosterMeta,
        isInRoster.isAcceptableOrUnknown(
          data['is_in_roster']!,
          _isInRosterMeta,
        ),
      );
    }
    if (data.containsKey('starting_position')) {
      context.handle(
        _startingPositionMeta,
        startingPosition.isAcceptableOrUnknown(
          data['starting_position']!,
          _startingPositionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, matchTeamId, matchId},
    {id, matchId},
    {matchTeamId, jerseyNumberSnapshot},
    {matchTeamId, startingPosition},
  ];
  @override
  DbMatchPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      matchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_team_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      ),
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      jerseyNumberSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jersey_number_snapshot'],
      ),
      roleSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_snapshot'],
      ),
      rosterOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}roster_order'],
      )!,
      isInRoster: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_in_roster'],
      )!,
      startingPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starting_position'],
      ),
    );
  }

  @override
  $MatchPlayersTable createAlias(String alias) {
    return $MatchPlayersTable(attachedDatabase, alias);
  }
}

class DbMatchPlayer extends DataClass implements Insertable<DbMatchPlayer> {
  final int id;
  final int matchId;
  final int matchTeamId;
  final int? playerId;
  final String nameSnapshot;
  final int? jerseyNumberSnapshot;
  final String? roleSnapshot;
  final int rosterOrder;
  final bool isInRoster;
  final int? startingPosition;
  const DbMatchPlayer({
    required this.id,
    required this.matchId,
    required this.matchTeamId,
    this.playerId,
    required this.nameSnapshot,
    this.jerseyNumberSnapshot,
    this.roleSnapshot,
    required this.rosterOrder,
    required this.isInRoster,
    this.startingPosition,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['match_team_id'] = Variable<int>(matchTeamId);
    if (!nullToAbsent || playerId != null) {
      map['player_id'] = Variable<int>(playerId);
    }
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    if (!nullToAbsent || jerseyNumberSnapshot != null) {
      map['jersey_number_snapshot'] = Variable<int>(jerseyNumberSnapshot);
    }
    if (!nullToAbsent || roleSnapshot != null) {
      map['role_snapshot'] = Variable<String>(roleSnapshot);
    }
    map['roster_order'] = Variable<int>(rosterOrder);
    map['is_in_roster'] = Variable<bool>(isInRoster);
    if (!nullToAbsent || startingPosition != null) {
      map['starting_position'] = Variable<int>(startingPosition);
    }
    return map;
  }

  MatchPlayersCompanion toCompanion(bool nullToAbsent) {
    return MatchPlayersCompanion(
      id: Value(id),
      matchId: Value(matchId),
      matchTeamId: Value(matchTeamId),
      playerId: playerId == null && nullToAbsent
          ? const Value.absent()
          : Value(playerId),
      nameSnapshot: Value(nameSnapshot),
      jerseyNumberSnapshot: jerseyNumberSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(jerseyNumberSnapshot),
      roleSnapshot: roleSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(roleSnapshot),
      rosterOrder: Value(rosterOrder),
      isInRoster: Value(isInRoster),
      startingPosition: startingPosition == null && nullToAbsent
          ? const Value.absent()
          : Value(startingPosition),
    );
  }

  factory DbMatchPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchPlayer(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      matchTeamId: serializer.fromJson<int>(json['matchTeamId']),
      playerId: serializer.fromJson<int?>(json['playerId']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      jerseyNumberSnapshot: serializer.fromJson<int?>(
        json['jerseyNumberSnapshot'],
      ),
      roleSnapshot: serializer.fromJson<String?>(json['roleSnapshot']),
      rosterOrder: serializer.fromJson<int>(json['rosterOrder']),
      isInRoster: serializer.fromJson<bool>(json['isInRoster']),
      startingPosition: serializer.fromJson<int?>(json['startingPosition']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'matchTeamId': serializer.toJson<int>(matchTeamId),
      'playerId': serializer.toJson<int?>(playerId),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'jerseyNumberSnapshot': serializer.toJson<int?>(jerseyNumberSnapshot),
      'roleSnapshot': serializer.toJson<String?>(roleSnapshot),
      'rosterOrder': serializer.toJson<int>(rosterOrder),
      'isInRoster': serializer.toJson<bool>(isInRoster),
      'startingPosition': serializer.toJson<int?>(startingPosition),
    };
  }

  DbMatchPlayer copyWith({
    int? id,
    int? matchId,
    int? matchTeamId,
    Value<int?> playerId = const Value.absent(),
    String? nameSnapshot,
    Value<int?> jerseyNumberSnapshot = const Value.absent(),
    Value<String?> roleSnapshot = const Value.absent(),
    int? rosterOrder,
    bool? isInRoster,
    Value<int?> startingPosition = const Value.absent(),
  }) => DbMatchPlayer(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    matchTeamId: matchTeamId ?? this.matchTeamId,
    playerId: playerId.present ? playerId.value : this.playerId,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    jerseyNumberSnapshot: jerseyNumberSnapshot.present
        ? jerseyNumberSnapshot.value
        : this.jerseyNumberSnapshot,
    roleSnapshot: roleSnapshot.present ? roleSnapshot.value : this.roleSnapshot,
    rosterOrder: rosterOrder ?? this.rosterOrder,
    isInRoster: isInRoster ?? this.isInRoster,
    startingPosition: startingPosition.present
        ? startingPosition.value
        : this.startingPosition,
  );
  DbMatchPlayer copyWithCompanion(MatchPlayersCompanion data) {
    return DbMatchPlayer(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      matchTeamId: data.matchTeamId.present
          ? data.matchTeamId.value
          : this.matchTeamId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      jerseyNumberSnapshot: data.jerseyNumberSnapshot.present
          ? data.jerseyNumberSnapshot.value
          : this.jerseyNumberSnapshot,
      roleSnapshot: data.roleSnapshot.present
          ? data.roleSnapshot.value
          : this.roleSnapshot,
      rosterOrder: data.rosterOrder.present
          ? data.rosterOrder.value
          : this.rosterOrder,
      isInRoster: data.isInRoster.present
          ? data.isInRoster.value
          : this.isInRoster,
      startingPosition: data.startingPosition.present
          ? data.startingPosition.value
          : this.startingPosition,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchPlayer(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('playerId: $playerId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('jerseyNumberSnapshot: $jerseyNumberSnapshot, ')
          ..write('roleSnapshot: $roleSnapshot, ')
          ..write('rosterOrder: $rosterOrder, ')
          ..write('isInRoster: $isInRoster, ')
          ..write('startingPosition: $startingPosition')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    matchTeamId,
    playerId,
    nameSnapshot,
    jerseyNumberSnapshot,
    roleSnapshot,
    rosterOrder,
    isInRoster,
    startingPosition,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchPlayer &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.matchTeamId == this.matchTeamId &&
          other.playerId == this.playerId &&
          other.nameSnapshot == this.nameSnapshot &&
          other.jerseyNumberSnapshot == this.jerseyNumberSnapshot &&
          other.roleSnapshot == this.roleSnapshot &&
          other.rosterOrder == this.rosterOrder &&
          other.isInRoster == this.isInRoster &&
          other.startingPosition == this.startingPosition);
}

class MatchPlayersCompanion extends UpdateCompanion<DbMatchPlayer> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> matchTeamId;
  final Value<int?> playerId;
  final Value<String> nameSnapshot;
  final Value<int?> jerseyNumberSnapshot;
  final Value<String?> roleSnapshot;
  final Value<int> rosterOrder;
  final Value<bool> isInRoster;
  final Value<int?> startingPosition;
  const MatchPlayersCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.matchTeamId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.jerseyNumberSnapshot = const Value.absent(),
    this.roleSnapshot = const Value.absent(),
    this.rosterOrder = const Value.absent(),
    this.isInRoster = const Value.absent(),
    this.startingPosition = const Value.absent(),
  });
  MatchPlayersCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int matchTeamId,
    this.playerId = const Value.absent(),
    required String nameSnapshot,
    this.jerseyNumberSnapshot = const Value.absent(),
    this.roleSnapshot = const Value.absent(),
    this.rosterOrder = const Value.absent(),
    this.isInRoster = const Value.absent(),
    this.startingPosition = const Value.absent(),
  }) : matchId = Value(matchId),
       matchTeamId = Value(matchTeamId),
       nameSnapshot = Value(nameSnapshot);
  static Insertable<DbMatchPlayer> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? matchTeamId,
    Expression<int>? playerId,
    Expression<String>? nameSnapshot,
    Expression<int>? jerseyNumberSnapshot,
    Expression<String>? roleSnapshot,
    Expression<int>? rosterOrder,
    Expression<bool>? isInRoster,
    Expression<int>? startingPosition,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (matchTeamId != null) 'match_team_id': matchTeamId,
      if (playerId != null) 'player_id': playerId,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (jerseyNumberSnapshot != null)
        'jersey_number_snapshot': jerseyNumberSnapshot,
      if (roleSnapshot != null) 'role_snapshot': roleSnapshot,
      if (rosterOrder != null) 'roster_order': rosterOrder,
      if (isInRoster != null) 'is_in_roster': isInRoster,
      if (startingPosition != null) 'starting_position': startingPosition,
    });
  }

  MatchPlayersCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? matchTeamId,
    Value<int?>? playerId,
    Value<String>? nameSnapshot,
    Value<int?>? jerseyNumberSnapshot,
    Value<String?>? roleSnapshot,
    Value<int>? rosterOrder,
    Value<bool>? isInRoster,
    Value<int?>? startingPosition,
  }) {
    return MatchPlayersCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      matchTeamId: matchTeamId ?? this.matchTeamId,
      playerId: playerId ?? this.playerId,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      jerseyNumberSnapshot: jerseyNumberSnapshot ?? this.jerseyNumberSnapshot,
      roleSnapshot: roleSnapshot ?? this.roleSnapshot,
      rosterOrder: rosterOrder ?? this.rosterOrder,
      isInRoster: isInRoster ?? this.isInRoster,
      startingPosition: startingPosition ?? this.startingPosition,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (matchTeamId.present) {
      map['match_team_id'] = Variable<int>(matchTeamId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (jerseyNumberSnapshot.present) {
      map['jersey_number_snapshot'] = Variable<int>(jerseyNumberSnapshot.value);
    }
    if (roleSnapshot.present) {
      map['role_snapshot'] = Variable<String>(roleSnapshot.value);
    }
    if (rosterOrder.present) {
      map['roster_order'] = Variable<int>(rosterOrder.value);
    }
    if (isInRoster.present) {
      map['is_in_roster'] = Variable<bool>(isInRoster.value);
    }
    if (startingPosition.present) {
      map['starting_position'] = Variable<int>(startingPosition.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchPlayersCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('playerId: $playerId, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('jerseyNumberSnapshot: $jerseyNumberSnapshot, ')
          ..write('roleSnapshot: $roleSnapshot, ')
          ..write('rosterOrder: $rosterOrder, ')
          ..write('isInRoster: $isInRoster, ')
          ..write('startingPosition: $startingPosition')
          ..write(')'))
        .toString();
  }
}

class $MatchSetsTable extends MatchSets
    with TableInfo<$MatchSetsTable, DbMatchSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _historyScopeMeta = const VerificationMeta(
    'historyScope',
  );
  @override
  late final GeneratedColumn<String> historyScope = GeneratedColumn<String>(
    'history_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trackingStartKayaPointsMeta =
      const VerificationMeta('trackingStartKayaPoints');
  @override
  late final GeneratedColumn<int> trackingStartKayaPoints =
      GeneratedColumn<int>(
        'tracking_start_kaya_points',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _trackingStartRivalPointsMeta =
      const VerificationMeta('trackingStartRivalPoints');
  @override
  late final GeneratedColumn<int> trackingStartRivalPoints =
      GeneratedColumn<int>(
        'tracking_start_rival_points',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _firstServerMatchTeamIdMeta =
      const VerificationMeta('firstServerMatchTeamId');
  @override
  late final GeneratedColumn<int> firstServerMatchTeamId = GeneratedColumn<int>(
    'first_server_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalKayaPointsMeta = const VerificationMeta(
    'finalKayaPoints',
  );
  @override
  late final GeneratedColumn<int> finalKayaPoints = GeneratedColumn<int>(
    'final_kaya_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalRivalPointsMeta = const VerificationMeta(
    'finalRivalPoints',
  );
  @override
  late final GeneratedColumn<int> finalRivalPoints = GeneratedColumn<int>(
    'final_rival_points',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _winnerMatchTeamIdMeta = const VerificationMeta(
    'winnerMatchTeamId',
  );
  @override
  late final GeneratedColumn<int> winnerMatchTeamId = GeneratedColumn<int>(
    'winner_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kayaEndAtCompletionMeta =
      const VerificationMeta('kayaEndAtCompletion');
  @override
  late final GeneratedColumn<String> kayaEndAtCompletion =
      GeneratedColumn<String>(
        'kaya_end_at_completion',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    setNumber,
    status,
    historyScope,
    trackingStartKayaPoints,
    trackingStartRivalPoints,
    firstServerMatchTeamId,
    finalKayaPoints,
    finalRivalPoints,
    winnerMatchTeamId,
    kayaEndAtCompletion,
    startedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_setNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('history_scope')) {
      context.handle(
        _historyScopeMeta,
        historyScope.isAcceptableOrUnknown(
          data['history_scope']!,
          _historyScopeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_historyScopeMeta);
    }
    if (data.containsKey('tracking_start_kaya_points')) {
      context.handle(
        _trackingStartKayaPointsMeta,
        trackingStartKayaPoints.isAcceptableOrUnknown(
          data['tracking_start_kaya_points']!,
          _trackingStartKayaPointsMeta,
        ),
      );
    }
    if (data.containsKey('tracking_start_rival_points')) {
      context.handle(
        _trackingStartRivalPointsMeta,
        trackingStartRivalPoints.isAcceptableOrUnknown(
          data['tracking_start_rival_points']!,
          _trackingStartRivalPointsMeta,
        ),
      );
    }
    if (data.containsKey('first_server_match_team_id')) {
      context.handle(
        _firstServerMatchTeamIdMeta,
        firstServerMatchTeamId.isAcceptableOrUnknown(
          data['first_server_match_team_id']!,
          _firstServerMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('final_kaya_points')) {
      context.handle(
        _finalKayaPointsMeta,
        finalKayaPoints.isAcceptableOrUnknown(
          data['final_kaya_points']!,
          _finalKayaPointsMeta,
        ),
      );
    }
    if (data.containsKey('final_rival_points')) {
      context.handle(
        _finalRivalPointsMeta,
        finalRivalPoints.isAcceptableOrUnknown(
          data['final_rival_points']!,
          _finalRivalPointsMeta,
        ),
      );
    }
    if (data.containsKey('winner_match_team_id')) {
      context.handle(
        _winnerMatchTeamIdMeta,
        winnerMatchTeamId.isAcceptableOrUnknown(
          data['winner_match_team_id']!,
          _winnerMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('kaya_end_at_completion')) {
      context.handle(
        _kayaEndAtCompletionMeta,
        kayaEndAtCompletion.isAcceptableOrUnknown(
          data['kaya_end_at_completion']!,
          _kayaEndAtCompletionMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, setNumber},
    {id, matchId},
  ];
  @override
  DbMatchSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      historyScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}history_scope'],
      )!,
      trackingStartKayaPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tracking_start_kaya_points'],
      ),
      trackingStartRivalPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tracking_start_rival_points'],
      ),
      firstServerMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_server_match_team_id'],
      ),
      finalKayaPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}final_kaya_points'],
      ),
      finalRivalPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}final_rival_points'],
      ),
      winnerMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}winner_match_team_id'],
      ),
      kayaEndAtCompletion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kaya_end_at_completion'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $MatchSetsTable createAlias(String alias) {
    return $MatchSetsTable(attachedDatabase, alias);
  }
}

class DbMatchSet extends DataClass implements Insertable<DbMatchSet> {
  final int id;
  final int matchId;
  final int setNumber;
  final String status;
  final String historyScope;
  final int? trackingStartKayaPoints;
  final int? trackingStartRivalPoints;
  final int? firstServerMatchTeamId;
  final int? finalKayaPoints;
  final int? finalRivalPoints;
  final int? winnerMatchTeamId;
  final String? kayaEndAtCompletion;
  final int? startedAt;
  final int? completedAt;
  const DbMatchSet({
    required this.id,
    required this.matchId,
    required this.setNumber,
    required this.status,
    required this.historyScope,
    this.trackingStartKayaPoints,
    this.trackingStartRivalPoints,
    this.firstServerMatchTeamId,
    this.finalKayaPoints,
    this.finalRivalPoints,
    this.winnerMatchTeamId,
    this.kayaEndAtCompletion,
    this.startedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['set_number'] = Variable<int>(setNumber);
    map['status'] = Variable<String>(status);
    map['history_scope'] = Variable<String>(historyScope);
    if (!nullToAbsent || trackingStartKayaPoints != null) {
      map['tracking_start_kaya_points'] = Variable<int>(
        trackingStartKayaPoints,
      );
    }
    if (!nullToAbsent || trackingStartRivalPoints != null) {
      map['tracking_start_rival_points'] = Variable<int>(
        trackingStartRivalPoints,
      );
    }
    if (!nullToAbsent || firstServerMatchTeamId != null) {
      map['first_server_match_team_id'] = Variable<int>(firstServerMatchTeamId);
    }
    if (!nullToAbsent || finalKayaPoints != null) {
      map['final_kaya_points'] = Variable<int>(finalKayaPoints);
    }
    if (!nullToAbsent || finalRivalPoints != null) {
      map['final_rival_points'] = Variable<int>(finalRivalPoints);
    }
    if (!nullToAbsent || winnerMatchTeamId != null) {
      map['winner_match_team_id'] = Variable<int>(winnerMatchTeamId);
    }
    if (!nullToAbsent || kayaEndAtCompletion != null) {
      map['kaya_end_at_completion'] = Variable<String>(kayaEndAtCompletion);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    return map;
  }

  MatchSetsCompanion toCompanion(bool nullToAbsent) {
    return MatchSetsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      setNumber: Value(setNumber),
      status: Value(status),
      historyScope: Value(historyScope),
      trackingStartKayaPoints: trackingStartKayaPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(trackingStartKayaPoints),
      trackingStartRivalPoints: trackingStartRivalPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(trackingStartRivalPoints),
      firstServerMatchTeamId: firstServerMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(firstServerMatchTeamId),
      finalKayaPoints: finalKayaPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(finalKayaPoints),
      finalRivalPoints: finalRivalPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(finalRivalPoints),
      winnerMatchTeamId: winnerMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(winnerMatchTeamId),
      kayaEndAtCompletion: kayaEndAtCompletion == null && nullToAbsent
          ? const Value.absent()
          : Value(kayaEndAtCompletion),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory DbMatchSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchSet(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      status: serializer.fromJson<String>(json['status']),
      historyScope: serializer.fromJson<String>(json['historyScope']),
      trackingStartKayaPoints: serializer.fromJson<int?>(
        json['trackingStartKayaPoints'],
      ),
      trackingStartRivalPoints: serializer.fromJson<int?>(
        json['trackingStartRivalPoints'],
      ),
      firstServerMatchTeamId: serializer.fromJson<int?>(
        json['firstServerMatchTeamId'],
      ),
      finalKayaPoints: serializer.fromJson<int?>(json['finalKayaPoints']),
      finalRivalPoints: serializer.fromJson<int?>(json['finalRivalPoints']),
      winnerMatchTeamId: serializer.fromJson<int?>(json['winnerMatchTeamId']),
      kayaEndAtCompletion: serializer.fromJson<String?>(
        json['kayaEndAtCompletion'],
      ),
      startedAt: serializer.fromJson<int?>(json['startedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'setNumber': serializer.toJson<int>(setNumber),
      'status': serializer.toJson<String>(status),
      'historyScope': serializer.toJson<String>(historyScope),
      'trackingStartKayaPoints': serializer.toJson<int?>(
        trackingStartKayaPoints,
      ),
      'trackingStartRivalPoints': serializer.toJson<int?>(
        trackingStartRivalPoints,
      ),
      'firstServerMatchTeamId': serializer.toJson<int?>(firstServerMatchTeamId),
      'finalKayaPoints': serializer.toJson<int?>(finalKayaPoints),
      'finalRivalPoints': serializer.toJson<int?>(finalRivalPoints),
      'winnerMatchTeamId': serializer.toJson<int?>(winnerMatchTeamId),
      'kayaEndAtCompletion': serializer.toJson<String?>(kayaEndAtCompletion),
      'startedAt': serializer.toJson<int?>(startedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
    };
  }

  DbMatchSet copyWith({
    int? id,
    int? matchId,
    int? setNumber,
    String? status,
    String? historyScope,
    Value<int?> trackingStartKayaPoints = const Value.absent(),
    Value<int?> trackingStartRivalPoints = const Value.absent(),
    Value<int?> firstServerMatchTeamId = const Value.absent(),
    Value<int?> finalKayaPoints = const Value.absent(),
    Value<int?> finalRivalPoints = const Value.absent(),
    Value<int?> winnerMatchTeamId = const Value.absent(),
    Value<String?> kayaEndAtCompletion = const Value.absent(),
    Value<int?> startedAt = const Value.absent(),
    Value<int?> completedAt = const Value.absent(),
  }) => DbMatchSet(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    setNumber: setNumber ?? this.setNumber,
    status: status ?? this.status,
    historyScope: historyScope ?? this.historyScope,
    trackingStartKayaPoints: trackingStartKayaPoints.present
        ? trackingStartKayaPoints.value
        : this.trackingStartKayaPoints,
    trackingStartRivalPoints: trackingStartRivalPoints.present
        ? trackingStartRivalPoints.value
        : this.trackingStartRivalPoints,
    firstServerMatchTeamId: firstServerMatchTeamId.present
        ? firstServerMatchTeamId.value
        : this.firstServerMatchTeamId,
    finalKayaPoints: finalKayaPoints.present
        ? finalKayaPoints.value
        : this.finalKayaPoints,
    finalRivalPoints: finalRivalPoints.present
        ? finalRivalPoints.value
        : this.finalRivalPoints,
    winnerMatchTeamId: winnerMatchTeamId.present
        ? winnerMatchTeamId.value
        : this.winnerMatchTeamId,
    kayaEndAtCompletion: kayaEndAtCompletion.present
        ? kayaEndAtCompletion.value
        : this.kayaEndAtCompletion,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  DbMatchSet copyWithCompanion(MatchSetsCompanion data) {
    return DbMatchSet(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      status: data.status.present ? data.status.value : this.status,
      historyScope: data.historyScope.present
          ? data.historyScope.value
          : this.historyScope,
      trackingStartKayaPoints: data.trackingStartKayaPoints.present
          ? data.trackingStartKayaPoints.value
          : this.trackingStartKayaPoints,
      trackingStartRivalPoints: data.trackingStartRivalPoints.present
          ? data.trackingStartRivalPoints.value
          : this.trackingStartRivalPoints,
      firstServerMatchTeamId: data.firstServerMatchTeamId.present
          ? data.firstServerMatchTeamId.value
          : this.firstServerMatchTeamId,
      finalKayaPoints: data.finalKayaPoints.present
          ? data.finalKayaPoints.value
          : this.finalKayaPoints,
      finalRivalPoints: data.finalRivalPoints.present
          ? data.finalRivalPoints.value
          : this.finalRivalPoints,
      winnerMatchTeamId: data.winnerMatchTeamId.present
          ? data.winnerMatchTeamId.value
          : this.winnerMatchTeamId,
      kayaEndAtCompletion: data.kayaEndAtCompletion.present
          ? data.kayaEndAtCompletion.value
          : this.kayaEndAtCompletion,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchSet(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('setNumber: $setNumber, ')
          ..write('status: $status, ')
          ..write('historyScope: $historyScope, ')
          ..write('trackingStartKayaPoints: $trackingStartKayaPoints, ')
          ..write('trackingStartRivalPoints: $trackingStartRivalPoints, ')
          ..write('firstServerMatchTeamId: $firstServerMatchTeamId, ')
          ..write('finalKayaPoints: $finalKayaPoints, ')
          ..write('finalRivalPoints: $finalRivalPoints, ')
          ..write('winnerMatchTeamId: $winnerMatchTeamId, ')
          ..write('kayaEndAtCompletion: $kayaEndAtCompletion, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    setNumber,
    status,
    historyScope,
    trackingStartKayaPoints,
    trackingStartRivalPoints,
    firstServerMatchTeamId,
    finalKayaPoints,
    finalRivalPoints,
    winnerMatchTeamId,
    kayaEndAtCompletion,
    startedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchSet &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.setNumber == this.setNumber &&
          other.status == this.status &&
          other.historyScope == this.historyScope &&
          other.trackingStartKayaPoints == this.trackingStartKayaPoints &&
          other.trackingStartRivalPoints == this.trackingStartRivalPoints &&
          other.firstServerMatchTeamId == this.firstServerMatchTeamId &&
          other.finalKayaPoints == this.finalKayaPoints &&
          other.finalRivalPoints == this.finalRivalPoints &&
          other.winnerMatchTeamId == this.winnerMatchTeamId &&
          other.kayaEndAtCompletion == this.kayaEndAtCompletion &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt);
}

class MatchSetsCompanion extends UpdateCompanion<DbMatchSet> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> setNumber;
  final Value<String> status;
  final Value<String> historyScope;
  final Value<int?> trackingStartKayaPoints;
  final Value<int?> trackingStartRivalPoints;
  final Value<int?> firstServerMatchTeamId;
  final Value<int?> finalKayaPoints;
  final Value<int?> finalRivalPoints;
  final Value<int?> winnerMatchTeamId;
  final Value<String?> kayaEndAtCompletion;
  final Value<int?> startedAt;
  final Value<int?> completedAt;
  const MatchSetsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.historyScope = const Value.absent(),
    this.trackingStartKayaPoints = const Value.absent(),
    this.trackingStartRivalPoints = const Value.absent(),
    this.firstServerMatchTeamId = const Value.absent(),
    this.finalKayaPoints = const Value.absent(),
    this.finalRivalPoints = const Value.absent(),
    this.winnerMatchTeamId = const Value.absent(),
    this.kayaEndAtCompletion = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  MatchSetsCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int setNumber,
    required String status,
    required String historyScope,
    this.trackingStartKayaPoints = const Value.absent(),
    this.trackingStartRivalPoints = const Value.absent(),
    this.firstServerMatchTeamId = const Value.absent(),
    this.finalKayaPoints = const Value.absent(),
    this.finalRivalPoints = const Value.absent(),
    this.winnerMatchTeamId = const Value.absent(),
    this.kayaEndAtCompletion = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : matchId = Value(matchId),
       setNumber = Value(setNumber),
       status = Value(status),
       historyScope = Value(historyScope);
  static Insertable<DbMatchSet> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? setNumber,
    Expression<String>? status,
    Expression<String>? historyScope,
    Expression<int>? trackingStartKayaPoints,
    Expression<int>? trackingStartRivalPoints,
    Expression<int>? firstServerMatchTeamId,
    Expression<int>? finalKayaPoints,
    Expression<int>? finalRivalPoints,
    Expression<int>? winnerMatchTeamId,
    Expression<String>? kayaEndAtCompletion,
    Expression<int>? startedAt,
    Expression<int>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (setNumber != null) 'set_number': setNumber,
      if (status != null) 'status': status,
      if (historyScope != null) 'history_scope': historyScope,
      if (trackingStartKayaPoints != null)
        'tracking_start_kaya_points': trackingStartKayaPoints,
      if (trackingStartRivalPoints != null)
        'tracking_start_rival_points': trackingStartRivalPoints,
      if (firstServerMatchTeamId != null)
        'first_server_match_team_id': firstServerMatchTeamId,
      if (finalKayaPoints != null) 'final_kaya_points': finalKayaPoints,
      if (finalRivalPoints != null) 'final_rival_points': finalRivalPoints,
      if (winnerMatchTeamId != null) 'winner_match_team_id': winnerMatchTeamId,
      if (kayaEndAtCompletion != null)
        'kaya_end_at_completion': kayaEndAtCompletion,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  MatchSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? setNumber,
    Value<String>? status,
    Value<String>? historyScope,
    Value<int?>? trackingStartKayaPoints,
    Value<int?>? trackingStartRivalPoints,
    Value<int?>? firstServerMatchTeamId,
    Value<int?>? finalKayaPoints,
    Value<int?>? finalRivalPoints,
    Value<int?>? winnerMatchTeamId,
    Value<String?>? kayaEndAtCompletion,
    Value<int?>? startedAt,
    Value<int?>? completedAt,
  }) {
    return MatchSetsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      setNumber: setNumber ?? this.setNumber,
      status: status ?? this.status,
      historyScope: historyScope ?? this.historyScope,
      trackingStartKayaPoints:
          trackingStartKayaPoints ?? this.trackingStartKayaPoints,
      trackingStartRivalPoints:
          trackingStartRivalPoints ?? this.trackingStartRivalPoints,
      firstServerMatchTeamId:
          firstServerMatchTeamId ?? this.firstServerMatchTeamId,
      finalKayaPoints: finalKayaPoints ?? this.finalKayaPoints,
      finalRivalPoints: finalRivalPoints ?? this.finalRivalPoints,
      winnerMatchTeamId: winnerMatchTeamId ?? this.winnerMatchTeamId,
      kayaEndAtCompletion: kayaEndAtCompletion ?? this.kayaEndAtCompletion,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (historyScope.present) {
      map['history_scope'] = Variable<String>(historyScope.value);
    }
    if (trackingStartKayaPoints.present) {
      map['tracking_start_kaya_points'] = Variable<int>(
        trackingStartKayaPoints.value,
      );
    }
    if (trackingStartRivalPoints.present) {
      map['tracking_start_rival_points'] = Variable<int>(
        trackingStartRivalPoints.value,
      );
    }
    if (firstServerMatchTeamId.present) {
      map['first_server_match_team_id'] = Variable<int>(
        firstServerMatchTeamId.value,
      );
    }
    if (finalKayaPoints.present) {
      map['final_kaya_points'] = Variable<int>(finalKayaPoints.value);
    }
    if (finalRivalPoints.present) {
      map['final_rival_points'] = Variable<int>(finalRivalPoints.value);
    }
    if (winnerMatchTeamId.present) {
      map['winner_match_team_id'] = Variable<int>(winnerMatchTeamId.value);
    }
    if (kayaEndAtCompletion.present) {
      map['kaya_end_at_completion'] = Variable<String>(
        kayaEndAtCompletion.value,
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchSetsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('setNumber: $setNumber, ')
          ..write('status: $status, ')
          ..write('historyScope: $historyScope, ')
          ..write('trackingStartKayaPoints: $trackingStartKayaPoints, ')
          ..write('trackingStartRivalPoints: $trackingStartRivalPoints, ')
          ..write('firstServerMatchTeamId: $firstServerMatchTeamId, ')
          ..write('finalKayaPoints: $finalKayaPoints, ')
          ..write('finalRivalPoints: $finalRivalPoints, ')
          ..write('winnerMatchTeamId: $winnerMatchTeamId, ')
          ..write('kayaEndAtCompletion: $kayaEndAtCompletion, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $RalliesTable extends Rallies with TableInfo<$RalliesTable, DbRally> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RalliesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setIdMeta = const VerificationMeta('setId');
  @override
  late final GeneratedColumn<int> setId = GeneratedColumn<int>(
    'set_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rallyNumberMeta = const VerificationMeta(
    'rallyNumber',
  );
  @override
  late final GeneratedColumn<int> rallyNumber = GeneratedColumn<int>(
    'rally_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingMatchTeamIdMeta =
      const VerificationMeta('servingMatchTeamId');
  @override
  late final GeneratedColumn<int> servingMatchTeamId = GeneratedColumn<int>(
    'serving_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverMatchPlayerIdMeta =
      const VerificationMeta('serverMatchPlayerId');
  @override
  late final GeneratedColumn<int> serverMatchPlayerId = GeneratedColumn<int>(
    'server_match_player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    setId,
    rallyNumber,
    servingMatchTeamId,
    serverMatchPlayerId,
    startedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rallies';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbRally> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('set_id')) {
      context.handle(
        _setIdMeta,
        setId.isAcceptableOrUnknown(data['set_id']!, _setIdMeta),
      );
    } else if (isInserting) {
      context.missing(_setIdMeta);
    }
    if (data.containsKey('rally_number')) {
      context.handle(
        _rallyNumberMeta,
        rallyNumber.isAcceptableOrUnknown(
          data['rally_number']!,
          _rallyNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rallyNumberMeta);
    }
    if (data.containsKey('serving_match_team_id')) {
      context.handle(
        _servingMatchTeamIdMeta,
        servingMatchTeamId.isAcceptableOrUnknown(
          data['serving_match_team_id']!,
          _servingMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('server_match_player_id')) {
      context.handle(
        _serverMatchPlayerIdMeta,
        serverMatchPlayerId.isAcceptableOrUnknown(
          data['server_match_player_id']!,
          _serverMatchPlayerIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {setId, rallyNumber},
    {id, matchId},
  ];
  @override
  DbRally map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbRally(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      setId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_id'],
      )!,
      rallyNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rally_number'],
      )!,
      servingMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serving_match_team_id'],
      ),
      serverMatchPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_match_player_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
    );
  }

  @override
  $RalliesTable createAlias(String alias) {
    return $RalliesTable(attachedDatabase, alias);
  }
}

class DbRally extends DataClass implements Insertable<DbRally> {
  final int id;
  final int matchId;
  final int setId;
  final int rallyNumber;
  final int? servingMatchTeamId;
  final int? serverMatchPlayerId;
  final int startedAt;
  const DbRally({
    required this.id,
    required this.matchId,
    required this.setId,
    required this.rallyNumber,
    this.servingMatchTeamId,
    this.serverMatchPlayerId,
    required this.startedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['set_id'] = Variable<int>(setId);
    map['rally_number'] = Variable<int>(rallyNumber);
    if (!nullToAbsent || servingMatchTeamId != null) {
      map['serving_match_team_id'] = Variable<int>(servingMatchTeamId);
    }
    if (!nullToAbsent || serverMatchPlayerId != null) {
      map['server_match_player_id'] = Variable<int>(serverMatchPlayerId);
    }
    map['started_at'] = Variable<int>(startedAt);
    return map;
  }

  RalliesCompanion toCompanion(bool nullToAbsent) {
    return RalliesCompanion(
      id: Value(id),
      matchId: Value(matchId),
      setId: Value(setId),
      rallyNumber: Value(rallyNumber),
      servingMatchTeamId: servingMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(servingMatchTeamId),
      serverMatchPlayerId: serverMatchPlayerId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverMatchPlayerId),
      startedAt: Value(startedAt),
    );
  }

  factory DbRally.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbRally(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      setId: serializer.fromJson<int>(json['setId']),
      rallyNumber: serializer.fromJson<int>(json['rallyNumber']),
      servingMatchTeamId: serializer.fromJson<int?>(json['servingMatchTeamId']),
      serverMatchPlayerId: serializer.fromJson<int?>(
        json['serverMatchPlayerId'],
      ),
      startedAt: serializer.fromJson<int>(json['startedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'setId': serializer.toJson<int>(setId),
      'rallyNumber': serializer.toJson<int>(rallyNumber),
      'servingMatchTeamId': serializer.toJson<int?>(servingMatchTeamId),
      'serverMatchPlayerId': serializer.toJson<int?>(serverMatchPlayerId),
      'startedAt': serializer.toJson<int>(startedAt),
    };
  }

  DbRally copyWith({
    int? id,
    int? matchId,
    int? setId,
    int? rallyNumber,
    Value<int?> servingMatchTeamId = const Value.absent(),
    Value<int?> serverMatchPlayerId = const Value.absent(),
    int? startedAt,
  }) => DbRally(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    setId: setId ?? this.setId,
    rallyNumber: rallyNumber ?? this.rallyNumber,
    servingMatchTeamId: servingMatchTeamId.present
        ? servingMatchTeamId.value
        : this.servingMatchTeamId,
    serverMatchPlayerId: serverMatchPlayerId.present
        ? serverMatchPlayerId.value
        : this.serverMatchPlayerId,
    startedAt: startedAt ?? this.startedAt,
  );
  DbRally copyWithCompanion(RalliesCompanion data) {
    return DbRally(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      setId: data.setId.present ? data.setId.value : this.setId,
      rallyNumber: data.rallyNumber.present
          ? data.rallyNumber.value
          : this.rallyNumber,
      servingMatchTeamId: data.servingMatchTeamId.present
          ? data.servingMatchTeamId.value
          : this.servingMatchTeamId,
      serverMatchPlayerId: data.serverMatchPlayerId.present
          ? data.serverMatchPlayerId.value
          : this.serverMatchPlayerId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbRally(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('setId: $setId, ')
          ..write('rallyNumber: $rallyNumber, ')
          ..write('servingMatchTeamId: $servingMatchTeamId, ')
          ..write('serverMatchPlayerId: $serverMatchPlayerId, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    setId,
    rallyNumber,
    servingMatchTeamId,
    serverMatchPlayerId,
    startedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbRally &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.setId == this.setId &&
          other.rallyNumber == this.rallyNumber &&
          other.servingMatchTeamId == this.servingMatchTeamId &&
          other.serverMatchPlayerId == this.serverMatchPlayerId &&
          other.startedAt == this.startedAt);
}

class RalliesCompanion extends UpdateCompanion<DbRally> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> setId;
  final Value<int> rallyNumber;
  final Value<int?> servingMatchTeamId;
  final Value<int?> serverMatchPlayerId;
  final Value<int> startedAt;
  const RalliesCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.setId = const Value.absent(),
    this.rallyNumber = const Value.absent(),
    this.servingMatchTeamId = const Value.absent(),
    this.serverMatchPlayerId = const Value.absent(),
    this.startedAt = const Value.absent(),
  });
  RalliesCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int setId,
    required int rallyNumber,
    this.servingMatchTeamId = const Value.absent(),
    this.serverMatchPlayerId = const Value.absent(),
    required int startedAt,
  }) : matchId = Value(matchId),
       setId = Value(setId),
       rallyNumber = Value(rallyNumber),
       startedAt = Value(startedAt);
  static Insertable<DbRally> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? setId,
    Expression<int>? rallyNumber,
    Expression<int>? servingMatchTeamId,
    Expression<int>? serverMatchPlayerId,
    Expression<int>? startedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (setId != null) 'set_id': setId,
      if (rallyNumber != null) 'rally_number': rallyNumber,
      if (servingMatchTeamId != null)
        'serving_match_team_id': servingMatchTeamId,
      if (serverMatchPlayerId != null)
        'server_match_player_id': serverMatchPlayerId,
      if (startedAt != null) 'started_at': startedAt,
    });
  }

  RalliesCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? setId,
    Value<int>? rallyNumber,
    Value<int?>? servingMatchTeamId,
    Value<int?>? serverMatchPlayerId,
    Value<int>? startedAt,
  }) {
    return RalliesCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      setId: setId ?? this.setId,
      rallyNumber: rallyNumber ?? this.rallyNumber,
      servingMatchTeamId: servingMatchTeamId ?? this.servingMatchTeamId,
      serverMatchPlayerId: serverMatchPlayerId ?? this.serverMatchPlayerId,
      startedAt: startedAt ?? this.startedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (setId.present) {
      map['set_id'] = Variable<int>(setId.value);
    }
    if (rallyNumber.present) {
      map['rally_number'] = Variable<int>(rallyNumber.value);
    }
    if (servingMatchTeamId.present) {
      map['serving_match_team_id'] = Variable<int>(servingMatchTeamId.value);
    }
    if (serverMatchPlayerId.present) {
      map['server_match_player_id'] = Variable<int>(serverMatchPlayerId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RalliesCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('setId: $setId, ')
          ..write('rallyNumber: $rallyNumber, ')
          ..write('servingMatchTeamId: $servingMatchTeamId, ')
          ..write('serverMatchPlayerId: $serverMatchPlayerId, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }
}

class $RallyRotationsTable extends RallyRotations
    with TableInfo<$RallyRotationsTable, DbRallyRotation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RallyRotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rallyIdMeta = const VerificationMeta(
    'rallyId',
  );
  @override
  late final GeneratedColumn<int> rallyId = GeneratedColumn<int>(
    'rally_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchTeamIdMeta = const VerificationMeta(
    'matchTeamId',
  );
  @override
  late final GeneratedColumn<int> matchTeamId = GeneratedColumn<int>(
    'match_team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rotationNumberMeta = const VerificationMeta(
    'rotationNumber',
  );
  @override
  late final GeneratedColumn<int> rotationNumber = GeneratedColumn<int>(
    'rotation_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rallyId,
    matchId,
    matchTeamId,
    rotationNumber,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rally_rotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbRallyRotation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rally_id')) {
      context.handle(
        _rallyIdMeta,
        rallyId.isAcceptableOrUnknown(data['rally_id']!, _rallyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rallyIdMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('match_team_id')) {
      context.handle(
        _matchTeamIdMeta,
        matchTeamId.isAcceptableOrUnknown(
          data['match_team_id']!,
          _matchTeamIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchTeamIdMeta);
    }
    if (data.containsKey('rotation_number')) {
      context.handle(
        _rotationNumberMeta,
        rotationNumber.isAcceptableOrUnknown(
          data['rotation_number']!,
          _rotationNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rotationNumberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rallyId, matchTeamId};
  @override
  DbRallyRotation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbRallyRotation(
      rallyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rally_id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      matchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_team_id'],
      )!,
      rotationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation_number'],
      )!,
    );
  }

  @override
  $RallyRotationsTable createAlias(String alias) {
    return $RallyRotationsTable(attachedDatabase, alias);
  }
}

class DbRallyRotation extends DataClass implements Insertable<DbRallyRotation> {
  final int rallyId;
  final int matchId;
  final int matchTeamId;
  final int rotationNumber;
  const DbRallyRotation({
    required this.rallyId,
    required this.matchId,
    required this.matchTeamId,
    required this.rotationNumber,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rally_id'] = Variable<int>(rallyId);
    map['match_id'] = Variable<int>(matchId);
    map['match_team_id'] = Variable<int>(matchTeamId);
    map['rotation_number'] = Variable<int>(rotationNumber);
    return map;
  }

  RallyRotationsCompanion toCompanion(bool nullToAbsent) {
    return RallyRotationsCompanion(
      rallyId: Value(rallyId),
      matchId: Value(matchId),
      matchTeamId: Value(matchTeamId),
      rotationNumber: Value(rotationNumber),
    );
  }

  factory DbRallyRotation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbRallyRotation(
      rallyId: serializer.fromJson<int>(json['rallyId']),
      matchId: serializer.fromJson<int>(json['matchId']),
      matchTeamId: serializer.fromJson<int>(json['matchTeamId']),
      rotationNumber: serializer.fromJson<int>(json['rotationNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rallyId': serializer.toJson<int>(rallyId),
      'matchId': serializer.toJson<int>(matchId),
      'matchTeamId': serializer.toJson<int>(matchTeamId),
      'rotationNumber': serializer.toJson<int>(rotationNumber),
    };
  }

  DbRallyRotation copyWith({
    int? rallyId,
    int? matchId,
    int? matchTeamId,
    int? rotationNumber,
  }) => DbRallyRotation(
    rallyId: rallyId ?? this.rallyId,
    matchId: matchId ?? this.matchId,
    matchTeamId: matchTeamId ?? this.matchTeamId,
    rotationNumber: rotationNumber ?? this.rotationNumber,
  );
  DbRallyRotation copyWithCompanion(RallyRotationsCompanion data) {
    return DbRallyRotation(
      rallyId: data.rallyId.present ? data.rallyId.value : this.rallyId,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      matchTeamId: data.matchTeamId.present
          ? data.matchTeamId.value
          : this.matchTeamId,
      rotationNumber: data.rotationNumber.present
          ? data.rotationNumber.value
          : this.rotationNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbRallyRotation(')
          ..write('rallyId: $rallyId, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('rotationNumber: $rotationNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rallyId, matchId, matchTeamId, rotationNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbRallyRotation &&
          other.rallyId == this.rallyId &&
          other.matchId == this.matchId &&
          other.matchTeamId == this.matchTeamId &&
          other.rotationNumber == this.rotationNumber);
}

class RallyRotationsCompanion extends UpdateCompanion<DbRallyRotation> {
  final Value<int> rallyId;
  final Value<int> matchId;
  final Value<int> matchTeamId;
  final Value<int> rotationNumber;
  final Value<int> rowid;
  const RallyRotationsCompanion({
    this.rallyId = const Value.absent(),
    this.matchId = const Value.absent(),
    this.matchTeamId = const Value.absent(),
    this.rotationNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RallyRotationsCompanion.insert({
    required int rallyId,
    required int matchId,
    required int matchTeamId,
    required int rotationNumber,
    this.rowid = const Value.absent(),
  }) : rallyId = Value(rallyId),
       matchId = Value(matchId),
       matchTeamId = Value(matchTeamId),
       rotationNumber = Value(rotationNumber);
  static Insertable<DbRallyRotation> custom({
    Expression<int>? rallyId,
    Expression<int>? matchId,
    Expression<int>? matchTeamId,
    Expression<int>? rotationNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rallyId != null) 'rally_id': rallyId,
      if (matchId != null) 'match_id': matchId,
      if (matchTeamId != null) 'match_team_id': matchTeamId,
      if (rotationNumber != null) 'rotation_number': rotationNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RallyRotationsCompanion copyWith({
    Value<int>? rallyId,
    Value<int>? matchId,
    Value<int>? matchTeamId,
    Value<int>? rotationNumber,
    Value<int>? rowid,
  }) {
    return RallyRotationsCompanion(
      rallyId: rallyId ?? this.rallyId,
      matchId: matchId ?? this.matchId,
      matchTeamId: matchTeamId ?? this.matchTeamId,
      rotationNumber: rotationNumber ?? this.rotationNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rallyId.present) {
      map['rally_id'] = Variable<int>(rallyId.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (matchTeamId.present) {
      map['match_team_id'] = Variable<int>(matchTeamId.value);
    }
    if (rotationNumber.present) {
      map['rotation_number'] = Variable<int>(rotationNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RallyRotationsCompanion(')
          ..write('rallyId: $rallyId, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('rotationNumber: $rotationNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RallyLineupPlayersTable extends RallyLineupPlayers
    with TableInfo<$RallyLineupPlayersTable, DbRallyLineupPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RallyLineupPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rallyIdMeta = const VerificationMeta(
    'rallyId',
  );
  @override
  late final GeneratedColumn<int> rallyId = GeneratedColumn<int>(
    'rally_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchTeamIdMeta = const VerificationMeta(
    'matchTeamId',
  );
  @override
  late final GeneratedColumn<int> matchTeamId = GeneratedColumn<int>(
    'match_team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courtPositionMeta = const VerificationMeta(
    'courtPosition',
  );
  @override
  late final GeneratedColumn<int> courtPosition = GeneratedColumn<int>(
    'court_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchPlayerIdMeta = const VerificationMeta(
    'matchPlayerId',
  );
  @override
  late final GeneratedColumn<int> matchPlayerId = GeneratedColumn<int>(
    'match_player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rallyId,
    matchId,
    matchTeamId,
    courtPosition,
    matchPlayerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rally_lineup_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbRallyLineupPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rally_id')) {
      context.handle(
        _rallyIdMeta,
        rallyId.isAcceptableOrUnknown(data['rally_id']!, _rallyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rallyIdMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('match_team_id')) {
      context.handle(
        _matchTeamIdMeta,
        matchTeamId.isAcceptableOrUnknown(
          data['match_team_id']!,
          _matchTeamIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchTeamIdMeta);
    }
    if (data.containsKey('court_position')) {
      context.handle(
        _courtPositionMeta,
        courtPosition.isAcceptableOrUnknown(
          data['court_position']!,
          _courtPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_courtPositionMeta);
    }
    if (data.containsKey('match_player_id')) {
      context.handle(
        _matchPlayerIdMeta,
        matchPlayerId.isAcceptableOrUnknown(
          data['match_player_id']!,
          _matchPlayerIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rallyId, matchTeamId, courtPosition};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {rallyId, matchTeamId, matchPlayerId},
  ];
  @override
  DbRallyLineupPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbRallyLineupPlayer(
      rallyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rally_id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      matchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_team_id'],
      )!,
      courtPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}court_position'],
      )!,
      matchPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_player_id'],
      ),
    );
  }

  @override
  $RallyLineupPlayersTable createAlias(String alias) {
    return $RallyLineupPlayersTable(attachedDatabase, alias);
  }
}

class DbRallyLineupPlayer extends DataClass
    implements Insertable<DbRallyLineupPlayer> {
  final int rallyId;
  final int matchId;
  final int matchTeamId;
  final int courtPosition;
  final int? matchPlayerId;
  const DbRallyLineupPlayer({
    required this.rallyId,
    required this.matchId,
    required this.matchTeamId,
    required this.courtPosition,
    this.matchPlayerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rally_id'] = Variable<int>(rallyId);
    map['match_id'] = Variable<int>(matchId);
    map['match_team_id'] = Variable<int>(matchTeamId);
    map['court_position'] = Variable<int>(courtPosition);
    if (!nullToAbsent || matchPlayerId != null) {
      map['match_player_id'] = Variable<int>(matchPlayerId);
    }
    return map;
  }

  RallyLineupPlayersCompanion toCompanion(bool nullToAbsent) {
    return RallyLineupPlayersCompanion(
      rallyId: Value(rallyId),
      matchId: Value(matchId),
      matchTeamId: Value(matchTeamId),
      courtPosition: Value(courtPosition),
      matchPlayerId: matchPlayerId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchPlayerId),
    );
  }

  factory DbRallyLineupPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbRallyLineupPlayer(
      rallyId: serializer.fromJson<int>(json['rallyId']),
      matchId: serializer.fromJson<int>(json['matchId']),
      matchTeamId: serializer.fromJson<int>(json['matchTeamId']),
      courtPosition: serializer.fromJson<int>(json['courtPosition']),
      matchPlayerId: serializer.fromJson<int?>(json['matchPlayerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rallyId': serializer.toJson<int>(rallyId),
      'matchId': serializer.toJson<int>(matchId),
      'matchTeamId': serializer.toJson<int>(matchTeamId),
      'courtPosition': serializer.toJson<int>(courtPosition),
      'matchPlayerId': serializer.toJson<int?>(matchPlayerId),
    };
  }

  DbRallyLineupPlayer copyWith({
    int? rallyId,
    int? matchId,
    int? matchTeamId,
    int? courtPosition,
    Value<int?> matchPlayerId = const Value.absent(),
  }) => DbRallyLineupPlayer(
    rallyId: rallyId ?? this.rallyId,
    matchId: matchId ?? this.matchId,
    matchTeamId: matchTeamId ?? this.matchTeamId,
    courtPosition: courtPosition ?? this.courtPosition,
    matchPlayerId: matchPlayerId.present
        ? matchPlayerId.value
        : this.matchPlayerId,
  );
  DbRallyLineupPlayer copyWithCompanion(RallyLineupPlayersCompanion data) {
    return DbRallyLineupPlayer(
      rallyId: data.rallyId.present ? data.rallyId.value : this.rallyId,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      matchTeamId: data.matchTeamId.present
          ? data.matchTeamId.value
          : this.matchTeamId,
      courtPosition: data.courtPosition.present
          ? data.courtPosition.value
          : this.courtPosition,
      matchPlayerId: data.matchPlayerId.present
          ? data.matchPlayerId.value
          : this.matchPlayerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbRallyLineupPlayer(')
          ..write('rallyId: $rallyId, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('courtPosition: $courtPosition, ')
          ..write('matchPlayerId: $matchPlayerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rallyId, matchId, matchTeamId, courtPosition, matchPlayerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbRallyLineupPlayer &&
          other.rallyId == this.rallyId &&
          other.matchId == this.matchId &&
          other.matchTeamId == this.matchTeamId &&
          other.courtPosition == this.courtPosition &&
          other.matchPlayerId == this.matchPlayerId);
}

class RallyLineupPlayersCompanion extends UpdateCompanion<DbRallyLineupPlayer> {
  final Value<int> rallyId;
  final Value<int> matchId;
  final Value<int> matchTeamId;
  final Value<int> courtPosition;
  final Value<int?> matchPlayerId;
  final Value<int> rowid;
  const RallyLineupPlayersCompanion({
    this.rallyId = const Value.absent(),
    this.matchId = const Value.absent(),
    this.matchTeamId = const Value.absent(),
    this.courtPosition = const Value.absent(),
    this.matchPlayerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RallyLineupPlayersCompanion.insert({
    required int rallyId,
    required int matchId,
    required int matchTeamId,
    required int courtPosition,
    this.matchPlayerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : rallyId = Value(rallyId),
       matchId = Value(matchId),
       matchTeamId = Value(matchTeamId),
       courtPosition = Value(courtPosition);
  static Insertable<DbRallyLineupPlayer> custom({
    Expression<int>? rallyId,
    Expression<int>? matchId,
    Expression<int>? matchTeamId,
    Expression<int>? courtPosition,
    Expression<int>? matchPlayerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rallyId != null) 'rally_id': rallyId,
      if (matchId != null) 'match_id': matchId,
      if (matchTeamId != null) 'match_team_id': matchTeamId,
      if (courtPosition != null) 'court_position': courtPosition,
      if (matchPlayerId != null) 'match_player_id': matchPlayerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RallyLineupPlayersCompanion copyWith({
    Value<int>? rallyId,
    Value<int>? matchId,
    Value<int>? matchTeamId,
    Value<int>? courtPosition,
    Value<int?>? matchPlayerId,
    Value<int>? rowid,
  }) {
    return RallyLineupPlayersCompanion(
      rallyId: rallyId ?? this.rallyId,
      matchId: matchId ?? this.matchId,
      matchTeamId: matchTeamId ?? this.matchTeamId,
      courtPosition: courtPosition ?? this.courtPosition,
      matchPlayerId: matchPlayerId ?? this.matchPlayerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rallyId.present) {
      map['rally_id'] = Variable<int>(rallyId.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (matchTeamId.present) {
      map['match_team_id'] = Variable<int>(matchTeamId.value);
    }
    if (courtPosition.present) {
      map['court_position'] = Variable<int>(courtPosition.value);
    }
    if (matchPlayerId.present) {
      map['match_player_id'] = Variable<int>(matchPlayerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RallyLineupPlayersCompanion(')
          ..write('rallyId: $rallyId, ')
          ..write('matchId: $matchId, ')
          ..write('matchTeamId: $matchTeamId, ')
          ..write('courtPosition: $courtPosition, ')
          ..write('matchPlayerId: $matchPlayerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchLogEntriesTable extends MatchLogEntries
    with TableInfo<$MatchLogEntriesTable, DbMatchLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchLogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _targetLogEntryIdMeta = const VerificationMeta(
    'targetLogEntryId',
  );
  @override
  late final GeneratedColumn<int> targetLogEntryId = GeneratedColumn<int>(
    'target_log_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetKindMeta = const VerificationMeta(
    'targetKind',
  );
  @override
  late final GeneratedColumn<String> targetKind = GeneratedColumn<String>(
    'target_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
    'target_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    sequence,
    kind,
    targetLogEntryId,
    targetKind,
    targetValue,
    occurredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('target_log_entry_id')) {
      context.handle(
        _targetLogEntryIdMeta,
        targetLogEntryId.isAcceptableOrUnknown(
          data['target_log_entry_id']!,
          _targetLogEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('target_kind')) {
      context.handle(
        _targetKindMeta,
        targetKind.isAcceptableOrUnknown(data['target_kind']!, _targetKindMeta),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, sequence},
    {id, matchId},
  ];
  @override
  DbMatchLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchLogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      targetLogEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_log_entry_id'],
      ),
      targetKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_kind'],
      ),
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_value'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
    );
  }

  @override
  $MatchLogEntriesTable createAlias(String alias) {
    return $MatchLogEntriesTable(attachedDatabase, alias);
  }
}

class DbMatchLogEntry extends DataClass implements Insertable<DbMatchLogEntry> {
  final int id;
  final int matchId;
  final int sequence;
  final String kind;
  final int? targetLogEntryId;
  final String? targetKind;
  final int? targetValue;
  final int occurredAt;
  const DbMatchLogEntry({
    required this.id,
    required this.matchId,
    required this.sequence,
    required this.kind,
    this.targetLogEntryId,
    this.targetKind,
    this.targetValue,
    required this.occurredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['sequence'] = Variable<int>(sequence);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || targetLogEntryId != null) {
      map['target_log_entry_id'] = Variable<int>(targetLogEntryId);
    }
    if (!nullToAbsent || targetKind != null) {
      map['target_kind'] = Variable<String>(targetKind);
    }
    if (!nullToAbsent || targetValue != null) {
      map['target_value'] = Variable<int>(targetValue);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    return map;
  }

  MatchLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return MatchLogEntriesCompanion(
      id: Value(id),
      matchId: Value(matchId),
      sequence: Value(sequence),
      kind: Value(kind),
      targetLogEntryId: targetLogEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetLogEntryId),
      targetKind: targetKind == null && nullToAbsent
          ? const Value.absent()
          : Value(targetKind),
      targetValue: targetValue == null && nullToAbsent
          ? const Value.absent()
          : Value(targetValue),
      occurredAt: Value(occurredAt),
    );
  }

  factory DbMatchLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchLogEntry(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      kind: serializer.fromJson<String>(json['kind']),
      targetLogEntryId: serializer.fromJson<int?>(json['targetLogEntryId']),
      targetKind: serializer.fromJson<String?>(json['targetKind']),
      targetValue: serializer.fromJson<int?>(json['targetValue']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'sequence': serializer.toJson<int>(sequence),
      'kind': serializer.toJson<String>(kind),
      'targetLogEntryId': serializer.toJson<int?>(targetLogEntryId),
      'targetKind': serializer.toJson<String?>(targetKind),
      'targetValue': serializer.toJson<int?>(targetValue),
      'occurredAt': serializer.toJson<int>(occurredAt),
    };
  }

  DbMatchLogEntry copyWith({
    int? id,
    int? matchId,
    int? sequence,
    String? kind,
    Value<int?> targetLogEntryId = const Value.absent(),
    Value<String?> targetKind = const Value.absent(),
    Value<int?> targetValue = const Value.absent(),
    int? occurredAt,
  }) => DbMatchLogEntry(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    sequence: sequence ?? this.sequence,
    kind: kind ?? this.kind,
    targetLogEntryId: targetLogEntryId.present
        ? targetLogEntryId.value
        : this.targetLogEntryId,
    targetKind: targetKind.present ? targetKind.value : this.targetKind,
    targetValue: targetValue.present ? targetValue.value : this.targetValue,
    occurredAt: occurredAt ?? this.occurredAt,
  );
  DbMatchLogEntry copyWithCompanion(MatchLogEntriesCompanion data) {
    return DbMatchLogEntry(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      kind: data.kind.present ? data.kind.value : this.kind,
      targetLogEntryId: data.targetLogEntryId.present
          ? data.targetLogEntryId.value
          : this.targetLogEntryId,
      targetKind: data.targetKind.present
          ? data.targetKind.value
          : this.targetKind,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchLogEntry(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('sequence: $sequence, ')
          ..write('kind: $kind, ')
          ..write('targetLogEntryId: $targetLogEntryId, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetValue: $targetValue, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    sequence,
    kind,
    targetLogEntryId,
    targetKind,
    targetValue,
    occurredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchLogEntry &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.sequence == this.sequence &&
          other.kind == this.kind &&
          other.targetLogEntryId == this.targetLogEntryId &&
          other.targetKind == this.targetKind &&
          other.targetValue == this.targetValue &&
          other.occurredAt == this.occurredAt);
}

class MatchLogEntriesCompanion extends UpdateCompanion<DbMatchLogEntry> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> sequence;
  final Value<String> kind;
  final Value<int?> targetLogEntryId;
  final Value<String?> targetKind;
  final Value<int?> targetValue;
  final Value<int> occurredAt;
  const MatchLogEntriesCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.kind = const Value.absent(),
    this.targetLogEntryId = const Value.absent(),
    this.targetKind = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.occurredAt = const Value.absent(),
  });
  MatchLogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int sequence,
    required String kind,
    this.targetLogEntryId = const Value.absent(),
    this.targetKind = const Value.absent(),
    this.targetValue = const Value.absent(),
    required int occurredAt,
  }) : matchId = Value(matchId),
       sequence = Value(sequence),
       kind = Value(kind),
       occurredAt = Value(occurredAt);
  static Insertable<DbMatchLogEntry> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? sequence,
    Expression<String>? kind,
    Expression<int>? targetLogEntryId,
    Expression<String>? targetKind,
    Expression<int>? targetValue,
    Expression<int>? occurredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (sequence != null) 'sequence': sequence,
      if (kind != null) 'kind': kind,
      if (targetLogEntryId != null) 'target_log_entry_id': targetLogEntryId,
      if (targetKind != null) 'target_kind': targetKind,
      if (targetValue != null) 'target_value': targetValue,
      if (occurredAt != null) 'occurred_at': occurredAt,
    });
  }

  MatchLogEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? sequence,
    Value<String>? kind,
    Value<int?>? targetLogEntryId,
    Value<String?>? targetKind,
    Value<int?>? targetValue,
    Value<int>? occurredAt,
  }) {
    return MatchLogEntriesCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      sequence: sequence ?? this.sequence,
      kind: kind ?? this.kind,
      targetLogEntryId: targetLogEntryId ?? this.targetLogEntryId,
      targetKind: targetKind ?? this.targetKind,
      targetValue: targetValue ?? this.targetValue,
      occurredAt: occurredAt ?? this.occurredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (targetLogEntryId.present) {
      map['target_log_entry_id'] = Variable<int>(targetLogEntryId.value);
    }
    if (targetKind.present) {
      map['target_kind'] = Variable<String>(targetKind.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchLogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('sequence: $sequence, ')
          ..write('kind: $kind, ')
          ..write('targetLogEntryId: $targetLogEntryId, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetValue: $targetValue, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }
}

class $MatchEventsTable extends MatchEvents
    with TableInfo<$MatchEventsTable, DbMatchEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logEntryIdMeta = const VerificationMeta(
    'logEntryId',
  );
  @override
  late final GeneratedColumn<int> logEntryId = GeneratedColumn<int>(
    'log_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rallyIdMeta = const VerificationMeta(
    'rallyId',
  );
  @override
  late final GeneratedColumn<int> rallyId = GeneratedColumn<int>(
    'rally_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMatchPlayerIdMeta =
      const VerificationMeta('actorMatchPlayerId');
  @override
  late final GeneratedColumn<int> actorMatchPlayerId = GeneratedColumn<int>(
    'actor_match_player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorMatchTeamIdMeta = const VerificationMeta(
    'actorMatchTeamId',
  );
  @override
  late final GeneratedColumn<int> actorMatchTeamId = GeneratedColumn<int>(
    'actor_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _faultingMatchTeamIdMeta =
      const VerificationMeta('faultingMatchTeamId');
  @override
  late final GeneratedColumn<int> faultingMatchTeamId = GeneratedColumn<int>(
    'faulting_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointWinnerMatchTeamIdMeta =
      const VerificationMeta('pointWinnerMatchTeamId');
  @override
  late final GeneratedColumn<int> pointWinnerMatchTeamId = GeneratedColumn<int>(
    'point_winner_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtMatchTeamIdMeta = const VerificationMeta(
    'courtMatchTeamId',
  );
  @override
  late final GeneratedColumn<int> courtMatchTeamId = GeneratedColumn<int>(
    'court_match_team_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtUMeta = const VerificationMeta('courtU');
  @override
  late final GeneratedColumn<double> courtU = GeneratedColumn<double>(
    'court_u',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtVMeta = const VerificationMeta('courtV');
  @override
  late final GeneratedColumn<double> courtV = GeneratedColumn<double>(
    'court_v',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courtEndAtCaptureMeta = const VerificationMeta(
    'courtEndAtCapture',
  );
  @override
  late final GeneratedColumn<String> courtEndAtCapture =
      GeneratedColumn<String>(
        'court_end_at_capture',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _kayaPointsAfterMeta = const VerificationMeta(
    'kayaPointsAfter',
  );
  @override
  late final GeneratedColumn<int> kayaPointsAfter = GeneratedColumn<int>(
    'kaya_points_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rivalPointsAfterMeta = const VerificationMeta(
    'rivalPointsAfter',
  );
  @override
  late final GeneratedColumn<int> rivalPointsAfter = GeneratedColumn<int>(
    'rival_points_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchId,
    logEntryId,
    rallyId,
    eventType,
    actorMatchPlayerId,
    actorMatchTeamId,
    faultingMatchTeamId,
    pointWinnerMatchTeamId,
    courtMatchTeamId,
    courtU,
    courtV,
    courtEndAtCapture,
    kayaPointsAfter,
    rivalPointsAfter,
    occurredAt,
    metadataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('log_entry_id')) {
      context.handle(
        _logEntryIdMeta,
        logEntryId.isAcceptableOrUnknown(
          data['log_entry_id']!,
          _logEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logEntryIdMeta);
    }
    if (data.containsKey('rally_id')) {
      context.handle(
        _rallyIdMeta,
        rallyId.isAcceptableOrUnknown(data['rally_id']!, _rallyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rallyIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('actor_match_player_id')) {
      context.handle(
        _actorMatchPlayerIdMeta,
        actorMatchPlayerId.isAcceptableOrUnknown(
          data['actor_match_player_id']!,
          _actorMatchPlayerIdMeta,
        ),
      );
    }
    if (data.containsKey('actor_match_team_id')) {
      context.handle(
        _actorMatchTeamIdMeta,
        actorMatchTeamId.isAcceptableOrUnknown(
          data['actor_match_team_id']!,
          _actorMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('faulting_match_team_id')) {
      context.handle(
        _faultingMatchTeamIdMeta,
        faultingMatchTeamId.isAcceptableOrUnknown(
          data['faulting_match_team_id']!,
          _faultingMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('point_winner_match_team_id')) {
      context.handle(
        _pointWinnerMatchTeamIdMeta,
        pointWinnerMatchTeamId.isAcceptableOrUnknown(
          data['point_winner_match_team_id']!,
          _pointWinnerMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('court_match_team_id')) {
      context.handle(
        _courtMatchTeamIdMeta,
        courtMatchTeamId.isAcceptableOrUnknown(
          data['court_match_team_id']!,
          _courtMatchTeamIdMeta,
        ),
      );
    }
    if (data.containsKey('court_u')) {
      context.handle(
        _courtUMeta,
        courtU.isAcceptableOrUnknown(data['court_u']!, _courtUMeta),
      );
    }
    if (data.containsKey('court_v')) {
      context.handle(
        _courtVMeta,
        courtV.isAcceptableOrUnknown(data['court_v']!, _courtVMeta),
      );
    }
    if (data.containsKey('court_end_at_capture')) {
      context.handle(
        _courtEndAtCaptureMeta,
        courtEndAtCapture.isAcceptableOrUnknown(
          data['court_end_at_capture']!,
          _courtEndAtCaptureMeta,
        ),
      );
    }
    if (data.containsKey('kaya_points_after')) {
      context.handle(
        _kayaPointsAfterMeta,
        kayaPointsAfter.isAcceptableOrUnknown(
          data['kaya_points_after']!,
          _kayaPointsAfterMeta,
        ),
      );
    }
    if (data.containsKey('rival_points_after')) {
      context.handle(
        _rivalPointsAfterMeta,
        rivalPointsAfter.isAcceptableOrUnknown(
          data['rival_points_after']!,
          _rivalPointsAfterMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {logEntryId},
  ];
  @override
  DbMatchEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      logEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}log_entry_id'],
      )!,
      rallyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rally_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      actorMatchPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actor_match_player_id'],
      ),
      actorMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actor_match_team_id'],
      ),
      faultingMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}faulting_match_team_id'],
      ),
      pointWinnerMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}point_winner_match_team_id'],
      ),
      courtMatchTeamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}court_match_team_id'],
      ),
      courtU: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}court_u'],
      ),
      courtV: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}court_v'],
      ),
      courtEndAtCapture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}court_end_at_capture'],
      ),
      kayaPointsAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kaya_points_after'],
      ),
      rivalPointsAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rival_points_after'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
    );
  }

  @override
  $MatchEventsTable createAlias(String alias) {
    return $MatchEventsTable(attachedDatabase, alias);
  }
}

class DbMatchEvent extends DataClass implements Insertable<DbMatchEvent> {
  final int id;
  final int matchId;
  final int logEntryId;
  final int rallyId;
  final String eventType;
  final int? actorMatchPlayerId;
  final int? actorMatchTeamId;
  final int? faultingMatchTeamId;
  final int? pointWinnerMatchTeamId;

  /// The match participant whose court half contains this event's location.
  final int? courtMatchTeamId;

  /// `courtU`: that team's end line (0) toward the net (1).
  final double? courtU;

  /// `courtV`: that team's left sideline (0) to right sideline (1), facing net.
  final double? courtV;

  /// Physical left/right end occupied by `courtMatchTeamId` when captured.
  final String? courtEndAtCapture;
  final int? kayaPointsAfter;
  final int? rivalPointsAfter;
  final int occurredAt;
  final String? metadataJson;
  const DbMatchEvent({
    required this.id,
    required this.matchId,
    required this.logEntryId,
    required this.rallyId,
    required this.eventType,
    this.actorMatchPlayerId,
    this.actorMatchTeamId,
    this.faultingMatchTeamId,
    this.pointWinnerMatchTeamId,
    this.courtMatchTeamId,
    this.courtU,
    this.courtV,
    this.courtEndAtCapture,
    this.kayaPointsAfter,
    this.rivalPointsAfter,
    required this.occurredAt,
    this.metadataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['log_entry_id'] = Variable<int>(logEntryId);
    map['rally_id'] = Variable<int>(rallyId);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || actorMatchPlayerId != null) {
      map['actor_match_player_id'] = Variable<int>(actorMatchPlayerId);
    }
    if (!nullToAbsent || actorMatchTeamId != null) {
      map['actor_match_team_id'] = Variable<int>(actorMatchTeamId);
    }
    if (!nullToAbsent || faultingMatchTeamId != null) {
      map['faulting_match_team_id'] = Variable<int>(faultingMatchTeamId);
    }
    if (!nullToAbsent || pointWinnerMatchTeamId != null) {
      map['point_winner_match_team_id'] = Variable<int>(pointWinnerMatchTeamId);
    }
    if (!nullToAbsent || courtMatchTeamId != null) {
      map['court_match_team_id'] = Variable<int>(courtMatchTeamId);
    }
    if (!nullToAbsent || courtU != null) {
      map['court_u'] = Variable<double>(courtU);
    }
    if (!nullToAbsent || courtV != null) {
      map['court_v'] = Variable<double>(courtV);
    }
    if (!nullToAbsent || courtEndAtCapture != null) {
      map['court_end_at_capture'] = Variable<String>(courtEndAtCapture);
    }
    if (!nullToAbsent || kayaPointsAfter != null) {
      map['kaya_points_after'] = Variable<int>(kayaPointsAfter);
    }
    if (!nullToAbsent || rivalPointsAfter != null) {
      map['rival_points_after'] = Variable<int>(rivalPointsAfter);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    return map;
  }

  MatchEventsCompanion toCompanion(bool nullToAbsent) {
    return MatchEventsCompanion(
      id: Value(id),
      matchId: Value(matchId),
      logEntryId: Value(logEntryId),
      rallyId: Value(rallyId),
      eventType: Value(eventType),
      actorMatchPlayerId: actorMatchPlayerId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorMatchPlayerId),
      actorMatchTeamId: actorMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorMatchTeamId),
      faultingMatchTeamId: faultingMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(faultingMatchTeamId),
      pointWinnerMatchTeamId: pointWinnerMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(pointWinnerMatchTeamId),
      courtMatchTeamId: courtMatchTeamId == null && nullToAbsent
          ? const Value.absent()
          : Value(courtMatchTeamId),
      courtU: courtU == null && nullToAbsent
          ? const Value.absent()
          : Value(courtU),
      courtV: courtV == null && nullToAbsent
          ? const Value.absent()
          : Value(courtV),
      courtEndAtCapture: courtEndAtCapture == null && nullToAbsent
          ? const Value.absent()
          : Value(courtEndAtCapture),
      kayaPointsAfter: kayaPointsAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(kayaPointsAfter),
      rivalPointsAfter: rivalPointsAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(rivalPointsAfter),
      occurredAt: Value(occurredAt),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
    );
  }

  factory DbMatchEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchEvent(
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      logEntryId: serializer.fromJson<int>(json['logEntryId']),
      rallyId: serializer.fromJson<int>(json['rallyId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      actorMatchPlayerId: serializer.fromJson<int?>(json['actorMatchPlayerId']),
      actorMatchTeamId: serializer.fromJson<int?>(json['actorMatchTeamId']),
      faultingMatchTeamId: serializer.fromJson<int?>(
        json['faultingMatchTeamId'],
      ),
      pointWinnerMatchTeamId: serializer.fromJson<int?>(
        json['pointWinnerMatchTeamId'],
      ),
      courtMatchTeamId: serializer.fromJson<int?>(json['courtMatchTeamId']),
      courtU: serializer.fromJson<double?>(json['courtU']),
      courtV: serializer.fromJson<double?>(json['courtV']),
      courtEndAtCapture: serializer.fromJson<String?>(
        json['courtEndAtCapture'],
      ),
      kayaPointsAfter: serializer.fromJson<int?>(json['kayaPointsAfter']),
      rivalPointsAfter: serializer.fromJson<int?>(json['rivalPointsAfter']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'logEntryId': serializer.toJson<int>(logEntryId),
      'rallyId': serializer.toJson<int>(rallyId),
      'eventType': serializer.toJson<String>(eventType),
      'actorMatchPlayerId': serializer.toJson<int?>(actorMatchPlayerId),
      'actorMatchTeamId': serializer.toJson<int?>(actorMatchTeamId),
      'faultingMatchTeamId': serializer.toJson<int?>(faultingMatchTeamId),
      'pointWinnerMatchTeamId': serializer.toJson<int?>(pointWinnerMatchTeamId),
      'courtMatchTeamId': serializer.toJson<int?>(courtMatchTeamId),
      'courtU': serializer.toJson<double?>(courtU),
      'courtV': serializer.toJson<double?>(courtV),
      'courtEndAtCapture': serializer.toJson<String?>(courtEndAtCapture),
      'kayaPointsAfter': serializer.toJson<int?>(kayaPointsAfter),
      'rivalPointsAfter': serializer.toJson<int?>(rivalPointsAfter),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'metadataJson': serializer.toJson<String?>(metadataJson),
    };
  }

  DbMatchEvent copyWith({
    int? id,
    int? matchId,
    int? logEntryId,
    int? rallyId,
    String? eventType,
    Value<int?> actorMatchPlayerId = const Value.absent(),
    Value<int?> actorMatchTeamId = const Value.absent(),
    Value<int?> faultingMatchTeamId = const Value.absent(),
    Value<int?> pointWinnerMatchTeamId = const Value.absent(),
    Value<int?> courtMatchTeamId = const Value.absent(),
    Value<double?> courtU = const Value.absent(),
    Value<double?> courtV = const Value.absent(),
    Value<String?> courtEndAtCapture = const Value.absent(),
    Value<int?> kayaPointsAfter = const Value.absent(),
    Value<int?> rivalPointsAfter = const Value.absent(),
    int? occurredAt,
    Value<String?> metadataJson = const Value.absent(),
  }) => DbMatchEvent(
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    logEntryId: logEntryId ?? this.logEntryId,
    rallyId: rallyId ?? this.rallyId,
    eventType: eventType ?? this.eventType,
    actorMatchPlayerId: actorMatchPlayerId.present
        ? actorMatchPlayerId.value
        : this.actorMatchPlayerId,
    actorMatchTeamId: actorMatchTeamId.present
        ? actorMatchTeamId.value
        : this.actorMatchTeamId,
    faultingMatchTeamId: faultingMatchTeamId.present
        ? faultingMatchTeamId.value
        : this.faultingMatchTeamId,
    pointWinnerMatchTeamId: pointWinnerMatchTeamId.present
        ? pointWinnerMatchTeamId.value
        : this.pointWinnerMatchTeamId,
    courtMatchTeamId: courtMatchTeamId.present
        ? courtMatchTeamId.value
        : this.courtMatchTeamId,
    courtU: courtU.present ? courtU.value : this.courtU,
    courtV: courtV.present ? courtV.value : this.courtV,
    courtEndAtCapture: courtEndAtCapture.present
        ? courtEndAtCapture.value
        : this.courtEndAtCapture,
    kayaPointsAfter: kayaPointsAfter.present
        ? kayaPointsAfter.value
        : this.kayaPointsAfter,
    rivalPointsAfter: rivalPointsAfter.present
        ? rivalPointsAfter.value
        : this.rivalPointsAfter,
    occurredAt: occurredAt ?? this.occurredAt,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
  );
  DbMatchEvent copyWithCompanion(MatchEventsCompanion data) {
    return DbMatchEvent(
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      logEntryId: data.logEntryId.present
          ? data.logEntryId.value
          : this.logEntryId,
      rallyId: data.rallyId.present ? data.rallyId.value : this.rallyId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      actorMatchPlayerId: data.actorMatchPlayerId.present
          ? data.actorMatchPlayerId.value
          : this.actorMatchPlayerId,
      actorMatchTeamId: data.actorMatchTeamId.present
          ? data.actorMatchTeamId.value
          : this.actorMatchTeamId,
      faultingMatchTeamId: data.faultingMatchTeamId.present
          ? data.faultingMatchTeamId.value
          : this.faultingMatchTeamId,
      pointWinnerMatchTeamId: data.pointWinnerMatchTeamId.present
          ? data.pointWinnerMatchTeamId.value
          : this.pointWinnerMatchTeamId,
      courtMatchTeamId: data.courtMatchTeamId.present
          ? data.courtMatchTeamId.value
          : this.courtMatchTeamId,
      courtU: data.courtU.present ? data.courtU.value : this.courtU,
      courtV: data.courtV.present ? data.courtV.value : this.courtV,
      courtEndAtCapture: data.courtEndAtCapture.present
          ? data.courtEndAtCapture.value
          : this.courtEndAtCapture,
      kayaPointsAfter: data.kayaPointsAfter.present
          ? data.kayaPointsAfter.value
          : this.kayaPointsAfter,
      rivalPointsAfter: data.rivalPointsAfter.present
          ? data.rivalPointsAfter.value
          : this.rivalPointsAfter,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchEvent(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('logEntryId: $logEntryId, ')
          ..write('rallyId: $rallyId, ')
          ..write('eventType: $eventType, ')
          ..write('actorMatchPlayerId: $actorMatchPlayerId, ')
          ..write('actorMatchTeamId: $actorMatchTeamId, ')
          ..write('faultingMatchTeamId: $faultingMatchTeamId, ')
          ..write('pointWinnerMatchTeamId: $pointWinnerMatchTeamId, ')
          ..write('courtMatchTeamId: $courtMatchTeamId, ')
          ..write('courtU: $courtU, ')
          ..write('courtV: $courtV, ')
          ..write('courtEndAtCapture: $courtEndAtCapture, ')
          ..write('kayaPointsAfter: $kayaPointsAfter, ')
          ..write('rivalPointsAfter: $rivalPointsAfter, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    matchId,
    logEntryId,
    rallyId,
    eventType,
    actorMatchPlayerId,
    actorMatchTeamId,
    faultingMatchTeamId,
    pointWinnerMatchTeamId,
    courtMatchTeamId,
    courtU,
    courtV,
    courtEndAtCapture,
    kayaPointsAfter,
    rivalPointsAfter,
    occurredAt,
    metadataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchEvent &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.logEntryId == this.logEntryId &&
          other.rallyId == this.rallyId &&
          other.eventType == this.eventType &&
          other.actorMatchPlayerId == this.actorMatchPlayerId &&
          other.actorMatchTeamId == this.actorMatchTeamId &&
          other.faultingMatchTeamId == this.faultingMatchTeamId &&
          other.pointWinnerMatchTeamId == this.pointWinnerMatchTeamId &&
          other.courtMatchTeamId == this.courtMatchTeamId &&
          other.courtU == this.courtU &&
          other.courtV == this.courtV &&
          other.courtEndAtCapture == this.courtEndAtCapture &&
          other.kayaPointsAfter == this.kayaPointsAfter &&
          other.rivalPointsAfter == this.rivalPointsAfter &&
          other.occurredAt == this.occurredAt &&
          other.metadataJson == this.metadataJson);
}

class MatchEventsCompanion extends UpdateCompanion<DbMatchEvent> {
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> logEntryId;
  final Value<int> rallyId;
  final Value<String> eventType;
  final Value<int?> actorMatchPlayerId;
  final Value<int?> actorMatchTeamId;
  final Value<int?> faultingMatchTeamId;
  final Value<int?> pointWinnerMatchTeamId;
  final Value<int?> courtMatchTeamId;
  final Value<double?> courtU;
  final Value<double?> courtV;
  final Value<String?> courtEndAtCapture;
  final Value<int?> kayaPointsAfter;
  final Value<int?> rivalPointsAfter;
  final Value<int> occurredAt;
  final Value<String?> metadataJson;
  const MatchEventsCompanion({
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.logEntryId = const Value.absent(),
    this.rallyId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.actorMatchPlayerId = const Value.absent(),
    this.actorMatchTeamId = const Value.absent(),
    this.faultingMatchTeamId = const Value.absent(),
    this.pointWinnerMatchTeamId = const Value.absent(),
    this.courtMatchTeamId = const Value.absent(),
    this.courtU = const Value.absent(),
    this.courtV = const Value.absent(),
    this.courtEndAtCapture = const Value.absent(),
    this.kayaPointsAfter = const Value.absent(),
    this.rivalPointsAfter = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.metadataJson = const Value.absent(),
  });
  MatchEventsCompanion.insert({
    this.id = const Value.absent(),
    required int matchId,
    required int logEntryId,
    required int rallyId,
    required String eventType,
    this.actorMatchPlayerId = const Value.absent(),
    this.actorMatchTeamId = const Value.absent(),
    this.faultingMatchTeamId = const Value.absent(),
    this.pointWinnerMatchTeamId = const Value.absent(),
    this.courtMatchTeamId = const Value.absent(),
    this.courtU = const Value.absent(),
    this.courtV = const Value.absent(),
    this.courtEndAtCapture = const Value.absent(),
    this.kayaPointsAfter = const Value.absent(),
    this.rivalPointsAfter = const Value.absent(),
    required int occurredAt,
    this.metadataJson = const Value.absent(),
  }) : matchId = Value(matchId),
       logEntryId = Value(logEntryId),
       rallyId = Value(rallyId),
       eventType = Value(eventType),
       occurredAt = Value(occurredAt);
  static Insertable<DbMatchEvent> custom({
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? logEntryId,
    Expression<int>? rallyId,
    Expression<String>? eventType,
    Expression<int>? actorMatchPlayerId,
    Expression<int>? actorMatchTeamId,
    Expression<int>? faultingMatchTeamId,
    Expression<int>? pointWinnerMatchTeamId,
    Expression<int>? courtMatchTeamId,
    Expression<double>? courtU,
    Expression<double>? courtV,
    Expression<String>? courtEndAtCapture,
    Expression<int>? kayaPointsAfter,
    Expression<int>? rivalPointsAfter,
    Expression<int>? occurredAt,
    Expression<String>? metadataJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (logEntryId != null) 'log_entry_id': logEntryId,
      if (rallyId != null) 'rally_id': rallyId,
      if (eventType != null) 'event_type': eventType,
      if (actorMatchPlayerId != null)
        'actor_match_player_id': actorMatchPlayerId,
      if (actorMatchTeamId != null) 'actor_match_team_id': actorMatchTeamId,
      if (faultingMatchTeamId != null)
        'faulting_match_team_id': faultingMatchTeamId,
      if (pointWinnerMatchTeamId != null)
        'point_winner_match_team_id': pointWinnerMatchTeamId,
      if (courtMatchTeamId != null) 'court_match_team_id': courtMatchTeamId,
      if (courtU != null) 'court_u': courtU,
      if (courtV != null) 'court_v': courtV,
      if (courtEndAtCapture != null) 'court_end_at_capture': courtEndAtCapture,
      if (kayaPointsAfter != null) 'kaya_points_after': kayaPointsAfter,
      if (rivalPointsAfter != null) 'rival_points_after': rivalPointsAfter,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (metadataJson != null) 'metadata_json': metadataJson,
    });
  }

  MatchEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? logEntryId,
    Value<int>? rallyId,
    Value<String>? eventType,
    Value<int?>? actorMatchPlayerId,
    Value<int?>? actorMatchTeamId,
    Value<int?>? faultingMatchTeamId,
    Value<int?>? pointWinnerMatchTeamId,
    Value<int?>? courtMatchTeamId,
    Value<double?>? courtU,
    Value<double?>? courtV,
    Value<String?>? courtEndAtCapture,
    Value<int?>? kayaPointsAfter,
    Value<int?>? rivalPointsAfter,
    Value<int>? occurredAt,
    Value<String?>? metadataJson,
  }) {
    return MatchEventsCompanion(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      logEntryId: logEntryId ?? this.logEntryId,
      rallyId: rallyId ?? this.rallyId,
      eventType: eventType ?? this.eventType,
      actorMatchPlayerId: actorMatchPlayerId ?? this.actorMatchPlayerId,
      actorMatchTeamId: actorMatchTeamId ?? this.actorMatchTeamId,
      faultingMatchTeamId: faultingMatchTeamId ?? this.faultingMatchTeamId,
      pointWinnerMatchTeamId:
          pointWinnerMatchTeamId ?? this.pointWinnerMatchTeamId,
      courtMatchTeamId: courtMatchTeamId ?? this.courtMatchTeamId,
      courtU: courtU ?? this.courtU,
      courtV: courtV ?? this.courtV,
      courtEndAtCapture: courtEndAtCapture ?? this.courtEndAtCapture,
      kayaPointsAfter: kayaPointsAfter ?? this.kayaPointsAfter,
      rivalPointsAfter: rivalPointsAfter ?? this.rivalPointsAfter,
      occurredAt: occurredAt ?? this.occurredAt,
      metadataJson: metadataJson ?? this.metadataJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (logEntryId.present) {
      map['log_entry_id'] = Variable<int>(logEntryId.value);
    }
    if (rallyId.present) {
      map['rally_id'] = Variable<int>(rallyId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (actorMatchPlayerId.present) {
      map['actor_match_player_id'] = Variable<int>(actorMatchPlayerId.value);
    }
    if (actorMatchTeamId.present) {
      map['actor_match_team_id'] = Variable<int>(actorMatchTeamId.value);
    }
    if (faultingMatchTeamId.present) {
      map['faulting_match_team_id'] = Variable<int>(faultingMatchTeamId.value);
    }
    if (pointWinnerMatchTeamId.present) {
      map['point_winner_match_team_id'] = Variable<int>(
        pointWinnerMatchTeamId.value,
      );
    }
    if (courtMatchTeamId.present) {
      map['court_match_team_id'] = Variable<int>(courtMatchTeamId.value);
    }
    if (courtU.present) {
      map['court_u'] = Variable<double>(courtU.value);
    }
    if (courtV.present) {
      map['court_v'] = Variable<double>(courtV.value);
    }
    if (courtEndAtCapture.present) {
      map['court_end_at_capture'] = Variable<String>(courtEndAtCapture.value);
    }
    if (kayaPointsAfter.present) {
      map['kaya_points_after'] = Variable<int>(kayaPointsAfter.value);
    }
    if (rivalPointsAfter.present) {
      map['rival_points_after'] = Variable<int>(rivalPointsAfter.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchEventsCompanion(')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('logEntryId: $logEntryId, ')
          ..write('rallyId: $rallyId, ')
          ..write('eventType: $eventType, ')
          ..write('actorMatchPlayerId: $actorMatchPlayerId, ')
          ..write('actorMatchTeamId: $actorMatchTeamId, ')
          ..write('faultingMatchTeamId: $faultingMatchTeamId, ')
          ..write('pointWinnerMatchTeamId: $pointWinnerMatchTeamId, ')
          ..write('courtMatchTeamId: $courtMatchTeamId, ')
          ..write('courtU: $courtU, ')
          ..write('courtV: $courtV, ')
          ..write('courtEndAtCapture: $courtEndAtCapture, ')
          ..write('kayaPointsAfter: $kayaPointsAfter, ')
          ..write('rivalPointsAfter: $rivalPointsAfter, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }
}

class $MatchStateSnapshotsTable extends MatchStateSnapshots
    with TableInfo<$MatchStateSnapshotsTable, DbMatchStateSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchStateSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _currentSetIdMeta = const VerificationMeta(
    'currentSetId',
  );
  @override
  late final GeneratedColumn<int> currentSetId = GeneratedColumn<int>(
    'current_set_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatVersionMeta = const VerificationMeta(
    'formatVersion',
  );
  @override
  late final GeneratedColumn<int> formatVersion = GeneratedColumn<int>(
    'format_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateJsonMeta = const VerificationMeta(
    'stateJson',
  );
  @override
  late final GeneratedColumn<String> stateJson = GeneratedColumn<String>(
    'state_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _undoStackJsonMeta = const VerificationMeta(
    'undoStackJson',
  );
  @override
  late final GeneratedColumn<String> undoStackJson = GeneratedColumn<String>(
    'undo_stack_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastLogSequenceMeta = const VerificationMeta(
    'lastLogSequence',
  );
  @override
  late final GeneratedColumn<int> lastLogSequence = GeneratedColumn<int>(
    'last_log_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    matchId,
    currentSetId,
    formatVersion,
    stateJson,
    undoStackJson,
    lastLogSequence,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_state_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMatchStateSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    }
    if (data.containsKey('current_set_id')) {
      context.handle(
        _currentSetIdMeta,
        currentSetId.isAcceptableOrUnknown(
          data['current_set_id']!,
          _currentSetIdMeta,
        ),
      );
    }
    if (data.containsKey('format_version')) {
      context.handle(
        _formatVersionMeta,
        formatVersion.isAcceptableOrUnknown(
          data['format_version']!,
          _formatVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formatVersionMeta);
    }
    if (data.containsKey('state_json')) {
      context.handle(
        _stateJsonMeta,
        stateJson.isAcceptableOrUnknown(data['state_json']!, _stateJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stateJsonMeta);
    }
    if (data.containsKey('undo_stack_json')) {
      context.handle(
        _undoStackJsonMeta,
        undoStackJson.isAcceptableOrUnknown(
          data['undo_stack_json']!,
          _undoStackJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_undoStackJsonMeta);
    }
    if (data.containsKey('last_log_sequence')) {
      context.handle(
        _lastLogSequenceMeta,
        lastLogSequence.isAcceptableOrUnknown(
          data['last_log_sequence']!,
          _lastLogSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastLogSequenceMeta);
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
  Set<GeneratedColumn> get $primaryKey => {matchId};
  @override
  DbMatchStateSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMatchStateSnapshot(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      currentSetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_set_id'],
      ),
      formatVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}format_version'],
      )!,
      stateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_json'],
      )!,
      undoStackJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}undo_stack_json'],
      )!,
      lastLogSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_log_sequence'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MatchStateSnapshotsTable createAlias(String alias) {
    return $MatchStateSnapshotsTable(attachedDatabase, alias);
  }
}

class DbMatchStateSnapshot extends DataClass
    implements Insertable<DbMatchStateSnapshot> {
  final int matchId;
  final int? currentSetId;
  final int formatVersion;
  final String stateJson;
  final String undoStackJson;
  final int lastLogSequence;
  final int updatedAt;
  const DbMatchStateSnapshot({
    required this.matchId,
    this.currentSetId,
    required this.formatVersion,
    required this.stateJson,
    required this.undoStackJson,
    required this.lastLogSequence,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<int>(matchId);
    if (!nullToAbsent || currentSetId != null) {
      map['current_set_id'] = Variable<int>(currentSetId);
    }
    map['format_version'] = Variable<int>(formatVersion);
    map['state_json'] = Variable<String>(stateJson);
    map['undo_stack_json'] = Variable<String>(undoStackJson);
    map['last_log_sequence'] = Variable<int>(lastLogSequence);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MatchStateSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return MatchStateSnapshotsCompanion(
      matchId: Value(matchId),
      currentSetId: currentSetId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentSetId),
      formatVersion: Value(formatVersion),
      stateJson: Value(stateJson),
      undoStackJson: Value(undoStackJson),
      lastLogSequence: Value(lastLogSequence),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbMatchStateSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMatchStateSnapshot(
      matchId: serializer.fromJson<int>(json['matchId']),
      currentSetId: serializer.fromJson<int?>(json['currentSetId']),
      formatVersion: serializer.fromJson<int>(json['formatVersion']),
      stateJson: serializer.fromJson<String>(json['stateJson']),
      undoStackJson: serializer.fromJson<String>(json['undoStackJson']),
      lastLogSequence: serializer.fromJson<int>(json['lastLogSequence']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<int>(matchId),
      'currentSetId': serializer.toJson<int?>(currentSetId),
      'formatVersion': serializer.toJson<int>(formatVersion),
      'stateJson': serializer.toJson<String>(stateJson),
      'undoStackJson': serializer.toJson<String>(undoStackJson),
      'lastLogSequence': serializer.toJson<int>(lastLogSequence),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DbMatchStateSnapshot copyWith({
    int? matchId,
    Value<int?> currentSetId = const Value.absent(),
    int? formatVersion,
    String? stateJson,
    String? undoStackJson,
    int? lastLogSequence,
    int? updatedAt,
  }) => DbMatchStateSnapshot(
    matchId: matchId ?? this.matchId,
    currentSetId: currentSetId.present ? currentSetId.value : this.currentSetId,
    formatVersion: formatVersion ?? this.formatVersion,
    stateJson: stateJson ?? this.stateJson,
    undoStackJson: undoStackJson ?? this.undoStackJson,
    lastLogSequence: lastLogSequence ?? this.lastLogSequence,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbMatchStateSnapshot copyWithCompanion(MatchStateSnapshotsCompanion data) {
    return DbMatchStateSnapshot(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      currentSetId: data.currentSetId.present
          ? data.currentSetId.value
          : this.currentSetId,
      formatVersion: data.formatVersion.present
          ? data.formatVersion.value
          : this.formatVersion,
      stateJson: data.stateJson.present ? data.stateJson.value : this.stateJson,
      undoStackJson: data.undoStackJson.present
          ? data.undoStackJson.value
          : this.undoStackJson,
      lastLogSequence: data.lastLogSequence.present
          ? data.lastLogSequence.value
          : this.lastLogSequence,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMatchStateSnapshot(')
          ..write('matchId: $matchId, ')
          ..write('currentSetId: $currentSetId, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('stateJson: $stateJson, ')
          ..write('undoStackJson: $undoStackJson, ')
          ..write('lastLogSequence: $lastLogSequence, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    matchId,
    currentSetId,
    formatVersion,
    stateJson,
    undoStackJson,
    lastLogSequence,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMatchStateSnapshot &&
          other.matchId == this.matchId &&
          other.currentSetId == this.currentSetId &&
          other.formatVersion == this.formatVersion &&
          other.stateJson == this.stateJson &&
          other.undoStackJson == this.undoStackJson &&
          other.lastLogSequence == this.lastLogSequence &&
          other.updatedAt == this.updatedAt);
}

class MatchStateSnapshotsCompanion
    extends UpdateCompanion<DbMatchStateSnapshot> {
  final Value<int> matchId;
  final Value<int?> currentSetId;
  final Value<int> formatVersion;
  final Value<String> stateJson;
  final Value<String> undoStackJson;
  final Value<int> lastLogSequence;
  final Value<int> updatedAt;
  const MatchStateSnapshotsCompanion({
    this.matchId = const Value.absent(),
    this.currentSetId = const Value.absent(),
    this.formatVersion = const Value.absent(),
    this.stateJson = const Value.absent(),
    this.undoStackJson = const Value.absent(),
    this.lastLogSequence = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MatchStateSnapshotsCompanion.insert({
    this.matchId = const Value.absent(),
    this.currentSetId = const Value.absent(),
    required int formatVersion,
    required String stateJson,
    required String undoStackJson,
    required int lastLogSequence,
    required int updatedAt,
  }) : formatVersion = Value(formatVersion),
       stateJson = Value(stateJson),
       undoStackJson = Value(undoStackJson),
       lastLogSequence = Value(lastLogSequence),
       updatedAt = Value(updatedAt);
  static Insertable<DbMatchStateSnapshot> custom({
    Expression<int>? matchId,
    Expression<int>? currentSetId,
    Expression<int>? formatVersion,
    Expression<String>? stateJson,
    Expression<String>? undoStackJson,
    Expression<int>? lastLogSequence,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (currentSetId != null) 'current_set_id': currentSetId,
      if (formatVersion != null) 'format_version': formatVersion,
      if (stateJson != null) 'state_json': stateJson,
      if (undoStackJson != null) 'undo_stack_json': undoStackJson,
      if (lastLogSequence != null) 'last_log_sequence': lastLogSequence,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MatchStateSnapshotsCompanion copyWith({
    Value<int>? matchId,
    Value<int?>? currentSetId,
    Value<int>? formatVersion,
    Value<String>? stateJson,
    Value<String>? undoStackJson,
    Value<int>? lastLogSequence,
    Value<int>? updatedAt,
  }) {
    return MatchStateSnapshotsCompanion(
      matchId: matchId ?? this.matchId,
      currentSetId: currentSetId ?? this.currentSetId,
      formatVersion: formatVersion ?? this.formatVersion,
      stateJson: stateJson ?? this.stateJson,
      undoStackJson: undoStackJson ?? this.undoStackJson,
      lastLogSequence: lastLogSequence ?? this.lastLogSequence,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (currentSetId.present) {
      map['current_set_id'] = Variable<int>(currentSetId.value);
    }
    if (formatVersion.present) {
      map['format_version'] = Variable<int>(formatVersion.value);
    }
    if (stateJson.present) {
      map['state_json'] = Variable<String>(stateJson.value);
    }
    if (undoStackJson.present) {
      map['undo_stack_json'] = Variable<String>(undoStackJson.value);
    }
    if (lastLogSequence.present) {
      map['last_log_sequence'] = Variable<int>(lastLogSequence.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchStateSnapshotsCompanion(')
          ..write('matchId: $matchId, ')
          ..write('currentSetId: $currentSetId, ')
          ..write('formatVersion: $formatVersion, ')
          ..write('stateJson: $stateJson, ')
          ..write('undoStackJson: $undoStackJson, ')
          ..write('lastLogSequence: $lastLogSequence, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TeamsTable teams = $TeamsTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $TeamPlayersTable teamPlayers = $TeamPlayersTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $MatchTeamsTable matchTeams = $MatchTeamsTable(this);
  late final $MatchPlayersTable matchPlayers = $MatchPlayersTable(this);
  late final $MatchSetsTable matchSets = $MatchSetsTable(this);
  late final $RalliesTable rallies = $RalliesTable(this);
  late final $RallyRotationsTable rallyRotations = $RallyRotationsTable(this);
  late final $RallyLineupPlayersTable rallyLineupPlayers =
      $RallyLineupPlayersTable(this);
  late final $MatchLogEntriesTable matchLogEntries = $MatchLogEntriesTable(
    this,
  );
  late final $MatchEventsTable matchEvents = $MatchEventsTable(this);
  late final $MatchStateSnapshotsTable matchStateSnapshots =
      $MatchStateSnapshotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    teams,
    players,
    teamPlayers,
    matches,
    matchTeams,
    matchPlayers,
    matchSets,
    rallies,
    rallyRotations,
    rallyLineupPlayers,
    matchLogEntries,
    matchEvents,
    matchStateSnapshots,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'teams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('team_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('team_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_teams', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'teams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_teams', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_players', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_log_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_state_snapshots', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TeamsTableCreateCompanionBuilder = TeamsCompanion Function({
  Value<int> id,
  required String currentName,
  required int createdAt,
  Value<int?> archivedAt,
});
typedef $$TeamsTableUpdateCompanionBuilder = TeamsCompanion Function({
  Value<int> id,
  Value<String> currentName,
  Value<int> createdAt,
  Value<int?> archivedAt,
});

final class $$TeamsTableReferences
    extends BaseReferences<_$AppDatabase, $TeamsTable, DbTeam> {
  $$TeamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TeamPlayersTable, List<DbTeamPlayer>>
  _teamPlayersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.teamPlayers,
    aliasName: 'teams__id__team_players__team_id',
  );

  $$TeamPlayersTableProcessedTableManager get teamPlayersRefs {
    final manager = $$TeamPlayersTableTableManager(
      $_db,
      $_db.teamPlayers,
    ).filter((f) => f.teamId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_teamPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchTeamsTable, List<DbMatchTeam>>
  _matchTeamsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchTeams,
    aliasName: 'teams__id__match_teams__team_id',
  );

  $$MatchTeamsTableProcessedTableManager get matchTeamsRefs {
    final manager = $$MatchTeamsTableTableManager(
      $_db,
      $_db.matchTeams,
    ).filter((f) => f.teamId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchTeamsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TeamsTableFilterComposer extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableFilterComposer({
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

  ColumnFilters<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> teamPlayersRefs(
    Expression<bool> Function($$TeamPlayersTableFilterComposer f) f,
  ) {
    final $$TeamPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamPlayers,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamPlayersTableFilterComposer(
            $db: $db,
            $table: $db.teamPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchTeamsRefs(
    Expression<bool> Function($$MatchTeamsTableFilterComposer f) f,
  ) {
    final $$MatchTeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchTeams,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchTeamsTableFilterComposer(
            $db: $db,
            $table: $db.matchTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TeamsTableOrderingComposer
    extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableOrderingComposer({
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

  ColumnOrderings<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  Expression<T> teamPlayersRefs<T extends Object>(
    Expression<T> Function($$TeamPlayersTableAnnotationComposer a) f,
  ) {
    final $$TeamPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamPlayers,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.teamPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchTeamsRefs<T extends Object>(
    Expression<T> Function($$MatchTeamsTableAnnotationComposer a) f,
  ) {
    final $$MatchTeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchTeams,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchTeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TeamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeamsTable,
          DbTeam,
          $$TeamsTableFilterComposer,
          $$TeamsTableOrderingComposer,
          $$TeamsTableAnnotationComposer,
          $$TeamsTableCreateCompanionBuilder,
          $$TeamsTableUpdateCompanionBuilder,
          (DbTeam, $$TeamsTableReferences),
          DbTeam,
          PrefetchHooks Function({bool teamPlayersRefs, bool matchTeamsRefs})
        > {
  $$TeamsTableTableManager(_$AppDatabase db, $TeamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currentName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
              }) => TeamsCompanion(
                id: id,
                currentName: currentName,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String currentName,
                required int createdAt,
                Value<int?> archivedAt = const Value.absent(),
              }) => TeamsCompanion.insert(
                id: id,
                currentName: currentName,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeamsTable, DbTeam>(table),
                  $$TeamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({teamPlayersRefs = false, matchTeamsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (teamPlayersRefs) db.teamPlayers,
                    if (matchTeamsRefs) db.matchTeams,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (teamPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          DbTeam,
                          $TeamsTable,
                          DbTeamPlayer,
                          $TeamPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$TeamsTableReferences
                              ._teamPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TeamsTableReferences(
                                db,
                                table,
                                p0,
                              ).teamPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'team_id',
                          typedResults: items,
                        ),
                      if (matchTeamsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbTeam,
                          $TeamsTable,
                          DbMatchTeam,
                          $MatchTeamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TeamsTableReferences
                              ._matchTeamsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TeamsTableReferences(
                                db,
                                table,
                                p0,
                              ).matchTeamsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'team_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TeamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeamsTable,
      DbTeam,
      $$TeamsTableFilterComposer,
      $$TeamsTableOrderingComposer,
      $$TeamsTableAnnotationComposer,
      $$TeamsTableCreateCompanionBuilder,
      $$TeamsTableUpdateCompanionBuilder,
      (DbTeam, $$TeamsTableReferences),
      DbTeam,
      PrefetchHooks Function({bool teamPlayersRefs, bool matchTeamsRefs})
    >;
typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  required String currentName,
  required int createdAt,
  Value<int?> archivedAt,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  Value<String> currentName,
  Value<int> createdAt,
  Value<int?> archivedAt,
});

final class $$PlayersTableReferences
    extends BaseReferences<_$AppDatabase, $PlayersTable, DbPlayer> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TeamPlayersTable, List<DbTeamPlayer>>
  _teamPlayersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.teamPlayers,
    aliasName: 'players__id__team_players__player_id',
  );

  $$TeamPlayersTableProcessedTableManager get teamPlayersRefs {
    final manager = $$TeamPlayersTableTableManager(
      $_db,
      $_db.teamPlayers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_teamPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchPlayersTable, List<DbMatchPlayer>>
  _matchPlayersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchPlayers,
    aliasName: 'players__id__match_players__player_id',
  );

  $$MatchPlayersTableProcessedTableManager get matchPlayersRefs {
    final manager = $$MatchPlayersTableTableManager(
      $_db,
      $_db.matchPlayers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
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

  ColumnFilters<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> teamPlayersRefs(
    Expression<bool> Function($$TeamPlayersTableFilterComposer f) f,
  ) {
    final $$TeamPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamPlayersTableFilterComposer(
            $db: $db,
            $table: $db.teamPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchPlayersRefs(
    Expression<bool> Function($$MatchPlayersTableFilterComposer f) f,
  ) {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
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

  ColumnOrderings<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get currentName => $composableBuilder(
    column: $table.currentName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  Expression<T> teamPlayersRefs<T extends Object>(
    Expression<T> Function($$TeamPlayersTableAnnotationComposer a) f,
  ) {
    final $$TeamPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teamPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.teamPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchPlayersRefs<T extends Object>(
    Expression<T> Function($$MatchPlayersTableAnnotationComposer a) f,
  ) {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          DbPlayer,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (DbPlayer, $$PlayersTableReferences),
          DbPlayer,
          PrefetchHooks Function({bool teamPlayersRefs, bool matchPlayersRefs})
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> currentName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                currentName: currentName,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String currentName,
                required int createdAt,
                Value<int?> archivedAt = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                currentName: currentName,
                createdAt: createdAt,
                archivedAt: archivedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, DbPlayer>(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({teamPlayersRefs = false, matchPlayersRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (teamPlayersRefs) db.teamPlayers,
                    if (matchPlayersRefs) db.matchPlayers,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (teamPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          DbPlayer,
                          $PlayersTable,
                          DbTeamPlayer,
                          $TeamPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._teamPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).teamPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                      if (matchPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          DbPlayer,
                          $PlayersTable,
                          DbMatchPlayer,
                          $MatchPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlayersTableReferences
                              ._matchPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).matchPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'player_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      DbPlayer,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (DbPlayer, $$PlayersTableReferences),
      DbPlayer,
      PrefetchHooks Function({bool teamPlayersRefs, bool matchPlayersRefs})
    >;
typedef $$TeamPlayersTableCreateCompanionBuilder =
    TeamPlayersCompanion Function({
      required int teamId,
      required int playerId,
      Value<int?> jerseyNumber,
      Value<String?> role,
      Value<bool> isActive,
      required int joinedAt,
      Value<int> rowid,
    });
typedef $$TeamPlayersTableUpdateCompanionBuilder =
    TeamPlayersCompanion Function({
      Value<int> teamId,
      Value<int> playerId,
      Value<int?> jerseyNumber,
      Value<String?> role,
      Value<bool> isActive,
      Value<int> joinedAt,
      Value<int> rowid,
    });

final class $$TeamPlayersTableReferences
    extends BaseReferences<_$AppDatabase, $TeamPlayersTable, DbTeamPlayer> {
  $$TeamPlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TeamsTable _teamIdTable(_$AppDatabase db) =>
      db.teams.createAlias('team_players__team_id__teams__id');

  $$TeamsTableProcessedTableManager get teamId {
    final $_column = $_itemColumn<int>('team_id')!;

    final manager = $$TeamsTableTableManager(
      $_db,
      $_db.teams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_teamIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias('team_players__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TeamPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $TeamPlayersTable> {
  $$TeamPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get jerseyNumber => $composableBuilder(
    column: $table.jerseyNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TeamsTableFilterComposer get teamId {
    final $$TeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableFilterComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $TeamPlayersTable> {
  $$TeamPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get jerseyNumber => $composableBuilder(
    column: $table.jerseyNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TeamsTableOrderingComposer get teamId {
    final $$TeamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableOrderingComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeamPlayersTable> {
  $$TeamPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get jerseyNumber => $composableBuilder(
    column: $table.jerseyNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  $$TeamsTableAnnotationComposer get teamId {
    final $$TeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeamPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeamPlayersTable,
          DbTeamPlayer,
          $$TeamPlayersTableFilterComposer,
          $$TeamPlayersTableOrderingComposer,
          $$TeamPlayersTableAnnotationComposer,
          $$TeamPlayersTableCreateCompanionBuilder,
          $$TeamPlayersTableUpdateCompanionBuilder,
          (DbTeamPlayer, $$TeamPlayersTableReferences),
          DbTeamPlayer,
          PrefetchHooks Function({bool teamId, bool playerId})
        > {
  $$TeamPlayersTableTableManager(_$AppDatabase db, $TeamPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeamPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeamPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeamPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> teamId = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<int?> jerseyNumber = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> joinedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeamPlayersCompanion(
                teamId: teamId,
                playerId: playerId,
                jerseyNumber: jerseyNumber,
                role: role,
                isActive: isActive,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int teamId,
                required int playerId,
                Value<int?> jerseyNumber = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required int joinedAt,
                Value<int> rowid = const Value.absent(),
              }) => TeamPlayersCompanion.insert(
                teamId: teamId,
                playerId: playerId,
                jerseyNumber: jerseyNumber,
                role: role,
                isActive: isActive,
                joinedAt: joinedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeamPlayersTable, DbTeamPlayer>(table),
                  $$TeamPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({teamId = false, playerId = false}) {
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
                    if (teamId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.teamId,
                        referencedTable: $$TeamPlayersTableReferences
                            ._teamIdTable(db),
                        referencedColumn: $$TeamPlayersTableReferences
                            ._teamIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (playerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playerId,
                        referencedTable: $$TeamPlayersTableReferences
                            ._playerIdTable(db),
                        referencedColumn: $$TeamPlayersTableReferences
                            ._playerIdTable(db)
                            .id,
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

typedef $$TeamPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeamPlayersTable,
      DbTeamPlayer,
      $$TeamPlayersTableFilterComposer,
      $$TeamPlayersTableOrderingComposer,
      $$TeamPlayersTableAnnotationComposer,
      $$TeamPlayersTableCreateCompanionBuilder,
      $$TeamPlayersTableUpdateCompanionBuilder,
      (DbTeamPlayer, $$TeamPlayersTableReferences),
      DbTeamPlayer,
      PrefetchHooks Function({bool teamId, bool playerId})
    >;
typedef $$MatchesTableCreateCompanionBuilder = MatchesCompanion Function({
  Value<int> id,
  required String name,
  required String status,
  required int createdAt,
  Value<int?> startedAt,
  Value<int?> completedAt,
  Value<int?> archivedAt,
  Value<int> regularSetPoints,
  Value<int> decidingSetPoints,
  Value<bool> winByTwo,
  Value<int> matchWinsRequired,
  Value<int?> maxExtraPoints,
  Value<int> maxPlayerChanges,
  Value<int> maxTimeoutsPerSet,
  Value<int> timeoutSeconds,
  Value<int> matchSetCount,
  Value<int> initialKayaSets,
  Value<int> initialRivalSets,
});
typedef $$MatchesTableUpdateCompanionBuilder = MatchesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> status,
  Value<int> createdAt,
  Value<int?> startedAt,
  Value<int?> completedAt,
  Value<int?> archivedAt,
  Value<int> regularSetPoints,
  Value<int> decidingSetPoints,
  Value<bool> winByTwo,
  Value<int> matchWinsRequired,
  Value<int?> maxExtraPoints,
  Value<int> maxPlayerChanges,
  Value<int> maxTimeoutsPerSet,
  Value<int> timeoutSeconds,
  Value<int> matchSetCount,
  Value<int> initialKayaSets,
  Value<int> initialRivalSets,
});

final class $$MatchesTableReferences
    extends BaseReferences<_$AppDatabase, $MatchesTable, DbMatch> {
  $$MatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MatchTeamsTable, List<DbMatchTeam>>
  _matchTeamsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchTeams,
    aliasName: 'matches__id__match_teams__match_id',
  );

  $$MatchTeamsTableProcessedTableManager get matchTeamsRefs {
    final manager = $$MatchTeamsTableTableManager(
      $_db,
      $_db.matchTeams,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchTeamsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchSetsTable, List<DbMatchSet>>
  _matchSetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchSets,
    aliasName: 'matches__id__match_sets__match_id',
  );

  $$MatchSetsTableProcessedTableManager get matchSetsRefs {
    final manager = $$MatchSetsTableTableManager(
      $_db,
      $_db.matchSets,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchSetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchLogEntriesTable, List<DbMatchLogEntry>>
  _matchLogEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchLogEntries,
    aliasName: 'matches__id__match_log_entries__match_id',
  );

  $$MatchLogEntriesTableProcessedTableManager get matchLogEntriesRefs {
    final manager = $$MatchLogEntriesTableTableManager(
      $_db,
      $_db.matchLogEntries,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchLogEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MatchStateSnapshotsTable,
    List<DbMatchStateSnapshot>
  >
  _matchStateSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.matchStateSnapshots,
        aliasName: 'matches__id__match_state_snapshots__match_id',
      );

  $$MatchStateSnapshotsTableProcessedTableManager get matchStateSnapshotsRefs {
    final manager = $$MatchStateSnapshotsTableTableManager(
      $_db,
      $_db.matchStateSnapshots,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _matchStateSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get regularSetPoints => $composableBuilder(
    column: $table.regularSetPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decidingSetPoints => $composableBuilder(
    column: $table.decidingSetPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get winByTwo => $composableBuilder(
    column: $table.winByTwo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchWinsRequired => $composableBuilder(
    column: $table.matchWinsRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxExtraPoints => $composableBuilder(
    column: $table.maxExtraPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxPlayerChanges => $composableBuilder(
    column: $table.maxPlayerChanges,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxTimeoutsPerSet => $composableBuilder(
    column: $table.maxTimeoutsPerSet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeoutSeconds => $composableBuilder(
    column: $table.timeoutSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchSetCount => $composableBuilder(
    column: $table.matchSetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialKayaSets => $composableBuilder(
    column: $table.initialKayaSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialRivalSets => $composableBuilder(
    column: $table.initialRivalSets,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> matchTeamsRefs(
    Expression<bool> Function($$MatchTeamsTableFilterComposer f) f,
  ) {
    final $$MatchTeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchTeams,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchTeamsTableFilterComposer(
            $db: $db,
            $table: $db.matchTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchSetsRefs(
    Expression<bool> Function($$MatchSetsTableFilterComposer f) f,
  ) {
    final $$MatchSetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchSets,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchSetsTableFilterComposer(
            $db: $db,
            $table: $db.matchSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchLogEntriesRefs(
    Expression<bool> Function($$MatchLogEntriesTableFilterComposer f) f,
  ) {
    final $$MatchLogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchLogEntries,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchLogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.matchLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchStateSnapshotsRefs(
    Expression<bool> Function($$MatchStateSnapshotsTableFilterComposer f) f,
  ) {
    final $$MatchStateSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchStateSnapshots,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchStateSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.matchStateSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get regularSetPoints => $composableBuilder(
    column: $table.regularSetPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decidingSetPoints => $composableBuilder(
    column: $table.decidingSetPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get winByTwo => $composableBuilder(
    column: $table.winByTwo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchWinsRequired => $composableBuilder(
    column: $table.matchWinsRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxExtraPoints => $composableBuilder(
    column: $table.maxExtraPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxPlayerChanges => $composableBuilder(
    column: $table.maxPlayerChanges,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxTimeoutsPerSet => $composableBuilder(
    column: $table.maxTimeoutsPerSet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeoutSeconds => $composableBuilder(
    column: $table.timeoutSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchSetCount => $composableBuilder(
    column: $table.matchSetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialKayaSets => $composableBuilder(
    column: $table.initialKayaSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialRivalSets => $composableBuilder(
    column: $table.initialRivalSets,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get regularSetPoints => $composableBuilder(
    column: $table.regularSetPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decidingSetPoints => $composableBuilder(
    column: $table.decidingSetPoints,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get winByTwo =>
      $composableBuilder(column: $table.winByTwo, builder: (column) => column);

  GeneratedColumn<int> get matchWinsRequired => $composableBuilder(
    column: $table.matchWinsRequired,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxExtraPoints => $composableBuilder(
    column: $table.maxExtraPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxPlayerChanges => $composableBuilder(
    column: $table.maxPlayerChanges,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxTimeoutsPerSet => $composableBuilder(
    column: $table.maxTimeoutsPerSet,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeoutSeconds => $composableBuilder(
    column: $table.timeoutSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchSetCount => $composableBuilder(
    column: $table.matchSetCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialKayaSets => $composableBuilder(
    column: $table.initialKayaSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialRivalSets => $composableBuilder(
    column: $table.initialRivalSets,
    builder: (column) => column,
  );

  Expression<T> matchTeamsRefs<T extends Object>(
    Expression<T> Function($$MatchTeamsTableAnnotationComposer a) f,
  ) {
    final $$MatchTeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchTeams,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchTeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchTeams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchSetsRefs<T extends Object>(
    Expression<T> Function($$MatchSetsTableAnnotationComposer a) f,
  ) {
    final $$MatchSetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchSets,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchSetsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchSets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchLogEntriesRefs<T extends Object>(
    Expression<T> Function($$MatchLogEntriesTableAnnotationComposer a) f,
  ) {
    final $$MatchLogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchLogEntries,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchLogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.matchLogEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchStateSnapshotsRefs<T extends Object>(
    Expression<T> Function($$MatchStateSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$MatchStateSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.matchStateSnapshots,
          getReferencedColumn: (t) => t.matchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MatchStateSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.matchStateSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          DbMatch,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (DbMatch, $$MatchesTableReferences),
          DbMatch,
          PrefetchHooks Function({
            bool matchTeamsRefs,
            bool matchSetsRefs,
            bool matchLogEntriesRefs,
            bool matchStateSnapshotsRefs,
          })
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> regularSetPoints = const Value.absent(),
                Value<int> decidingSetPoints = const Value.absent(),
                Value<bool> winByTwo = const Value.absent(),
                Value<int> matchWinsRequired = const Value.absent(),
                Value<int?> maxExtraPoints = const Value.absent(),
                Value<int> maxPlayerChanges = const Value.absent(),
                Value<int> maxTimeoutsPerSet = const Value.absent(),
                Value<int> timeoutSeconds = const Value.absent(),
                Value<int> matchSetCount = const Value.absent(),
                Value<int> initialKayaSets = const Value.absent(),
                Value<int> initialRivalSets = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                name: name,
                status: status,
                createdAt: createdAt,
                startedAt: startedAt,
                completedAt: completedAt,
                archivedAt: archivedAt,
                regularSetPoints: regularSetPoints,
                decidingSetPoints: decidingSetPoints,
                winByTwo: winByTwo,
                matchWinsRequired: matchWinsRequired,
                maxExtraPoints: maxExtraPoints,
                maxPlayerChanges: maxPlayerChanges,
                maxTimeoutsPerSet: maxTimeoutsPerSet,
                timeoutSeconds: timeoutSeconds,
                matchSetCount: matchSetCount,
                initialKayaSets: initialKayaSets,
                initialRivalSets: initialRivalSets,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String status,
                required int createdAt,
                Value<int?> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> regularSetPoints = const Value.absent(),
                Value<int> decidingSetPoints = const Value.absent(),
                Value<bool> winByTwo = const Value.absent(),
                Value<int> matchWinsRequired = const Value.absent(),
                Value<int?> maxExtraPoints = const Value.absent(),
                Value<int> maxPlayerChanges = const Value.absent(),
                Value<int> maxTimeoutsPerSet = const Value.absent(),
                Value<int> timeoutSeconds = const Value.absent(),
                Value<int> matchSetCount = const Value.absent(),
                Value<int> initialKayaSets = const Value.absent(),
                Value<int> initialRivalSets = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                name: name,
                status: status,
                createdAt: createdAt,
                startedAt: startedAt,
                completedAt: completedAt,
                archivedAt: archivedAt,
                regularSetPoints: regularSetPoints,
                decidingSetPoints: decidingSetPoints,
                winByTwo: winByTwo,
                matchWinsRequired: matchWinsRequired,
                maxExtraPoints: maxExtraPoints,
                maxPlayerChanges: maxPlayerChanges,
                maxTimeoutsPerSet: maxTimeoutsPerSet,
                timeoutSeconds: timeoutSeconds,
                matchSetCount: matchSetCount,
                initialKayaSets: initialKayaSets,
                initialRivalSets: initialRivalSets,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchesTable, DbMatch>(table),
                  $$MatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                matchTeamsRefs = false,
                matchSetsRefs = false,
                matchLogEntriesRefs = false,
                matchStateSnapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (matchTeamsRefs) db.matchTeams,
                    if (matchSetsRefs) db.matchSets,
                    if (matchLogEntriesRefs) db.matchLogEntries,
                    if (matchStateSnapshotsRefs) db.matchStateSnapshots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (matchTeamsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbMatch,
                          $MatchesTable,
                          DbMatchTeam,
                          $MatchTeamsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchTeamsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchTeamsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchSetsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbMatch,
                          $MatchesTable,
                          DbMatchSet,
                          $MatchSetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchSetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchSetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchLogEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbMatch,
                          $MatchesTable,
                          DbMatchLogEntry,
                          $MatchLogEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchLogEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchLogEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchStateSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbMatch,
                          $MatchesTable,
                          DbMatchStateSnapshot,
                          $MatchStateSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchStateSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchStateSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      DbMatch,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (DbMatch, $$MatchesTableReferences),
      DbMatch,
      PrefetchHooks Function({
        bool matchTeamsRefs,
        bool matchSetsRefs,
        bool matchLogEntriesRefs,
        bool matchStateSnapshotsRefs,
      })
    >;
typedef $$MatchTeamsTableCreateCompanionBuilder = MatchTeamsCompanion Function({
  Value<int> id,
  required int matchId,
  Value<int?> teamId,
  required String side,
  required String nameSnapshot,
});
typedef $$MatchTeamsTableUpdateCompanionBuilder = MatchTeamsCompanion Function({
  Value<int> id,
  Value<int> matchId,
  Value<int?> teamId,
  Value<String> side,
  Value<String> nameSnapshot,
});

final class $$MatchTeamsTableReferences
    extends BaseReferences<_$AppDatabase, $MatchTeamsTable, DbMatchTeam> {
  $$MatchTeamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_teams__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TeamsTable _teamIdTable(_$AppDatabase db) =>
      db.teams.createAlias('match_teams__team_id__teams__id');

  $$TeamsTableProcessedTableManager? get teamId {
    final $_column = $_itemColumn<int>('team_id');
    if ($_column == null) return null;
    final manager = $$TeamsTableTableManager(
      $_db,
      $_db.teams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_teamIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchTeamsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchTeamsTable> {
  $$MatchTeamsTableFilterComposer({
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

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TeamsTableFilterComposer get teamId {
    final $$TeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableFilterComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchTeamsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchTeamsTable> {
  $$MatchTeamsTableOrderingComposer({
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

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TeamsTableOrderingComposer get teamId {
    final $$TeamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableOrderingComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchTeamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchTeamsTable> {
  $$MatchTeamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => column,
  );

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TeamsTableAnnotationComposer get teamId {
    final $$TeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchTeamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchTeamsTable,
          DbMatchTeam,
          $$MatchTeamsTableFilterComposer,
          $$MatchTeamsTableOrderingComposer,
          $$MatchTeamsTableAnnotationComposer,
          $$MatchTeamsTableCreateCompanionBuilder,
          $$MatchTeamsTableUpdateCompanionBuilder,
          (DbMatchTeam, $$MatchTeamsTableReferences),
          DbMatchTeam,
          PrefetchHooks Function({bool matchId, bool teamId})
        > {
  $$MatchTeamsTableTableManager(_$AppDatabase db, $MatchTeamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchTeamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchTeamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchTeamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int?> teamId = const Value.absent(),
                Value<String> side = const Value.absent(),
                Value<String> nameSnapshot = const Value.absent(),
              }) => MatchTeamsCompanion(
                id: id,
                matchId: matchId,
                teamId: teamId,
                side: side,
                nameSnapshot: nameSnapshot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                Value<int?> teamId = const Value.absent(),
                required String side,
                required String nameSnapshot,
              }) => MatchTeamsCompanion.insert(
                id: id,
                matchId: matchId,
                teamId: teamId,
                side: side,
                nameSnapshot: nameSnapshot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchTeamsTable, DbMatchTeam>(table),
                  $$MatchTeamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false, teamId = false}) {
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
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable: $$MatchTeamsTableReferences
                            ._matchIdTable(db),
                        referencedColumn: $$MatchTeamsTableReferences
                            ._matchIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (teamId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.teamId,
                        referencedTable: $$MatchTeamsTableReferences
                            ._teamIdTable(db),
                        referencedColumn: $$MatchTeamsTableReferences
                            ._teamIdTable(db)
                            .id,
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

typedef $$MatchTeamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchTeamsTable,
      DbMatchTeam,
      $$MatchTeamsTableFilterComposer,
      $$MatchTeamsTableOrderingComposer,
      $$MatchTeamsTableAnnotationComposer,
      $$MatchTeamsTableCreateCompanionBuilder,
      $$MatchTeamsTableUpdateCompanionBuilder,
      (DbMatchTeam, $$MatchTeamsTableReferences),
      DbMatchTeam,
      PrefetchHooks Function({bool matchId, bool teamId})
    >;
typedef $$MatchPlayersTableCreateCompanionBuilder =
    MatchPlayersCompanion Function({
      Value<int> id,
      required int matchId,
      required int matchTeamId,
      Value<int?> playerId,
      required String nameSnapshot,
      Value<int?> jerseyNumberSnapshot,
      Value<String?> roleSnapshot,
      Value<int> rosterOrder,
      Value<bool> isInRoster,
      Value<int?> startingPosition,
    });
typedef $$MatchPlayersTableUpdateCompanionBuilder =
    MatchPlayersCompanion Function({
      Value<int> id,
      Value<int> matchId,
      Value<int> matchTeamId,
      Value<int?> playerId,
      Value<String> nameSnapshot,
      Value<int?> jerseyNumberSnapshot,
      Value<String?> roleSnapshot,
      Value<int> rosterOrder,
      Value<bool> isInRoster,
      Value<int?> startingPosition,
    });

final class $$MatchPlayersTableReferences
    extends BaseReferences<_$AppDatabase, $MatchPlayersTable, DbMatchPlayer> {
  $$MatchPlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias('match_players__player_id__players__id');

  $$PlayersTableProcessedTableManager? get playerId {
    final $_column = $_itemColumn<int>('player_id');
    if ($_column == null) return null;
    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableFilterComposer({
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

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jerseyNumberSnapshot => $composableBuilder(
    column: $table.jerseyNumberSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleSnapshot => $composableBuilder(
    column: $table.roleSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rosterOrder => $composableBuilder(
    column: $table.rosterOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInRoster => $composableBuilder(
    column: $table.isInRoster,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startingPosition => $composableBuilder(
    column: $table.startingPosition,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableOrderingComposer({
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

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jerseyNumberSnapshot => $composableBuilder(
    column: $table.jerseyNumberSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleSnapshot => $composableBuilder(
    column: $table.roleSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rosterOrder => $composableBuilder(
    column: $table.rosterOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInRoster => $composableBuilder(
    column: $table.isInRoster,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startingPosition => $composableBuilder(
    column: $table.startingPosition,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get jerseyNumberSnapshot => $composableBuilder(
    column: $table.jerseyNumberSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roleSnapshot => $composableBuilder(
    column: $table.roleSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rosterOrder => $composableBuilder(
    column: $table.rosterOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isInRoster => $composableBuilder(
    column: $table.isInRoster,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startingPosition => $composableBuilder(
    column: $table.startingPosition,
    builder: (column) => column,
  );

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchPlayersTable,
          DbMatchPlayer,
          $$MatchPlayersTableFilterComposer,
          $$MatchPlayersTableOrderingComposer,
          $$MatchPlayersTableAnnotationComposer,
          $$MatchPlayersTableCreateCompanionBuilder,
          $$MatchPlayersTableUpdateCompanionBuilder,
          (DbMatchPlayer, $$MatchPlayersTableReferences),
          DbMatchPlayer,
          PrefetchHooks Function({bool playerId})
        > {
  $$MatchPlayersTableTableManager(_$AppDatabase db, $MatchPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> matchTeamId = const Value.absent(),
                Value<int?> playerId = const Value.absent(),
                Value<String> nameSnapshot = const Value.absent(),
                Value<int?> jerseyNumberSnapshot = const Value.absent(),
                Value<String?> roleSnapshot = const Value.absent(),
                Value<int> rosterOrder = const Value.absent(),
                Value<bool> isInRoster = const Value.absent(),
                Value<int?> startingPosition = const Value.absent(),
              }) => MatchPlayersCompanion(
                id: id,
                matchId: matchId,
                matchTeamId: matchTeamId,
                playerId: playerId,
                nameSnapshot: nameSnapshot,
                jerseyNumberSnapshot: jerseyNumberSnapshot,
                roleSnapshot: roleSnapshot,
                rosterOrder: rosterOrder,
                isInRoster: isInRoster,
                startingPosition: startingPosition,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int matchTeamId,
                Value<int?> playerId = const Value.absent(),
                required String nameSnapshot,
                Value<int?> jerseyNumberSnapshot = const Value.absent(),
                Value<String?> roleSnapshot = const Value.absent(),
                Value<int> rosterOrder = const Value.absent(),
                Value<bool> isInRoster = const Value.absent(),
                Value<int?> startingPosition = const Value.absent(),
              }) => MatchPlayersCompanion.insert(
                id: id,
                matchId: matchId,
                matchTeamId: matchTeamId,
                playerId: playerId,
                nameSnapshot: nameSnapshot,
                jerseyNumberSnapshot: jerseyNumberSnapshot,
                roleSnapshot: roleSnapshot,
                rosterOrder: rosterOrder,
                isInRoster: isInRoster,
                startingPosition: startingPosition,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchPlayersTable, DbMatchPlayer>(table),
                  $$MatchPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false}) {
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
                    if (playerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playerId,
                        referencedTable: $$MatchPlayersTableReferences
                            ._playerIdTable(db),
                        referencedColumn: $$MatchPlayersTableReferences
                            ._playerIdTable(db)
                            .id,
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

typedef $$MatchPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchPlayersTable,
      DbMatchPlayer,
      $$MatchPlayersTableFilterComposer,
      $$MatchPlayersTableOrderingComposer,
      $$MatchPlayersTableAnnotationComposer,
      $$MatchPlayersTableCreateCompanionBuilder,
      $$MatchPlayersTableUpdateCompanionBuilder,
      (DbMatchPlayer, $$MatchPlayersTableReferences),
      DbMatchPlayer,
      PrefetchHooks Function({bool playerId})
    >;
typedef $$MatchSetsTableCreateCompanionBuilder = MatchSetsCompanion Function({
  Value<int> id,
  required int matchId,
  required int setNumber,
  required String status,
  required String historyScope,
  Value<int?> trackingStartKayaPoints,
  Value<int?> trackingStartRivalPoints,
  Value<int?> firstServerMatchTeamId,
  Value<int?> finalKayaPoints,
  Value<int?> finalRivalPoints,
  Value<int?> winnerMatchTeamId,
  Value<String?> kayaEndAtCompletion,
  Value<int?> startedAt,
  Value<int?> completedAt,
});
typedef $$MatchSetsTableUpdateCompanionBuilder = MatchSetsCompanion Function({
  Value<int> id,
  Value<int> matchId,
  Value<int> setNumber,
  Value<String> status,
  Value<String> historyScope,
  Value<int?> trackingStartKayaPoints,
  Value<int?> trackingStartRivalPoints,
  Value<int?> firstServerMatchTeamId,
  Value<int?> finalKayaPoints,
  Value<int?> finalRivalPoints,
  Value<int?> winnerMatchTeamId,
  Value<String?> kayaEndAtCompletion,
  Value<int?> startedAt,
  Value<int?> completedAt,
});

final class $$MatchSetsTableReferences
    extends BaseReferences<_$AppDatabase, $MatchSetsTable, DbMatchSet> {
  $$MatchSetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_sets__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchSetsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchSetsTable> {
  $$MatchSetsTableFilterComposer({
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

  ColumnFilters<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get historyScope => $composableBuilder(
    column: $table.historyScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackingStartKayaPoints => $composableBuilder(
    column: $table.trackingStartKayaPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackingStartRivalPoints => $composableBuilder(
    column: $table.trackingStartRivalPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstServerMatchTeamId => $composableBuilder(
    column: $table.firstServerMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finalKayaPoints => $composableBuilder(
    column: $table.finalKayaPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finalRivalPoints => $composableBuilder(
    column: $table.finalRivalPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get winnerMatchTeamId => $composableBuilder(
    column: $table.winnerMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kayaEndAtCompletion => $composableBuilder(
    column: $table.kayaEndAtCompletion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchSetsTable> {
  $$MatchSetsTableOrderingComposer({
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

  ColumnOrderings<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get historyScope => $composableBuilder(
    column: $table.historyScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackingStartKayaPoints => $composableBuilder(
    column: $table.trackingStartKayaPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackingStartRivalPoints => $composableBuilder(
    column: $table.trackingStartRivalPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstServerMatchTeamId => $composableBuilder(
    column: $table.firstServerMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finalKayaPoints => $composableBuilder(
    column: $table.finalKayaPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finalRivalPoints => $composableBuilder(
    column: $table.finalRivalPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get winnerMatchTeamId => $composableBuilder(
    column: $table.winnerMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kayaEndAtCompletion => $composableBuilder(
    column: $table.kayaEndAtCompletion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchSetsTable> {
  $$MatchSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setNumber =>
      $composableBuilder(column: $table.setNumber, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get historyScope => $composableBuilder(
    column: $table.historyScope,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackingStartKayaPoints => $composableBuilder(
    column: $table.trackingStartKayaPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get trackingStartRivalPoints => $composableBuilder(
    column: $table.trackingStartRivalPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstServerMatchTeamId => $composableBuilder(
    column: $table.firstServerMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finalKayaPoints => $composableBuilder(
    column: $table.finalKayaPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finalRivalPoints => $composableBuilder(
    column: $table.finalRivalPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get winnerMatchTeamId => $composableBuilder(
    column: $table.winnerMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kayaEndAtCompletion => $composableBuilder(
    column: $table.kayaEndAtCompletion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchSetsTable,
          DbMatchSet,
          $$MatchSetsTableFilterComposer,
          $$MatchSetsTableOrderingComposer,
          $$MatchSetsTableAnnotationComposer,
          $$MatchSetsTableCreateCompanionBuilder,
          $$MatchSetsTableUpdateCompanionBuilder,
          (DbMatchSet, $$MatchSetsTableReferences),
          DbMatchSet,
          PrefetchHooks Function({bool matchId})
        > {
  $$MatchSetsTableTableManager(_$AppDatabase db, $MatchSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> historyScope = const Value.absent(),
                Value<int?> trackingStartKayaPoints = const Value.absent(),
                Value<int?> trackingStartRivalPoints = const Value.absent(),
                Value<int?> firstServerMatchTeamId = const Value.absent(),
                Value<int?> finalKayaPoints = const Value.absent(),
                Value<int?> finalRivalPoints = const Value.absent(),
                Value<int?> winnerMatchTeamId = const Value.absent(),
                Value<String?> kayaEndAtCompletion = const Value.absent(),
                Value<int?> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
              }) => MatchSetsCompanion(
                id: id,
                matchId: matchId,
                setNumber: setNumber,
                status: status,
                historyScope: historyScope,
                trackingStartKayaPoints: trackingStartKayaPoints,
                trackingStartRivalPoints: trackingStartRivalPoints,
                firstServerMatchTeamId: firstServerMatchTeamId,
                finalKayaPoints: finalKayaPoints,
                finalRivalPoints: finalRivalPoints,
                winnerMatchTeamId: winnerMatchTeamId,
                kayaEndAtCompletion: kayaEndAtCompletion,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int setNumber,
                required String status,
                required String historyScope,
                Value<int?> trackingStartKayaPoints = const Value.absent(),
                Value<int?> trackingStartRivalPoints = const Value.absent(),
                Value<int?> firstServerMatchTeamId = const Value.absent(),
                Value<int?> finalKayaPoints = const Value.absent(),
                Value<int?> finalRivalPoints = const Value.absent(),
                Value<int?> winnerMatchTeamId = const Value.absent(),
                Value<String?> kayaEndAtCompletion = const Value.absent(),
                Value<int?> startedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
              }) => MatchSetsCompanion.insert(
                id: id,
                matchId: matchId,
                setNumber: setNumber,
                status: status,
                historyScope: historyScope,
                trackingStartKayaPoints: trackingStartKayaPoints,
                trackingStartRivalPoints: trackingStartRivalPoints,
                firstServerMatchTeamId: firstServerMatchTeamId,
                finalKayaPoints: finalKayaPoints,
                finalRivalPoints: finalRivalPoints,
                winnerMatchTeamId: winnerMatchTeamId,
                kayaEndAtCompletion: kayaEndAtCompletion,
                startedAt: startedAt,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchSetsTable, DbMatchSet>(table),
                  $$MatchSetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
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
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable: $$MatchSetsTableReferences
                            ._matchIdTable(db),
                        referencedColumn: $$MatchSetsTableReferences
                            ._matchIdTable(db)
                            .id,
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

typedef $$MatchSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchSetsTable,
      DbMatchSet,
      $$MatchSetsTableFilterComposer,
      $$MatchSetsTableOrderingComposer,
      $$MatchSetsTableAnnotationComposer,
      $$MatchSetsTableCreateCompanionBuilder,
      $$MatchSetsTableUpdateCompanionBuilder,
      (DbMatchSet, $$MatchSetsTableReferences),
      DbMatchSet,
      PrefetchHooks Function({bool matchId})
    >;
typedef $$RalliesTableCreateCompanionBuilder = RalliesCompanion Function({
  Value<int> id,
  required int matchId,
  required int setId,
  required int rallyNumber,
  Value<int?> servingMatchTeamId,
  Value<int?> serverMatchPlayerId,
  required int startedAt,
});
typedef $$RalliesTableUpdateCompanionBuilder = RalliesCompanion Function({
  Value<int> id,
  Value<int> matchId,
  Value<int> setId,
  Value<int> rallyNumber,
  Value<int?> servingMatchTeamId,
  Value<int?> serverMatchPlayerId,
  Value<int> startedAt,
});

class $$RalliesTableFilterComposer
    extends Composer<_$AppDatabase, $RalliesTable> {
  $$RalliesTableFilterComposer({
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

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rallyNumber => $composableBuilder(
    column: $table.rallyNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get servingMatchTeamId => $composableBuilder(
    column: $table.servingMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverMatchPlayerId => $composableBuilder(
    column: $table.serverMatchPlayerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RalliesTableOrderingComposer
    extends Composer<_$AppDatabase, $RalliesTable> {
  $$RalliesTableOrderingComposer({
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

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setId => $composableBuilder(
    column: $table.setId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rallyNumber => $composableBuilder(
    column: $table.rallyNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get servingMatchTeamId => $composableBuilder(
    column: $table.servingMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverMatchPlayerId => $composableBuilder(
    column: $table.serverMatchPlayerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RalliesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RalliesTable> {
  $$RalliesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get setId =>
      $composableBuilder(column: $table.setId, builder: (column) => column);

  GeneratedColumn<int> get rallyNumber => $composableBuilder(
    column: $table.rallyNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get servingMatchTeamId => $composableBuilder(
    column: $table.servingMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverMatchPlayerId => $composableBuilder(
    column: $table.serverMatchPlayerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);
}

class $$RalliesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RalliesTable,
          DbRally,
          $$RalliesTableFilterComposer,
          $$RalliesTableOrderingComposer,
          $$RalliesTableAnnotationComposer,
          $$RalliesTableCreateCompanionBuilder,
          $$RalliesTableUpdateCompanionBuilder,
          (DbRally, BaseReferences<_$AppDatabase, $RalliesTable, DbRally>),
          DbRally,
          PrefetchHooks Function()
        > {
  $$RalliesTableTableManager(_$AppDatabase db, $RalliesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RalliesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RalliesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RalliesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> setId = const Value.absent(),
                Value<int> rallyNumber = const Value.absent(),
                Value<int?> servingMatchTeamId = const Value.absent(),
                Value<int?> serverMatchPlayerId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
              }) => RalliesCompanion(
                id: id,
                matchId: matchId,
                setId: setId,
                rallyNumber: rallyNumber,
                servingMatchTeamId: servingMatchTeamId,
                serverMatchPlayerId: serverMatchPlayerId,
                startedAt: startedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int setId,
                required int rallyNumber,
                Value<int?> servingMatchTeamId = const Value.absent(),
                Value<int?> serverMatchPlayerId = const Value.absent(),
                required int startedAt,
              }) => RalliesCompanion.insert(
                id: id,
                matchId: matchId,
                setId: setId,
                rallyNumber: rallyNumber,
                servingMatchTeamId: servingMatchTeamId,
                serverMatchPlayerId: serverMatchPlayerId,
                startedAt: startedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RalliesTable, DbRally>(table),
                  BaseReferences<_$AppDatabase, $RalliesTable, DbRally>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RalliesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RalliesTable,
      DbRally,
      $$RalliesTableFilterComposer,
      $$RalliesTableOrderingComposer,
      $$RalliesTableAnnotationComposer,
      $$RalliesTableCreateCompanionBuilder,
      $$RalliesTableUpdateCompanionBuilder,
      (DbRally, BaseReferences<_$AppDatabase, $RalliesTable, DbRally>),
      DbRally,
      PrefetchHooks Function()
    >;
typedef $$RallyRotationsTableCreateCompanionBuilder =
    RallyRotationsCompanion Function({
      required int rallyId,
      required int matchId,
      required int matchTeamId,
      required int rotationNumber,
      Value<int> rowid,
    });
typedef $$RallyRotationsTableUpdateCompanionBuilder =
    RallyRotationsCompanion Function({
      Value<int> rallyId,
      Value<int> matchId,
      Value<int> matchTeamId,
      Value<int> rotationNumber,
      Value<int> rowid,
    });

class $$RallyRotationsTableFilterComposer
    extends Composer<_$AppDatabase, $RallyRotationsTable> {
  $$RallyRotationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotationNumber => $composableBuilder(
    column: $table.rotationNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RallyRotationsTableOrderingComposer
    extends Composer<_$AppDatabase, $RallyRotationsTable> {
  $$RallyRotationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotationNumber => $composableBuilder(
    column: $table.rotationNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RallyRotationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RallyRotationsTable> {
  $$RallyRotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rallyId =>
      $composableBuilder(column: $table.rallyId, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rotationNumber => $composableBuilder(
    column: $table.rotationNumber,
    builder: (column) => column,
  );
}

class $$RallyRotationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RallyRotationsTable,
          DbRallyRotation,
          $$RallyRotationsTableFilterComposer,
          $$RallyRotationsTableOrderingComposer,
          $$RallyRotationsTableAnnotationComposer,
          $$RallyRotationsTableCreateCompanionBuilder,
          $$RallyRotationsTableUpdateCompanionBuilder,
          (
            DbRallyRotation,
            BaseReferences<
              _$AppDatabase,
              $RallyRotationsTable,
              DbRallyRotation
            >,
          ),
          DbRallyRotation,
          PrefetchHooks Function()
        > {
  $$RallyRotationsTableTableManager(
    _$AppDatabase db,
    $RallyRotationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RallyRotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RallyRotationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RallyRotationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rallyId = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> matchTeamId = const Value.absent(),
                Value<int> rotationNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RallyRotationsCompanion(
                rallyId: rallyId,
                matchId: matchId,
                matchTeamId: matchTeamId,
                rotationNumber: rotationNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int rallyId,
                required int matchId,
                required int matchTeamId,
                required int rotationNumber,
                Value<int> rowid = const Value.absent(),
              }) => RallyRotationsCompanion.insert(
                rallyId: rallyId,
                matchId: matchId,
                matchTeamId: matchTeamId,
                rotationNumber: rotationNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RallyRotationsTable, DbRallyRotation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RallyRotationsTable,
                    DbRallyRotation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RallyRotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RallyRotationsTable,
      DbRallyRotation,
      $$RallyRotationsTableFilterComposer,
      $$RallyRotationsTableOrderingComposer,
      $$RallyRotationsTableAnnotationComposer,
      $$RallyRotationsTableCreateCompanionBuilder,
      $$RallyRotationsTableUpdateCompanionBuilder,
      (
        DbRallyRotation,
        BaseReferences<_$AppDatabase, $RallyRotationsTable, DbRallyRotation>,
      ),
      DbRallyRotation,
      PrefetchHooks Function()
    >;
typedef $$RallyLineupPlayersTableCreateCompanionBuilder =
    RallyLineupPlayersCompanion Function({
      required int rallyId,
      required int matchId,
      required int matchTeamId,
      required int courtPosition,
      Value<int?> matchPlayerId,
      Value<int> rowid,
    });
typedef $$RallyLineupPlayersTableUpdateCompanionBuilder =
    RallyLineupPlayersCompanion Function({
      Value<int> rallyId,
      Value<int> matchId,
      Value<int> matchTeamId,
      Value<int> courtPosition,
      Value<int?> matchPlayerId,
      Value<int> rowid,
    });

class $$RallyLineupPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $RallyLineupPlayersTable> {
  $$RallyLineupPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get courtPosition => $composableBuilder(
    column: $table.courtPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchPlayerId => $composableBuilder(
    column: $table.matchPlayerId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RallyLineupPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $RallyLineupPlayersTable> {
  $$RallyLineupPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get courtPosition => $composableBuilder(
    column: $table.courtPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchPlayerId => $composableBuilder(
    column: $table.matchPlayerId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RallyLineupPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RallyLineupPlayersTable> {
  $$RallyLineupPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rallyId =>
      $composableBuilder(column: $table.rallyId, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get matchTeamId => $composableBuilder(
    column: $table.matchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get courtPosition => $composableBuilder(
    column: $table.courtPosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchPlayerId => $composableBuilder(
    column: $table.matchPlayerId,
    builder: (column) => column,
  );
}

class $$RallyLineupPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RallyLineupPlayersTable,
          DbRallyLineupPlayer,
          $$RallyLineupPlayersTableFilterComposer,
          $$RallyLineupPlayersTableOrderingComposer,
          $$RallyLineupPlayersTableAnnotationComposer,
          $$RallyLineupPlayersTableCreateCompanionBuilder,
          $$RallyLineupPlayersTableUpdateCompanionBuilder,
          (
            DbRallyLineupPlayer,
            BaseReferences<
              _$AppDatabase,
              $RallyLineupPlayersTable,
              DbRallyLineupPlayer
            >,
          ),
          DbRallyLineupPlayer,
          PrefetchHooks Function()
        > {
  $$RallyLineupPlayersTableTableManager(
    _$AppDatabase db,
    $RallyLineupPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RallyLineupPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RallyLineupPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RallyLineupPlayersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> rallyId = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> matchTeamId = const Value.absent(),
                Value<int> courtPosition = const Value.absent(),
                Value<int?> matchPlayerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RallyLineupPlayersCompanion(
                rallyId: rallyId,
                matchId: matchId,
                matchTeamId: matchTeamId,
                courtPosition: courtPosition,
                matchPlayerId: matchPlayerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int rallyId,
                required int matchId,
                required int matchTeamId,
                required int courtPosition,
                Value<int?> matchPlayerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RallyLineupPlayersCompanion.insert(
                rallyId: rallyId,
                matchId: matchId,
                matchTeamId: matchTeamId,
                courtPosition: courtPosition,
                matchPlayerId: matchPlayerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RallyLineupPlayersTable, DbRallyLineupPlayer>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $RallyLineupPlayersTable,
                    DbRallyLineupPlayer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RallyLineupPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RallyLineupPlayersTable,
      DbRallyLineupPlayer,
      $$RallyLineupPlayersTableFilterComposer,
      $$RallyLineupPlayersTableOrderingComposer,
      $$RallyLineupPlayersTableAnnotationComposer,
      $$RallyLineupPlayersTableCreateCompanionBuilder,
      $$RallyLineupPlayersTableUpdateCompanionBuilder,
      (
        DbRallyLineupPlayer,
        BaseReferences<
          _$AppDatabase,
          $RallyLineupPlayersTable,
          DbRallyLineupPlayer
        >,
      ),
      DbRallyLineupPlayer,
      PrefetchHooks Function()
    >;
typedef $$MatchLogEntriesTableCreateCompanionBuilder =
    MatchLogEntriesCompanion Function({
      Value<int> id,
      required int matchId,
      required int sequence,
      required String kind,
      Value<int?> targetLogEntryId,
      Value<String?> targetKind,
      Value<int?> targetValue,
      required int occurredAt,
    });
typedef $$MatchLogEntriesTableUpdateCompanionBuilder =
    MatchLogEntriesCompanion Function({
      Value<int> id,
      Value<int> matchId,
      Value<int> sequence,
      Value<String> kind,
      Value<int?> targetLogEntryId,
      Value<String?> targetKind,
      Value<int?> targetValue,
      Value<int> occurredAt,
    });

final class $$MatchLogEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $MatchLogEntriesTable, DbMatchLogEntry> {
  $$MatchLogEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_log_entries__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchLogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchLogEntriesTable> {
  $$MatchLogEntriesTableFilterComposer({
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

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetLogEntryId => $composableBuilder(
    column: $table.targetLogEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchLogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchLogEntriesTable> {
  $$MatchLogEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetLogEntryId => $composableBuilder(
    column: $table.targetLogEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchLogEntriesTable> {
  $$MatchLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get targetLogEntryId => $composableBuilder(
    column: $table.targetLogEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchLogEntriesTable,
          DbMatchLogEntry,
          $$MatchLogEntriesTableFilterComposer,
          $$MatchLogEntriesTableOrderingComposer,
          $$MatchLogEntriesTableAnnotationComposer,
          $$MatchLogEntriesTableCreateCompanionBuilder,
          $$MatchLogEntriesTableUpdateCompanionBuilder,
          (DbMatchLogEntry, $$MatchLogEntriesTableReferences),
          DbMatchLogEntry,
          PrefetchHooks Function({bool matchId})
        > {
  $$MatchLogEntriesTableTableManager(
    _$AppDatabase db,
    $MatchLogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> targetLogEntryId = const Value.absent(),
                Value<String?> targetKind = const Value.absent(),
                Value<int?> targetValue = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
              }) => MatchLogEntriesCompanion(
                id: id,
                matchId: matchId,
                sequence: sequence,
                kind: kind,
                targetLogEntryId: targetLogEntryId,
                targetKind: targetKind,
                targetValue: targetValue,
                occurredAt: occurredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int sequence,
                required String kind,
                Value<int?> targetLogEntryId = const Value.absent(),
                Value<String?> targetKind = const Value.absent(),
                Value<int?> targetValue = const Value.absent(),
                required int occurredAt,
              }) => MatchLogEntriesCompanion.insert(
                id: id,
                matchId: matchId,
                sequence: sequence,
                kind: kind,
                targetLogEntryId: targetLogEntryId,
                targetKind: targetKind,
                targetValue: targetValue,
                occurredAt: occurredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchLogEntriesTable, DbMatchLogEntry>(table),
                  $$MatchLogEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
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
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable: $$MatchLogEntriesTableReferences
                            ._matchIdTable(db),
                        referencedColumn: $$MatchLogEntriesTableReferences
                            ._matchIdTable(db)
                            .id,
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

typedef $$MatchLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchLogEntriesTable,
      DbMatchLogEntry,
      $$MatchLogEntriesTableFilterComposer,
      $$MatchLogEntriesTableOrderingComposer,
      $$MatchLogEntriesTableAnnotationComposer,
      $$MatchLogEntriesTableCreateCompanionBuilder,
      $$MatchLogEntriesTableUpdateCompanionBuilder,
      (DbMatchLogEntry, $$MatchLogEntriesTableReferences),
      DbMatchLogEntry,
      PrefetchHooks Function({bool matchId})
    >;
typedef $$MatchEventsTableCreateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<int> id,
      required int matchId,
      required int logEntryId,
      required int rallyId,
      required String eventType,
      Value<int?> actorMatchPlayerId,
      Value<int?> actorMatchTeamId,
      Value<int?> faultingMatchTeamId,
      Value<int?> pointWinnerMatchTeamId,
      Value<int?> courtMatchTeamId,
      Value<double?> courtU,
      Value<double?> courtV,
      Value<String?> courtEndAtCapture,
      Value<int?> kayaPointsAfter,
      Value<int?> rivalPointsAfter,
      required int occurredAt,
      Value<String?> metadataJson,
    });
typedef $$MatchEventsTableUpdateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<int> id,
      Value<int> matchId,
      Value<int> logEntryId,
      Value<int> rallyId,
      Value<String> eventType,
      Value<int?> actorMatchPlayerId,
      Value<int?> actorMatchTeamId,
      Value<int?> faultingMatchTeamId,
      Value<int?> pointWinnerMatchTeamId,
      Value<int?> courtMatchTeamId,
      Value<double?> courtU,
      Value<double?> courtV,
      Value<String?> courtEndAtCapture,
      Value<int?> kayaPointsAfter,
      Value<int?> rivalPointsAfter,
      Value<int> occurredAt,
      Value<String?> metadataJson,
    });

class $$MatchEventsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableFilterComposer({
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

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get logEntryId => $composableBuilder(
    column: $table.logEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actorMatchPlayerId => $composableBuilder(
    column: $table.actorMatchPlayerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actorMatchTeamId => $composableBuilder(
    column: $table.actorMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get faultingMatchTeamId => $composableBuilder(
    column: $table.faultingMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointWinnerMatchTeamId => $composableBuilder(
    column: $table.pointWinnerMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get courtMatchTeamId => $composableBuilder(
    column: $table.courtMatchTeamId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courtU => $composableBuilder(
    column: $table.courtU,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get courtV => $composableBuilder(
    column: $table.courtV,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courtEndAtCapture => $composableBuilder(
    column: $table.courtEndAtCapture,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kayaPointsAfter => $composableBuilder(
    column: $table.kayaPointsAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rivalPointsAfter => $composableBuilder(
    column: $table.rivalPointsAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MatchEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableOrderingComposer({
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

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get logEntryId => $composableBuilder(
    column: $table.logEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rallyId => $composableBuilder(
    column: $table.rallyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actorMatchPlayerId => $composableBuilder(
    column: $table.actorMatchPlayerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actorMatchTeamId => $composableBuilder(
    column: $table.actorMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get faultingMatchTeamId => $composableBuilder(
    column: $table.faultingMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointWinnerMatchTeamId => $composableBuilder(
    column: $table.pointWinnerMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get courtMatchTeamId => $composableBuilder(
    column: $table.courtMatchTeamId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courtU => $composableBuilder(
    column: $table.courtU,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get courtV => $composableBuilder(
    column: $table.courtV,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courtEndAtCapture => $composableBuilder(
    column: $table.courtEndAtCapture,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kayaPointsAfter => $composableBuilder(
    column: $table.kayaPointsAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rivalPointsAfter => $composableBuilder(
    column: $table.rivalPointsAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get logEntryId => $composableBuilder(
    column: $table.logEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rallyId =>
      $composableBuilder(column: $table.rallyId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get actorMatchPlayerId => $composableBuilder(
    column: $table.actorMatchPlayerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actorMatchTeamId => $composableBuilder(
    column: $table.actorMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get faultingMatchTeamId => $composableBuilder(
    column: $table.faultingMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pointWinnerMatchTeamId => $composableBuilder(
    column: $table.pointWinnerMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get courtMatchTeamId => $composableBuilder(
    column: $table.courtMatchTeamId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get courtU =>
      $composableBuilder(column: $table.courtU, builder: (column) => column);

  GeneratedColumn<double> get courtV =>
      $composableBuilder(column: $table.courtV, builder: (column) => column);

  GeneratedColumn<String> get courtEndAtCapture => $composableBuilder(
    column: $table.courtEndAtCapture,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kayaPointsAfter => $composableBuilder(
    column: $table.kayaPointsAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rivalPointsAfter => $composableBuilder(
    column: $table.rivalPointsAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );
}

class $$MatchEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchEventsTable,
          DbMatchEvent,
          $$MatchEventsTableFilterComposer,
          $$MatchEventsTableOrderingComposer,
          $$MatchEventsTableAnnotationComposer,
          $$MatchEventsTableCreateCompanionBuilder,
          $$MatchEventsTableUpdateCompanionBuilder,
          (
            DbMatchEvent,
            BaseReferences<_$AppDatabase, $MatchEventsTable, DbMatchEvent>,
          ),
          DbMatchEvent,
          PrefetchHooks Function()
        > {
  $$MatchEventsTableTableManager(_$AppDatabase db, $MatchEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> logEntryId = const Value.absent(),
                Value<int> rallyId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int?> actorMatchPlayerId = const Value.absent(),
                Value<int?> actorMatchTeamId = const Value.absent(),
                Value<int?> faultingMatchTeamId = const Value.absent(),
                Value<int?> pointWinnerMatchTeamId = const Value.absent(),
                Value<int?> courtMatchTeamId = const Value.absent(),
                Value<double?> courtU = const Value.absent(),
                Value<double?> courtV = const Value.absent(),
                Value<String?> courtEndAtCapture = const Value.absent(),
                Value<int?> kayaPointsAfter = const Value.absent(),
                Value<int?> rivalPointsAfter = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
              }) => MatchEventsCompanion(
                id: id,
                matchId: matchId,
                logEntryId: logEntryId,
                rallyId: rallyId,
                eventType: eventType,
                actorMatchPlayerId: actorMatchPlayerId,
                actorMatchTeamId: actorMatchTeamId,
                faultingMatchTeamId: faultingMatchTeamId,
                pointWinnerMatchTeamId: pointWinnerMatchTeamId,
                courtMatchTeamId: courtMatchTeamId,
                courtU: courtU,
                courtV: courtV,
                courtEndAtCapture: courtEndAtCapture,
                kayaPointsAfter: kayaPointsAfter,
                rivalPointsAfter: rivalPointsAfter,
                occurredAt: occurredAt,
                metadataJson: metadataJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int matchId,
                required int logEntryId,
                required int rallyId,
                required String eventType,
                Value<int?> actorMatchPlayerId = const Value.absent(),
                Value<int?> actorMatchTeamId = const Value.absent(),
                Value<int?> faultingMatchTeamId = const Value.absent(),
                Value<int?> pointWinnerMatchTeamId = const Value.absent(),
                Value<int?> courtMatchTeamId = const Value.absent(),
                Value<double?> courtU = const Value.absent(),
                Value<double?> courtV = const Value.absent(),
                Value<String?> courtEndAtCapture = const Value.absent(),
                Value<int?> kayaPointsAfter = const Value.absent(),
                Value<int?> rivalPointsAfter = const Value.absent(),
                required int occurredAt,
                Value<String?> metadataJson = const Value.absent(),
              }) => MatchEventsCompanion.insert(
                id: id,
                matchId: matchId,
                logEntryId: logEntryId,
                rallyId: rallyId,
                eventType: eventType,
                actorMatchPlayerId: actorMatchPlayerId,
                actorMatchTeamId: actorMatchTeamId,
                faultingMatchTeamId: faultingMatchTeamId,
                pointWinnerMatchTeamId: pointWinnerMatchTeamId,
                courtMatchTeamId: courtMatchTeamId,
                courtU: courtU,
                courtV: courtV,
                courtEndAtCapture: courtEndAtCapture,
                kayaPointsAfter: kayaPointsAfter,
                rivalPointsAfter: rivalPointsAfter,
                occurredAt: occurredAt,
                metadataJson: metadataJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchEventsTable, DbMatchEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MatchEventsTable,
                    DbMatchEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MatchEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchEventsTable,
      DbMatchEvent,
      $$MatchEventsTableFilterComposer,
      $$MatchEventsTableOrderingComposer,
      $$MatchEventsTableAnnotationComposer,
      $$MatchEventsTableCreateCompanionBuilder,
      $$MatchEventsTableUpdateCompanionBuilder,
      (
        DbMatchEvent,
        BaseReferences<_$AppDatabase, $MatchEventsTable, DbMatchEvent>,
      ),
      DbMatchEvent,
      PrefetchHooks Function()
    >;
typedef $$MatchStateSnapshotsTableCreateCompanionBuilder =
    MatchStateSnapshotsCompanion Function({
      Value<int> matchId,
      Value<int?> currentSetId,
      required int formatVersion,
      required String stateJson,
      required String undoStackJson,
      required int lastLogSequence,
      required int updatedAt,
    });
typedef $$MatchStateSnapshotsTableUpdateCompanionBuilder =
    MatchStateSnapshotsCompanion Function({
      Value<int> matchId,
      Value<int?> currentSetId,
      Value<int> formatVersion,
      Value<String> stateJson,
      Value<String> undoStackJson,
      Value<int> lastLogSequence,
      Value<int> updatedAt,
    });

final class $$MatchStateSnapshotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MatchStateSnapshotsTable,
          DbMatchStateSnapshot
        > {
  $$MatchStateSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_state_snapshots__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchStateSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchStateSnapshotsTable> {
  $$MatchStateSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get currentSetId => $composableBuilder(
    column: $table.currentSetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get undoStackJson => $composableBuilder(
    column: $table.undoStackJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastLogSequence => $composableBuilder(
    column: $table.lastLogSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchStateSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchStateSnapshotsTable> {
  $$MatchStateSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get currentSetId => $composableBuilder(
    column: $table.currentSetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateJson => $composableBuilder(
    column: $table.stateJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get undoStackJson => $composableBuilder(
    column: $table.undoStackJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastLogSequence => $composableBuilder(
    column: $table.lastLogSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchStateSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchStateSnapshotsTable> {
  $$MatchStateSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get currentSetId => $composableBuilder(
    column: $table.currentSetId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get formatVersion => $composableBuilder(
    column: $table.formatVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateJson =>
      $composableBuilder(column: $table.stateJson, builder: (column) => column);

  GeneratedColumn<String> get undoStackJson => $composableBuilder(
    column: $table.undoStackJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastLogSequence => $composableBuilder(
    column: $table.lastLogSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchStateSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchStateSnapshotsTable,
          DbMatchStateSnapshot,
          $$MatchStateSnapshotsTableFilterComposer,
          $$MatchStateSnapshotsTableOrderingComposer,
          $$MatchStateSnapshotsTableAnnotationComposer,
          $$MatchStateSnapshotsTableCreateCompanionBuilder,
          $$MatchStateSnapshotsTableUpdateCompanionBuilder,
          (DbMatchStateSnapshot, $$MatchStateSnapshotsTableReferences),
          DbMatchStateSnapshot,
          PrefetchHooks Function({bool matchId})
        > {
  $$MatchStateSnapshotsTableTableManager(
    _$AppDatabase db,
    $MatchStateSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchStateSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchStateSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MatchStateSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> matchId = const Value.absent(),
                Value<int?> currentSetId = const Value.absent(),
                Value<int> formatVersion = const Value.absent(),
                Value<String> stateJson = const Value.absent(),
                Value<String> undoStackJson = const Value.absent(),
                Value<int> lastLogSequence = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => MatchStateSnapshotsCompanion(
                matchId: matchId,
                currentSetId: currentSetId,
                formatVersion: formatVersion,
                stateJson: stateJson,
                undoStackJson: undoStackJson,
                lastLogSequence: lastLogSequence,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> matchId = const Value.absent(),
                Value<int?> currentSetId = const Value.absent(),
                required int formatVersion,
                required String stateJson,
                required String undoStackJson,
                required int lastLogSequence,
                required int updatedAt,
              }) => MatchStateSnapshotsCompanion.insert(
                matchId: matchId,
                currentSetId: currentSetId,
                formatVersion: formatVersion,
                stateJson: stateJson,
                undoStackJson: undoStackJson,
                lastLogSequence: lastLogSequence,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchStateSnapshotsTable, DbMatchStateSnapshot>(
                    table,
                  ),
                  $$MatchStateSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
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
                    if (matchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.matchId,
                        referencedTable: $$MatchStateSnapshotsTableReferences
                            ._matchIdTable(db),
                        referencedColumn: $$MatchStateSnapshotsTableReferences
                            ._matchIdTable(db)
                            .id,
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

typedef $$MatchStateSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchStateSnapshotsTable,
      DbMatchStateSnapshot,
      $$MatchStateSnapshotsTableFilterComposer,
      $$MatchStateSnapshotsTableOrderingComposer,
      $$MatchStateSnapshotsTableAnnotationComposer,
      $$MatchStateSnapshotsTableCreateCompanionBuilder,
      $$MatchStateSnapshotsTableUpdateCompanionBuilder,
      (DbMatchStateSnapshot, $$MatchStateSnapshotsTableReferences),
      DbMatchStateSnapshot,
      PrefetchHooks Function({bool matchId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TeamsTableTableManager get teams =>
      $$TeamsTableTableManager(_db, _db.teams);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$TeamPlayersTableTableManager get teamPlayers =>
      $$TeamPlayersTableTableManager(_db, _db.teamPlayers);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$MatchTeamsTableTableManager get matchTeams =>
      $$MatchTeamsTableTableManager(_db, _db.matchTeams);
  $$MatchPlayersTableTableManager get matchPlayers =>
      $$MatchPlayersTableTableManager(_db, _db.matchPlayers);
  $$MatchSetsTableTableManager get matchSets =>
      $$MatchSetsTableTableManager(_db, _db.matchSets);
  $$RalliesTableTableManager get rallies =>
      $$RalliesTableTableManager(_db, _db.rallies);
  $$RallyRotationsTableTableManager get rallyRotations =>
      $$RallyRotationsTableTableManager(_db, _db.rallyRotations);
  $$RallyLineupPlayersTableTableManager get rallyLineupPlayers =>
      $$RallyLineupPlayersTableTableManager(_db, _db.rallyLineupPlayers);
  $$MatchLogEntriesTableTableManager get matchLogEntries =>
      $$MatchLogEntriesTableTableManager(_db, _db.matchLogEntries);
  $$MatchEventsTableTableManager get matchEvents =>
      $$MatchEventsTableTableManager(_db, _db.matchEvents);
  $$MatchStateSnapshotsTableTableManager get matchStateSnapshots =>
      $$MatchStateSnapshotsTableTableManager(_db, _db.matchStateSnapshots);
}
