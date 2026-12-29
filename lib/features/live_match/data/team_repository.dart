class RosterPlayer {
  const RosterPlayer({
    required this.playerId,
    required this.name,
    required this.isActive,
    this.jerseyNumber,
    this.role,
  });

  final int playerId;
  final String name;
  final bool isActive;
  final int? jerseyNumber;
  final String? role;
}

class TeamRecord {
  const TeamRecord({
    required this.id,
    required this.name,
    required this.archived,
  });

  final int id;
  final String name;
  final bool archived;
}

abstract interface class TeamRepository {
  Future<int> createTeam(String name);

  Future<int> createPlayer(String name);

  Future<void> renameTeam(int teamId, String name);

  Future<void> renamePlayer(int playerId, String name);

  Future<void> addPlayerToTeam({
    required int teamId,
    required int playerId,
    int? jerseyNumber,
    String? role,
  });

  Future<void> movePlayer({
    required int playerId,
    required int fromTeamId,
    required int toTeamId,
    int? jerseyNumber,
    String? role,
  });

  Future<List<TeamRecord>> listTeams({bool includeArchived = false});

  Future<List<RosterPlayer>> listPlayers(int teamId, {bool activeOnly = true});

  Future<void> archiveTeam(int teamId);

  Future<void> archivePlayer(int playerId);
}
