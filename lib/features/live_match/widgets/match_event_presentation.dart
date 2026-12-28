import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';

/// Visual treatment for match events, kept outside the domain model.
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
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.opponentError => KayaColors.olive,
    MatchEventType.blockTouch ||
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set ||
    MatchEventType.kayaPoint => KayaColors.blue,
    MatchEventType.attackError || MatchEventType.serveError => KayaColors.red,
    MatchEventType.rivalPoint => KayaColors.orange,
  };

  Color get tint => switch (this) {
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.opponentError => const Color(0xFFF0F0E7),
    MatchEventType.blockTouch ||
    MatchEventType.pass ||
    MatchEventType.dig ||
    MatchEventType.set => const Color(0xFFEFEAFF),
    MatchEventType.attackError ||
    MatchEventType.serveError => KayaColors.redSoft,
    MatchEventType.kayaPoint => KayaColors.blueSoft,
    MatchEventType.rivalPoint => const Color(0xFFFFF0E9),
  };
}
