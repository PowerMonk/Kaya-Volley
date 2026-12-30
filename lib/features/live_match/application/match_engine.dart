import '../domain/live_match.dart';
import '../domain/match_rules.dart';
import '../domain/match_state.dart';
import '../models/match_settings.dart';

/// Applies match actions and owns the undo stack. This class has no Flutter or
/// database dependency, so scoring behavior can be tested as plain Dart.
class MatchEngine {
  MatchEngine({MatchState? initialState, DateTime Function()? clock})
    : _state = initialState?.copy() ?? MatchState.demo(),
      _clock = clock ?? DateTime.now;

  MatchState _state;
  final DateTime Function() _clock;
  final List<MatchUndoFrame> _undoFrames = [];

  MatchState get state => _state;
  bool get canUndo =>
      _state.pendingMarker != null ||
      _state.selectedPlayerNumber != null ||
      _undoFrames.isNotEmpty;

  void placeCourtMarker(CourtLocation location) {
    _state.markerSequence++;
    _state.pendingMarker = PendingCourtMarker(
      id: _state.markerSequence,
      location: location,
    );
  }

  void togglePlayerSelection(int number) {
    _state.selectedPlayerNumber = _state.selectedPlayerNumber == number
        ? null
        : number;
  }

  bool recordEvent(MatchEventType type) {
    if (_state.completedSetWinner != null || _state.matchWinner != null) {
      return false;
    }

    final selectedPlayerNumber = _state.selectedPlayerNumber;
    final pendingMarker = _state.pendingMarker;
    if (pendingMarker == null &&
        selectedPlayerNumber == null &&
        !type.isExplicitPoint) {
      return false;
    }

    final eventId = _state.nextLogEntryId;
    _captureUndoFrame(MatchUndoTarget.rallyEvent, eventId);

    final servingTeamAtStart = _state.kayaServing
        ? MatchTeam.kaya
        : MatchTeam.rival;
    final rallyNumber = _state.activeRallyNumber ?? ++_state.rallyCounter;
    final pointWinner = type.pointWinnerFor(pendingMarker?.location);
    final kayaPointsAfter =
        _state.kayaPoints + (pointWinner == MatchTeam.kaya ? 1 : 0);
    final rivalPointsAfter =
        _state.rivalPoints + (pointWinner == MatchTeam.rival ? 1 : 0);
    final event = MatchEvent(
      id: eventId,
      type: type,
      rallyNumber: rallyNumber,
      setNumber: _state.setNumber,
      kayaRotationAtStart: _state.rotation,
      rivalRotationAtStart: _state.rivalRotation,
      servingTeamAtStart: servingTeamAtStart,
      serverNumberAtStart: servingTeamAtStart == MatchTeam.kaya
          ? _state.playersAtPositions.first.number
          : null,
      actorTeam: selectedPlayerNumber != null
          ? MatchTeam.kaya
          : type.defaultActorTeam,
      faultingTeam: type.defaultFaultingTeam,
      pointWinner: pointWinner,
      kayaPointsAfter: kayaPointsAfter,
      rivalPointsAfter: rivalPointsAfter,
      recordedAt: _clock(),
      playerNumber: selectedPlayerNumber,
      playerNumbersAtStart: [
        for (final player in _state.playersAtPositions) player.number,
      ],
      courtLocation: pendingMarker?.location,
    );
    _state.logEntries.add(MatchLogEntry.rally(id: eventId, event: event));
    _state.nextLogEntryId++;

    if (pointWinner == MatchTeam.kaya) {
      _state.kayaPoints++;
      if (servingTeamAtStart != MatchTeam.kaya) _rotateKayaLineup();
      _state.kayaServing = true;
      _state.activeRallyNumber = null;
    } else if (pointWinner == MatchTeam.rival) {
      _state.rivalPoints++;
      if (servingTeamAtStart != MatchTeam.rival) {
        _state.rivalRotation = _state.rivalRotation % 6 + 1;
      }
      _state.kayaServing = false;
      _state.activeRallyNumber = null;
    } else {
      _state.activeRallyNumber = rallyNumber;
    }

    if (pointWinner != null) {
      _applyDecidingSetEndChange();
      _evaluateSetCompletion();
    }
    _state.pendingMarker = null;
    _state.selectedPlayerNumber = null;
    return true;
  }

  void swapCourtEnds() {
    _captureUndoFrame(MatchUndoTarget.courtEnds, null);
    _state.kayaEnd = _state.kayaEnd.opposite;
  }

  bool startTimeout({required DateTime startedAt}) {
    if (_state.completedSetWinner != null ||
        _state.matchWinner != null ||
        _state.timeoutEndsAtMilliseconds != null ||
        _state.timeoutsUsed >= _state.settings.maxTimeoutsPerSet) {
      return false;
    }
    _state.timeoutsUsed++;
    _state.timeoutStartedAtMilliseconds = startedAt.millisecondsSinceEpoch;
    _state.timeoutEndsAtMilliseconds = startedAt
        .add(Duration(seconds: _state.settings.timeoutSeconds))
        .millisecondsSinceEpoch;
    return true;
  }

  void finishTimeout() {
    _state.timeoutStartedAtMilliseconds = null;
    _state.timeoutEndsAtMilliseconds = null;
  }

  bool startNextSet(MatchTeam firstServer, CourtEnd kayaEnd) {
    if (_state.completedSetWinner == null || _state.matchWinner != null) {
      return false;
    }
    _captureUndoFrame(MatchUndoTarget.nextSet, null);
    _state.setNumber++;
    _state.kayaPoints = 0;
    _state.rivalPoints = 0;
    _state.rotation = 1;
    _state.rotationTurns = 0;
    _state.rivalRotation = 1;
    _state.playerChangesUsed = 0;
    _state.timeoutsUsed = 0;
    _state.timeoutStartedAtMilliseconds = null;
    _state.timeoutEndsAtMilliseconds = null;
    _state.playersAtPositions = List.of(_state.startingLineup);
    _state.kayaServing = firstServer == MatchTeam.kaya;
    _state.firstServeTeamInSet = firstServer;
    _state.kayaEnd = kayaEnd;
    _state.decidingSetEndsChanged = false;
    _state.completedSetWinner = null;
    _state.activeRallyNumber = null;
    _state.pendingMarker = null;
    _state.selectedPlayerNumber = null;
    return true;
  }

  void updateSettings(MatchSettings settings) {
    updateConfiguration(
      settings: settings,
      roster: _state.roster,
      startingLineup: _state.startingLineup,
    );
  }

  void updateConfiguration({
    required MatchSettings settings,
    required List<CourtPlayer> roster,
    required List<CourtPlayer> startingLineup,
  }) {
    _validateRoster(roster, startingLineup);
    _captureUndoFrame(MatchUndoTarget.settings, null);
    _state.settings = settings;
    _state.roster = List.of(roster);
    _state.startingLineup = List.of(startingLineup);
    _state.playersAtPositions = _lineupAtCurrentRotation(startingLineup);
    _state.selectedPlayerNumber = null;
    _applyDecidingSetEndChange();
    _evaluateSetCompletion();
    _evaluateMatchWinner();
  }

  bool substitutePlayer({
    required int playerOnCourtNumber,
    required int substituteNumber,
  }) {
    if (_state.completedSetWinner != null ||
        _state.matchWinner != null ||
        _state.playerChangesUsed >= _state.settings.maxPlayerChanges) {
      return false;
    }
    final courtIndex = _state.playersAtPositions.indexWhere(
      (player) => player.number == playerOnCourtNumber,
    );
    final lineupIndex = _state.startingLineup.indexWhere(
      (player) => player.number == playerOnCourtNumber,
    );
    final rosterIndex = _state.roster.indexWhere(
      (player) => player.number == substituteNumber,
    );
    if (courtIndex < 0 || lineupIndex < 0 || rosterIndex < 0) {
      throw ArgumentError('Choose an active player and a rostered substitute.');
    }
    if (_state.playersAtPositions.any(
      (player) => player.number == substituteNumber,
    )) {
      throw ArgumentError('The selected substitute is already on court.');
    }

    _captureUndoFrame(MatchUndoTarget.substitution, playerOnCourtNumber);
    final substitute = _state.roster[rosterIndex];
    _state.playersAtPositions[courtIndex] = substitute;
    _state.startingLineup[lineupIndex] = substitute;
    _state.playerChangesUsed++;
    if (_state.selectedPlayerNumber == playerOnCourtNumber) {
      _state.selectedPlayerNumber = null;
    }
    return true;
  }

  bool undo() {
    if (_state.pendingMarker != null) {
      _state.pendingMarker = null;
      _appendUndoEntry(MatchUndoTarget.courtMarker, _state.markerSequence);
      return true;
    }
    if (_state.selectedPlayerNumber != null) {
      final playerNumber = _state.selectedPlayerNumber;
      _state.selectedPlayerNumber = null;
      _appendUndoEntry(MatchUndoTarget.playerSelection, playerNumber);
      return true;
    }
    if (_undoFrames.isEmpty) return false;

    final auditLog = List<MatchLogEntry>.of(_state.logEntries);
    final nextLogEntryId = _state.nextLogEntryId;
    final frame = _undoFrames.removeLast();
    final preserveTimeoutState = frame.target != MatchUndoTarget.nextSet;
    final timeoutsUsed = _state.timeoutsUsed;
    final timeoutStartedAtMilliseconds = _state.timeoutStartedAtMilliseconds;
    final timeoutEndsAtMilliseconds = _state.timeoutEndsAtMilliseconds;
    _state = frame.state.copy();
    if (preserveTimeoutState) {
      _state.timeoutsUsed = timeoutsUsed;
      _state.timeoutStartedAtMilliseconds = timeoutStartedAtMilliseconds;
      _state.timeoutEndsAtMilliseconds = timeoutEndsAtMilliseconds;
    }
    _state.logEntries = auditLog;
    _state.nextLogEntryId = nextLogEntryId;
    _appendUndoEntry(frame.target, frame.targetId);
    return true;
  }

  MatchEngineSnapshot snapshot() => MatchEngineSnapshot(
    state: _state.copy(),
    undoFrames: [
      for (final frame in _undoFrames)
        MatchUndoFrame(
          state: frame.state.copy(includeLogEntries: false),
          target: frame.target,
          targetId: frame.targetId,
        ),
    ],
  );

  void restore(MatchEngineSnapshot snapshot) {
    _state = snapshot.state.copy();
    _undoFrames
      ..clear()
      ..addAll(
        snapshot.undoFrames.map(
          (frame) => MatchUndoFrame(
            state: frame.state.copy(includeLogEntries: false),
            target: frame.target,
            targetId: frame.targetId,
          ),
        ),
      );
  }

  void _captureUndoFrame(MatchUndoTarget target, int? targetId) {
    _undoFrames.add(
      MatchUndoFrame(
        state: _state.copy(includeLogEntries: false),
        target: target,
        targetId: targetId,
      ),
    );
  }

  void _validateRoster(
    List<CourtPlayer> roster,
    List<CourtPlayer> startingLineup,
  ) {
    final rosterNumbers = roster.map((player) => player.number).toSet();
    final startingNumbers = startingLineup
        .map((player) => player.number)
        .toSet();
    if (rosterNumbers.length != roster.length) {
      throw ArgumentError('Roster player numbers must be unique.');
    }
    if (startingLineup.length != 6 || startingNumbers.length != 6) {
      throw ArgumentError(
        'A volleyball starting lineup must contain six players.',
      );
    }
    if (!startingNumbers.every(rosterNumbers.contains)) {
      throw ArgumentError('Every starter must belong to the match roster.');
    }
  }

  void _appendUndoEntry(MatchUndoTarget target, int? targetId) {
    _state.logEntries.add(
      MatchLogEntry.undo(
        id: _state.nextLogEntryId,
        undoTarget: target,
        targetId: targetId,
        recordedAt: _clock(),
      ),
    );
    _state.nextLogEntryId++;
  }

  void _rotateKayaLineup() {
    _state.playersAtPositions = [
      ..._state.playersAtPositions.skip(1),
      _state.playersAtPositions.first,
    ];
    _state.rotation = _state.rotation % 6 + 1;
    _state.rotationTurns++;
  }

  List<CourtPlayer> _lineupAtCurrentRotation(List<CourtPlayer> startingLineup) {
    final turns = _state.rotationTurns % startingLineup.length;
    return [...startingLineup.skip(turns), ...startingLineup.take(turns)];
  }

  void _applyDecidingSetEndChange() {
    if (_state.setNumber != _state.settings.matchSetCount ||
        _state.decidingSetEndsChanged) {
      return;
    }
    if (_state.kayaPoints >= 8 || _state.rivalPoints >= 8) {
      _state.kayaEnd = _state.kayaEnd.opposite;
      _state.decidingSetEndsChanged = true;
    }
  }

  void _evaluateSetCompletion() {
    if (_state.completedSetWinner != null || _state.matchWinner != null) return;
    final winner = _state.settings.winnerForSet(
      setNumber: _state.setNumber,
      kayaPoints: _state.kayaPoints,
      rivalPoints: _state.rivalPoints,
    );
    if (winner == null) return;

    _state.completedSetWinner = winner;
    _state.completedSets = [
      ..._state.completedSets,
      CompletedSetResult(
        setNumber: _state.setNumber,
        kayaPoints: _state.kayaPoints,
        rivalPoints: _state.rivalPoints,
        winner: winner,
        firstServingTeam: _state.firstServeTeamInSet,
        kayaEnd: _state.kayaEnd,
      ),
    ];
    if (winner == MatchTeam.kaya) {
      _state.kayaSets++;
    } else {
      _state.rivalSets++;
    }
    _evaluateMatchWinner();
  }

  void _evaluateMatchWinner() {
    if (_state.matchWinner != null) return;
    if (_state.kayaSets >= _state.settings.setsToWin) {
      _state.matchWinner = MatchTeam.kaya;
    } else if (_state.rivalSets >= _state.settings.setsToWin) {
      _state.matchWinner = MatchTeam.rival;
    }
  }
}
