import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';

class CourtPlayer {
  const CourtPlayer({
    required this.number,
    required this.name,
    required this.role,
  });

  final int number;
  final String name;
  final String role;
}

const mockStartingLineup = <CourtPlayer>[
  CourtPlayer(number: 1, name: 'Sofía', role: 'S'),
  CourtPlayer(number: 4, name: 'Valeria', role: 'OH'),
  CourtPlayer(number: 7, name: 'Camila', role: 'MB'),
  CourtPlayer(number: 13, name: 'Daniela', role: 'MB'),
  CourtPlayer(number: 9, name: 'Lucía', role: 'OPP'),
  CourtPlayer(number: 5, name: 'Renata', role: 'OH'),
];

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

extension MatchEventPresentation on MatchEventType {
  String get label => switch (this) {
    MatchEventType.kill => 'Kill',
    MatchEventType.ace => 'Ace',
    MatchEventType.block => 'Block point',
    MatchEventType.blockTouch => 'Block touch',
    MatchEventType.opponentError => 'Opp. error',
    MatchEventType.pass => 'Pass',
    MatchEventType.dig => 'Dig',
    MatchEventType.set => 'Set',
    MatchEventType.attackError => 'Attack err.',
    MatchEventType.serveError => 'Serve err.',
    MatchEventType.kayaPoint => 'Kaya +1',
    MatchEventType.rivalPoint => 'Rival +1',
  };

  IconData get icon => switch (this) {
    MatchEventType.kill => Icons.north_east_rounded,
    MatchEventType.ace => Icons.sports_volleyball_rounded,
    MatchEventType.block => Icons.shield_outlined,
    MatchEventType.blockTouch => Icons.pan_tool_alt_outlined,
    MatchEventType.opponentError => Icons.add_rounded,
    MatchEventType.pass => Icons.back_hand_outlined,
    MatchEventType.dig => Icons.south_rounded,
    MatchEventType.set => Icons.arrow_outward_rounded,
    MatchEventType.attackError => Icons.warning_amber_rounded,
    MatchEventType.serveError => Icons.close_rounded,
    MatchEventType.kayaPoint => Icons.add_circle_outline_rounded,
    MatchEventType.rivalPoint => Icons.add_circle_outline_rounded,
  };

  Color get color => switch (this) {
    MatchEventType.kill => KayaColors.olive,
    MatchEventType.ace => KayaColors.olive,
    MatchEventType.block => KayaColors.olive,
    MatchEventType.blockTouch => KayaColors.blue,
    MatchEventType.opponentError => KayaColors.olive,
    MatchEventType.pass => KayaColors.blue,
    MatchEventType.dig => KayaColors.blue,
    MatchEventType.set => KayaColors.blue,
    MatchEventType.attackError => KayaColors.red,
    MatchEventType.serveError => KayaColors.red,
    MatchEventType.kayaPoint => KayaColors.blue,
    MatchEventType.rivalPoint => KayaColors.orange,
  };

  Color get tint => switch (this) {
    MatchEventType.kill => const Color(0xFFF0F0E7),
    MatchEventType.ace => const Color(0xFFF0F0E7),
    MatchEventType.block => const Color(0xFFF0F0E7),
    MatchEventType.blockTouch => const Color(0xFFEFEAFF),
    MatchEventType.opponentError => const Color(0xFFF0F0E7),
    MatchEventType.pass => const Color(0xFFEFEAFF),
    MatchEventType.dig => const Color(0xFFEFEAFF),
    MatchEventType.set => const Color(0xFFEFEAFF),
    MatchEventType.attackError => KayaColors.redSoft,
    MatchEventType.serveError => KayaColors.redSoft,
    MatchEventType.kayaPoint => KayaColors.blueSoft,
    MatchEventType.rivalPoint => const Color(0xFFFFF0E9),
  };

  MatchTeam? get defaultPointWinner => switch (this) {
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.kayaPoint => MatchTeam.kaya,
    MatchEventType.opponentError => MatchTeam.kaya,
    MatchEventType.attackError ||
    MatchEventType.serveError ||
    MatchEventType.rivalPoint => MatchTeam.rival,
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set ||
    MatchEventType.blockTouch => null,
  };

  MatchTeam? get defaultActorTeam => switch (this) {
    MatchEventType.opponentError => MatchTeam.rival,
    MatchEventType.attackError || MatchEventType.serveError => MatchTeam.kaya,
    MatchEventType.rivalPoint => null,
    MatchEventType.kayaPoint => null,
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.blockTouch ||
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set => MatchTeam.kaya,
  };

  MatchTeam? get defaultFaultingTeam => switch (this) {
    MatchEventType.opponentError => MatchTeam.rival,
    MatchEventType.attackError || MatchEventType.serveError => MatchTeam.kaya,
    _ => null,
  };

  bool get scoreFromCourtHalf => switch (this) {
    MatchEventType.kill || MatchEventType.ace || MatchEventType.block => true,
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set ||
    MatchEventType.blockTouch ||
    MatchEventType.opponentError ||
    MatchEventType.attackError ||
    MatchEventType.serveError ||
    MatchEventType.kayaPoint ||
    MatchEventType.rivalPoint => false,
  };

  bool get isExplicitPoint =>
      this == MatchEventType.kayaPoint || this == MatchEventType.rivalPoint;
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

class CourtLocation {
  const CourtLocation({
    required this.team,
    required this.position,
    required this.teamEndAtCapture,
  });

  /// The team whose half contains the location, not the team that won the point.
  final MatchTeam team;

  /// Normalized team-relative coordinates: end line to net, then team-left to right.
  final Offset position;

  /// Physical end when captured; retained for historical rendering/debugging.
  final CourtEnd teamEndAtCapture;

  factory CourtLocation.fromScreenPoint({
    required Offset screenPosition,
    required Size boardSize,
    required CourtEnd kayaEnd,
  }) {
    final onScreenLeft = screenPosition.dx < boardSize.width / 2;
    final kayaOnScreenLeft = kayaEnd == CourtEnd.left;
    final team = onScreenLeft == kayaOnScreenLeft
        ? MatchTeam.kaya
        : MatchTeam.rival;
    final teamEnd = team == MatchTeam.kaya ? kayaEnd : kayaEnd.opposite;
    final halfWidth = boardSize.width / 2;
    final u = teamEnd == CourtEnd.left
        ? screenPosition.dx / halfWidth
        : (boardSize.width - screenPosition.dx) / halfWidth;
    final v = teamEnd == CourtEnd.left
        ? screenPosition.dy / boardSize.height
        : (boardSize.height - screenPosition.dy) / boardSize.height;
    return CourtLocation(
      team: team,
      position: Offset(
        u.clamp(0.02, 0.98).toDouble(),
        v.clamp(0.04, 0.96).toDouble(),
      ),
      teamEndAtCapture: teamEnd,
    );
  }

  Offset toScreenPoint({required Size boardSize, required CourtEnd kayaEnd}) {
    final teamEnd = team == MatchTeam.kaya ? kayaEnd : kayaEnd.opposite;
    final halfWidth = boardSize.width / 2;
    return Offset(
      teamEnd == CourtEnd.left
          ? position.dx * halfWidth
          : boardSize.width - position.dx * halfWidth,
      teamEnd == CourtEnd.left
          ? position.dy * boardSize.height
          : boardSize.height - position.dy * boardSize.height,
    );
  }
}

class MatchEvent {
  const MatchEvent({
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
    required this.recordedAt,
    this.playerNumber,
    this.courtLocation,
  });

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
  final DateTime recordedAt;
  final int? playerNumber;
  final CourtLocation? courtLocation;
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
}

class PendingCourtMarker {
  const PendingCourtMarker({required this.id, required this.location});

  final int id;
  final CourtLocation location;
}

String? playerNameForNumber(int? number) {
  if (number == null) return null;
  for (final player in mockStartingLineup) {
    if (player.number == number) return player.name;
  }
  return null;
}
