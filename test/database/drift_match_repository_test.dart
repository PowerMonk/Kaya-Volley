import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/features/live_match/application/match_engine.dart';
import 'package:kaya_volley/features/live_match/data/db/app_database.dart';
import 'package:kaya_volley/features/live_match/data/drift_match_repository.dart';
import 'package:kaya_volley/features/live_match/data/drift_team_repository.dart';
import 'package:kaya_volley/features/live_match/data/match_repository.dart';
import 'package:kaya_volley/features/live_match/domain/live_match.dart';
import 'package:kaya_volley/features/live_match/domain/match_state.dart';
import 'package:kaya_volley/features/live_match/models/point_heatmap.dart';
import 'package:kaya_volley/features/live_match/models/match_settings.dart';
import 'package:path/path.dart' as p;

import 'legacy_database.dart';

void main() {
  late AppDatabase database;
  late DriftMatchRepository matches;
  late DriftTeamRepository teams;
  Directory? temporaryDirectory;

  setUp(() {
    database = AppDatabase(
      executor: DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    matches = DriftMatchRepository(database);
    teams = DriftTeamRepository(database);
  });

  tearDown(() async {
    await database.close();
    final directory = temporaryDirectory;
    if (directory != null && await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  test('creates a relational schema and enables foreign keys', () async {
    await database.select(database.matches).get();
    final foreignKeys = await database
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.read<int>('foreign_keys'), 1);

    final tables = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final names = tables.map((row) => row.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'teams',
        'players',
        'team_players',
        'matches',
        'match_teams',
        'match_players',
        'match_sets',
        'rallies',
        'rally_rotations',
        'rally_lineup_players',
        'match_log_entries',
        'match_events',
        'match_state_snapshots',
      ]),
    );
    expect(names, isNot(contains('active_match')));
  });

  test(
    'upgrades v2 match players and preserves reserved jersey numbers',
    () async {
      await database.close();
      temporaryDirectory = await Directory.systemTemp.createTemp(
        'kaya-drift-v2-upgrade-',
      );
      final file = File(p.join(temporaryDirectory!.path, 'kaya_match.db'));
      database = AppDatabase(
        executor: DatabaseConnection(
          NativeDatabase(file),
          closeStreamsSynchronously: true,
        ),
      );
      matches = DriftMatchRepository(database);
      final matchId = await matches.createMatch(_draft(name: 'v2 upgrade'));
      final before = await (database.select(
        database.matchPlayers,
      )..where((player) => player.matchId.equals(matchId))).get();
      expect(before, hasLength(6));

      await database.close();
      database = AppDatabase(
        executor: DatabaseConnection(
          NativeDatabase(
            file,
            setup: (rawDb) {
              rawDb.execute('PRAGMA foreign_keys = OFF');
              rawDb.execute('''
              CREATE TEMP TABLE saved_match_players AS
              SELECT id, match_id, match_team_id, player_id, name_snapshot,
                     jersey_number_snapshot, role_snapshot, roster_order
              FROM match_players
            ''');
              rawDb.execute('DROP TABLE match_players');
              rawDb.execute('''
              CREATE TABLE match_players (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                match_id INTEGER NOT NULL,
                match_team_id INTEGER NOT NULL,
                player_id INTEGER REFERENCES players(id) ON DELETE SET NULL,
                name_snapshot TEXT NOT NULL,
                jersey_number_snapshot INTEGER,
                role_snapshot TEXT,
                roster_order INTEGER NOT NULL DEFAULT 0,
                UNIQUE (match_team_id, jersey_number_snapshot),
                UNIQUE (id, match_id),
                UNIQUE (id, match_team_id, match_id),
                FOREIGN KEY (match_team_id, match_id)
                  REFERENCES match_teams(id, match_id) ON DELETE CASCADE,
                CHECK (jersey_number_snapshot IS NULL OR jersey_number_snapshot >= 0),
                CHECK (roster_order >= 0)
              )
            ''');
              rawDb.execute('''
              INSERT INTO match_players (
                id, match_id, match_team_id, player_id, name_snapshot,
                jersey_number_snapshot, role_snapshot, roster_order
              )
              SELECT id, match_id, match_team_id, player_id, name_snapshot,
                     jersey_number_snapshot, role_snapshot, roster_order
              FROM saved_match_players
            ''');
              rawDb.execute('DROP TABLE saved_match_players');
              rawDb.execute('''
              CREATE TEMP TABLE saved_matches AS
              SELECT id, name, status, created_at, started_at, completed_at,
                     archived_at, regular_set_points, deciding_set_points,
                     win_by_two, match_wins_required, max_extra_points, initial_kaya_sets,
                     initial_rival_sets
              FROM matches
            ''');
              rawDb.execute('DROP TABLE matches');
              rawDb.execute('''
              CREATE TABLE matches (
                id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                status TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                started_at INTEGER,
                completed_at INTEGER,
                archived_at INTEGER,
                regular_set_points INTEGER NOT NULL DEFAULT 25,
                deciding_set_points INTEGER NOT NULL DEFAULT 15,
                win_by_two INTEGER NOT NULL DEFAULT 1,
                match_wins_required INTEGER NOT NULL DEFAULT 3,
                max_extra_points INTEGER,
                initial_kaya_sets INTEGER NOT NULL DEFAULT 0,
                initial_rival_sets INTEGER NOT NULL DEFAULT 0,
                CHECK (status IN ('in_progress', 'completed', 'archived')),
                CHECK (match_wins_required >= 1),
                CHECK (initial_kaya_sets >= 0 AND initial_rival_sets >= 0),
                CHECK (regular_set_points > 0 AND deciding_set_points > 0),
                CHECK (max_extra_points IS NULL OR max_extra_points >= 0)
              )
            ''');
              rawDb.execute('''
              INSERT INTO matches (
                id, name, status, created_at, started_at, completed_at,
                archived_at, regular_set_points, deciding_set_points,
                win_by_two, match_wins_required, max_extra_points, initial_kaya_sets,
                initial_rival_sets
              )
              SELECT id, name, status, created_at, started_at, completed_at,
                     archived_at, regular_set_points, deciding_set_points,
                     win_by_two, match_wins_required, max_extra_points, initial_kaya_sets,
                     initial_rival_sets
              FROM saved_matches
            ''');
              rawDb.execute('DROP TABLE saved_matches');
              rawDb.execute('PRAGMA user_version = 2');
            },
          ),
          closeStreamsSynchronously: true,
        ),
      );
      matches = DriftMatchRepository(database);

      final reserved = await matches.reservedJerseyNumbers(matchId);
      final migrated = await (database.select(
        database.matchPlayers,
      )..where((player) => player.matchId.equals(matchId))).get();
      final kayaTeam =
          await (database.select(database.matchTeams)..where(
                (team) =>
                    team.matchId.equals(matchId) & team.side.equals('kaya'),
              ))
              .getSingle();
      final migratedKayaPlayers = migrated
          .where((player) => player.matchTeamId == kayaTeam.id)
          .toList();

      expect(reserved, hasLength(6));
      expect(migrated, hasLength(6));
      final loadedMatch = (await matches.loadMatch(matchId))!;
      expect(loadedMatch.snapshot.state.settings.maxPlayerChanges, 6);
      expect(loadedMatch.snapshot.state.settings.maxTimeoutsPerSet, 2);
      expect(loadedMatch.snapshot.state.settings.timeoutSeconds, 30);
      expect(loadedMatch.snapshot.state.settings.matchSetCount, 5);
      expect(
        migratedKayaPlayers.map((player) => player.startingPosition).toSet(),
        {1, 2, 3, 4, 5, 6},
      );
      expect(migrated.every((player) => player.isInRoster), isTrue);
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
    },
  );

  test(
    'imports the legacy JSON row once and preserves its active score',
    () async {
      await database.close();
      temporaryDirectory = await Directory.systemTemp.createTemp(
        'kaya-drift-migration-',
      );
      final file = File(p.join(temporaryDirectory!.path, 'kaya_match.db'));
      final legacy = LegacyDatabase(
        DatabaseConnection(
          NativeDatabase(file),
          closeStreamsSynchronously: true,
        ),
      );
      final oldSnapshot = MatchEngine().snapshot();
      await legacy
          .into(legacy.legacyActiveMatches)
          .insert(
            LegacyActiveMatchesCompanion.insert(
              id: const Value(1),
              payload: jsonEncode(oldSnapshot.toJson()),
              updatedAt: '2026-12-27T00:00:00.000Z',
            ),
          );
      await legacy.close();

      database = AppDatabase(
        executor: DatabaseConnection(
          NativeDatabase(file),
          closeStreamsSynchronously: true,
        ),
      );
      matches = DriftMatchRepository(database);
      final imported = (await matches.loadActive())!;

      expect(imported.summary.kayaPoints, 12);
      expect(imported.summary.rivalPoints, 10);
      expect(imported.snapshot.state.logEntries, hasLength(3));
      expect(await database.select(database.matchEvents).get(), hasLength(3));
      final importedSet = await (database.select(
        database.matchSets,
      )..where((set) => set.matchId.equals(imported.summary.id))).getSingle();
      expect(importedSet.historyScope, 'imported_partial');
      expect(importedSet.trackingStartKayaPoints, isNull);
      expect(importedSet.trackingStartRivalPoints, isNull);
      expect(
        await database
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'active_match'",
            )
            .get(),
        isEmpty,
      );
    },
  );

  test(
    'roster changes do not mutate match-time participant snapshots',
    () async {
      final trackedTeamId = await teams.createTeam('North Club');
      final rivalTeamId = await teams.createTeam('South Club');
      final canonicalPlayerId = await teams.createPlayer('Alex Original');
      await teams.addPlayerToTeam(
        teamId: trackedTeamId,
        playerId: canonicalPlayerId,
        jerseyNumber: 4,
        role: 'OH',
      );

      final draft = _draft(
        name: 'Roster snapshot test',
        trackedTeamId: trackedTeamId,
        rivalTeamId: rivalTeamId,
        trackedTeamName: 'North Club',
        rivalTeamName: 'South Club',
        trackedPlayers: [
          MatchPlayerDraft(
            player: const CourtPlayer(
              number: 4,
              name: 'Alex Original',
              role: 'OH',
            ),
            canonicalPlayerId: canonicalPlayerId,
          ),
        ],
      );
      final matchId = await matches.createMatch(draft);

      await teams.renameTeam(trackedTeamId, 'North Club Renamed');
      await teams.renamePlayer(canonicalPlayerId, 'Alex Updated');
      await teams.movePlayer(
        playerId: canonicalPlayerId,
        fromTeamId: trackedTeamId,
        toTeamId: rivalTeamId,
        jerseyNumber: 12,
        role: 'S',
      );

      final matchTeam =
          await (database.select(database.matchTeams)..where(
                (row) => row.matchId.equals(matchId) & row.side.equals('kaya'),
              ))
              .getSingle();
      final matchPlayer =
          await (database.select(database.matchPlayers)..where(
                (row) =>
                    row.matchTeamId.equals(matchTeam.id) &
                    row.jerseyNumberSnapshot.equals(4),
              ))
              .getSingle();

      expect(matchTeam.nameSnapshot, 'North Club');
      expect(matchPlayer.nameSnapshot, 'Alex Original');
      expect(matchPlayer.jerseyNumberSnapshot, 4);
      expect(matchPlayer.roleSnapshot, 'OH');
      expect(matchPlayer.playerId, canonicalPlayerId);
      expect(
        (await teams.listPlayers(trackedTeamId))
            .any((player) => player.playerId == canonicalPlayerId),
        isFalse,
      );
      expect(
        (await teams.listPlayers(rivalTeamId)).single.name,
        'Alex Updated',
      );

      await teams.archiveTeam(trackedTeamId);
      expect(
        (await teams.listTeams(includeArchived: true))
            .singleWhere((team) => team.id == trackedTeamId)
            .archived,
        isTrue,
      );
      await (database.delete(
        database.teams,
      )..where((team) => team.id.equals(trackedTeamId))).go();
      await (database.delete(
        database.players,
      )..where((player) => player.id.equals(canonicalPlayerId))).go();
      final retainedTeamSnapshot = await (database.select(
        database.matchTeams,
      )..where((row) => row.id.equals(matchTeam.id))).getSingle();
      final retainedPlayerSnapshot = await (database.select(
        database.matchPlayers,
      )..where((row) => row.id.equals(matchPlayer.id))).getSingle();
      expect(retainedTeamSnapshot.nameSnapshot, 'North Club');
      expect(retainedTeamSnapshot.teamId, isNull);
      expect(retainedPlayerSnapshot.nameSnapshot, 'Alex Original');
      expect(retainedPlayerSnapshot.jerseyNumberSnapshot, 4);
      expect(retainedPlayerSnapshot.playerId, isNull);
    },
  );

  test('deleting a match removes only match-owned rows', () async {
    final canonicalTeamId = await teams.createTeam('Persistent team');
    final canonicalPlayerId = await teams.createPlayer('Persistent player');
    await teams.addPlayerToTeam(
      teamId: canonicalTeamId,
      playerId: canonicalPlayerId,
      jerseyNumber: 8,
      role: 'OH',
    );
    final matchId = await matches.createMatch(
      _draft(
        name: 'Delete match test',
        trackedTeamId: canonicalTeamId,
        trackedTeamName: 'Persistent team',
        trackedPlayers: [
          MatchPlayerDraft(
            player: const CourtPlayer(
              number: 8,
              name: 'Persistent player',
              role: 'OH',
            ),
            canonicalPlayerId: canonicalPlayerId,
          ),
        ],
      ),
    );

    await matches.deleteMatch(matchId);

    expect(await database.select(database.matches).get(), isEmpty);
    expect(await database.select(database.matchEvents).get(), isEmpty);
    expect(await database.select(database.matchLogEntries).get(), isEmpty);
    expect((await teams.listTeams()).single.id, canonicalTeamId);
    expect(
      (await teams.listPlayers(canonicalTeamId)).single.playerId,
      canonicalPlayerId,
    );
  });

  test('cancelled matches remain archived until permanently deleted', () async {
    final matchId = await matches.createMatch(_draft(name: 'Cancelled match'));

    await matches.archiveMatch(matchId);

    expect(await matches.loadActive(), isNull);
    expect(
      (await matches.listMatches()).any((match) => match.id == matchId),
      isFalse,
    );
    final archived = await matches.listMatches(includeArchived: true);
    expect(
      archived.singleWhere((match) => match.id == matchId).status,
      StoredMatchStatus.archived,
    );

    await matches.deleteMatch(matchId);

    expect(await matches.loadMatch(matchId), isNull);
    expect(
      (await matches.listMatches(includeArchived: true))
          .any((match) => match.id == matchId),
      isFalse,
    );
  });

  test('multiple matches remain listable and completed matches load', () async {
    final activeId = await matches.createMatch(_draft(name: 'Current match'));
    final completedState = MatchState.demo()
      ..kayaSets = 3
      ..completedSetWinner = MatchTeam.kaya
      ..matchWinner = MatchTeam.kaya
      ..completedSets = [
        const CompletedSetResult(
          setNumber: 2,
          kayaPoints: 25,
          rivalPoints: 20,
          winner: MatchTeam.kaya,
          firstServingTeam: MatchTeam.kaya,
          kayaEnd: CourtEnd.left,
        ),
      ];
    final completedId = await matches.createMatch(
      _draft(
        name: 'Completed match',
        snapshot: MatchEngine(initialState: completedState).snapshot(),
        initialKayaSets: 2,
      ),
    );

    expect((await matches.loadActive())!.summary.id, activeId);
    final listed = await matches.listMatches();
    expect(
      listed.map((match) => match.id),
      containsAll([activeId, completedId]),
    );
    expect(
      (await matches.loadMatch(completedId))!.snapshot.state.matchWinner,
      MatchTeam.kaya,
    );
  });

  test(
    'creating a match from a free board starts a clean saved match',
    () async {
      final settings = const MatchSettings(
        matchSetCount: 3,
        regularSetPoints: 25,
        decidingSetPoints: 15,
      );
      final freshState = MatchState.newMatch(
        settings: settings,
        roster: mockStartingLineup,
        startingLineup: mockStartingLineup,
      );
      final matchId = await matches.createMatch(
        _draft(
          name: 'Kaya vs North Club',
          snapshot: MatchEngine(initialState: freshState).snapshot(),
        ),
      );

      final reopened = (await matches.loadMatch(matchId))!;
      expect(reopened.summary.status, StoredMatchStatus.inProgress);
      expect(reopened.snapshot.state.kayaPoints, 0);
      expect(reopened.snapshot.state.rivalPoints, 0);
      expect(reopened.snapshot.state.kayaSets, 0);
      expect(reopened.snapshot.state.rivalSets, 0);
      expect(reopened.snapshot.state.setNumber, 1);
      expect(reopened.snapshot.state.events, isEmpty);
      expect(reopened.snapshot.state.settings.matchSetCount, 3);
      expect(
        reopened.snapshot.state.startingLineup.map((player) => player.number),
        mockStartingLineup.map((player) => player.number),
      );
    },
  );

  test(
    'match roster and starting six update the active court immediately',
    () async {
      final matchId = await matches.createMatch(
        _draft(name: 'Roster recovery'),
      );
      final session = (await matches.loadMatch(matchId))!;
      final engine = MatchEngine()..restore(session.snapshot);
      final reserve = const CourtPlayer(
        number: 18,
        name: 'Taylor Reserve',
        role: 'OH',
      );
      final newStartingLineup = [
        engine.state.startingLineup[1],
        engine.state.startingLineup[0],
        ...engine.state.startingLineup.skip(2),
      ];

      engine.updateConfiguration(
        settings: engine.state.settings,
        roster: [...engine.state.roster, reserve],
        startingLineup: newStartingLineup,
      );
      await matches.saveSnapshot(matchId, engine.snapshot());

      final reopened = (await matches.loadMatch(matchId))!;
      expect(
        reopened.snapshot.state.roster.any(
          (player) =>
              player.number == reserve.number && player.name == reserve.name,
        ),
        isTrue,
      );
      expect(reopened.snapshot.state.startingLineup.first.number, 4);
      expect(reopened.snapshot.state.playersAtPositions.first.number, 4);
      final dbReserve =
          await (database.select(database.matchPlayers)..where(
                (player) =>
                    player.matchId.equals(matchId) &
                    player.jerseyNumberSnapshot.equals(18),
              ))
              .getSingle();
      expect(dbReserve.isInRoster, isTrue);
      expect(dbReserve.startingPosition, isNull);
      final playerFour =
          await (database.select(database.matchPlayers)..where(
                (player) =>
                    player.matchId.equals(matchId) &
                    player.jerseyNumberSnapshot.equals(4),
              ))
              .getSingle();
      expect(playerFour.startingPosition, 1);
    },
  );

  test('court substitutions persist and update the next-set lineup', () async {
    final matchId = await matches.createMatch(_draft(name: 'Substitution'));
    final session = (await matches.loadMatch(matchId))!;
    final engine = MatchEngine()..restore(session.snapshot);
    final leavingPlayer = engine.state.playersAtPositions.first;
    const enteringPlayer = CourtPlayer(
      number: 18,
      name: 'Taylor Reserve',
      role: 'OH',
    );

    engine.updateConfiguration(
      settings: engine.state.settings,
      roster: [...engine.state.roster, enteringPlayer],
      startingLineup: engine.state.startingLineup,
    );
    engine.substitutePlayer(
      playerOnCourtNumber: leavingPlayer.number,
      substituteNumber: enteringPlayer.number,
    );
    final secondPlayerLeaving = engine.state.playersAtPositions[2];
    engine.substitutePlayer(
      playerOnCourtNumber: secondPlayerLeaving.number,
      substituteNumber: leavingPlayer.number,
    );
    await matches.saveSnapshot(matchId, engine.snapshot());

    final reopened = (await matches.loadMatch(matchId))!;
    expect(
      reopened.snapshot.state.playersAtPositions.first.number,
      enteringPlayer.number,
    );
    expect(
      reopened.snapshot.state.startingLineup.first.number,
      enteringPlayer.number,
    );
    expect(
      reopened.snapshot.state.playersAtPositions[2].number,
      leavingPlayer.number,
    );
    expect(
      reopened.snapshot.state.startingLineup[2].number,
      leavingPlayer.number,
    );
    expect(
      reopened.snapshot.state.roster.any(
        (player) => player.number == leavingPlayer.number,
      ),
      isTrue,
    );
    final enteringRow =
        await (database.select(database.matchPlayers)..where(
              (player) =>
                  player.matchId.equals(matchId) &
                  player.jerseyNumberSnapshot.equals(enteringPlayer.number),
            ))
            .getSingle();
    final leavingRow =
        await (database.select(database.matchPlayers)..where(
              (player) =>
                  player.matchId.equals(matchId) &
                  player.jerseyNumberSnapshot.equals(leavingPlayer.number),
            ))
            .getSingle();
    expect(enteringRow.startingPosition, 1);
    expect(leavingRow.startingPosition, 3);
    final secondLeavingRow =
        await (database.select(database.matchPlayers)..where(
              (player) =>
                  player.matchId.equals(matchId) &
                  player.jerseyNumberSnapshot.equals(
                    secondPlayerLeaving.number,
                  ),
            ))
            .getSingle();
    expect(secondLeavingRow.startingPosition, isNull);
  });

  test('player-change limit persists and resets when a set starts', () async {
    final engine = MatchEngine();
    final initial = engine.state;
    const reserve = CourtPlayer(number: 21, name: 'Morgan Bench', role: 'MB');
    engine.updateConfiguration(
      settings: const MatchSettings(
        maxPlayerChanges: 1,
        maxTimeoutsPerSet: 3,
        timeoutSeconds: 45,
      ),
      roster: [...initial.roster, reserve],
      startingLineup: initial.startingLineup,
    );
    final matchId = await matches.createMatch(
      _draft(name: 'One change limit', snapshot: engine.snapshot()),
    );
    final active = MatchEngine()
      ..restore((await matches.loadMatch(matchId))!.snapshot);
    final outgoing = active.state.playersAtPositions.first;

    expect(
      active.substitutePlayer(
        playerOnCourtNumber: outgoing.number,
        substituteNumber: reserve.number,
      ),
      isTrue,
    );
    expect(active.state.playerChangesUsed, 1);
    expect(
      active.substitutePlayer(
        playerOnCourtNumber: reserve.number,
        substituteNumber: outgoing.number,
      ),
      isFalse,
    );
    await matches.saveSnapshot(matchId, active.snapshot());

    final reopened = (await matches.loadMatch(matchId))!;
    expect(reopened.snapshot.state.settings.maxPlayerChanges, 1);
    expect(reopened.snapshot.state.settings.maxTimeoutsPerSet, 3);
    expect(reopened.snapshot.state.settings.timeoutSeconds, 45);
    expect(reopened.snapshot.state.playerChangesUsed, 1);
    final setCompleteState = reopened.snapshot.state.copy()
      ..completedSetWinner = MatchTeam.kaya;
    final nextSet = MatchEngine(initialState: setCompleteState);
    expect(nextSet.startNextSet(MatchTeam.rival, CourtEnd.right), isTrue);
    expect(nextSet.state.playerChangesUsed, 0);
  });

  test('odd match set count controls deciding points and match victory', () {
    final oneSetState = MatchState.demo()
      ..settings = const MatchSettings(
        matchSetCount: 1,
        regularSetPoints: 25,
        decidingSetPoints: 15,
      )
      ..kayaSets = 0
      ..rivalSets = 0
      ..setNumber = 1
      ..kayaPoints = 14
      ..rivalPoints = 13
      ..completedSets = []
      ..logEntries = []
      ..nextLogEntryId = 1;
    final oneSet = MatchEngine(initialState: oneSetState);

    expect(oneSet.state.settings.targetForSet(1), 15);
    expect(oneSet.recordEvent(MatchEventType.kayaPoint), isTrue);
    expect(oneSet.state.completedSetWinner, MatchTeam.kaya);
    expect(oneSet.state.kayaSets, 1);
    expect(oneSet.state.matchWinner, MatchTeam.kaya);

    final bestOfThreeState = MatchState.demo()
      ..settings = const MatchSettings(
        matchSetCount: 3,
        regularSetPoints: 25,
        decidingSetPoints: 15,
      )
      ..kayaSets = 1
      ..rivalSets = 1
      ..setNumber = 3
      ..kayaPoints = 14
      ..rivalPoints = 13
      ..completedSets = []
      ..logEntries = []
      ..nextLogEntryId = 1;
    final bestOfThree = MatchEngine(initialState: bestOfThreeState);

    expect(bestOfThree.state.settings.targetForSet(2), 25);
    expect(bestOfThree.state.settings.targetForSet(3), 15);
    expect(bestOfThree.recordEvent(MatchEventType.kayaPoint), isTrue);
    expect(bestOfThree.state.kayaSets, 2);
    expect(bestOfThree.state.matchWinner, MatchTeam.kaya);
  });

  test(
    'timeout count and active countdown persist and reset per set',
    () async {
      final engine = MatchEngine();
      engine.updateConfiguration(
        settings: const MatchSettings(
          maxTimeoutsPerSet: 1,
          timeoutSeconds: 30,
          matchSetCount: 3,
        ),
        roster: engine.state.roster,
        startingLineup: engine.state.startingLineup,
      );
      final matchId = await matches.createMatch(
        _draft(name: 'Timeout limit', snapshot: engine.snapshot()),
      );
      final active = MatchEngine()
        ..restore((await matches.loadMatch(matchId))!.snapshot);
      final timeoutStartedAt = DateTime.utc(2027, 1, 1, 12);
      active.placeCourtMarker(
        const CourtLocation(
          team: MatchTeam.rival,
          position: CourtCoordinate(0.7, 0.4),
          teamEndAtCapture: CourtEnd.right,
        ),
      );
      expect(active.recordEvent(MatchEventType.kill), isTrue);

      expect(active.startTimeout(startedAt: timeoutStartedAt), isTrue);
      expect(active.state.timeoutsUsed, 1);
      expect(
        active.state.timeoutStartedAtMilliseconds,
        timeoutStartedAt.millisecondsSinceEpoch,
      );
      expect(
        active.state.timeoutEndsAtMilliseconds,
        timeoutStartedAt
            .add(const Duration(seconds: 30))
            .millisecondsSinceEpoch,
      );
      expect(active.undo(), isTrue);
      expect(active.state.timeoutsUsed, 1);
      expect(
        active.state.timeoutStartedAtMilliseconds,
        timeoutStartedAt.millisecondsSinceEpoch,
      );
      expect(active.startTimeout(startedAt: timeoutStartedAt), isFalse);
      await matches.saveSnapshot(matchId, active.snapshot());

      final reopened = (await matches.loadMatch(matchId))!;
      expect(reopened.snapshot.state.timeoutsUsed, 1);
      expect(
        reopened.snapshot.state.timeoutStartedAtMilliseconds,
        timeoutStartedAt.millisecondsSinceEpoch,
      );
      expect(
        reopened.snapshot.state.timeoutEndsAtMilliseconds,
        timeoutStartedAt
            .add(const Duration(seconds: 30))
            .millisecondsSinceEpoch,
      );
      expect(reopened.snapshot.state.settings.maxTimeoutsPerSet, 1);
      expect(reopened.snapshot.state.settings.timeoutSeconds, 30);
      expect(reopened.snapshot.state.settings.matchSetCount, 3);

      final setCompleteState = reopened.snapshot.state.copy()
        ..completedSetWinner = MatchTeam.kaya;
      final nextSet = MatchEngine(initialState: setCompleteState);
      expect(nextSet.startNextSet(MatchTeam.rival, CourtEnd.right), isTrue);
      expect(nextSet.state.timeoutsUsed, 0);
      expect(nextSet.state.timeoutStartedAtMilliseconds, isNull);
      expect(nextSet.state.timeoutEndsAtMilliseconds, isNull);
    },
  );

  test('event and undo history survive database close and reopen', () async {
    await database.close();
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'kaya-drift-reopen-',
    );
    final file = File(p.join(temporaryDirectory!.path, 'kaya_match.db'));
    database = AppDatabase(
      executor: DatabaseConnection(
        NativeDatabase(file),
        closeStreamsSynchronously: true,
      ),
    );
    matches = DriftMatchRepository(database);
    final matchId = await matches.createMatch(_draft(name: 'Recovery test'));
    final session = (await matches.loadMatch(matchId))!;
    final engine = MatchEngine()..restore(session.snapshot);
    engine.placeCourtMarker(
      const CourtLocation(
        team: MatchTeam.rival,
        position: CourtCoordinate(0.8, 0.25),
        teamEndAtCapture: CourtEnd.right,
      ),
    );
    engine.recordEvent(MatchEventType.kill);
    await matches.saveSnapshot(matchId, engine.snapshot());
    final recordedEventId = engine.state.events.first.id;

    expect(await database.select(database.matchSets).get(), hasLength(1));
    expect(await database.select(database.rallies).get(), hasLength(4));
    expect(await database.select(database.rallyRotations).get(), hasLength(8));
    expect(await database.select(database.matchEvents).get(), hasLength(4));

    await database.close();
    database = AppDatabase(
      executor: DatabaseConnection(
        NativeDatabase(file),
        closeStreamsSynchronously: true,
      ),
    );
    matches = DriftMatchRepository(database);
    final reopened = (await matches.loadMatch(matchId))!;
    final restoredEngine = MatchEngine()..restore(reopened.snapshot);
    expect(reopened.snapshot.state.kayaPoints, 13);
    expect(reopened.snapshot.state.events.first.kayaPointsAfter, 13);
    expect(reopened.snapshot.state.events.first.kayaRotationAtStart, 1);
    expect(reopened.snapshot.state.events.first.rivalRotationAtStart, 1);
    expect(
      reopened.snapshot.state.events.first.courtLocation!.position.x,
      closeTo(0.8, 0.0001),
    );
    expect(restoredEngine.canUndo, isTrue);
    expect(restoredEngine.undo(), isTrue);
    expect(restoredEngine.state.kayaPoints, 12);
    expect(restoredEngine.state.isEventUndone(recordedEventId), isTrue);
    await matches.saveSnapshot(matchId, restoredEngine.snapshot());

    await database.close();
    database = AppDatabase(
      executor: DatabaseConnection(
        NativeDatabase(file),
        closeStreamsSynchronously: true,
      ),
    );
    matches = DriftMatchRepository(database);
    final afterUndo = (await matches.loadMatch(matchId))!;
    expect(afterUndo.snapshot.state.kayaPoints, 12);
    expect(afterUndo.snapshot.state.isEventUndone(recordedEventId), isTrue);
    expect(
      afterUndo.snapshot.state.events.any(
        (event) => event.id == recordedEventId,
      ),
      isFalse,
    );
    expect(
      afterUndo.snapshot.state.logEntries.last.kind,
      MatchLogEntryKind.undo,
    );
    final heatmap = PointHeatmapStats.fromEvents(
      events: afterUndo.snapshot.state.events,
      setNumber: 2,
      scoringTeam: MatchTeam.kaya,
    );
    expect(heatmap.pointEventCount, 2);
    expect(heatmap.plottedPointCount, 2);
  });

  test(
    'invalid court coordinates roll back the complete match transaction',
    () async {
      final matchId = await matches.createMatch(
        _draft(name: 'Constraint test'),
      );
      final before = (await matches.loadMatch(matchId))!;
      final eventCountBefore =
          await (database.select(database.matchEvents)
                ..where((event) => event.matchId.equals(matchId)))
              .get()
              .then((rows) => rows.length);
      final logCountBefore =
          await (database.select(database.matchLogEntries)
                ..where((entry) => entry.matchId.equals(matchId)))
              .get()
              .then((rows) => rows.length);
      final rallyCountBefore =
          await (database.select(database.rallies)
                ..where((rally) => rally.matchId.equals(matchId)))
              .get()
              .then((rows) => rows.length);
      final engine = MatchEngine()..restore(before.snapshot);
      engine.placeCourtMarker(
        const CourtLocation(
          team: MatchTeam.rival,
          position: CourtCoordinate(1.2, 0.5),
          teamEndAtCapture: CourtEnd.right,
        ),
      );
      engine.recordEvent(MatchEventType.kill);

      await expectLater(
        matches.saveSnapshot(matchId, engine.snapshot()),
        throwsA(anything),
      );

      final after = (await matches.loadMatch(matchId))!;
      expect(after.snapshot.state.kayaPoints, before.snapshot.state.kayaPoints);
      expect(
        after.snapshot.state.logEntries.length,
        before.snapshot.state.logEntries.length,
      );
      expect(
        (await (database.select(
          database.matchEvents,
        )..where((event) => event.matchId.equals(matchId))).get()).length,
        eventCountBefore,
      );
      expect(
        await (database.select(database.matchLogEntries)
              ..where((entry) => entry.matchId.equals(matchId)))
            .get()
            .then((rows) => rows.length),
        logCountBefore,
      );
      expect(
        await (database.select(database.rallies)
              ..where((rally) => rally.matchId.equals(matchId)))
            .get()
            .then((rows) => rows.length),
        rallyCountBefore,
      );
    },
  );

  test('composite constraints reject cross-team lineup assignments', () async {
    final trackedTeamId = await teams.createTeam('Kaya');
    final rivalTeamId = await teams.createTeam('Rival');
    final playerId = await teams.createPlayer('Sofía');
    final matchId = await matches.createMatch(
      _draft(
        name: 'Lineup constraints',
        trackedTeamId: trackedTeamId,
        rivalTeamId: rivalTeamId,
        trackedPlayers: [
          MatchPlayerDraft(
            player: const CourtPlayer(number: 1, name: 'Sofía', role: 'S'),
            canonicalPlayerId: playerId,
          ),
        ],
      ),
    );
    final rivalMatchTeam =
        await (database.select(database.matchTeams)..where(
              (team) =>
                  team.matchId.equals(matchId) & team.side.equals('rival'),
            ))
            .getSingle();
    final kayaMatchPlayer =
        await (database.select(database.matchPlayers)..where(
              (player) =>
                  player.matchId.equals(matchId) &
                  player.jerseyNumberSnapshot.equals(1),
            ))
            .getSingle();
    final rally =
        await (database.select(database.rallies)..where(
              (row) => row.matchId.equals(matchId) & row.rallyNumber.equals(20),
            ))
            .getSingle();

    await expectLater(
      database
          .into(database.rallyLineupPlayers)
          .insert(
            RallyLineupPlayersCompanion.insert(
              rallyId: rally.id,
              matchId: matchId,
              matchTeamId: rivalMatchTeam.id,
              courtPosition: 6,
              matchPlayerId: Value(kayaMatchPlayer.id),
            ),
          ),
      throwsA(anything),
    );

    final kayaMatchTeam =
        await (database.select(database.matchTeams)..where(
              (team) => team.matchId.equals(matchId) & team.side.equals('kaya'),
            ))
            .getSingle();
    final existingAssignment =
        await (database.select(database.rallyLineupPlayers)..where(
              (row) =>
                  row.rallyId.equals(rally.id) &
                  row.matchTeamId.equals(kayaMatchTeam.id) &
                  row.matchPlayerId.equals(kayaMatchPlayer.id),
            ))
            .getSingle();
    await expectLater(
      database
          .into(database.rallyLineupPlayers)
          .insert(
            RallyLineupPlayersCompanion.insert(
              rallyId: rally.id,
              matchId: matchId,
              matchTeamId: kayaMatchTeam.id,
              courtPosition: existingAssignment.courtPosition % 6 + 1,
              matchPlayerId: Value(kayaMatchPlayer.id),
            ),
          ),
      throwsA(anything),
    );

    await expectLater(
      database
          .into(database.rallyLineupPlayers)
          .insert(
            RallyLineupPlayersCompanion.insert(
              rallyId: rally.id,
              matchId: matchId,
              matchTeamId: kayaMatchTeam.id,
              courtPosition: 7,
              matchPlayerId: const Value.absent(),
            ),
          ),
      throwsA(anything),
    );
  });
}

NewMatchDraft _draft({
  required String name,
  int? trackedTeamId,
  int? rivalTeamId,
  String trackedTeamName = 'Kaya',
  String rivalTeamName = 'Rival',
  List<MatchPlayerDraft> trackedPlayers = const [],
  MatchEngineSnapshot? snapshot,
  int? initialKayaSets,
  int? initialRivalSets,
}) {
  final initial = snapshot ?? MatchEngine().snapshot();
  final overrides = {
    for (final player in trackedPlayers) player.player.number: player,
  };
  final rosterByNumber = {
    for (final player in initial.state.roster)
      player.number: overrides[player.number]?.player ?? player,
  };
  for (final override in trackedPlayers) {
    rosterByNumber.putIfAbsent(override.player.number, () => override.player);
  }
  final roster = rosterByNumber.values.toList();
  final startingLineup = [
    for (final player in initial.state.startingLineup)
      rosterByNumber[player.number] ?? player,
  ];
  final state = initial.state.copy()
    ..roster = roster
    ..startingLineup = startingLineup
    ..playersAtPositions = [
      for (final player in initial.state.playersAtPositions)
        rosterByNumber[player.number] ?? player,
    ];
  final initialSnapshot = MatchEngineSnapshot(
    state: state,
    undoFrames: initial.undoFrames,
  );
  return NewMatchDraft(
    name: name,
    teams: [
      MatchTeamDraft(
        side: MatchTeam.kaya,
        name: trackedTeamName,
        canonicalTeamId: trackedTeamId,
        players: [
          for (var index = 0; index < roster.length; index++)
            MatchPlayerDraft(
              player: roster[index],
              canonicalPlayerId:
                  overrides[roster[index].number]?.canonicalPlayerId,
              startingPosition:
                  startingLineup.indexWhere(
                        (player) => player.number == roster[index].number,
                      ) >=
                      0
                  ? startingLineup.indexWhere(
                          (player) => player.number == roster[index].number,
                        ) +
                        1
                  : null,
            ),
        ],
      ),
      MatchTeamDraft(
        side: MatchTeam.rival,
        name: rivalTeamName,
        canonicalTeamId: rivalTeamId,
      ),
    ],
    initialSnapshot: initialSnapshot,
    createdAt: DateTime.utc(2026, 12, 27),
    initialKayaSets: initialKayaSets ?? initial.state.kayaSets,
    initialRivalSets: initialRivalSets ?? initial.state.rivalSets,
    historyScope: 'imported_partial',
  );
}
