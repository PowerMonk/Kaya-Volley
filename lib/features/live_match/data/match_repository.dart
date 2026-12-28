import '../domain/match_state.dart';

/// Persistence boundary for the single active match currently supported by
/// Kaya's live-match flow.
abstract interface class MatchRepository {
  Future<MatchEngineSnapshot?> load();

  Future<void> save(MatchEngineSnapshot snapshot);
}

/// Lightweight adapter for widget tests and previews.
class InMemoryMatchRepository implements MatchRepository {
  MatchEngineSnapshot? _snapshot;

  @override
  Future<MatchEngineSnapshot?> load() async {
    final snapshot = _snapshot;
    return snapshot == null ? null : _copySnapshot(snapshot);
  }

  @override
  Future<void> save(MatchEngineSnapshot snapshot) async {
    _snapshot = _copySnapshot(snapshot);
  }
}

MatchEngineSnapshot _copySnapshot(MatchEngineSnapshot snapshot) =>
    MatchEngineSnapshot.fromJson(snapshot.toJson());
