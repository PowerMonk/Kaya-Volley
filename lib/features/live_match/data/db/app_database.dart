import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as legacy_sqlite;

part 'app_database.g.dart';

@DataClassName('DbTeam')
class Teams extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get currentName => text().withLength(min: 1, max: 120)();
  IntColumn get createdAt => integer()();
  IntColumn get archivedAt => integer().nullable()();
}

@DataClassName('DbPlayer')
class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get currentName => text().withLength(min: 1, max: 120)();
  IntColumn get createdAt => integer()();
  IntColumn get archivedAt => integer().nullable()();
}

@DataClassName('DbTeamPlayer')
class TeamPlayers extends Table {
  IntColumn get teamId =>
      integer().references(Teams, #id, onDelete: KeyAction.cascade)();
  IntColumn get playerId =>
      integer().references(Players, #id, onDelete: KeyAction.cascade)();
  IntColumn get jerseyNumber => integer().nullable()();
  TextColumn get role => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get joinedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {teamId, playerId};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {teamId, jerseyNumber},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (jersey_number IS NULL OR jersey_number >= 0)',
  ];
}

@DataClassName('DbMatch')
class Matches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get status => text()();
  IntColumn get createdAt => integer()();
  IntColumn get startedAt => integer().nullable()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get archivedAt => integer().nullable()();
  IntColumn get regularSetPoints => integer().withDefault(const Constant(25))();
  IntColumn get decidingSetPoints =>
      integer().withDefault(const Constant(15))();
  BoolColumn get winByTwo => boolean().withDefault(const Constant(true))();
  IntColumn get matchWinsRequired => integer().withDefault(const Constant(3))();
  IntColumn get maxExtraPoints => integer().nullable()();
  IntColumn get maxPlayerChanges => integer().withDefault(const Constant(6))();
  IntColumn get maxTimeoutsPerSet => integer().withDefault(const Constant(2))();
  IntColumn get timeoutSeconds => integer().withDefault(const Constant(30))();
  IntColumn get matchSetCount => integer().withDefault(const Constant(5))();
  IntColumn get initialKayaSets => integer().withDefault(const Constant(0))();
  IntColumn get initialRivalSets => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('in_progress', 'completed', 'archived'))",
    'CHECK (match_wins_required >= 1)',
    'CHECK (initial_kaya_sets >= 0 AND initial_rival_sets >= 0)',
    'CHECK (regular_set_points > 0 AND deciding_set_points > 0)',
    'CHECK (max_extra_points IS NULL OR max_extra_points >= 0)',
    'CHECK (max_player_changes >= 0)',
    'CHECK (max_timeouts_per_set >= 0)',
    'CHECK (timeout_seconds > 0)',
    'CHECK (match_set_count >= 1 AND match_set_count % 2 = 1)',
  ];
}

@DataClassName('DbMatchTeam')
class MatchTeams extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get teamId => integer().nullable().references(
    Teams,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get side => text()();
  TextColumn get nameSnapshot => text().withLength(min: 1, max: 120)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {matchId, side},
    {id, matchId},
  ];

  @override
  List<String> get customConstraints => ["CHECK (side IN ('kaya', 'rival'))"];
}

@DataClassName('DbMatchPlayer')
class MatchPlayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer()();
  IntColumn get matchTeamId => integer()();
  IntColumn get playerId => integer().nullable().references(
    Players,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get nameSnapshot => text().withLength(min: 1, max: 120)();
  IntColumn get jerseyNumberSnapshot => integer().nullable()();
  TextColumn get roleSnapshot => text().nullable()();
  IntColumn get rosterOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isInRoster => boolean().withDefault(const Constant(true))();
  IntColumn get startingPosition => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {id, matchTeamId, matchId},
    {id, matchId},
    {matchTeamId, jerseyNumberSnapshot},
    {matchTeamId, startingPosition},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'CHECK (jersey_number_snapshot IS NULL OR jersey_number_snapshot >= 0)',
    'CHECK (roster_order >= 0)',
    'CHECK (starting_position IS NULL OR '
        '(starting_position BETWEEN 1 AND 6 AND is_in_roster = 1))',
  ];
}

@DataClassName('DbMatchSet')
class MatchSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get setNumber => integer()();
  TextColumn get status => text()();
  TextColumn get historyScope => text()();
  IntColumn get trackingStartKayaPoints => integer().nullable()();
  IntColumn get trackingStartRivalPoints => integer().nullable()();
  IntColumn get firstServerMatchTeamId => integer().nullable()();
  IntColumn get finalKayaPoints => integer().nullable()();
  IntColumn get finalRivalPoints => integer().nullable()();
  IntColumn get winnerMatchTeamId => integer().nullable()();
  TextColumn get kayaEndAtCompletion => text().nullable()();
  IntColumn get startedAt => integer().nullable()();
  IntColumn get completedAt => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {matchId, setNumber},
    {id, matchId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (first_server_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (winner_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'CHECK ((tracking_start_kaya_points IS NULL) = '
        '(tracking_start_rival_points IS NULL))',
    'CHECK ((final_kaya_points IS NULL) = (final_rival_points IS NULL))',
    'CHECK (tracking_start_kaya_points IS NULL OR '
        '(tracking_start_kaya_points >= 0 AND tracking_start_rival_points >= 0))',
    'CHECK (final_kaya_points IS NULL OR '
        '(final_kaya_points >= 0 AND final_rival_points >= 0))',
    'CHECK (set_number >= 1)',
    "CHECK (status IN ('not_started', 'in_progress', 'completed', 'unknown'))",
    "CHECK (history_scope IN ('full_from_zero', 'started_mid_set', 'imported_partial'))",
  ];
}

@DataClassName('DbRally')
class Rallies extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer()();
  IntColumn get setId => integer()();
  IntColumn get rallyNumber => integer()();
  IntColumn get servingMatchTeamId => integer().nullable()();
  IntColumn get serverMatchPlayerId => integer().nullable()();
  IntColumn get startedAt => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {setId, rallyNumber},
    {id, matchId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (set_id, match_id) REFERENCES match_sets (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (serving_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (server_match_player_id, serving_match_team_id, match_id) '
        'REFERENCES match_players (id, match_team_id, match_id) ON DELETE CASCADE',
    'CHECK (server_match_player_id IS NULL OR serving_match_team_id IS NOT NULL)',
    'CHECK (started_at >= 0)',
    'CHECK (rally_number >= 1)',
  ];
}

@DataClassName('DbRallyRotation')
class RallyRotations extends Table {
  IntColumn get rallyId => integer()();
  IntColumn get matchId => integer()();
  IntColumn get matchTeamId => integer()();
  IntColumn get rotationNumber => integer()();

  @override
  Set<Column<Object>> get primaryKey => {rallyId, matchTeamId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (rally_id, match_id) REFERENCES rallies (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (match_team_id, match_id) REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'CHECK (rotation_number BETWEEN 1 AND 6)',
  ];
}

@DataClassName('DbRallyLineupPlayer')
class RallyLineupPlayers extends Table {
  IntColumn get rallyId => integer()();
  IntColumn get matchId => integer()();
  IntColumn get matchTeamId => integer()();
  IntColumn get courtPosition => integer()();
  IntColumn get matchPlayerId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {rallyId, matchTeamId, courtPosition};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {rallyId, matchTeamId, matchPlayerId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (rally_id, match_id) REFERENCES rallies (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (match_team_id, match_id) REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (match_player_id, match_team_id, match_id) '
        'REFERENCES match_players (id, match_team_id, match_id) ON DELETE CASCADE',
    'CHECK (court_position BETWEEN 1 AND 6)',
  ];
}

@DataClassName('DbMatchLogEntry')
class MatchLogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get sequence => integer()();
  TextColumn get kind => text()();
  IntColumn get targetLogEntryId => integer().nullable()();
  TextColumn get targetKind => text().nullable()();
  IntColumn get targetValue => integer().nullable()();
  IntColumn get occurredAt => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {matchId, sequence},
    {id, matchId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (target_log_entry_id, match_id) '
        'REFERENCES match_log_entries (id, match_id) ON DELETE CASCADE',
    "CHECK (kind IN ('event', 'undo', 'action'))",
    'CHECK (sequence >= 1)',
    'CHECK ((target_log_entry_id IS NULL) OR '
        '(kind = \'undo\' AND target_kind IS NOT NULL))',
  ];
}

@DataClassName('DbMatchEvent')
class MatchEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer()();
  IntColumn get logEntryId => integer()();
  IntColumn get rallyId => integer()();
  TextColumn get eventType => text()();
  IntColumn get actorMatchPlayerId => integer().nullable()();
  IntColumn get actorMatchTeamId => integer().nullable()();
  IntColumn get faultingMatchTeamId => integer().nullable()();
  IntColumn get pointWinnerMatchTeamId => integer().nullable()();

  /// The match participant whose court half contains this event's location.
  IntColumn get courtMatchTeamId => integer().nullable()();

  /// `courtU`: that team's end line (0) toward the net (1).
  RealColumn get courtU => real().nullable()();

  /// `courtV`: that team's left sideline (0) to right sideline (1), facing net.
  RealColumn get courtV => real().nullable()();

  /// Physical left/right end occupied by `courtMatchTeamId` when captured.
  TextColumn get courtEndAtCapture => text().nullable()();
  IntColumn get kayaPointsAfter => integer().nullable()();
  IntColumn get rivalPointsAfter => integer().nullable()();
  IntColumn get occurredAt => integer()();
  TextColumn get metadataJson => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {logEntryId},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (log_entry_id, match_id) '
        'REFERENCES match_log_entries (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (rally_id, match_id) '
        'REFERENCES rallies (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (actor_match_player_id, actor_match_team_id, match_id) '
        'REFERENCES match_players (id, match_team_id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (actor_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (faulting_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (point_winner_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'FOREIGN KEY (court_match_team_id, match_id) '
        'REFERENCES match_teams (id, match_id) ON DELETE CASCADE',
    'CHECK (actor_match_player_id IS NULL OR actor_match_team_id IS NOT NULL)',
    'CHECK (occurred_at >= 0)',
    "CHECK ((court_u IS NULL AND court_v IS NULL AND court_match_team_id IS NULL AND court_end_at_capture IS NULL) OR (court_u IS NOT NULL AND court_v IS NOT NULL AND court_match_team_id IS NOT NULL AND court_end_at_capture IN ('left', 'right') AND court_u BETWEEN 0.0 AND 1.0 AND court_v BETWEEN 0.0 AND 1.0))",
    'CHECK ((kaya_points_after IS NULL) = (rival_points_after IS NULL))',
    'CHECK ((kaya_points_after IS NULL) OR '
        '(kaya_points_after >= 0 AND rival_points_after >= 0))',
  ];
}

@DataClassName('DbMatchStateSnapshot')
class MatchStateSnapshots extends Table {
  IntColumn get matchId =>
      integer().references(Matches, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentSetId => integer().nullable()();
  IntColumn get formatVersion => integer()();
  TextColumn get stateJson => text()();
  TextColumn get undoStackJson => text()();
  IntColumn get lastLogSequence => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {matchId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (current_set_id, match_id) '
        'REFERENCES match_sets (id, match_id)',
  ];
}

@DriftDatabase(
  tables: [
    Teams,
    Players,
    TeamPlayers,
    Matches,
    MatchTeams,
    MatchPlayers,
    MatchSets,
    Rallies,
    RallyRotations,
    RallyLineupPlayers,
    MatchLogEntries,
    MatchEvents,
    MatchStateSnapshots,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor}) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createIndexes();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await _upgradeLegacyV1(migrator);
        return;
      }
      if (from < 3) await _upgradeV2ToV3(migrator);
      if (from < 4) await _upgradeV3ToV4(migrator);
      if (from < 5) await _upgradeV4ToV5(migrator);
      if (from < 6) await _upgradeV5ToV6(migrator);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _upgradeLegacyV1(Migrator migrator) async {
    // The old schema has no foreign keys. Enable them before the migration
    // transaction; PRAGMA foreign_keys cannot be changed inside a transaction.
    await customStatement('PRAGMA foreign_keys = ON');
    await transaction(() async {
      await migrator.createAll();
      await _createIndexes();
    });
    final violations = await customSelect('PRAGMA foreign_key_check').get();
    if (violations.isNotEmpty) {
      throw StateError('Legacy match migration created foreign-key violations');
    }
  }

  Future<void> _upgradeV2ToV3(Migrator migrator) async {
    // v3 adds match-roster membership/starting slots and permits jersey reuse
    // after a roster member is removed. Rebuild both tables so existing v2
    // rows are preserved while the new checks/indexes become active.
    await customStatement('PRAGMA foreign_keys = OFF');
    await transaction(() async {
      await customStatement(
        'DROP INDEX IF EXISTS idx_team_players_active_jersey',
      );
      await migrator.alterTable(TableMigration(teamPlayers));
      await migrator.alterTable(
        TableMigration(
          matchPlayers,
          newColumns: [matchPlayers.isInRoster, matchPlayers.startingPosition],
          columnTransformer: {
            matchPlayers.isInRoster: const Constant(true),
            matchPlayers.startingPosition: const Constant(null),
          },
        ),
      );
      await customStatement('''
        UPDATE match_players
        SET starting_position = roster_order + 1
        WHERE is_in_roster = 1
          AND roster_order BETWEEN 0 AND 5
          AND match_team_id IN (
            SELECT id FROM match_teams WHERE side = 'kaya'
          )
      ''');
      await _createIndexes();
    });
    final violations = await customSelect('PRAGMA foreign_key_check').get();
    if (violations.isNotEmpty) {
      await customStatement('PRAGMA foreign_keys = ON');
      throw StateError(
        'Roster schema migration created foreign-key violations',
      );
    }
    await customStatement('PRAGMA foreign_keys = ON');
  }

  Future<void> _upgradeV3ToV4(Migrator migrator) async {
    await migrator.addColumn(matches, matches.maxPlayerChanges);
  }

  Future<void> _upgradeV4ToV5(Migrator migrator) async {
    await migrator.addColumn(matches, matches.maxTimeoutsPerSet);
    await migrator.addColumn(matches, matches.timeoutSeconds);
  }

  Future<void> _upgradeV5ToV6(Migrator migrator) async {
    await migrator.addColumn(matches, matches.matchSetCount);
  }

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_matches_status_started '
      'ON matches(status, started_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_log_match_sequence '
      'ON match_log_entries(match_id, sequence)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_events_actor_type '
      'ON match_events(actor_match_player_id, event_type)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_events_point_court '
      'ON match_events(point_winner_match_team_id, court_match_team_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_rally_rotations_team_rotation '
      'ON rally_rotations(match_team_id, rotation_number, rally_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_rally_lineup_player '
      'ON rally_lineup_players(match_player_id, rally_id)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_team_players_active_jersey '
      'ON team_players(team_id, jersey_number) '
      'WHERE is_active = 1 AND jersey_number IS NOT NULL',
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'kaya_match',
      native: DriftNativeOptions(
        databasePath: () async {
          final databaseDirectory = await legacy_sqlite.getDatabasesPath();
          // Keep the existing sqflite file path so Drift can migrate its v1 row.
          return p.join(databaseDirectory, 'kaya_match.db');
        },
      ),
    );
  }
}
