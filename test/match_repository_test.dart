import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/features/live_match/data/match_repository.dart';
import 'package:kaya_volley/features/live_match/domain/match_state.dart';

void main() {
  test('in-memory repository returns an isolated snapshot copy', () async {
    final repository = InMemoryMatchRepository();
    final snapshot = MatchEngineSnapshot(
      state: MatchState.demo(),
      undoFrames: const [],
    );

    await repository.save(snapshot);
    final loaded = await repository.load();
    loaded!.state.kayaPoints = 99;

    expect((await repository.load())!.state.kayaPoints, 12);
  });
}
