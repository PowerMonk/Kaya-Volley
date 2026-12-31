import 'live_match.dart';
import '../models/match_settings.dart';

/// Mutable match data owned by [MatchEngine], never by a Flutter widget.
class MatchState {
  MatchState({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.rotation,
    required this.rotationTurns,
    required this.rivalRotation,
    required this.rallyCounter,
    required this.activeRallyNumber,
    required this.kayaEnd,
    required this.settings,
    required this.firstServeTeamInSet,
    required this.decidingSetEndsChanged,
    required this.completedSetWinner,
    required this.matchWinner,
    required Iterable<CompletedSetResult> completedSets,
    required this.pendingMarker,
    required this.markerSequence,
    required this.selectedPlayerNumber,
    required this.kayaServing,
    this.playerChangesUsed = 0,
    this.timeoutsUsed = 0,
    this.timeoutStartedAtMilliseconds,
    this.timeoutEndsAtMilliseconds,
    required Iterable<CourtPlayer> playersAtPositions,
    required Iterable<CourtPlayer> roster,
    required Iterable<CourtPlayer> startingLineup,
    required Iterable<MatchLogEntry> logEntries,
    required this.nextLogEntryId,
  }) : completedSets = List.of(completedSets),
       playersAtPositions = List.of(playersAtPositions),
       roster = List.of(roster),
       startingLineup = List.of(startingLineup),
       logEntries = List.of(logEntries);

  int kayaPoints;
  int rivalPoints;
  int kayaSets;
  int rivalSets;
  int setNumber;
  int rotation;
  int rotationTurns;
  int rivalRotation;
  int rallyCounter;
  int? activeRallyNumber;
  CourtEnd kayaEnd;
  MatchSettings settings;
  MatchTeam firstServeTeamInSet;
  bool decidingSetEndsChanged;
  MatchTeam? completedSetWinner;
  MatchTeam? matchWinner;
  List<CompletedSetResult> completedSets;
  PendingCourtMarker? pendingMarker;
  int markerSequence;
  int? selectedPlayerNumber;
  bool kayaServing;
  int playerChangesUsed;
  int timeoutsUsed;
  int? timeoutStartedAtMilliseconds;
  int? timeoutEndsAtMilliseconds;
  List<CourtPlayer> playersAtPositions;
  List<CourtPlayer> roster;
  List<CourtPlayer> startingLineup;
  List<MatchLogEntry> logEntries;
  int nextLogEntryId;

  /// Active events are a projection of the audit log; undone events are kept
  /// in [logEntries] for review but omitted from live statistics and heatmaps.
  List<MatchEvent> get events {
    final undoneIds = _undoneEventIds;
    return [
      for (final entry in logEntries.reversed)
        if (entry.kind == MatchLogEntryKind.rallyEvent &&
            !undoneIds.contains(entry.id))
          entry.event!,
    ];
  }

  MatchEvent? get lastEvent {
    final activeEvents = events;
    return activeEvents.isEmpty ? null : activeEvents.first;
  }

  Set<int> get undoneEventIds => Set.unmodifiable(_undoneEventIds);

  Set<int> get _undoneEventIds => {
    for (final entry in logEntries)
      if (entry.kind == MatchLogEntryKind.undo &&
          entry.undoTarget == MatchUndoTarget.rallyEvent &&
          entry.targetId != null)
        entry.targetId!,
  };

  bool isEventUndone(int eventId) => _undoneEventIds.contains(eventId);

  MatchState copy({bool includeLogEntries = true}) => MatchState(
    kayaPoints: kayaPoints,
    rivalPoints: rivalPoints,
    kayaSets: kayaSets,
    rivalSets: rivalSets,
    setNumber: setNumber,
    rotation: rotation,
    rotationTurns: rotationTurns,
    rivalRotation: rivalRotation,
    rallyCounter: rallyCounter,
    activeRallyNumber: activeRallyNumber,
    kayaEnd: kayaEnd,
    settings: settings,
    firstServeTeamInSet: firstServeTeamInSet,
    decidingSetEndsChanged: decidingSetEndsChanged,
    completedSetWinner: completedSetWinner,
    matchWinner: matchWinner,
    completedSets: completedSets,
    pendingMarker: pendingMarker,
    markerSequence: markerSequence,
    selectedPlayerNumber: selectedPlayerNumber,
    kayaServing: kayaServing,
    playerChangesUsed: playerChangesUsed,
    timeoutsUsed: timeoutsUsed,
    timeoutStartedAtMilliseconds: timeoutStartedAtMilliseconds,
    timeoutEndsAtMilliseconds: timeoutEndsAtMilliseconds,
    playersAtPositions: playersAtPositions,
    roster: roster,
    startingLineup: startingLineup,
    logEntries: includeLogEntries ? logEntries : const [],
    nextLogEntryId: nextLogEntryId,
  );

  factory MatchState.newMatch({
    required MatchSettings settings,
    required Iterable<CourtPlayer> roster,
    required Iterable<CourtPlayer> startingLineup,
  }) {
    final lineup = List<CourtPlayer>.of(startingLineup);
    return MatchState(
      kayaPoints: 0,
      rivalPoints: 0,
      kayaSets: 0,
      rivalSets: 0,
      setNumber: 1,
      rotation: 1,
      rotationTurns: 0,
      rivalRotation: 1,
      rallyCounter: 0,
      activeRallyNumber: null,
      kayaEnd: CourtEnd.left,
      settings: settings,
      firstServeTeamInSet: MatchTeam.kaya,
      decidingSetEndsChanged: false,
      completedSetWinner: null,
      matchWinner: null,
      completedSets: const [],
      pendingMarker: null,
      markerSequence: 0,
      selectedPlayerNumber: null,
      kayaServing: true,
      playersAtPositions: lineup,
      roster: roster,
      startingLineup: lineup,
      logEntries: const [],
      nextLogEntryId: 1,
    );
  }

  factory MatchState.demo() {
    final events = [
      MatchEvent(
        id: 20,
        type: MatchEventType.ace,
        rallyNumber: 20,
        setNumber: 2,
        kayaRotationAtStart: 1,
        rivalRotationAtStart: 1,
        servingTeamAtStart: MatchTeam.kaya,
        serverNumberAtStart: 1,
        actorTeam: MatchTeam.kaya,
        pointWinner: MatchTeam.kaya,
        kayaPointsAfter: 11,
        rivalPointsAfter: 10,
        recordedAt: DateTime(2026, 5, 14, 18, 29),
        playerNumber: 4,
        playerNumbersAtStart: [1, 4, 7, 13, 9, 5],
        courtLocation: const CourtLocation(
          team: MatchTeam.rival,
          position: CourtCoordinate(0.35, 0.72),
          teamEndAtCapture: CourtEnd.right,
        ),
      ),
      MatchEvent(
        id: 21,
        type: MatchEventType.pass,
        rallyNumber: 21,
        setNumber: 2,
        kayaRotationAtStart: 1,
        rivalRotationAtStart: 1,
        servingTeamAtStart: MatchTeam.rival,
        actorTeam: MatchTeam.kaya,
        kayaPointsAfter: 11,
        rivalPointsAfter: 10,
        recordedAt: DateTime(2026, 5, 14, 18, 30),
        playerNumber: 9,
        playerNumbersAtStart: [1, 4, 7, 13, 9, 5],
      ),
      MatchEvent(
        id: 22,
        type: MatchEventType.kill,
        rallyNumber: 22,
        setNumber: 2,
        kayaRotationAtStart: 1,
        rivalRotationAtStart: 1,
        servingTeamAtStart: MatchTeam.kaya,
        serverNumberAtStart: 1,
        actorTeam: MatchTeam.kaya,
        pointWinner: MatchTeam.kaya,
        kayaPointsAfter: 12,
        rivalPointsAfter: 10,
        recordedAt: DateTime(2026, 5, 14, 18, 31),
        playerNumber: 4,
        playerNumbersAtStart: [1, 4, 7, 13, 9, 5],
        courtLocation: const CourtLocation(
          team: MatchTeam.rival,
          position: CourtCoordinate(0.82, 0.24),
          teamEndAtCapture: CourtEnd.right,
        ),
      ),
    ];

    return MatchState(
      kayaPoints: 12,
      rivalPoints: 10,
      kayaSets: 1,
      rivalSets: 0,
      setNumber: 2,
      rotation: 1,
      rotationTurns: 0,
      rivalRotation: 1,
      rallyCounter: 22,
      activeRallyNumber: null,
      kayaEnd: CourtEnd.left,
      settings: const MatchSettings(),
      firstServeTeamInSet: MatchTeam.kaya,
      decidingSetEndsChanged: false,
      completedSetWinner: null,
      matchWinner: null,
      completedSets: const [],
      pendingMarker: null,
      markerSequence: 0,
      selectedPlayerNumber: null,
      kayaServing: true,
      playersAtPositions: mockStartingLineup,
      roster: mockStartingLineup,
      startingLineup: mockStartingLineup,
      logEntries: [
        for (final event in events)
          MatchLogEntry.rally(id: event.id, event: event),
      ],
      nextLogEntryId: 23,
    );
  }

  Map<String, Object?> toJson() => {
    'kayaPoints': kayaPoints,
    'rivalPoints': rivalPoints,
    'kayaSets': kayaSets,
    'rivalSets': rivalSets,
    'setNumber': setNumber,
    'rotation': rotation,
    'rotationTurns': rotationTurns,
    'rivalRotation': rivalRotation,
    'rallyCounter': rallyCounter,
    'activeRallyNumber': activeRallyNumber,
    'kayaEnd': kayaEnd.name,
    'settings': {
      'regularSetPoints': settings.regularSetPoints,
      'decidingSetPoints': settings.decidingSetPoints,
      'winByTwo': settings.winByTwo,
      'maxExtraPoints': settings.maxExtraPoints,
      'maxPlayerChanges': settings.maxPlayerChanges,
      'maxTimeoutsPerSet': settings.maxTimeoutsPerSet,
      'timeoutSeconds': settings.timeoutSeconds,
      'matchSetCount': settings.matchSetCount,
    },
    'firstServeTeamInSet': firstServeTeamInSet.name,
    'decidingSetEndsChanged': decidingSetEndsChanged,
    'completedSetWinner': completedSetWinner?.name,
    'matchWinner': matchWinner?.name,
    'completedSets': completedSets.map((result) => result.toJson()).toList(),
    'pendingMarker': pendingMarker?.toJson(),
    'markerSequence': markerSequence,
    'selectedPlayerNumber': selectedPlayerNumber,
    'kayaServing': kayaServing,
    'playerChangesUsed': playerChangesUsed,
    'timeoutsUsed': timeoutsUsed,
    'timeoutStartedAtMilliseconds': timeoutStartedAtMilliseconds,
    'timeoutEndsAtMilliseconds': timeoutEndsAtMilliseconds,
    'playersAtPositions': playersAtPositions
        .map((player) => player.toJson())
        .toList(),
    'roster': roster.map((player) => player.toJson()).toList(),
    'startingLineup': startingLineup.map((player) => player.toJson()).toList(),
    'logEntries': logEntries.map((entry) => entry.toJson()).toList(),
    'nextLogEntryId': nextLogEntryId,
  };

  factory MatchState.fromJson(Map<String, Object?> json) {
    final rawSettings = Map<String, Object?>.from(json['settings']! as Map);
    final playersAtPositions =
        (json['playersAtPositions'] as List?)
            ?.map(
              (item) =>
                  CourtPlayer.fromJson(Map<String, Object?>.from(item as Map)),
            )
            .toList() ??
        List<CourtPlayer>.of(mockStartingLineup);
    final roster =
        (json['roster'] as List?)
            ?.map(
              (item) =>
                  CourtPlayer.fromJson(Map<String, Object?>.from(item as Map)),
            )
            .toList() ??
        List<CourtPlayer>.of(playersAtPositions);
    final startingLineup =
        (json['startingLineup'] as List?)
            ?.map(
              (item) =>
                  CourtPlayer.fromJson(Map<String, Object?>.from(item as Map)),
            )
            .toList() ??
        List<CourtPlayer>.of(mockStartingLineup);
    return MatchState(
      kayaPoints: json['kayaPoints']! as int,
      rivalPoints: json['rivalPoints']! as int,
      kayaSets: json['kayaSets']! as int,
      rivalSets: json['rivalSets']! as int,
      setNumber: json['setNumber']! as int,
      rotation: json['rotation']! as int,
      rotationTurns: json['rotationTurns']! as int,
      rivalRotation: json['rivalRotation']! as int,
      rallyCounter: json['rallyCounter']! as int,
      activeRallyNumber: json['activeRallyNumber'] as int?,
      kayaEnd: CourtEnd.values.byName(json['kayaEnd']! as String),
      settings: MatchSettings(
        regularSetPoints: rawSettings['regularSetPoints']! as int,
        decidingSetPoints: rawSettings['decidingSetPoints']! as int,
        winByTwo: rawSettings['winByTwo']! as bool,
        maxExtraPoints: rawSettings['maxExtraPoints'] as int?,
        maxPlayerChanges: rawSettings['maxPlayerChanges'] as int? ?? 6,
        maxTimeoutsPerSet: rawSettings['maxTimeoutsPerSet'] as int? ?? 2,
        timeoutSeconds: rawSettings['timeoutSeconds'] as int? ?? 30,
        matchSetCount: rawSettings['matchSetCount'] as int? ?? 5,
      ),
      firstServeTeamInSet: MatchTeam.values.byName(
        json['firstServeTeamInSet']! as String,
      ),
      decidingSetEndsChanged: json['decidingSetEndsChanged']! as bool,
      completedSetWinner: _teamOrNull(json['completedSetWinner']),
      matchWinner: _teamOrNull(json['matchWinner']),
      completedSets: (json['completedSets']! as List)
          .map(
            (item) => CompletedSetResult.fromJson(
              Map<String, Object?>.from(item as Map),
            ),
          )
          .toList(),
      pendingMarker: json['pendingMarker'] == null
          ? null
          : PendingCourtMarker.fromJson(
              Map<String, Object?>.from(json['pendingMarker']! as Map),
            ),
      markerSequence: json['markerSequence']! as int,
      selectedPlayerNumber: json['selectedPlayerNumber'] as int?,
      kayaServing: json['kayaServing']! as bool,
      playerChangesUsed: json['playerChangesUsed'] as int? ?? 0,
      timeoutsUsed: json['timeoutsUsed'] as int? ?? 0,
      timeoutStartedAtMilliseconds:
          json['timeoutStartedAtMilliseconds'] as int?,
      timeoutEndsAtMilliseconds: json['timeoutEndsAtMilliseconds'] as int?,
      playersAtPositions: playersAtPositions,
      roster: roster,
      startingLineup: startingLineup,
      logEntries: (json['logEntries']! as List)
          .map(
            (item) =>
                MatchLogEntry.fromJson(Map<String, Object?>.from(item as Map)),
          )
          .toList(),
      nextLogEntryId: json['nextLogEntryId']! as int,
    );
  }
}

class MatchUndoFrame {
  const MatchUndoFrame({
    required this.state,
    required this.target,
    required this.targetId,
  });

  final MatchState state;
  final MatchUndoTarget target;
  final int? targetId;

  Map<String, Object?> toJson() => {
    'state': state.toJson(),
    'target': target.name,
    'targetId': targetId,
  };

  factory MatchUndoFrame.fromJson(Map<String, Object?> json) => MatchUndoFrame(
    state: MatchState.fromJson(
      Map<String, Object?>.from(json['state']! as Map),
    ),
    target: MatchUndoTarget.values.byName(json['target']! as String),
    targetId: json['targetId'] as int?,
  );
}

class MatchEngineSnapshot {
  const MatchEngineSnapshot({required this.state, required this.undoFrames});

  final MatchState state;
  final List<MatchUndoFrame> undoFrames;

  Map<String, Object?> toJson() => {
    'formatVersion': 1,
    'state': state.toJson(),
    'undoFrames': undoFrames.map((frame) => frame.toJson()).toList(),
  };

  factory MatchEngineSnapshot.fromJson(Map<String, Object?> json) {
    if (json['formatVersion'] != 1) {
      throw FormatException(
        'Unsupported match data version: ${json['formatVersion']}',
      );
    }
    return MatchEngineSnapshot(
      state: MatchState.fromJson(
        Map<String, Object?>.from(json['state']! as Map),
      ),
      undoFrames: (json['undoFrames']! as List)
          .map(
            (item) =>
                MatchUndoFrame.fromJson(Map<String, Object?>.from(item as Map)),
          )
          .toList(),
    );
  }
}

MatchTeam? _teamOrNull(Object? value) =>
    value == null ? null : MatchTeam.values.byName(value as String);
