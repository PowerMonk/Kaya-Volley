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
    final compact = MediaQuery.sizeOf(context).width < 760;
    return AspectRatio(
      key: const ValueKey('point-heatmap-court'),
      aspectRatio: 2,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: KayaColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: KayaColors.line),
          boxShadow: [
            BoxShadow(
              color: KayaColors.ink.withValues(alpha: 0.055),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final courtSize = Size(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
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
            ),
            SizedBox(height: compact ? 19 : 26),
            _CourtZoneLabels(compact: compact),
          ],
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
    canvas.drawRect(courtBounds, Paint()..color = const Color(0xFFF9FAFA));

    for (final team in MatchTeam.values) {
      for (var number = 1; number <= 6; number++) {
        final zone = PointHeatmapZone(courtTeam: team, number: number);
        var bounds = _rectFor(zone, size).deflate(3);
        if (zone.number >= 2 && zone.number <= 4) {
          final netClearance = (size.width * 0.023).clamp(4.0, 12.0).toDouble();
          bounds = zone.courtTeam == MatchTeam.kaya
              ? Rect.fromLTRB(
                  bounds.left,
                  bounds.top,
                  bounds.right - netClearance,
                  bounds.bottom,
                )
              : Rect.fromLTRB(
                  bounds.left + netClearance,
                  bounds.top,
                  bounds.right,
                  bounds.bottom,
                );
        }
        final borderRadius = RRect.fromRectAndRadius(
          bounds,
          const Radius.circular(11),
        );
        final count = stats.countFor(zone);
        final intensity = pointHeatmapIntensityForCount(count);
        final baseColor = pointHeatmapColorForCount(count);
        final fillColor = count == 0
            ? const Color(0xFFE7EAEA)
            : Color.lerp(
                const Color(0xFFE7EAEA),
                baseColor,
                0.62 + intensity * 0.28,
              )!;
        canvas.drawRRect(borderRadius, Paint()..color = fillColor);
        canvas.drawRRect(
          borderRadius,
          Paint()
            ..color = count == 0
                ? const Color(0xFFD1D7D9)
                : baseColor.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );

        _paintZoneLabel(canvas, zone, bounds, count);

        if (zone == selectedZone) {
          canvas.drawRect(
            bounds.deflate(1),
            Paint()
              ..color = KayaColors.ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5,
          );
        }
      }
    }

    _paintNet(canvas, size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        courtBounds.deflate(0.75),
        const Radius.circular(11),
      ),
      Paint()
        ..color = const Color(0xFFD5DBDD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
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
  ) {
    final compact = bounds.height < 95;
    final numberStyle = TextStyle(
      color: KayaColors.ink.withValues(alpha: 0.62),
      fontSize: compact ? 8 : 12,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.45,
    );
    final numberPainter = TextPainter(
      text: TextSpan(text: 'ZONE ${zone.number}', style: numberStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: bounds.width - 12);
    numberPainter.paint(canvas, Offset(bounds.left + 7, bounds.top + 7));

    final countStyle = TextStyle(
      color: count == 0 ? KayaColors.muted : KayaColors.ink,
      fontSize: compact ? 16 : 32,
      fontWeight: FontWeight.w900,
    );
    final countPainter = TextPainter(
      text: TextSpan(text: '$count', style: countStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: bounds.width - 12);
    final hasShare = count > 0 && !compact;
    final groupHeight = countPainter.height + (hasShare ? 25 : 0);
    final topLimit = bounds.top + numberPainter.height + 8;
    var countTop = bounds.center.dy - groupHeight / 2;
    if (countTop < topLimit) countTop = topLimit;
    if (countTop + groupHeight > bounds.bottom - 4) {
      countTop = bounds.bottom - 4 - groupHeight;
    }
    countPainter.paint(
      canvas,
      Offset(bounds.center.dx - countPainter.width / 2, countTop),
    );
    if (hasShare) {
      _paintPointShare(
        canvas,
        bounds,
        count,
        countTop + countPainter.height + 4,
      );
    }
  }

  void _paintPointShare(Canvas canvas, Rect bounds, int count, double top) {
    final percent = stats.plottedPointCount == 0
        ? 0
        : (count * 100 / stats.plottedPointCount).round();
    final narrow = bounds.width < 130;
    final badgePainter = TextPainter(
      text: TextSpan(
        text: '$count ${count == 1 ? 'pt' : 'pts'} · $percent%',
        style: TextStyle(
          color: KayaColors.ink,
          fontSize: narrow ? 8 : 10,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: bounds.width - 18);
    final badgeRect = Rect.fromCenter(
      center: Offset(bounds.center.dx, top + badgePainter.height / 2),
      width: badgePainter.width + (narrow ? 10 : 14),
      height: badgePainter.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, const Radius.circular(12)),
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
    badgePainter.paint(
      canvas,
      Offset(
        bounds.center.dx - badgePainter.width / 2,
        badgeRect.center.dy - badgePainter.height / 2,
      ),
    );
  }

  void _paintNet(Canvas canvas, Size size) {
    final netWidth = (size.width * 0.014).clamp(10.0, 17.0).toDouble();
    final netRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: netWidth,
      height: size.height - 8,
    );
    final net = RRect.fromRectAndRadius(netRect, Radius.circular(netWidth / 2));
    canvas.drawRRect(net, Paint()..color = KayaColors.ink);

    final mesh = Paint()
      ..color = Colors.white.withValues(alpha: 0.58)
      ..strokeWidth = 0.8;
    for (var y = netRect.top + 7; y < netRect.bottom - 3; y += 8) {
      canvas.drawLine(
        Offset(netRect.left + 2, y),
        Offset(netRect.right - 2, y),
        mesh,
      );
    }
    for (
      var x = netRect.left + netWidth / 3;
      x < netRect.right;
      x += netWidth / 3
    ) {
      canvas.drawLine(
        Offset(x, netRect.top + 2),
        Offset(x, netRect.bottom - 2),
        mesh,
      );
    }

    final post = Paint()..color = KayaColors.ink;
    canvas.drawCircle(Offset(size.width / 2, netRect.top), 4, post);
    canvas.drawCircle(Offset(size.width / 2, netRect.bottom), 4, post);
  }

  @override
  bool shouldRepaint(covariant _PointHeatmapCourtPainter oldDelegate) =>
      !_sameZoneCounts(stats.pointsByZone, oldDelegate.stats.pointsByZone) ||
      selectedZone != oldDelegate.selectedZone;
}

class _CourtZoneLabels extends StatelessWidget {
  const _CourtZoneLabels({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: KayaColors.muted,
      fontSize: compact ? 8 : 10,
      fontWeight: FontWeight.w900,
      letterSpacing: compact ? 0.15 : 0.45,
    );
    return Row(
      children: [
        Expanded(
          flex: 29,
          child: Center(child: Text('BACK ROW', style: style)),
        ),
        Expanded(
          flex: 21,
          child: Center(child: Text('FRONT ROW · 3M', style: style)),
        ),
        Expanded(
          flex: 21,
          child: Center(child: Text('FRONT ROW · 3M', style: style)),
        ),
        Expanded(
          flex: 29,
          child: Center(child: Text('BACK ROW', style: style)),
        ),
      ],
    );
  }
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
