import 'live_match.dart';

/// Configurable scoring, timeout, and player-change rules for this match.
///
/// A null [maxExtraPoints] means a two-point lead can extend deuce without a
/// ceiling. A finite limit caps the score at `target + maxExtraPoints`; reaching
/// that cap ends the set even if the lead is one point.
class MatchSettings {
  const MatchSettings({
    this.regularSetPoints = 25,
    this.decidingSetPoints = 15,
    this.winByTwo = true,
    this.maxExtraPoints,
    this.maxPlayerChanges = 6,
    this.maxTimeoutsPerSet = 2,
    this.timeoutSeconds = 30,
    this.matchSetCount = 5,
  }) : assert(regularSetPoints > 0),
       assert(decidingSetPoints > 0),
       assert(maxExtraPoints == null || maxExtraPoints >= 0),
       assert(maxPlayerChanges >= 0),
       assert(maxTimeoutsPerSet >= 0),
       assert(timeoutSeconds > 0),
       assert(matchSetCount > 0 && matchSetCount % 2 == 1);

  final int regularSetPoints;
  final int decidingSetPoints;
  final bool winByTwo;
  final int? maxExtraPoints;
  final int maxPlayerChanges;
  final int maxTimeoutsPerSet;
  final int timeoutSeconds;
  final int matchSetCount;

  int get setsToWin => matchSetCount ~/ 2 + 1;

  int targetForSet(int setNumber) =>
      setNumber == matchSetCount ? decidingSetPoints : regularSetPoints;

  MatchTeam? winnerForSet({
    required int setNumber,
    required int kayaPoints,
    required int rivalPoints,
  }) {
    final target = targetForSet(setNumber);

    if (!winByTwo) {
      if (kayaPoints >= target && kayaPoints > rivalPoints) {
        return MatchTeam.kaya;
      }
      if (rivalPoints >= target && rivalPoints > kayaPoints) {
        return MatchTeam.rival;
      }
      return null;
    }

    if (kayaPoints >= target && kayaPoints - rivalPoints >= 2) {
      return MatchTeam.kaya;
    }
    if (rivalPoints >= target && rivalPoints - kayaPoints >= 2) {
      return MatchTeam.rival;
    }

    final extraLimit = maxExtraPoints;
    if (extraLimit != null) {
      final hardCap = target + extraLimit;
      if (kayaPoints >= hardCap && kayaPoints > rivalPoints) {
        return MatchTeam.kaya;
      }
      if (rivalPoints >= hardCap && rivalPoints > kayaPoints) {
        return MatchTeam.rival;
      }
    }

    return null;
  }
}

/// Values applied from the match-settings page in one match-state change.
class MatchSettingsResult {
  const MatchSettingsResult({
    required this.settings,
    required this.roster,
    required this.startingLineup,
  });

  final MatchSettings settings;
  final List<CourtPlayer> roster;
  final List<CourtPlayer> startingLineup;
}
