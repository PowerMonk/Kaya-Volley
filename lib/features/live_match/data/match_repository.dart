import '../domain/live_match.dart';
import '../domain/match_state.dart';

enum StoredMatchStatus { inProgress, completed, archived }

class MatchTeamDraft {
  const MatchTeamDraft({
    required this.side,
    required this.name,
    this.canonicalTeamId,
    this.players = const [],
  });

  final MatchTeam side;
  final String name;
  final int? canonicalTeamId;
  final List<MatchPlayerDraft> players;
}

class MatchPlayerDraft {
  const MatchPlayerDraft({
    required this.player,
    this.canonicalPlayerId,
    this.startingPosition,
  });

  final CourtPlayer player;
  final int? canonicalPlayerId;
  final int? startingPosition;
}

class NewMatchDraft {
  const NewMatchDraft({
    required this.name,
    required this.teams,
    required this.initialSnapshot,
    required this.createdAt,
    this.initialKayaSets = 0,
    this.initialRivalSets = 0,
    this.historyScope = 'full_from_zero',
    this.trackingStartKayaPoints = 0,
    this.trackingStartRivalPoints = 0,
  });

  final String name;
  final List<MatchTeamDraft> teams;
  final MatchEngineSnapshot initialSnapshot;
  final DateTime createdAt;
  final int initialKayaSets;
  final int initialRivalSets;
  final String historyScope;
  final int? trackingStartKayaPoints;
  final int? trackingStartRivalPoints;
}

class MatchSummary {
  const MatchSummary({
    required this.id,
    required this.name,
    required this.status,
    required this.createdAt,
    required this.trackedTeamName,
    required this.opponentTeamName,
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
  });

  final int id;
  final String name;
  final StoredMatchStatus status;
  final DateTime createdAt;
  final String trackedTeamName;
  final String opponentTeamName;
  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
}

class StoredMatch {
  const StoredMatch({required this.summary, required this.snapshot});

  final MatchSummary summary;
  final MatchEngineSnapshot snapshot;
}

/// Persistence boundary for match lifecycle and recovery. Implementations keep
/// scoring rules outside the database and commit the snapshot plus its
/// structured history atomically.
abstract interface class MatchRepository {
  Future<StoredMatch?> loadActive();

  Future<StoredMatch?> loadMatch(int matchId);

  Future<List<MatchSummary>> listMatches({bool includeArchived = false});

  Future<Set<int>> reservedJerseyNumbers(int matchId);

  Future<int> createMatch(NewMatchDraft draft);

  Future<void> saveSnapshot(int matchId, MatchEngineSnapshot snapshot);

  Future<void> archiveMatch(int matchId);

  Future<void> deleteMatch(int matchId);
}

/// Lightweight adapter for widget tests and previews.
class InMemoryMatchRepository implements MatchRepository {
  final Map<int, StoredMatch> _matches = {};
  int _nextMatchId = 1;

  @override
  Future<StoredMatch?> loadActive() async {
    final active =
        _matches.values
            .where(
              (match) => match.summary.status == StoredMatchStatus.inProgress,
            )
            .toList()
          ..sort((a, b) => b.summary.createdAt.compareTo(a.summary.createdAt));
    return active.isEmpty ? null : _copyStoredMatch(active.first);
  }

  @override
  Future<StoredMatch?> loadMatch(int matchId) async {
    final match = _matches[matchId];
    return match == null ? null : _copyStoredMatch(match);
  }

  @override
  Future<List<MatchSummary>> listMatches({bool includeArchived = false}) async {
    final matches =
        _matches.values
            .where(
              (match) =>
                  includeArchived ||
                  match.summary.status != StoredMatchStatus.archived,
            )
            .map((match) => match.summary)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matches;
  }

  @override
  Future<Set<int>> reservedJerseyNumbers(int matchId) async {
    final match = _matches[matchId];
    if (match == null) return const {};
    return {
      for (final player in match.snapshot.state.roster) player.number,
      for (final event in match.snapshot.state.events)
        if (event.playerNumber != null) event.playerNumber!,
    };
  }

  @override
  Future<int> createMatch(NewMatchDraft draft) async {
    final id = _nextMatchId++;
    final summary = _summaryFromDraft(id, draft);
    _matches[id] = StoredMatch(
      summary: summary,
      snapshot: _copySnapshot(draft.initialSnapshot),
    );
    return id;
  }

  @override
  Future<void> saveSnapshot(int matchId, MatchEngineSnapshot snapshot) async {
    final existing = _matches[matchId];
    if (existing == null) throw StateError('Unknown match id $matchId');
    final state = snapshot.state;
    final status = state.matchWinner == null
        ? StoredMatchStatus.inProgress
        : StoredMatchStatus.completed;
    _matches[matchId] = StoredMatch(
      summary: MatchSummary(
        id: existing.summary.id,
        name: existing.summary.name,
        status: status,
        createdAt: existing.summary.createdAt,
        trackedTeamName: existing.summary.trackedTeamName,
        opponentTeamName: existing.summary.opponentTeamName,
        kayaPoints: state.kayaPoints,
        rivalPoints: state.rivalPoints,
        kayaSets: state.kayaSets,
        rivalSets: state.rivalSets,
        setNumber: state.setNumber,
      ),
      snapshot: _copySnapshot(snapshot),
    );
  }

  @override
  Future<void> archiveMatch(int matchId) async {
    final existing = _matches[matchId];
    if (existing == null) return;
    _matches[matchId] = StoredMatch(
      summary: MatchSummary(
        id: existing.summary.id,
        name: existing.summary.name,
        status: StoredMatchStatus.archived,
        createdAt: existing.summary.createdAt,
        trackedTeamName: existing.summary.trackedTeamName,
        opponentTeamName: existing.summary.opponentTeamName,
        kayaPoints: existing.summary.kayaPoints,
        rivalPoints: existing.summary.rivalPoints,
        kayaSets: existing.summary.kayaSets,
        rivalSets: existing.summary.rivalSets,
        setNumber: existing.summary.setNumber,
      ),
      snapshot: _copySnapshot(existing.snapshot),
    );
  }

  @override
  Future<void> deleteMatch(int matchId) async {
    _matches.remove(matchId);
  }

  MatchSummary _summaryFromDraft(int id, NewMatchDraft draft) {
    final trackedTeam = _teamFor(draft.teams, MatchTeam.kaya);
    final opponentTeam = _teamFor(draft.teams, MatchTeam.rival);
    final state = draft.initialSnapshot.state;
    return MatchSummary(
      id: id,
      name: draft.name,
      status: state.matchWinner == null
          ? StoredMatchStatus.inProgress
          : StoredMatchStatus.completed,
      createdAt: draft.createdAt,
      trackedTeamName: trackedTeam.name,
      opponentTeamName: opponentTeam.name,
      kayaPoints: state.kayaPoints,
      rivalPoints: state.rivalPoints,
      kayaSets: state.kayaSets,
      rivalSets: state.rivalSets,
      setNumber: state.setNumber,
    );
  }

  MatchTeamDraft _teamFor(List<MatchTeamDraft> teams, MatchTeam side) =>
      teams.firstWhere((team) => team.side == side);
}

StoredMatch _copyStoredMatch(StoredMatch match) => StoredMatch(
  summary: match.summary,
  snapshot: _copySnapshot(match.snapshot),
);

MatchEngineSnapshot _copySnapshot(MatchEngineSnapshot snapshot) =>
    MatchEngineSnapshot.fromJson(snapshot.toJson());
