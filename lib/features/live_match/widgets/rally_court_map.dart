import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';

class RallyCourtMap extends StatelessWidget {
  const RallyCourtMap({required this.location, super.key});

  final CourtLocation? location;

  @override
  Widget build(BuildContext context) {
    final canonicalPoint = location?.toNormalizedScreenPoint(
      kayaEnd: CourtEnd.left,
    );
    return AspectRatio(
      aspectRatio: 2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _RallyCourtPainter()),
                ),
                Positioned(
                  left: constraints.maxWidth * 0.06,
                  top: 10,
                  child: const _CourtSideLabel('KAYA'),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.06,
                  top: 10,
                  child: const _CourtSideLabel('RIVAL'),
                ),
                if (canonicalPoint != null)
                  Positioned(
                    left: canonicalPoint.x * constraints.maxWidth - 18,
                    top: canonicalPoint.y * constraints.maxHeight - 18,
                    child: const _BallMarker(),
                  ),
                if (location == null)
                  const Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          'No court location recorded',
                          style: TextStyle(
                            color: KayaColors.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BallMarker extends StatelessWidget {
  const _BallMarker();

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('rally-ball-marker'),
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: KayaColors.blue, width: 2),
      boxShadow: [
        BoxShadow(
          color: KayaColors.ink.withValues(alpha: 0.24),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: const Icon(
      Icons.sports_volleyball_rounded,
      color: KayaColors.orange,
      size: 23,
    ),
  );
}

class _CourtSideLabel extends StatelessWidget {
  const _CourtSideLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.86),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: KayaColors.ink,
        fontSize: 8,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class _RallyCourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFF2E6D6));

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(bounds.deflate(2), line);
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      line,
    );
    canvas.drawLine(
      Offset(size.width * 0.29, 0),
      Offset(size.width * 0.29, size.height),
      line,
    );
    canvas.drawLine(
      Offset(size.width * 0.71, 0),
      Offset(size.width * 0.71, size.height),
      line,
    );

    final net = Paint()
      ..color = KayaColors.ink
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      net,
    );
  }

  @override
  bool shouldRepaint(covariant _RallyCourtPainter oldDelegate) => false;
}
