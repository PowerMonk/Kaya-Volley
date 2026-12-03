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
    MatchEventType.block => 'Block',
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
    MatchEventType.opponentError => const Color(0xFFF0F0E7),
    MatchEventType.pass => const Color(0xFFEFEAFF),
    MatchEventType.dig => const Color(0xFFEFEAFF),
    MatchEventType.set => const Color(0xFFEFEAFF),
    MatchEventType.attackError => KayaColors.redSoft,
    MatchEventType.serveError => KayaColors.redSoft,
    MatchEventType.kayaPoint => KayaColors.blueSoft,
    MatchEventType.rivalPoint => const Color(0xFFFFF0E9),
  };

  ScoringSide? get scoringSide => switch (this) {
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.opponentError ||
    MatchEventType.kayaPoint => ScoringSide.kaya,
    MatchEventType.attackError ||
    MatchEventType.serveError ||
    MatchEventType.rivalPoint => ScoringSide.rival,
    MatchEventType.pass || MatchEventType.dig || MatchEventType.set => null,
  };

  bool get scoreFromCourtHalf => switch (this) {
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.opponentError ||
    MatchEventType.attackError ||
    MatchEventType.serveError => true,
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set ||
    MatchEventType.kayaPoint ||
    MatchEventType.rivalPoint => false,
  };

  bool get isExplicitPoint =>
      this == MatchEventType.kayaPoint || this == MatchEventType.rivalPoint;
}

enum ScoringSide { kaya, rival }

class MatchEvent {
  const MatchEvent({
    required this.type,
    this.scoringSide,
    required this.recordedAt,
    this.playerNumber,
    this.courtPosition,
  });

  final MatchEventType type;
  final ScoringSide? scoringSide;
  final DateTime recordedAt;
  final int? playerNumber;
  final Offset? courtPosition;
}

class PendingCourtMarker {
  const PendingCourtMarker({required this.id, required this.position});

  final int id;
  final Offset position;
}

String? playerNameForNumber(int? number) {
  if (number == null) return null;
  for (final player in mockStartingLineup) {
    if (player.number == number) return player.name;
  }
  return null;
}
