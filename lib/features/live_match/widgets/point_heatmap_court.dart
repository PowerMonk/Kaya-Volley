import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';
import '../models/point_heatmap.dart';

class PointHeatmapCourt extends StatelessWidget {
  const PointHeatmapCourt({
    required this.stats,
    required this.selectedZone,
    required this.onZoneSelected,
    super.key,
  });

  final PointHeatmapStats stats;
  final PointHeatmapZone? selectedZone;
  final ValueChanged<PointHeatmapZone> onZoneSelected;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      key: const ValueKey('point-heatmap-court'),
      aspectRatio: 2,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final courtSize = Size(constraints.maxWidth, constraints.maxHeight);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final zone = PointHeatmapZone.fromBoardPoint(
                  Offset(
                    details.localPosition.dx / courtSize.width,
                    details.localPosition.dy / courtSize.height,
                  ),
                );
                onZoneSelected(zone);
              },
              child: CustomPaint(
                painter: _PointHeatmapCourtPainter(
                  stats: stats,
                  selectedZone: selectedZone,
                ),
                child: const SizedBox.expand(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PointHeatmapCourtPainter extends CustomPainter {
  const _PointHeatmapCourtPainter({
    required this.stats,
    required this.selectedZone,
  });

  final PointHeatmapStats stats;
  final PointHeatmapZone? selectedZone;

  @override
  void paint(Canvas canvas, Size size) {
    final courtBounds = Offset.zero & size;
    canvas.drawRect(courtBounds, Paint()..color = const Color(0xFFE4EBE8));

    for (final team in MatchTeam.values) {
      for (var number = 1; number <= 6; number++) {
        final zone = PointHeatmapZone(courtTeam: team, number: number);
        final bounds = _rectFor(zone, size);
        final count = stats.countFor(zone);
        if (count > 0) {
          final intensity = pointHeatmapIntensityForCount(count);
          final color = pointHeatmapColorForCount(count);
          canvas.drawRect(
            bounds,
            Paint()..color = color.withValues(alpha: 0.32 + intensity * 0.48),
          );
        }
        _paintZoneLabel(canvas, zone, bounds, count, size.shortestSide);

        if (zone == selectedZone) {
          canvas.drawRect(
            bounds.deflate(2),
            Paint()
              ..color = KayaColors.ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
        }
      }
    }

    final courtLines = Paint()
      ..color = Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final fraction in const [0.29, 0.5, 0.71]) {
      canvas.drawLine(
        Offset(size.width * fraction, 0),
        Offset(size.width * fraction, size.height),
        courtLines..strokeWidth = fraction == 0.5 ? 3 : 1.8,
      );
    }
    for (final fraction in const [1 / 3, 2 / 3]) {
      canvas.drawLine(
        Offset(0, size.height * fraction),
        Offset(size.width, size.height * fraction),
        courtLines..strokeWidth = 1.6,
      );
    }
    canvas.drawRect(courtBounds.deflate(1), courtLines..strokeWidth = 2);
  }

  Rect _rectFor(PointHeatmapZone zone, Size size) {
    final normalized = zone.normalizedBounds;
    return Rect.fromLTRB(
      normalized.left * size.width,
      normalized.top * size.height,
      normalized.right * size.width,
      normalized.bottom * size.height,
    );
  }

  void _paintZoneLabel(
    Canvas canvas,
    PointHeatmapZone zone,
    Rect bounds,
    int count,
    double shortSide,
  ) {
    final compact = shortSide < 210;
    final numberStyle = TextStyle(
      color: KayaColors.ink.withValues(alpha: 0.62),
      fontSize: compact ? 8 : 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.3,
    );
    final numberPainter = TextPainter(
      text: TextSpan(text: 'ZONE ${zone.number}', style: numberStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: bounds.width - 8);
    numberPainter.paint(canvas, Offset(bounds.left + 5, bounds.top + 5));

    final countStyle = TextStyle(
      color: count == 0 ? KayaColors.muted : KayaColors.ink,
      fontSize: compact ? 15 : 21,
      fontWeight: FontWeight.w900,
    );
    final countPainter = TextPainter(
      text: TextSpan(text: '$count', style: countStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: bounds.width - 8);
    countPainter.paint(
      canvas,
      Offset(
        bounds.center.dx - countPainter.width / 2,
        bounds.center.dy - countPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _PointHeatmapCourtPainter oldDelegate) =>
      !_sameZoneCounts(stats.pointsByZone, oldDelegate.stats.pointsByZone) ||
      selectedZone != oldDelegate.selectedZone;
}

bool _sameZoneCounts(
  Map<PointHeatmapZone, int> first,
  Map<PointHeatmapZone, int> second,
) {
  if (identical(first, second)) return true;
  if (first.length != second.length) return false;
  for (final entry in first.entries) {
    if (second[entry.key] != entry.value) return false;
  }
  return true;
}
