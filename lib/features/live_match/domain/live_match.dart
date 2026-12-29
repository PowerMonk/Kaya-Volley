const mockStartingLineup = <CourtPlayer>[
  CourtPlayer(number: 1, name: 'Sofía', role: 'S'),
  CourtPlayer(number: 4, name: 'Valeria', role: 'OH'),
  CourtPlayer(number: 7, name: 'Camila', role: 'MB'),
  CourtPlayer(number: 13, name: 'Daniela', role: 'MB'),
  CourtPlayer(number: 9, name: 'Lucía', role: 'OPP'),
  CourtPlayer(number: 5, name: 'Renata', role: 'OH'),
];

class CourtPlayer {
  const CourtPlayer({
    required this.number,
    required this.name,
    required this.role,
  });

  final int number;
  final String name;
  final String role;

  Map<String, Object?> toJson() => {
    'number': number,
    'name': name,
    'role': role,
  };

  factory CourtPlayer.fromJson(Map<String, Object?> json) => CourtPlayer(
    number: json['number']! as int,
    name: json['name']! as String,
    role: json['role']! as String,
  );
}

enum MatchEventType {
  kill,
  ace,
  block,
  blockTouch,
  opponentError,
  pass,
  dig,
  set,
  attackError,
  serveError,
  kayaPoint,
  rivalPoint,
}

enum MatchTeam { kaya, rival }

extension MatchTeamOpposite on MatchTeam {
  MatchTeam get opposite =>
      this == MatchTeam.kaya ? MatchTeam.rival : MatchTeam.kaya;
}

enum CourtEnd { left, right }

extension CourtEndOpposite on CourtEnd {
  CourtEnd get opposite =>
      this == CourtEnd.left ? CourtEnd.right : CourtEnd.left;
}

/// A point with normalized, team-relative court coordinates.
///
/// `x` runs from the team's own end line (0) toward the net (1). `y` runs
/// from the team's left sideline (0) to its right sideline (1), viewed while
/// standing on that team's end and facing the net.
class CourtCoordinate {
  const CourtCoordinate(this.x, this.y);

  final double x;
  final double y;

  Map<String, Object?> toJson() => {'x': x, 'y': y};

  factory CourtCoordinate.fromJson(Map<String, Object?> json) =>
      CourtCoordinate(
        (json['x']! as num).toDouble(),
        (json['y']! as num).toDouble(),
      );
}

class CourtLocation {
  const CourtLocation({
    required this.team,
    required this.position,
    required this.teamEndAtCapture,
  });

  /// The team whose half contains the location, not the team that won the point.
  final MatchTeam team;

  /// Normalized team-relative coordinates: baseline to net, then team-left to
  /// team-right while facing the net. Values are in the closed interval [0, 1].
  final CourtCoordinate position;

  /// Physical court end occupied by [team] when captured. This is the UI's
  /// fixed left/right court end, not the team that won the rally.
  final CourtEnd teamEndAtCapture;

  factory CourtLocation.fromNormalizedScreenPoint({
    required CourtCoordinate screenPosition,
    required CourtEnd kayaEnd,
  }) {
    assert(screenPosition.x >= 0 && screenPosition.x <= 1);
    assert(screenPosition.y >= 0 && screenPosition.y <= 1);
    final onScreenLeft = screenPosition.x < 0.5;
    final kayaOnScreenLeft = kayaEnd == CourtEnd.left;
    final team = onScreenLeft == kayaOnScreenLeft
        ? MatchTeam.kaya
        : MatchTeam.rival;
    final teamEnd = team == MatchTeam.kaya ? kayaEnd : kayaEnd.opposite;
    final u = teamEnd == CourtEnd.left
        ? screenPosition.x * 2
        : (1 - screenPosition.x) * 2;
    final v = teamEnd == CourtEnd.left
        ? screenPosition.y
        : 1 - screenPosition.y;

    return CourtLocation(
      team: team,
      position: CourtCoordinate(
        u.clamp(0.02, 0.98).toDouble(),
        v.clamp(0.04, 0.96).toDouble(),
      ),
      teamEndAtCapture: teamEnd,
    );
  }

  CourtCoordinate toNormalizedScreenPoint({required CourtEnd kayaEnd}) {
    final teamEnd = team == MatchTeam.kaya ? kayaEnd : kayaEnd.opposite;
    final halfWidth = position.x / 2;
    return CourtCoordinate(
      teamEnd == CourtEnd.left ? halfWidth : 1 - halfWidth,
      teamEnd == CourtEnd.left ? position.y : 1 - position.y,
    );
  }

  Map<String, Object?> toJson() => {
    'team': team.name,
    'position': position.toJson(),
    'teamEndAtCapture': teamEndAtCapture.name,
  };

  factory CourtLocation.fromJson(Map<String, Object?> json) => CourtLocation(
    team: MatchTeam.values.byName(json['team']! as String),
    position: CourtCoordinate.fromJson(
      Map<String, Object?>.from(json['position']! as Map),
    ),
    teamEndAtCapture: CourtEnd.values.byName(
      json['teamEndAtCapture']! as String,
    ),
  );
}

class MatchEvent {
  const MatchEvent({
    this.id = 0,
    required this.type,
    required this.rallyNumber,
    required this.setNumber,
    required this.kayaRotationAtStart,
    required this.rivalRotationAtStart,
    required this.servingTeamAtStart,
    this.serverNumberAtStart,
    this.actorTeam,
    this.faultingTeam,
    this.pointWinner,
    this.kayaPointsAfter,
    this.rivalPointsAfter,
    required this.recordedAt,
    this.playerNumber,
    this.playerNumbersAtStart,
    this.courtLocation,
  });

  final int id;
  final MatchEventType type;
  final int rallyNumber;
  final int setNumber;
  final int kayaRotationAtStart;
  final int rivalRotationAtStart;
  final MatchTeam servingTeamAtStart;
  final int? serverNumberAtStart;
  final MatchTeam? actorTeam;
  final MatchTeam? faultingTeam;
  final MatchTeam? pointWinner;
  final int? kayaPointsAfter;
  final int? rivalPointsAfter;
  final DateTime recordedAt;
  final int? playerNumber;
  final List<int>? playerNumbersAtStart;
  final CourtLocation? courtLocation;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'rallyNumber': rallyNumber,
    'setNumber': setNumber,
    'kayaRotationAtStart': kayaRotationAtStart,
    'rivalRotationAtStart': rivalRotationAtStart,
    'servingTeamAtStart': servingTeamAtStart.name,
    'serverNumberAtStart': serverNumberAtStart,
    'actorTeam': actorTeam?.name,
    'faultingTeam': faultingTeam?.name,
    'pointWinner': pointWinner?.name,
    'kayaPointsAfter': kayaPointsAfter,
    'rivalPointsAfter': rivalPointsAfter,
    'recordedAt': recordedAt.toIso8601String(),
    'playerNumber': playerNumber,
    'playerNumbersAtStart': playerNumbersAtStart,
    'courtLocation': courtLocation?.toJson(),
  };

  factory MatchEvent.fromJson(Map<String, Object?> json) => MatchEvent(
    id: json['id']! as int,
    type: MatchEventType.values.byName(json['type']! as String),
    rallyNumber: json['rallyNumber']! as int,
    setNumber: json['setNumber']! as int,
    kayaRotationAtStart: json['kayaRotationAtStart']! as int,
    rivalRotationAtStart: json['rivalRotationAtStart']! as int,
    servingTeamAtStart: MatchTeam.values.byName(
      json['servingTeamAtStart']! as String,
    ),
    serverNumberAtStart: json['serverNumberAtStart'] as int?,
    actorTeam: _enumOrNull(MatchTeam.values, json['actorTeam']),
    faultingTeam: _enumOrNull(MatchTeam.values, json['faultingTeam']),
    pointWinner: _enumOrNull(MatchTeam.values, json['pointWinner']),
    kayaPointsAfter: json['kayaPointsAfter'] as int?,
    rivalPointsAfter: json['rivalPointsAfter'] as int?,
    recordedAt: DateTime.parse(json['recordedAt']! as String),
    playerNumber: json['playerNumber'] as int?,
    playerNumbersAtStart: (json['playerNumbersAtStart'] as List?)
        ?.cast<int>()
        .toList(growable: false),
    courtLocation: json['courtLocation'] == null
        ? null
        : CourtLocation.fromJson(
            Map<String, Object?>.from(json['courtLocation']! as Map),
          ),
  );
}

class CompletedSetResult {
  const CompletedSetResult({
    required this.setNumber,
    required this.kayaPoints,
    required this.rivalPoints,
    required this.winner,
    required this.firstServingTeam,
    required this.kayaEnd,
  });

  final int setNumber;
  final int kayaPoints;
  final int rivalPoints;
  final MatchTeam winner;
  final MatchTeam firstServingTeam;
  final CourtEnd kayaEnd;

  Map<String, Object?> toJson() => {
    'setNumber': setNumber,
    'kayaPoints': kayaPoints,
    'rivalPoints': rivalPoints,
    'winner': winner.name,
    'firstServingTeam': firstServingTeam.name,
    'kayaEnd': kayaEnd.name,
  };

  factory CompletedSetResult.fromJson(Map<String, Object?> json) =>
      CompletedSetResult(
        setNumber: json['setNumber']! as int,
        kayaPoints: json['kayaPoints']! as int,
        rivalPoints: json['rivalPoints']! as int,
        winner: MatchTeam.values.byName(json['winner']! as String),
        firstServingTeam: MatchTeam.values.byName(
          json['firstServingTeam']! as String,
        ),
        kayaEnd: CourtEnd.values.byName(json['kayaEnd']! as String),
      );
}

class PendingCourtMarker {
  const PendingCourtMarker({required this.id, required this.location});

  final int id;
  final CourtLocation location;

  Map<String, Object?> toJson() => {'id': id, 'location': location.toJson()};

  factory PendingCourtMarker.fromJson(Map<String, Object?> json) =>
      PendingCourtMarker(
        id: json['id']! as int,
        location: CourtLocation.fromJson(
          Map<String, Object?>.from(json['location']! as Map),
        ),
      );
}

enum MatchLogEntryKind { rallyEvent, undo }

enum MatchUndoTarget {
  rallyEvent,
  courtMarker,
  playerSelection,
  courtEnds,
  settings,
  nextSet,
  substitution,
}

class MatchLogEntry {
  const MatchLogEntry.rally({required this.id, required this.event})
    : kind = MatchLogEntryKind.rallyEvent,
      undoTarget = null,
      targetId = null,
      recordedAt = null;

  const MatchLogEntry.undo({
    required this.id,
    required this.undoTarget,
    required this.targetId,
    required this.recordedAt,
  }) : kind = MatchLogEntryKind.undo,
       event = null;

  final int id;
  final MatchLogEntryKind kind;
  final MatchEvent? event;
  final MatchUndoTarget? undoTarget;
  final int? targetId;
  final DateTime? recordedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'event': event?.toJson(),
    'undoTarget': undoTarget?.name,
    'targetId': targetId,
    'recordedAt': recordedAt?.toIso8601String(),
  };

  factory MatchLogEntry.fromJson(Map<String, Object?> json) {
    final kind = MatchLogEntryKind.values.byName(json['kind']! as String);
    if (kind == MatchLogEntryKind.rallyEvent) {
      return MatchLogEntry.rally(
        id: json['id']! as int,
        event: MatchEvent.fromJson(
          Map<String, Object?>.from(json['event']! as Map),
        ),
      );
    }
    return MatchLogEntry.undo(
      id: json['id']! as int,
      undoTarget: MatchUndoTarget.values.byName(json['undoTarget']! as String),
      targetId: json['targetId'] as int?,
      recordedAt: DateTime.parse(json['recordedAt']! as String),
    );
  }
}

T? _enumOrNull<T extends Enum>(List<T> values, Object? name) {
  if (name == null) return null;
  return values.byName(name as String);
}

String? playerNameForNumber(
  int? number, {
  Iterable<CourtPlayer> players = mockStartingLineup,
}) {
  if (number == null) return null;
  for (final player in players) {
    if (player.number == number) return player.name;
  }
  return null;
}
