import 'package:drift/drift.dart';

import 'db/app_database.dart';
import 'team_repository.dart';

class DriftTeamRepository implements TeamRepository {
  const DriftTeamRepository(this.database);

  final AppDatabase database;

  @override
  Future<int> createTeam(String name) => database
      .into(database.teams)
      .insert(
        TeamsCompanion.insert(currentName: name.trim(), createdAt: _now()),
      );

  @override
  Future<int> createPlayer(String name) => database
      .into(database.players)
      .insert(
        PlayersCompanion.insert(currentName: name.trim(), createdAt: _now()),
      );

  @override
  Future<void> renameTeam(int teamId, String name) async {
    await (database.update(database.teams)
          ..where((row) => row.id.equals(teamId)))
        .write(TeamsCompanion(currentName: Value(name.trim())));
  }

  @override
  Future<void> renamePlayer(int playerId, String name) async {
    await (database.update(database.players)
          ..where((row) => row.id.equals(playerId)))
        .write(PlayersCompanion(currentName: Value(name.trim())));
  }

  @override
  Future<void> addPlayerToTeam({
    required int teamId,
    required int playerId,
    int? jerseyNumber,
    String? role,
  }) async {
    await database
        .into(database.teamPlayers)
        .insertOnConflictUpdate(
          TeamPlayersCompanion.insert(
            teamId: teamId,
            playerId: playerId,
            jerseyNumber: Value(jerseyNumber),
            role: Value(role),
            isActive: const Value(true),
            joinedAt: _now(),
          ),
        );
  }

  @override
  Future<void> movePlayer({
    required int playerId,
    required int fromTeamId,
    required int toTeamId,
    int? jerseyNumber,
    String? role,
  }) async {
    await database.transaction(() async {
      await (database.update(database.teamPlayers)..where(
            (row) =>
                row.playerId.equals(playerId) & row.teamId.equals(fromTeamId),
          ))
          .write(const TeamPlayersCompanion(isActive: Value(false)));
      await addPlayerToTeam(
        teamId: toTeamId,
        playerId: playerId,
        jerseyNumber: jerseyNumber,
        role: role,
      );
    });
  }

  @override
  Future<List<TeamRecord>> listTeams({bool includeArchived = false}) async {
    final query = database.select(database.teams);
    if (!includeArchived) {
      query.where((row) => row.archivedAt.isNull());
    }
    query.orderBy([(row) => OrderingTerm.asc(row.currentName)]);
    final rows = await query.get();
    return [
      for (final row in rows)
        TeamRecord(
          id: row.id,
          name: row.currentName,
          archived: row.archivedAt != null,
        ),
    ];
  }

  @override
  Future<List<RosterPlayer>> listPlayers(
    int teamId, {
    bool activeOnly = true,
  }) async {
    final query = database.select(database.teamPlayers).join([
      innerJoin(
        database.players,
        database.players.id.equalsExp(database.teamPlayers.playerId),
      ),
    ]);
    final conditions = <Expression<bool>>[
      database.teamPlayers.teamId.equals(teamId),
      if (activeOnly) database.teamPlayers.isActive.equals(true),
      if (activeOnly) database.players.archivedAt.isNull(),
    ];
    query.where(Expression.and(conditions));
    query.orderBy([
      OrderingTerm.asc(database.teamPlayers.jerseyNumber),
      OrderingTerm.asc(database.players.currentName),
    ]);
    final rows = await query.get();
    return [
      for (final row in rows)
        RosterPlayer(
          playerId: row.readTable(database.players).id,
          name: row.readTable(database.players).currentName,
          isActive: row.readTable(database.teamPlayers).isActive,
          jerseyNumber: row.readTable(database.teamPlayers).jerseyNumber,
          role: row.readTable(database.teamPlayers).role,
        ),
    ];
  }

  @override
  Future<void> archiveTeam(int teamId) async {
    final now = _now();
    await database.transaction(() async {
      await (database.update(database.teams)
            ..where((row) => row.id.equals(teamId)))
          .write(TeamsCompanion(archivedAt: Value(now)));
      await (database.update(database.teamPlayers)
            ..where((row) => row.teamId.equals(teamId)))
          .write(const TeamPlayersCompanion(isActive: Value(false)));
    });
  }

  @override
  Future<void> archivePlayer(int playerId) async {
    final now = _now();
    await database.transaction(() async {
      await (database.update(database.players)
            ..where((row) => row.id.equals(playerId)))
          .write(PlayersCompanion(archivedAt: Value(now)));
      await (database.update(database.teamPlayers)
            ..where((row) => row.playerId.equals(playerId)))
          .write(const TeamPlayersCompanion(isActive: Value(false)));
    });
  }

  int _now() => DateTime.now().toUtc().millisecondsSinceEpoch;
}
