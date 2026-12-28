import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/features/live_match/models/live_match.dart';
import 'package:kaya_volley/features/live_match/models/point_heatmap.dart';

void main() {
  test('intensity grows continuously without a match point ceiling', () {
    expect(pointHeatmapIntensityForCount(0), 0);
    expect(pointHeatmapIntensityForCount(2), closeTo(1 / 3, 0.0001));
    expect(pointHeatmapIntensityForCount(4), 0.5);
    expect(pointHeatmapIntensityForCount(8), closeTo(2 / 3, 0.0001));
    expect(pointHeatmapIntensityForCount(2), lessThan(1));
    expect(
      pointHeatmapColorForCount(2).r,
      lessThan(pointHeatmapColorForCount(8).r),
    );
    expect(pointHeatmapColorForCount(0).a, 0);
  });

  test(
    'zone mapping agrees between team-relative data and the fixed court',
    () {
      const location = CourtLocation(
        team: MatchTeam.rival,
        position: CourtCoordinate(0.82, 0.24),
        teamEndAtCapture: CourtEnd.right,
      );

      final zone = PointHeatmapZone.fromLocation(location);
      final bounds = zone.normalizedBounds;
      expect(
        zone,
        const PointHeatmapZone(courtTeam: MatchTeam.rival, number: 4),
      );
      expect(bounds.contains(const Offset(0.60, 0.83)), isTrue);
      expect(PointHeatmapZone.fromBoardPoint(const Offset(0.60, 0.83)), zone);
    },
  );

  test(
    'aggregation uses current-set points by selected winner with locations',
    () {
      const location = CourtLocation(
        team: MatchTeam.rival,
        position: CourtCoordinate(0.82, 0.24),
        teamEndAtCapture: CourtEnd.right,
      );
      final events = [
        _pointEvent(setNumber: 2, winner: MatchTeam.kaya, location: location),
        _pointEvent(setNumber: 2, winner: MatchTeam.kaya, location: location),
        _pointEvent(setNumber: 2, winner: MatchTeam.kaya),
        _pointEvent(setNumber: 1, winner: MatchTeam.kaya, location: location),
        _pointEvent(setNumber: 2, winner: MatchTeam.rival, location: location),
      ];

      final stats = PointHeatmapStats.fromEvents(
        events: events,
        setNumber: 2,
        scoringTeam: MatchTeam.kaya,
      );

      expect(stats.pointEventCount, 3);
      expect(stats.plottedPointCount, 2);
      expect(stats.unlocatedPointCount, 1);
      expect(
        stats.countFor(
          const PointHeatmapZone(courtTeam: MatchTeam.rival, number: 4),
        ),
        2,
      );
    },
  );
}

MatchEvent _pointEvent({
  required int setNumber,
  required MatchTeam winner,
  CourtLocation? location,
}) => MatchEvent(
  type: winner == MatchTeam.kaya
      ? MatchEventType.kayaPoint
      : MatchEventType.rivalPoint,
  rallyNumber: setNumber,
  setNumber: setNumber,
  kayaRotationAtStart: 1,
  rivalRotationAtStart: 1,
  servingTeamAtStart: MatchTeam.kaya,
  pointWinner: winner,
  recordedAt: DateTime(2026, 12, 21),
  courtLocation: location,
);
