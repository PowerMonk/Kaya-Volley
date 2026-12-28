import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/features/live_match/application/match_engine.dart';
import 'package:kaya_volley/features/live_match/domain/live_match.dart';
import 'package:kaya_volley/features/live_match/domain/match_state.dart';

void main() {
  final recordedAt = DateTime(2026, 12, 27, 19, 42);
  late MatchEngine engine;

  setUp(() {
    engine = MatchEngine(clock: () => recordedAt);
  });

  test('records an event and derives active history from its audit log', () {
    engine.placeCourtMarker(
      const CourtLocation(
        team: MatchTeam.rival,
        position: CourtCoordinate(0.7, 0.4),
        teamEndAtCapture: CourtEnd.right,
      ),
    );

    expect(engine.recordEvent(MatchEventType.kill), isTrue);
    expect(engine.state.kayaPoints, 13);
    expect(engine.state.rivalPoints, 10);
    expect(engine.state.events.first.type, MatchEventType.kill);
    expect(engine.state.events.first.pointWinner, MatchTeam.kaya);
    expect(engine.state.logEntries.last.kind, MatchLogEntryKind.rallyEvent);
    expect(engine.state.logEntries.last.event!.recordedAt, recordedAt);
  });

  test('undo restores the score and appends an audit entry', () {
    engine.placeCourtMarker(
      const CourtLocation(
        team: MatchTeam.kaya,
        position: CourtCoordinate(0.5, 0.5),
        teamEndAtCapture: CourtEnd.left,
      ),
    );
    engine.recordEvent(MatchEventType.kill);
    final eventId = engine.state.logEntries.last.id;

    expect(engine.undo(), isTrue);
    expect(engine.state.kayaPoints, 12);
    expect(engine.state.rivalPoints, 10);
    expect(engine.state.isEventUndone(eventId), isTrue);
    expect(engine.state.events.any((event) => event.id == eventId), isFalse);

    final undoEntry = engine.state.logEntries.last;
    expect(undoEntry.kind, MatchLogEntryKind.undo);
    expect(undoEntry.undoTarget, MatchUndoTarget.rallyEvent);
    expect(undoEntry.targetId, eventId);
  });

  test('undoing a pending marker is also recorded', () {
    engine.placeCourtMarker(
      const CourtLocation(
        team: MatchTeam.rival,
        position: CourtCoordinate(0.6, 0.2),
        teamEndAtCapture: CourtEnd.right,
      ),
    );

    expect(engine.undo(), isTrue);
    expect(engine.state.pendingMarker, isNull);
    expect(engine.state.logEntries.last.kind, MatchLogEntryKind.undo);
    expect(
      engine.state.logEntries.last.undoTarget,
      MatchUndoTarget.courtMarker,
    );
  });

  test(
    'snapshot round-trip preserves state, audit history, and undo stack',
    () {
      engine.placeCourtMarker(
        const CourtLocation(
          team: MatchTeam.rival,
          position: CourtCoordinate(0.7, 0.4),
          teamEndAtCapture: CourtEnd.right,
        ),
      );
      engine.recordEvent(MatchEventType.kill);

      final restored = MatchEngine();
      restored.restore(
        MatchEngineSnapshot.fromJson(engine.snapshot().toJson()),
      );

      expect(restored.state.kayaPoints, 13);
      expect(restored.state.events.first.id, engine.state.events.first.id);
      expect(restored.canUndo, isTrue);
      expect(restored.undo(), isTrue);
      expect(restored.state.kayaPoints, 12);
      expect(restored.state.logEntries.last.kind, MatchLogEntryKind.undo);
    },
  );

  test('an unlocated non-point action cannot be recorded', () {
    expect(engine.recordEvent(MatchEventType.pass), isFalse);
    expect(engine.state.kayaPoints, 12);
    expect(engine.state.logEntries, hasLength(3));
  });
}
