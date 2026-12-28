import 'live_match.dart';

/// Pure scoring rules for match events, independent of UI and persistence.
extension MatchEventRules on MatchEventType {
  MatchTeam? get defaultPointWinner => switch (this) {
    MatchEventType.kill ||
    MatchEventType.ace ||
    MatchEventType.block ||
    MatchEventType.kayaPoint ||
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
    MatchEventType.rivalPoint || MatchEventType.kayaPoint => null,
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

  MatchTeam? pointWinnerFor(CourtLocation? location) {
    if (scoreFromCourtHalf && location != null) {
      return location.team.opposite;
    }
    return defaultPointWinner;
  }
}
