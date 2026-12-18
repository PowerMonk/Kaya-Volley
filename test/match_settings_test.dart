import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/features/live_match/models/live_match.dart';
import 'package:kaya_volley/features/live_match/models/match_settings.dart';

void main() {
  test('regular FIVB-style set requires the target and a two-point lead', () {
    const settings = MatchSettings();

    expect(
      settings.winnerForSet(setNumber: 2, kayaPoints: 24, rivalPoints: 24),
      isNull,
    );
    expect(
      settings.winnerForSet(setNumber: 2, kayaPoints: 25, rivalPoints: 24),
      isNull,
    );
    expect(
      settings.winnerForSet(setNumber: 2, kayaPoints: 26, rivalPoints: 24),
      MatchTeam.kaya,
    );
    expect(
      settings.winnerForSet(setNumber: 2, kayaPoints: 24, rivalPoints: 26),
      MatchTeam.rival,
    );
  });

  test('fifth set uses its separate point target', () {
    const settings = MatchSettings();

    expect(
      settings.winnerForSet(setNumber: 5, kayaPoints: 14, rivalPoints: 14),
      isNull,
    );
    expect(
      settings.winnerForSet(setNumber: 5, kayaPoints: 16, rivalPoints: 14),
      MatchTeam.kaya,
    );
  });

  test('finite overtime cap ends the set at the configured hard score cap', () {
    const settings = MatchSettings(maxExtraPoints: 4);

    expect(
      settings.winnerForSet(setNumber: 1, kayaPoints: 28, rivalPoints: 28),
      isNull,
    );
    expect(
      settings.winnerForSet(setNumber: 1, kayaPoints: 29, rivalPoints: 28),
      MatchTeam.kaya,
    );
    expect(
      settings.winnerForSet(setNumber: 1, kayaPoints: 29, rivalPoints: 29),
      isNull,
    );
    expect(
      settings.winnerForSet(setNumber: 1, kayaPoints: 30, rivalPoints: 29),
      MatchTeam.kaya,
    );
  });

  test('turning off win-by-two ends the set at the target', () {
    const settings = MatchSettings(winByTwo: false);

    expect(
      settings.winnerForSet(setNumber: 3, kayaPoints: 25, rivalPoints: 24),
      MatchTeam.kaya,
    );
    expect(
      settings.winnerForSet(setNumber: 3, kayaPoints: 25, rivalPoints: 25),
      isNull,
    );
  });
}
