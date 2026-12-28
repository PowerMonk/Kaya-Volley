import 'package:flutter/material.dart';

import 'live_match.dart';

const pointHeatmapPalette = <Color>[
  Color(0xFFB7DDFB),
  Color(0xFF3478E5),
  Color(0xFF23BFD0),
  Color(0xFFF0D34F),
  Color(0xFFF28A35),
  Color(0xFFD94343),
];

const pointHeatmapPaletteStops = <double>[0, 0.25, 0.45, 0.65, 0.82, 1];

/// A volleyball zone on one of the two court halves.
@immutable
class PointHeatmapZone {
  const PointHeatmapZone({required this.courtTeam, required this.number});

  final MatchTeam courtTeam;
  final int number;

  static const _frontRowSplit = 0.58;

  factory PointHeatmapZone.fromLocation(CourtLocation location) {
    return _fromTeamPosition(
      location.team,
      location.position.x,
      location.position.y,
    );
  }

  /// Converts a point on the fixed Kaya-left/Rival-right map to its zone.
  factory PointHeatmapZone.fromBoardPoint(Offset point) {
    final x = point.dx.clamp(0.0, 1.0).toDouble();
    final y = point.dy.clamp(0.0, 1.0).toDouble();
    if (x < 0.5) {
      return _fromTeamPosition(MatchTeam.kaya, x * 2, y);
    }
    return _fromTeamPosition(MatchTeam.rival, (1 - x) * 2, 1 - y);
  }

  static PointHeatmapZone _fromTeamPosition(
    MatchTeam team,
    double x,
    double y,
  ) {
    final u = x.clamp(0.0, 1.0).toDouble();
    final v = y.clamp(0.0, 1.0).toDouble();
    final frontRow = u >= _frontRowSplit;
    final column = (v * 3).floor().clamp(0, 2);
    final number = frontRow ? const [4, 3, 2][column] : const [5, 6, 1][column];
    return PointHeatmapZone(courtTeam: team, number: number);
  }

  /// Bounds in the displayed full court, where Kaya is always on the left.
  Rect get normalizedBounds {
    final frontRow = number >= 2 && number <= 4;
    final column = switch (number) {
      4 || 5 => 0,
      3 || 6 => 1,
      2 || 1 => 2,
      _ => throw ArgumentError.value(number, 'number', 'Expected zone 1–6'),
    };
    final uMin = frontRow ? _frontRowSplit : 0.0;
    final uMax = frontRow ? 1.0 : _frontRowSplit;
    final vMin = column / 3;
    final vMax = (column + 1) / 3;

    if (courtTeam == MatchTeam.kaya) {
      return Rect.fromLTRB(uMin * 0.5, vMin, uMax * 0.5, vMax);
    }
    return Rect.fromLTRB(1 - uMax * 0.5, 1 - vMax, 1 - uMin * 0.5, 1 - vMin);
  }

  @override
  bool operator ==(Object other) =>
      other is PointHeatmapZone &&
      other.courtTeam == courtTeam &&
      other.number == number;

  @override
  int get hashCode => Object.hash(courtTeam, number);
}

/// Counts only point-winning events in one set for one selected team.
/// Events without a court marker remain in [pointEventCount] but are omitted
/// from the spatial distribution.
@immutable
class PointHeatmapStats {
  const PointHeatmapStats._({
    required this.pointEventCount,
    required this.plottedPointCount,
    required this.pointsByZone,
  });

  factory PointHeatmapStats.fromEvents({
    required Iterable<MatchEvent> events,
    required int setNumber,
    required MatchTeam scoringTeam,
  }) {
    final pointEvents = events
        .where(
          (event) =>
              event.setNumber == setNumber && event.pointWinner == scoringTeam,
        )
        .toList(growable: false);
    final counts = <PointHeatmapZone, int>{};
    var plottedPointCount = 0;

    for (final event in pointEvents) {
      final location = event.courtLocation;
      if (location == null) continue;
      final zone = PointHeatmapZone.fromLocation(location);
      counts.update(zone, (count) => count + 1, ifAbsent: () => 1);
      plottedPointCount++;
    }

    return PointHeatmapStats._(
      pointEventCount: pointEvents.length,
      plottedPointCount: plottedPointCount,
      pointsByZone: Map.unmodifiable(counts),
    );
  }

  final int pointEventCount;
  final int plottedPointCount;
  final Map<PointHeatmapZone, int> pointsByZone;

  int get unlocatedPointCount => pointEventCount - plottedPointCount;

  int countFor(PointHeatmapZone zone) => pointsByZone[zone] ?? 0;
}

/// Continuous, unbounded-count-to-intensity mapping; four points is the
/// half-saturation reference, not a match maximum.
double pointHeatmapIntensityForCount(int count) {
  if (count <= 0) return 0;
  return count / (count + 4.0);
}

Color pointHeatmapColorForCount(int count) {
  if (count <= 0) return Colors.transparent;

  final intensity = pointHeatmapIntensityForCount(count);
  for (var index = 0; index < pointHeatmapPaletteStops.length - 1; index++) {
    final lowerStop = pointHeatmapPaletteStops[index];
    final upperStop = pointHeatmapPaletteStops[index + 1];
    if (intensity <= upperStop) {
      final localIntensity = (intensity - lowerStop) / (upperStop - lowerStop);
      return Color.lerp(
            pointHeatmapPalette[index],
            pointHeatmapPalette[index + 1],
            localIntensity,
          ) ??
          pointHeatmapPalette[index + 1];
    }
  }
  return pointHeatmapPalette.last;
}
