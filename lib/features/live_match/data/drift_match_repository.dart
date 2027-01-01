import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/live_match.dart';
import '../domain/match_state.dart';
import 'db/app_database.dart';
import 'match_repository.dart';

class DriftMatchRepository implements MatchRepository {
  DriftMatchRepository(this.database);

  final AppDatabase database;
  Future<void>? _legacyImport;

  @override
  Future<StoredMatch?> loadActive() async {
    await _ensureLegacyImported();
    final row =
        await (database.select(database.matches)
              ..where((match) => match.status.equals(_inProgress))
              ..orderBy([
                (match) => OrderingTerm.desc(match.startedAt),
                (match) => OrderingTerm.desc(match.createdAt),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _loadMatch(row.id, row: row);
  }

  @override
  Future<StoredMatch?> loadMatch(int matchId) async {
    await _ensureLegacyImported();
    return _loadMatch(matchId);
  }

  @override
  Future<List<MatchSummary>> listMatches({bool includeArchived = false}) async {
    await _ensureLegacyImported();
    final query = database.select(database.matches)
      ..orderBy([
        (match) => OrderingTerm.desc(match.createdAt),
        (match) => OrderingTerm.desc(match.id),
      ]);
    if (!includeArchived) {
      query.where((match) => match.status.isNotValue(_archived));
    }
    final rows = await query.get();
    final summaries = <MatchSummary>[];
    for (final row in rows) {
      final summary = await _loadSummary(row);
      if (summary != null) summaries.add(summary);
    }
    return summaries;
  }

  @override
  Future<Set<int>> reservedJerseyNumbers(int matchId) async {
    await _ensureLegacyImported();
    final rows = await (database.select(
      database.matchPlayers,
    )..where((player) => player.matchId.equals(matchId))).get();
    return {
      for (final player in rows)
        if (player.jerseyNumberSnapshot != null) player.jerseyNumberSnapshot!,
    };
  }

  @override
  Future<int> createMatch(NewMatchDraft draft) async {
    await _ensureLegacyImported();
    _validateDraft(draft);
    return database.transaction(() => _createMatchInTransaction(draft));
  }

  @override
  Future<void> saveSnapshot(int matchId, MatchEngineSnapshot snapshot) async {
    await _ensureLegacyImported();
    await database.transaction(() async {
      final match = await (database.select(
        database.matches,
      )..where((row) => row.id.equals(matchId))).getSingleOrNull();
      if (match == null) throw StateError('Unknown match id $matchId');

      final teamIds = await _matchTeamIds(matchId);
      await _syncTrackedRoster(
        matchId: matchId,
        matchTeamId: teamIds[MatchTeam.kaya]!,
        roster: snapshot.state.roster,
        startingLineup: snapshot.state.startingLineup,
      );
      final players = await _matchPlayerIndex(matchId);
      final setIds = await _syncSets(
        matchId: matchId,
        state: snapshot.state,
        teamIds: teamIds,
      );

      final logIds = await _syncLogEntries(
        matchId: matchId,
        entries: snapshot.state.logEntries,
      );
      await _syncRallyAndEventRows(
        matchId: matchId,
        entries: snapshot.state.logEntries,
        teamIds: teamIds,
        players: players,
        setIds: setIds,
        logIds: logIds,
      );

      await _writeSnapshot(
        matchId: matchId,
        state: snapshot.state,
        undoFrames: snapshot.undoFrames,
        currentSetId: setIds[snapshot.state.setNumber],
      );
      await _updateMatchSettingsAndStatus(matchId, snapshot.state);
    });
  }

  @override
  Future<void> archiveMatch(int matchId) async {
    await _ensureLegacyImported();
    await (database.update(
      database.matches,
    )..where((match) => match.id.equals(matchId))).write(
      MatchesCompanion(
        status: const Value(_archived),
        archivedAt: Value(_now()),
      ),
    );
  }

  @override
  Future<void> deleteMatch(int matchId) async {
    await _ensureLegacyImported();
    await database.transaction(() async {
      await (database.delete(
        database.matches,
      )..where((match) => match.id.equals(matchId))).go();
    });
  }

  Future<int> _createMatchInTransaction(NewMatchDraft draft) async {
    final state = draft.initialSnapshot.state;
    final matchId = await database
        .into(database.matches)
        .insert(
          MatchesCompanion.insert(
            name: draft.name.trim(),
            status: state.matchWinner == null ? _inProgress : _completed,
            createdAt: draft.createdAt.toUtc().millisecondsSinceEpoch,
            startedAt: Value(draft.createdAt.toUtc().millisecondsSinceEpoch),
            completedAt: Value(state.matchWinner == null ? null : _now()),
            regularSetPoints: Value(state.settings.regularSetPoints),
            decidingSetPoints: Value(state.settings.decidingSetPoints),
            winByTwo: Value(state.settings.winByTwo),
            maxExtraPoints: Value(state.settings.maxExtraPoints),
            maxPlayerChanges: Value(state.settings.maxPlayerChanges),
            maxTimeoutsPerSet: Value(state.settings.maxTimeoutsPerSet),
            timeoutSeconds: Value(state.settings.timeoutSeconds),
            matchSetCount: Value(state.settings.matchSetCount),
            initialKayaSets: Value(draft.initialKayaSets),
            initialRivalSets: Value(draft.initialRivalSets),
          ),
        );

    final teamIds = <MatchTeam, int>{};
    for (final team in draft.teams) {
      teamIds[team.side] = await database
          .into(database.matchTeams)
          .insert(
            MatchTeamsCompanion.insert(
              matchId: matchId,
              teamId: Value(team.canonicalTeamId),
              side: team.side.name,
              nameSnapshot: team.name.trim(),
            ),
          );
    }

    for (final team in draft.teams) {
      final matchTeamId = teamIds[team.side]!;
      final startingPositions = {
        for (var index = 0; index < state.startingLineup.length; index++)
          state.startingLineup[index].number: index + 1,
      };
      for (var index = 0; index < team.players.length; index++) {
        final player = team.players[index];
        final startingPosition =
            player.startingPosition ??
            (team.side == MatchTeam.kaya
                ? startingPositions[player.player.number]
                : null);
        await database
            .into(database.matchPlayers)
            .insert(
              MatchPlayersCompanion.insert(
                matchId: matchId,
                matchTeamId: matchTeamId,
                playerId: Value(player.canonicalPlayerId),
                nameSnapshot: player.player.name,
                jerseyNumberSnapshot: Value(player.player.number),
                roleSnapshot: Value(player.player.role),
                rosterOrder: Value(index),
                isInRoster: const Value(true),
                startingPosition: Value(startingPosition),
              ),
            );
      }
    }

    final completedSetIds = await _syncSets(
      matchId: matchId,
      state: state,
      teamIds: teamIds,
      historyScope: draft.historyScope,
      trackingStartKayaPoints: draft.trackingStartKayaPoints,
      trackingStartRivalPoints: draft.trackingStartRivalPoints,
    );
    final playerIndex = await _matchPlayerIndex(matchId);
    final logIds = await _syncLogEntries(
      matchId: matchId,
      entries: state.logEntries,
    );
    await _syncRallyAndEventRows(
      matchId: matchId,
      entries: state.logEntries,
      teamIds: teamIds,
      players: playerIndex,
      setIds: completedSetIds,
      logIds: logIds,
    );
    await _writeSnapshot(
      matchId: matchId,
      state: state,
      undoFrames: draft.initialSnapshot.undoFrames,
      currentSetId: completedSetIds[state.setNumber],
    );
    await _updateMatchSettingsAndStatus(matchId, state);
    return matchId;
  }

  Future<Map<int, int>> _syncSets({
    required int matchId,
    required MatchState state,
    required Map<MatchTeam, int> teamIds,
    String? historyScope,
    int? trackingStartKayaPoints,
    int? trackingStartRivalPoints,
  }) async {
    final defaultHistoryScope = historyScope ?? _fullHistory;
    final defaultTrackingStart = defaultHistoryScope == _fullHistory ? 0 : null;
    final existing = await (database.select(
      database.matchSets,
    )..where((set) => set.matchId.equals(matchId))).get();
    final byNumber = {for (final set in existing) set.setNumber: set};
    final setIds = <int, int>{};

    for (final result in state.completedSets) {
      final previous = byNumber[result.setNumber];
      final companion = MatchSetsCompanion(
        matchId: Value(matchId),
        setNumber: Value(result.setNumber),
        status: const Value(_setCompleted),
        historyScope: Value(previous?.historyScope ?? defaultHistoryScope),
        trackingStartKayaPoints: Value(
          previous?.trackingStartKayaPoints ??
              (result.setNumber == state.setNumber
                  ? trackingStartKayaPoints ?? defaultTrackingStart
                  : 0),
        ),
        trackingStartRivalPoints: Value(
          previous?.trackingStartRivalPoints ??
              (result.setNumber == state.setNumber
                  ? trackingStartRivalPoints ?? defaultTrackingStart
                  : 0),
        ),
        firstServerMatchTeamId: Value(teamIds[result.firstServingTeam]),
        finalKayaPoints: Value(result.kayaPoints),
        finalRivalPoints: Value(result.rivalPoints),
        winnerMatchTeamId: Value(teamIds[result.winner]),
        kayaEndAtCompletion: Value(result.kayaEnd.name),
        startedAt: Value(previous?.startedAt ?? _now()),
        completedAt: Value(previous?.completedAt ?? _now()),
      );
      if (previous == null) {
        final id = await database
            .into(database.matchSets)
            .insert(
              MatchSetsCompanion.insert(
                matchId: matchId,
                setNumber: result.setNumber,
                status: _setCompleted,
                historyScope: defaultHistoryScope,
                trackingStartKayaPoints: Value(
                  trackingStartKayaPoints ?? defaultTrackingStart,
                ),
                trackingStartRivalPoints: Value(
                  trackingStartRivalPoints ?? defaultTrackingStart,
                ),
                firstServerMatchTeamId: Value(teamIds[result.firstServingTeam]),
                finalKayaPoints: Value(result.kayaPoints),
                finalRivalPoints: Value(result.rivalPoints),
                winnerMatchTeamId: Value(teamIds[result.winner]),
                kayaEndAtCompletion: Value(result.kayaEnd.name),
                startedAt: Value(_now()),
                completedAt: Value(_now()),
              ),
            );
        setIds[result.setNumber] = id;
        byNumber[result.setNumber] = await (database.select(
          database.matchSets,
        )..where((set) => set.id.equals(id))).getSingle();
      } else {
        await (database.update(
          database.matchSets,
        )..where((set) => set.id.equals(previous.id))).write(companion);
        setIds[result.setNumber] = previous.id;
      }
    }

    final eventSetNumbers = state.logEntries
        .where((entry) => entry.event != null)
        .map((entry) => entry.event!.setNumber)
        .toSet();
    for (final setNumber in eventSetNumbers) {
      if (setIds.containsKey(setNumber) || byNumber.containsKey(setNumber)) {
        continue;
      }
      final firstEvent = state.logEntries
          .map((entry) => entry.event)
          .whereType<MatchEvent>()
          .firstWhere((event) => event.setNumber == setNumber);
      final setId = await database
          .into(database.matchSets)
          .insert(
            MatchSetsCompanion.insert(
              matchId: matchId,
              setNumber: setNumber,
              status: _setImportedPartial,
              historyScope: 'imported_partial',
              trackingStartKayaPoints: const Value.absent(),
              trackingStartRivalPoints: const Value.absent(),
              firstServerMatchTeamId: Value(
                teamIds[firstEvent.servingTeamAtStart],
              ),
              startedAt: Value(
                firstEvent.recordedAt.toUtc().millisecondsSinceEpoch,
              ),
            ),
          );
      setIds[setNumber] = setId;
      byNumber[setNumber] = await (database.select(
        database.matchSets,
      )..where((set) => set.id.equals(setId))).getSingle();
    }

    var current = byNumber[state.setNumber];
    if (current == null) {
      final id = await database
          .into(database.matchSets)
          .insert(
            MatchSetsCompanion.insert(
              matchId: matchId,
              setNumber: state.setNumber,
              status: state.completedSetWinner == null
                  ? _setInProgress
                  : _setCompleted,
              historyScope: defaultHistoryScope,
              trackingStartKayaPoints: Value(
                trackingStartKayaPoints ?? defaultTrackingStart,
              ),
              trackingStartRivalPoints: Value(
                trackingStartRivalPoints ?? defaultTrackingStart,
              ),
              firstServerMatchTeamId: Value(teamIds[state.firstServeTeamInSet]),
              finalKayaPoints: Value(
                state.completedSetWinner == null ? null : state.kayaPoints,
              ),
              finalRivalPoints: Value(
                state.completedSetWinner == null ? null : state.rivalPoints,
              ),
              winnerMatchTeamId: Value(
                state.completedSetWinner == null
                    ? null
                    : teamIds[state.completedSetWinner],
              ),
              kayaEndAtCompletion: Value(
                state.completedSetWinner == null ? null : state.kayaEnd.name,
              ),
              startedAt: Value(_now()),
              completedAt: Value(
                state.completedSetWinner == null ? null : _now(),
              ),
            ),
          );
      setIds[state.setNumber] = id;
      current = await (database.select(
        database.matchSets,
      )..where((set) => set.id.equals(id))).getSingle();
    } else {
      final completedResult = state.completedSets
          .where((result) => result.setNumber == state.setNumber)
          .firstOrNull;
      final completed = state.completedSetWinner != null;
      await (database.update(
        database.matchSets,
      )..where((set) => set.id.equals(current!.id))).write(
        MatchSetsCompanion(
          status: Value(completed ? _setCompleted : _setInProgress),
          firstServerMatchTeamId: Value(teamIds[state.firstServeTeamInSet]),
          finalKayaPoints: Value(
            completed
                ? (completedResult?.kayaPoints ?? state.kayaPoints)
                : null,
          ),
          finalRivalPoints: Value(
            completed
                ? (completedResult?.rivalPoints ?? state.rivalPoints)
                : null,
          ),
          winnerMatchTeamId: Value(
            completed
                ? teamIds[completedResult?.winner ?? state.completedSetWinner]
                : null,
          ),
          kayaEndAtCompletion: Value(
            completed ? (completedResult?.kayaEnd ?? state.kayaEnd).name : null,
          ),
          completedAt: Value(completed ? _now() : null),
        ),
      );
      setIds[state.setNumber] = current.id;
    }

    final completedSetNumbers = state.completedSets
        .map((result) => result.setNumber)
        .toSet();
    for (final futureSet in byNumber.values.where(
      (set) =>
          set.setNumber > state.setNumber &&
          !completedSetNumbers.contains(set.setNumber) &&
          set.status != _setNotStarted,
    )) {
      await (database.update(
        database.matchSets,
      )..where((set) => set.id.equals(futureSet.id))).write(
        const MatchSetsCompanion(
          status: Value(_setNotStarted),
          firstServerMatchTeamId: Value(null),
          finalKayaPoints: Value(null),
          finalRivalPoints: Value(null),
          winnerMatchTeamId: Value(null),
          kayaEndAtCompletion: Value(null),
          startedAt: Value(null),
          completedAt: Value(null),
        ),
      );
    }

    return setIds;
  }

  Future<void> _syncTrackedRoster({
    required int matchId,
    required int matchTeamId,
    required List<CourtPlayer> roster,
    required List<CourtPlayer> startingLineup,
  }) async {
    await (database.update(database.matchPlayers)..where(
          (player) =>
              player.matchId.equals(matchId) &
              player.matchTeamId.equals(matchTeamId),
        ))
        .write(const MatchPlayersCompanion(startingPosition: Value(null)));
    final existing =
        await (database.select(database.matchPlayers)..where(
              (player) =>
                  player.matchId.equals(matchId) &
                  player.matchTeamId.equals(matchTeamId),
            ))
            .get();
    final existingByNumber = {
      for (final player in existing)
        if (player.jerseyNumberSnapshot != null)
          player.jerseyNumberSnapshot!: player,
    };
    final rosterByNumber = {for (final player in roster) player.number: player};
    final startingPositionByNumber = {
      for (var index = 0; index < startingLineup.length; index++)
        startingLineup[index].number: index + 1,
    };

    for (final oldPlayer in existing) {
      final number = oldPlayer.jerseyNumberSnapshot;
      if (number == null) continue;
      final currentPlayer = rosterByNumber[number];
      if (currentPlayer == null) {
        if (oldPlayer.isInRoster || oldPlayer.startingPosition != null) {
          await (database.update(
            database.matchPlayers,
          )..where((player) => player.id.equals(oldPlayer.id))).write(
            const MatchPlayersCompanion(
              isInRoster: Value(false),
              startingPosition: Value(null),
            ),
          );
        }
        continue;
      }
      if (currentPlayer.name != oldPlayer.nameSnapshot) {
        throw StateError(
          'A match participant snapshot cannot be renamed after it has been added.',
        );
      }
      await (database.update(
        database.matchPlayers,
      )..where((player) => player.id.equals(oldPlayer.id))).write(
        MatchPlayersCompanion(
          isInRoster: const Value(true),
          startingPosition: Value(startingPositionByNumber[number]),
          rosterOrder: Value(roster.indexOf(currentPlayer)),
        ),
      );
    }

    for (var index = 0; index < roster.length; index++) {
      final player = roster[index];
      if (existingByNumber.containsKey(player.number)) continue;
      await database
          .into(database.matchPlayers)
          .insert(
            MatchPlayersCompanion.insert(
              matchId: matchId,
              matchTeamId: matchTeamId,
              nameSnapshot: player.name,
              jerseyNumberSnapshot: Value(player.number),
              roleSnapshot: Value(player.role.isEmpty ? null : player.role),
              rosterOrder: Value(index),
              isInRoster: const Value(true),
              startingPosition: Value(startingPositionByNumber[player.number]),
            ),
          );
    }
  }

  Future<Map<int, int>> _syncLogEntries({
    required int matchId,
    required List<MatchLogEntry> entries,
  }) async {
    final existingRows = await (database.select(
      database.matchLogEntries,
    )..where((entry) => entry.matchId.equals(matchId))).get();
    final rowIdBySequence = {
      for (final row in existingRows) row.sequence: row.id,
    };

    for (final entry in entries) {
      final targetRowId =
          entry.kind == MatchLogEntryKind.undo &&
              entry.undoTarget == MatchUndoTarget.rallyEvent &&
              entry.targetId != null
          ? rowIdBySequence[entry.targetId]
          : null;
      final existingId = rowIdBySequence[entry.id];
      final occurredAt = (entry.event?.recordedAt ?? entry.recordedAt!)
          .toUtc()
          .millisecondsSinceEpoch;
      if (existingId == null) {
        final insertedId = await database
            .into(database.matchLogEntries)
            .insert(
              MatchLogEntriesCompanion.insert(
                matchId: matchId,
                sequence: entry.id,
                kind: entry.kind == MatchLogEntryKind.rallyEvent
                    ? 'event'
                    : 'undo',
                targetLogEntryId: Value(targetRowId),
                targetKind: Value(entry.undoTarget?.name),
                targetValue: Value(entry.targetId),
                occurredAt: occurredAt,
              ),
            );
        rowIdBySequence[entry.id] = insertedId;
      } else {
        await (database.update(
          database.matchLogEntries,
        )..where((stored) => stored.id.equals(existingId))).write(
          MatchLogEntriesCompanion(
            matchId: Value(matchId),
            sequence: Value(entry.id),
            kind: Value(
              entry.kind == MatchLogEntryKind.rallyEvent ? 'event' : 'undo',
            ),
            targetLogEntryId: Value(targetRowId),
            targetKind: Value(entry.undoTarget?.name),
            targetValue: Value(entry.targetId),
            occurredAt: Value(occurredAt),
          ),
        );
      }
    }
    return rowIdBySequence;
  }

  Future<void> _syncRallyAndEventRows({
    required int matchId,
    required List<MatchLogEntry> entries,
    required Map<MatchTeam, int> teamIds,
    required Map<(MatchTeam, int), DbMatchPlayer> players,
    required Map<int, int> setIds,
    required Map<int, int> logIds,
  }) async {
    for (final entry in entries) {
      final event = entry.event;
      if (event == null) continue;
      final setId = setIds[event.setNumber];
      if (setId == null) {
        throw StateError(
          'No database set ${event.setNumber} for event ${event.id}',
        );
      }
      final servingTeamId = teamIds[event.servingTeamAtStart];
      final server = event.serverNumberAtStart == null || servingTeamId == null
          ? null
          : players[(event.servingTeamAtStart, event.serverNumberAtStart!)];
      final existingRally =
          await (database.select(database.rallies)..where(
                (rally) =>
                    rally.setId.equals(setId) &
                    rally.rallyNumber.equals(event.rallyNumber),
              ))
              .getSingleOrNull();
      final rallyId =
          existingRally?.id ??
          await database
              .into(database.rallies)
              .insert(
                RalliesCompanion.insert(
                  matchId: matchId,
                  setId: setId,
                  rallyNumber: event.rallyNumber,
                  servingMatchTeamId: Value(servingTeamId),
                  serverMatchPlayerId: Value(server?.id),
                  startedAt: event.recordedAt.toUtc().millisecondsSinceEpoch,
                ),
              );

      await _upsertRotation(
        rallyId: rallyId,
        matchId: matchId,
        teamId: teamIds[MatchTeam.kaya]!,
        rotation: event.kayaRotationAtStart,
      );
      await _upsertRotation(
        rallyId: rallyId,
        matchId: matchId,
        teamId: teamIds[MatchTeam.rival]!,
        rotation: event.rivalRotationAtStart,
      );

      final playerNumbers = event.playerNumbersAtStart;
      if (playerNumbers != null) {
        final trackedTeamId = teamIds[MatchTeam.kaya]!;
        for (var position = 0; position < playerNumbers.length; position++) {
          final player = players[(MatchTeam.kaya, playerNumbers[position])];
          await database
              .into(database.rallyLineupPlayers)
              .insertOnConflictUpdate(
                RallyLineupPlayersCompanion.insert(
                  rallyId: rallyId,
                  matchId: matchId,
                  matchTeamId: trackedTeamId,
                  courtPosition: position + 1,
                  matchPlayerId: Value(player?.id),
                ),
              );
        }
      }

      final courtLocation = event.courtLocation;
      final actorTeamId = event.actorTeam == null
          ? null
          : teamIds[event.actorTeam];
      final actor = event.actorTeam == null || event.playerNumber == null
          ? null
          : players[(event.actorTeam!, event.playerNumber!)];
      final logEntryId = logIds[entry.id]!;
      final values = MatchEventsCompanion(
        matchId: Value(matchId),
        logEntryId: Value(logEntryId),
        rallyId: Value(rallyId),
        eventType: Value(event.type.name),
        actorMatchPlayerId: Value(actor?.id),
        actorMatchTeamId: Value(actorTeamId),
        faultingMatchTeamId: Value(
          event.faultingTeam == null ? null : teamIds[event.faultingTeam],
        ),
        pointWinnerMatchTeamId: Value(
          event.pointWinner == null ? null : teamIds[event.pointWinner],
        ),
        courtMatchTeamId: Value(
          courtLocation == null ? null : teamIds[courtLocation.team],
        ),
        courtU: Value(courtLocation?.position.x),
        courtV: Value(courtLocation?.position.y),
        courtEndAtCapture: Value(courtLocation?.teamEndAtCapture.name),
        kayaPointsAfter: Value(event.kayaPointsAfter),
        rivalPointsAfter: Value(event.rivalPointsAfter),
        occurredAt: Value(event.recordedAt.toUtc().millisecondsSinceEpoch),
      );
      final existing = await (database.select(
        database.matchEvents,
      )..where((row) => row.logEntryId.equals(logEntryId))).getSingleOrNull();
      if (existing == null) {
        await database
            .into(database.matchEvents)
            .insert(
              MatchEventsCompanion.insert(
                matchId: matchId,
                logEntryId: logEntryId,
                rallyId: rallyId,
                eventType: event.type.name,
                actorMatchPlayerId: Value(actor?.id),
                actorMatchTeamId: Value(actorTeamId),
                faultingMatchTeamId: Value(
                  event.faultingTeam == null
                      ? null
                      : teamIds[event.faultingTeam],
                ),
                pointWinnerMatchTeamId: Value(
                  event.pointWinner == null ? null : teamIds[event.pointWinner],
                ),
                courtMatchTeamId: Value(
                  courtLocation == null ? null : teamIds[courtLocation.team],
                ),
                courtU: Value(courtLocation?.position.x),
                courtV: Value(courtLocation?.position.y),
                courtEndAtCapture: Value(courtLocation?.teamEndAtCapture.name),
                kayaPointsAfter: Value(event.kayaPointsAfter),
                rivalPointsAfter: Value(event.rivalPointsAfter),
                occurredAt: event.recordedAt.toUtc().millisecondsSinceEpoch,
              ),
            );
      } else {
        await (database.update(
          database.matchEvents,
        )..where((row) => row.id.equals(existing.id))).write(values);
      }
    }
  }

  Future<void> _upsertRotation({
    required int rallyId,
    required int matchId,
    required int teamId,
    required int rotation,
  }) async {
    await database
        .into(database.rallyRotations)
        .insertOnConflictUpdate(
          RallyRotationsCompanion.insert(
            rallyId: rallyId,
            matchId: matchId,
            matchTeamId: teamId,
            rotationNumber: rotation,
          ),
        );
  }

  Future<void> _writeSnapshot({
    required int matchId,
    required MatchState state,
    required List<MatchUndoFrame> undoFrames,
    required int? currentSetId,
  }) async {
    final checkpoint = Map<String, Object?>.from(state.toJson())
      ..remove('logEntries')
      ..remove('settings')
      ..remove('completedSets')
      ..remove('setNumber')
      ..remove('kayaSets')
      ..remove('rivalSets')
      ..remove('firstServeTeamInSet')
      ..remove('completedSetWinner')
      ..remove('matchWinner')
      ..remove('playersAtPositions')
      ..remove('roster')
      ..remove('startingLineup')
      ..['playerNumbersAtPositions'] = state.playersAtPositions
          .map((player) => player.number)
          .toList(growable: false);
    checkpoint['formatVersion'] = 1;
    await database
        .into(database.matchStateSnapshots)
        .insertOnConflictUpdate(
          MatchStateSnapshotsCompanion.insert(
            matchId: Value(matchId),
            currentSetId: Value(currentSetId),
            formatVersion: 1,
            stateJson: jsonEncode(checkpoint),
            undoStackJson: jsonEncode(
              undoFrames.map((frame) => frame.toJson()).toList(),
            ),
            lastLogSequence: state.nextLogEntryId - 1,
            updatedAt: _now(),
          ),
        );
  }

  Future<void> _updateMatchSettingsAndStatus(
    int matchId,
    MatchState state,
  ) async {
    final status = state.matchWinner == null ? _inProgress : _completed;
    final existing = await (database.select(
      database.matches,
    )..where((match) => match.id.equals(matchId))).getSingle();
    await (database.update(
      database.matches,
    )..where((match) => match.id.equals(matchId))).write(
      MatchesCompanion(
        status: Value(status),
        archivedAt: const Value(null),
        completedAt: Value(
          status == _completed ? (existing.completedAt ?? _now()) : null,
        ),
        regularSetPoints: Value(state.settings.regularSetPoints),
        decidingSetPoints: Value(state.settings.decidingSetPoints),
        winByTwo: Value(state.settings.winByTwo),
        maxExtraPoints: Value(state.settings.maxExtraPoints),
        maxPlayerChanges: Value(state.settings.maxPlayerChanges),
        maxTimeoutsPerSet: Value(state.settings.maxTimeoutsPerSet),
        timeoutSeconds: Value(state.settings.timeoutSeconds),
        matchSetCount: Value(state.settings.matchSetCount),
      ),
    );
  }

  Future<StoredMatch?> _loadMatch(int matchId, {DbMatch? row}) async {
    final match =
        row ??
        await (database.select(database.matches)
              ..where((candidate) => candidate.id.equals(matchId)))
            .getSingleOrNull();
    if (match == null) return null;

    final teamRows = await (database.select(
      database.matchTeams,
    )..where((team) => team.matchId.equals(matchId))).get();
    final teamById = {for (final team in teamRows) team.id: team};
    final sideToTeam = {
      for (final team in teamRows) MatchTeam.values.byName(team.side): team.id,
    };
    final playerRows = await (database.select(
      database.matchPlayers,
    )..where((player) => player.matchId.equals(matchId))).get();
    final playerById = {for (final player in playerRows) player.id: player};
    final setRows =
        await (database.select(database.matchSets)
              ..where((set) => set.matchId.equals(matchId))
              ..orderBy([(set) => OrderingTerm.asc(set.setNumber)]))
            .get();
    final setById = {for (final set in setRows) set.id: set};
    final rotationRows = await (database.select(
      database.rallyRotations,
    )..where((rotation) => rotation.matchId.equals(matchId))).get();
    final rotationsByRallyTeam = {
      for (final rotation in rotationRows)
        (rotation.rallyId, rotation.matchTeamId): rotation.rotationNumber,
    };
    final lineupRows =
        await (database.select(database.rallyLineupPlayers)
              ..where((lineup) => lineup.matchId.equals(matchId))
              ..orderBy([(lineup) => OrderingTerm.asc(lineup.courtPosition)]))
            .get();
    final lineupByRally = <int, List<DbRallyLineupPlayer>>{};
    for (final lineup in lineupRows) {
      lineupByRally.putIfAbsent(lineup.rallyId, () => []).add(lineup);
    }
    final rallyRows = await (database.select(
      database.rallies,
    )..where((rally) => rally.matchId.equals(matchId))).get();
    final rallyById = {for (final rally in rallyRows) rally.id: rally};
    final eventRows = await (database.select(
      database.matchEvents,
    )..where((event) => event.matchId.equals(matchId))).get();
    final eventByLogId = {
      for (final event in eventRows) event.logEntryId: event,
    };
    final logRows =
        await (database.select(database.matchLogEntries)
              ..where((entry) => entry.matchId.equals(matchId))
              ..orderBy([(entry) => OrderingTerm.asc(entry.sequence)]))
            .get();
    final sequenceByDbLogId = {
      for (final entry in logRows) entry.id: entry.sequence,
    };
    final entries = <MatchLogEntry>[];
    for (final log in logRows) {
      if (log.kind == 'event') {
        final eventRow = eventByLogId[log.id];
        if (eventRow == null) {
          throw StateError(
            'Event log ${log.id} has no match_events detail row',
          );
        }
        final rally = rallyById[eventRow.rallyId]!;
        final set = setById[rally.setId]!;
        final servingTeam = rally.servingMatchTeamId == null
            ? MatchTeam.kaya
            : MatchTeam.values.byName(teamById[rally.servingMatchTeamId]!.side);
        final serverPlayer = rally.serverMatchPlayerId == null
            ? null
            : playerById[rally.serverMatchPlayerId];
        final actorPlayer = eventRow.actorMatchPlayerId == null
            ? null
            : playerById[eventRow.actorMatchPlayerId];
        final actorTeam = eventRow.actorMatchTeamId == null
            ? null
            : MatchTeam.values.byName(
                teamById[eventRow.actorMatchTeamId]!.side,
              );
        final courtTeam = eventRow.courtMatchTeamId == null
            ? null
            : MatchTeam.values.byName(
                teamById[eventRow.courtMatchTeamId]!.side,
              );
        final eventLineup = (lineupByRally[rally.id] ?? const [])
            .where((entry) => entry.matchTeamId == sideToTeam[MatchTeam.kaya])
            .map(
              (entry) => playerById[entry.matchPlayerId]?.jerseyNumberSnapshot,
            )
            .whereType<int>()
            .toList(growable: false);
        final event = MatchEvent(
          id: log.sequence,
          type: MatchEventType.values.byName(eventRow.eventType),
          rallyNumber: rally.rallyNumber,
          setNumber: set.setNumber,
          kayaRotationAtStart:
              rotationsByRallyTeam[(rally.id, sideToTeam[MatchTeam.kaya])] ?? 1,
          rivalRotationAtStart:
              rotationsByRallyTeam[(rally.id, sideToTeam[MatchTeam.rival])] ??
              1,
          servingTeamAtStart: servingTeam,
          serverNumberAtStart: serverPlayer?.jerseyNumberSnapshot,
          actorTeam: actorTeam,
          faultingTeam: eventRow.faultingMatchTeamId == null
              ? null
              : MatchTeam.values.byName(
                  teamById[eventRow.faultingMatchTeamId]!.side,
                ),
          pointWinner: eventRow.pointWinnerMatchTeamId == null
              ? null
              : MatchTeam.values.byName(
                  teamById[eventRow.pointWinnerMatchTeamId]!.side,
                ),
          kayaPointsAfter: eventRow.kayaPointsAfter,
          rivalPointsAfter: eventRow.rivalPointsAfter,
          recordedAt: DateTime.fromMillisecondsSinceEpoch(
            eventRow.occurredAt,
            isUtc: false,
          ),
          playerNumber: actorPlayer?.jerseyNumberSnapshot,
          playerNumbersAtStart: eventLineup.isEmpty ? null : eventLineup,
          courtLocation: eventRow.courtU == null
              ? null
              : CourtLocation(
                  team: courtTeam!,
                  position: CourtCoordinate(eventRow.courtU!, eventRow.courtV!),
                  teamEndAtCapture: CourtEnd.values.byName(
                    eventRow.courtEndAtCapture!,
                  ),
                ),
        );
        entries.add(MatchLogEntry.rally(id: log.sequence, event: event));
      } else if (log.kind == 'undo') {
        final targetSequence = log.targetLogEntryId == null
            ? log.targetValue
            : sequenceByDbLogId[log.targetLogEntryId];
        entries.add(
          MatchLogEntry.undo(
            id: log.sequence,
            undoTarget: MatchUndoTarget.values.byName(log.targetKind!),
            targetId: targetSequence,
            recordedAt: DateTime.fromMillisecondsSinceEpoch(
              log.occurredAt,
              isUtc: false,
            ),
          ),
        );
      }
    }

    final snapshotRow = await (database.select(
      database.matchStateSnapshots,
    )..where((snapshot) => snapshot.matchId.equals(matchId))).getSingleOrNull();
    if (snapshotRow == null) return null;
    final rawState = Map<String, Object?>.from(
      jsonDecode(snapshotRow.stateJson) as Map,
    );
    if (snapshotRow.formatVersion != 1 || rawState['formatVersion'] != 1) {
      throw FormatException(
        'Unsupported match checkpoint version ${snapshotRow.formatVersion}',
      );
    }
    final currentSet = snapshotRow.currentSetId == null
        ? null
        : setById[snapshotRow.currentSetId];
    if (currentSet == null) {
      throw StateError('Match $matchId has no current set checkpoint');
    }
    final completedSetRows = setRows
        .where(
          (set) =>
              set.status == _setCompleted &&
              set.finalKayaPoints != null &&
              set.finalRivalPoints != null &&
              set.winnerMatchTeamId != null &&
              set.firstServerMatchTeamId != null &&
              set.kayaEndAtCompletion != null,
        )
        .toList();
    final completedResults = [
      for (final set in completedSetRows)
        CompletedSetResult(
          setNumber: set.setNumber,
          kayaPoints: set.finalKayaPoints!,
          rivalPoints: set.finalRivalPoints!,
          winner: _matchTeamSide(teamById[set.winnerMatchTeamId!]!),
          firstServingTeam: _matchTeamSide(
            teamById[set.firstServerMatchTeamId!]!,
          ),
          kayaEnd: CourtEnd.values.byName(set.kayaEndAtCompletion!),
        ),
    ];
    final kayaSets =
        match.initialKayaSets +
        completedSetRows
            .where(
              (set) =>
                  teamById[set.winnerMatchTeamId]?.side == MatchTeam.kaya.name,
            )
            .length;
    final rivalSets =
        match.initialRivalSets +
        completedSetRows
            .where(
              (set) =>
                  teamById[set.winnerMatchTeamId]?.side == MatchTeam.rival.name,
            )
            .length;
    final matchWinner = match.status != _completed
        ? null
        : kayaSets >= match.matchWinsRequired
        ? MatchTeam.kaya
        : rivalSets >= match.matchWinsRequired
        ? MatchTeam.rival
        : null;
    final playerNumbers = (rawState.remove('playerNumbersAtPositions') as List?)
        ?.cast<int>()
        .toList(growable: false);
    final trackedTeamId = sideToTeam[MatchTeam.kaya];
    final playersByNumber = {
      for (final player in playerRows)
        if (player.matchTeamId == trackedTeamId &&
            player.jerseyNumberSnapshot != null)
          player.jerseyNumberSnapshot!: player,
    };
    final playersAtPositions = playerNumbers == null
        ? playerRows
              .where((player) => player.matchTeamId == trackedTeamId)
              .map((player) => _courtPlayerFromSnapshot(player))
              .toList()
        : [
            for (final number in playerNumbers)
              _courtPlayerFromSnapshot(
                playersByNumber[number],
                fallbackNumber: number,
              ),
          ];
    final trackedRosterRows =
        playerRows
            .where(
              (player) =>
                  player.matchTeamId == trackedTeamId && player.isInRoster,
            )
            .toList()
          ..sort(
            (first, second) => first.rosterOrder.compareTo(second.rosterOrder),
          );
    final startingRows =
        trackedRosterRows
            .where((player) => player.startingPosition != null)
            .toList()
          ..sort(
            (first, second) =>
                first.startingPosition!.compareTo(second.startingPosition!),
          );
    final currentFirstServer = currentSet.firstServerMatchTeamId == null
        ? MatchTeam.kaya
        : _matchTeamSide(teamById[currentSet.firstServerMatchTeamId]!);
    final completedSetWinner =
        currentSet.status == _setCompleted &&
            currentSet.winnerMatchTeamId != null
        ? _matchTeamSide(teamById[currentSet.winnerMatchTeamId!]!)
        : null;
    rawState.addAll({
      'settings': {
        'regularSetPoints': match.regularSetPoints,
        'decidingSetPoints': match.decidingSetPoints,
        'winByTwo': match.winByTwo,
        'maxExtraPoints': match.maxExtraPoints,
        'maxPlayerChanges': match.maxPlayerChanges,
        'maxTimeoutsPerSet': match.maxTimeoutsPerSet,
        'timeoutSeconds': match.timeoutSeconds,
        'matchSetCount': match.matchSetCount,
      },
      'setNumber': currentSet.setNumber,
      'kayaSets': kayaSets,
      'rivalSets': rivalSets,
      'firstServeTeamInSet': currentFirstServer.name,
      'completedSetWinner': completedSetWinner?.name,
      'matchWinner': matchWinner?.name,
      'completedSets': completedResults
          .map((result) => result.toJson())
          .toList(),
      'playersAtPositions': playersAtPositions
          .map((player) => player.toJson())
          .toList(),
      'roster': trackedRosterRows
          .map((player) => _courtPlayerFromSnapshot(player).toJson())
          .toList(),
      'startingLineup': startingRows
          .map((player) => _courtPlayerFromSnapshot(player).toJson())
          .toList(),
      'logEntries': entries.map((entry) => entry.toJson()).toList(),
    });
    final state = MatchState.fromJson(rawState);
    final undoFramesRaw = jsonDecode(snapshotRow.undoStackJson) as List;
    final snapshot = MatchEngineSnapshot(
      state: state,
      undoFrames: [
        for (final frame in undoFramesRaw)
          MatchUndoFrame.fromJson(Map<String, Object?>.from(frame as Map)),
      ],
    );
    final trackedName = teamRows
        .where((team) => team.side == MatchTeam.kaya.name)
        .firstOrNull
        ?.nameSnapshot;
    final opponentName = teamRows
        .where((team) => team.side == MatchTeam.rival.name)
        .firstOrNull
        ?.nameSnapshot;
    return StoredMatch(
      summary: MatchSummary(
        id: matchId,
        name: match.name,
        status: _statusFromDb(match.status),
        createdAt: DateTime.fromMillisecondsSinceEpoch(match.createdAt),
        trackedTeamName: trackedName ?? 'Kaya',
        opponentTeamName: opponentName ?? 'Rival',
        kayaPoints: state.kayaPoints,
        rivalPoints: state.rivalPoints,
        kayaSets: state.kayaSets,
        rivalSets: state.rivalSets,
        setNumber: state.setNumber,
      ),
      snapshot: snapshot,
    );
  }

  Future<MatchSummary?> _loadSummary(DbMatch match) async {
    final snapshot = await (database.select(
      database.matchStateSnapshots,
    )..where((row) => row.matchId.equals(match.id))).getSingleOrNull();
    if (snapshot == null) return null;
    final state = Map<String, Object?>.from(
      jsonDecode(snapshot.stateJson) as Map,
    );
    final teams = await (database.select(
      database.matchTeams,
    )..where((team) => team.matchId.equals(match.id))).get();
    final teamById = {for (final team in teams) team.id: team};
    final setRows = await (database.select(
      database.matchSets,
    )..where((set) => set.matchId.equals(match.id))).get();
    final kayaSets =
        match.initialKayaSets +
        setRows
            .where(
              (set) =>
                  set.status == _setCompleted &&
                  teamById[set.winnerMatchTeamId]?.side == MatchTeam.kaya.name,
            )
            .length;
    final rivalSets =
        match.initialRivalSets +
        setRows
            .where(
              (set) =>
                  set.status == _setCompleted &&
                  teamById[set.winnerMatchTeamId]?.side == MatchTeam.rival.name,
            )
            .length;
    final currentSet = snapshot.currentSetId == null
        ? null
        : setRows.where((set) => set.id == snapshot.currentSetId).firstOrNull;
    return MatchSummary(
      id: match.id,
      name: match.name,
      status: _statusFromDb(match.status),
      createdAt: DateTime.fromMillisecondsSinceEpoch(match.createdAt),
      trackedTeamName:
          teams
              .where((team) => team.side == MatchTeam.kaya.name)
              .firstOrNull
              ?.nameSnapshot ??
          'Kaya',
      opponentTeamName:
          teams
              .where((team) => team.side == MatchTeam.rival.name)
              .firstOrNull
              ?.nameSnapshot ??
          'Rival',
      kayaPoints: state['kayaPoints']! as int,
      rivalPoints: state['rivalPoints']! as int,
      kayaSets: kayaSets,
      rivalSets: rivalSets,
      setNumber: currentSet?.setNumber ?? 1,
    );
  }

  Future<Map<MatchTeam, int>> _matchTeamIds(int matchId) async {
    final rows = await (database.select(
      database.matchTeams,
    )..where((team) => team.matchId.equals(matchId))).get();
    return {for (final row in rows) MatchTeam.values.byName(row.side): row.id};
  }

  Future<Map<(MatchTeam, int), DbMatchPlayer>> _matchPlayerIndex(
    int matchId,
  ) async {
    final teams = await _matchTeamIds(matchId);
    final rows = await (database.select(
      database.matchPlayers,
    )..where((player) => player.matchId.equals(matchId))).get();
    return {
      for (final row in rows)
        if (row.jerseyNumberSnapshot != null)
          (
            MatchTeam.values.byName(
              teams.entries
                  .firstWhere((team) => team.value == row.matchTeamId)
                  .key
                  .name,
            ),
            row.jerseyNumberSnapshot!,
          ): row,
    };
  }

  Future<void> _ensureLegacyImported() async {
    final import = _legacyImport ??= _importLegacyIfPresent();
    try {
      await import;
    } catch (_) {
      _legacyImport = null;
      rethrow;
    }
  }

  Future<void> _importLegacyIfPresent() async {
    final table = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'active_match'",
        )
        .getSingleOrNull();
    if (table == null) return;

    await database.transaction(() async {
      final rows = await database
          .customSelect(
            'SELECT payload FROM active_match WHERE id = ?',
            variables: const [Variable<int>(1)],
          )
          .get();
      if (rows.isEmpty) {
        await database.customStatement('DROP TABLE active_match');
        return;
      }
      final payload = jsonDecode(rows.single.read<String>('payload'));
      final legacySnapshot = MatchEngineSnapshot.fromJson(
        Map<String, Object?>.from(payload as Map),
      );
      final players = <MatchPlayerDraft>{
        for (final player in legacySnapshot.state.playersAtPositions)
          MatchPlayerDraft(player: player),
      }.toList();
      final draft = NewMatchDraft(
        name: 'Imported legacy match',
        teams: [
          MatchTeamDraft(side: MatchTeam.kaya, name: 'Kaya', players: players),
          const MatchTeamDraft(side: MatchTeam.rival, name: 'Rival'),
        ],
        initialSnapshot: legacySnapshot,
        createdAt: legacySnapshot.state.logEntries.isEmpty
            ? DateTime.now()
            : legacySnapshot.state.logEntries.first.event?.recordedAt ??
                  DateTime.now(),
        initialKayaSets:
            legacySnapshot.state.kayaSets -
            legacySnapshot.state.completedSets
                .where((result) => result.winner == MatchTeam.kaya)
                .length,
        initialRivalSets:
            legacySnapshot.state.rivalSets -
            legacySnapshot.state.completedSets
                .where((result) => result.winner == MatchTeam.rival)
                .length,
        historyScope: 'imported_partial',
        trackingStartKayaPoints: null,
        trackingStartRivalPoints: null,
      );
      final importedMatchId = await _createMatchInTransaction(draft);
      final restored = await _loadMatch(importedMatchId);
      if (restored == null ||
          !_sameRecoveryState(legacySnapshot, restored.snapshot)) {
        throw StateError(
          'Migrated match did not reproduce the legacy engine snapshot',
        );
      }
      // The new rows and checkpoint commit with the drop. If anything fails,
      // SQLite rolls back and the original JSON row remains available to retry.
      await database.customStatement('DROP TABLE active_match');
    });
  }

  void _validateDraft(NewMatchDraft draft) {
    if (draft.teams.map((team) => team.side).toSet().length !=
        MatchTeam.values.length) {
      throw ArgumentError('A match must snapshot both Kaya and Rival teams.');
    }
    if (draft.teams.length != MatchTeam.values.length) {
      throw ArgumentError('This match engine currently supports two teams.');
    }
    final trackedTeam = draft.teams.firstWhere(
      (team) => team.side == MatchTeam.kaya,
    );
    final rosterNumbers = trackedTeam.players
        .map((player) => player.player.number)
        .toSet();
    final state = draft.initialSnapshot.state;
    final stateRosterNumbers = state.roster
        .map((player) => player.number)
        .toSet();
    final lineupNumbers = state.startingLineup
        .map((player) => player.number)
        .toSet();
    final currentNumbers = state.playersAtPositions
        .map((player) => player.number)
        .toSet();
    if (rosterNumbers.length != trackedTeam.players.length ||
        stateRosterNumbers.length != state.roster.length ||
        !rosterNumbers.containsAll(stateRosterNumbers) ||
        !stateRosterNumbers.containsAll(rosterNumbers) ||
        lineupNumbers.length != 6 ||
        !lineupNumbers.every(rosterNumbers.contains) ||
        !currentNumbers.every(rosterNumbers.contains)) {
      throw ArgumentError(
        'The match roster must include all current and starting players, with six unique starters.',
      );
    }
  }

  int _now() => DateTime.now().toUtc().millisecondsSinceEpoch;
}

const _inProgress = 'in_progress';
const _completed = 'completed';
const _archived = 'archived';
const _setInProgress = 'in_progress';
const _setCompleted = 'completed';
const _setImportedPartial = 'unknown';
const _setNotStarted = 'not_started';
const _fullHistory = 'full_from_zero';

StoredMatchStatus _statusFromDb(String status) => switch (status) {
  _inProgress => StoredMatchStatus.inProgress,
  _completed => StoredMatchStatus.completed,
  _archived => StoredMatchStatus.archived,
  _ => throw StateError('Unknown match status: $status'),
};

bool _sameRecoveryState(
  MatchEngineSnapshot expected,
  MatchEngineSnapshot actual,
) {
  final first = expected.state;
  final second = actual.state;
  if (first.kayaPoints != second.kayaPoints ||
      first.rivalPoints != second.rivalPoints ||
      first.kayaSets != second.kayaSets ||
      first.rivalSets != second.rivalSets ||
      first.setNumber != second.setNumber ||
      first.rotation != second.rotation ||
      first.rotationTurns != second.rotationTurns ||
      first.rivalRotation != second.rivalRotation ||
      first.rallyCounter != second.rallyCounter ||
      first.activeRallyNumber != second.activeRallyNumber ||
      first.kayaEnd != second.kayaEnd ||
      first.firstServeTeamInSet != second.firstServeTeamInSet ||
      first.decidingSetEndsChanged != second.decidingSetEndsChanged ||
      first.kayaServing != second.kayaServing ||
      first.markerSequence != second.markerSequence ||
      first.selectedPlayerNumber != second.selectedPlayerNumber ||
      first.nextLogEntryId != second.nextLogEntryId ||
      first.playerChangesUsed != second.playerChangesUsed ||
      first.timeoutsUsed != second.timeoutsUsed ||
      first.timeoutStartedAtMilliseconds !=
          second.timeoutStartedAtMilliseconds ||
      first.timeoutEndsAtMilliseconds != second.timeoutEndsAtMilliseconds ||
      first.completedSetWinner != second.completedSetWinner ||
      first.matchWinner != second.matchWinner ||
      first.settings.regularSetPoints != second.settings.regularSetPoints ||
      first.settings.decidingSetPoints != second.settings.decidingSetPoints ||
      first.settings.winByTwo != second.settings.winByTwo ||
      first.settings.maxExtraPoints != second.settings.maxExtraPoints ||
      first.settings.maxPlayerChanges != second.settings.maxPlayerChanges ||
      first.settings.maxTimeoutsPerSet != second.settings.maxTimeoutsPerSet ||
      first.settings.timeoutSeconds != second.settings.timeoutSeconds ||
      first.settings.matchSetCount != second.settings.matchSetCount ||
      first.logEntries.length != second.logEntries.length ||
      first.completedSets.length != second.completedSets.length ||
      first.playersAtPositions.length != second.playersAtPositions.length ||
      first.roster.length != second.roster.length ||
      first.startingLineup.length != second.startingLineup.length ||
      expected.undoFrames.length != actual.undoFrames.length) {
    return false;
  }

  for (var index = 0; index < first.playersAtPositions.length; index++) {
    final firstPlayer = first.playersAtPositions[index];
    final secondPlayer = second.playersAtPositions[index];
    if (firstPlayer.number != secondPlayer.number ||
        firstPlayer.name != secondPlayer.name ||
        firstPlayer.role != secondPlayer.role) {
      return false;
    }
  }
  if (!_samePlayers(first.roster, second.roster) ||
      !_samePlayers(first.startingLineup, second.startingLineup)) {
    return false;
  }

  for (var index = 0; index < first.completedSets.length; index++) {
    final firstSet = first.completedSets[index];
    final secondSet = second.completedSets[index];
    if (firstSet.setNumber != secondSet.setNumber ||
        firstSet.kayaPoints != secondSet.kayaPoints ||
        firstSet.rivalPoints != secondSet.rivalPoints ||
        firstSet.winner != secondSet.winner ||
        firstSet.firstServingTeam != secondSet.firstServingTeam ||
        firstSet.kayaEnd != secondSet.kayaEnd) {
      return false;
    }
  }

  for (var index = 0; index < first.logEntries.length; index++) {
    final firstEntry = first.logEntries[index];
    final secondEntry = second.logEntries[index];
    if (firstEntry.id != secondEntry.id ||
        firstEntry.kind != secondEntry.kind) {
      return false;
    }
    if (firstEntry.event case final firstEvent?) {
      final secondEvent = secondEntry.event;
      if (secondEvent == null ||
          firstEvent.type != secondEvent.type ||
          firstEvent.rallyNumber != secondEvent.rallyNumber ||
          firstEvent.setNumber != secondEvent.setNumber ||
          firstEvent.kayaRotationAtStart != secondEvent.kayaRotationAtStart ||
          firstEvent.rivalRotationAtStart != secondEvent.rivalRotationAtStart ||
          firstEvent.servingTeamAtStart != secondEvent.servingTeamAtStart ||
          firstEvent.serverNumberAtStart != secondEvent.serverNumberAtStart ||
          firstEvent.actorTeam != secondEvent.actorTeam ||
          firstEvent.faultingTeam != secondEvent.faultingTeam ||
          firstEvent.pointWinner != secondEvent.pointWinner ||
          firstEvent.kayaPointsAfter != secondEvent.kayaPointsAfter ||
          firstEvent.rivalPointsAfter != secondEvent.rivalPointsAfter ||
          firstEvent.playerNumber != secondEvent.playerNumber ||
          firstEvent.recordedAt.millisecondsSinceEpoch !=
              secondEvent.recordedAt.millisecondsSinceEpoch ||
          !_sameIntLists(
            firstEvent.playerNumbersAtStart,
            secondEvent.playerNumbersAtStart,
          )) {
        return false;
      }
      final firstLocation = firstEvent.courtLocation;
      final secondLocation = secondEvent.courtLocation;
      if ((firstLocation == null) != (secondLocation == null)) return false;
      if (firstLocation != null && secondLocation != null) {
        if (firstLocation.team != secondLocation.team ||
            firstLocation.position.x != secondLocation.position.x ||
            firstLocation.position.y != secondLocation.position.y ||
            firstLocation.teamEndAtCapture != secondLocation.teamEndAtCapture) {
          return false;
        }
      }
    } else if (firstEntry.undoTarget != secondEntry.undoTarget ||
        firstEntry.targetId != secondEntry.targetId) {
      return false;
    }
  }

  if ((first.pendingMarker == null) != (second.pendingMarker == null) ||
      first.pendingMarker?.id != second.pendingMarker?.id ||
      first.pendingMarker?.location.team !=
          second.pendingMarker?.location.team ||
      first.pendingMarker?.location.position.x !=
          second.pendingMarker?.location.position.x ||
      first.pendingMarker?.location.position.y !=
          second.pendingMarker?.location.position.y ||
      first.pendingMarker?.location.teamEndAtCapture !=
          second.pendingMarker?.location.teamEndAtCapture) {
    return false;
  }

  for (var index = 0; index < expected.undoFrames.length; index++) {
    final firstFrame = expected.undoFrames[index];
    final secondFrame = actual.undoFrames[index];
    if (firstFrame.target != secondFrame.target ||
        firstFrame.targetId != secondFrame.targetId ||
        firstFrame.state.kayaPoints != secondFrame.state.kayaPoints ||
        firstFrame.state.rivalPoints != secondFrame.state.rivalPoints ||
        firstFrame.state.setNumber != secondFrame.state.setNumber) {
      return false;
    }
  }
  return true;
}

bool _sameIntLists(List<int>? first, List<int>? second) {
  if (first == null || second == null) return first == second;
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index] != second[index]) return false;
  }
  return true;
}

bool _samePlayers(List<CourtPlayer> first, List<CourtPlayer> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (first[index].number != second[index].number ||
        first[index].name != second[index].name ||
        first[index].role != second[index].role) {
      return false;
    }
  }
  return true;
}

MatchTeam _matchTeamSide(DbMatchTeam team) =>
    MatchTeam.values.byName(team.side);

CourtPlayer _courtPlayerFromSnapshot(
  DbMatchPlayer? player, {
  int? fallbackNumber,
}) {
  if (player != null && player.jerseyNumberSnapshot != null) {
    return CourtPlayer(
      number: player.jerseyNumberSnapshot!,
      name: player.nameSnapshot,
      role: player.roleSnapshot ?? '',
    );
  }
  final number = fallbackNumber ?? player?.jerseyNumberSnapshot ?? 0;
  for (final demoPlayer in mockStartingLineup) {
    if (demoPlayer.number == number) return demoPlayer;
  }
  return CourtPlayer(number: number, name: 'Player $number', role: '');
}
