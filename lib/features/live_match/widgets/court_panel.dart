import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';

class CourtPanel extends StatefulWidget {
  const CourtPanel({
    required this.playersAtPositions,
    required this.rotation,
    required this.rotationTurns,
    required this.kayaServing,
    required this.kayaEnd,
    required this.pendingMarker,
    required this.selectedPlayerNumber,
    required this.compact,
    required this.onSwapEnds,
    required this.onCourtTap,
    required this.onPlayerSelected,
    super.key,
  });

  final List<CourtPlayer> playersAtPositions;
  final int rotation;
  final int rotationTurns;
  final bool kayaServing;
  final CourtEnd kayaEnd;
  final PendingCourtMarker? pendingMarker;
  final int? selectedPlayerNumber;
  final bool compact;
  final VoidCallback onSwapEnds;
  final ValueChanged<CourtLocation> onCourtTap;
  final ValueChanged<int> onPlayerSelected;

  @override
  State<CourtPanel> createState() => _CourtPanelState();
}

class _CourtPanelState extends State<CourtPanel> {
  void _placeMarker(Offset screenPosition, Size boardSize) {
    widget.onCourtTap(
      CourtLocation.fromNormalizedScreenPoint(
        screenPosition: CourtCoordinate(
          screenPosition.dx / boardSize.width,
          screenPosition.dy / boardSize.height,
        ),
        kayaEnd: widget.kayaEnd,
      ),
    );
  }

  Offset _screenPosition(CourtLocation location, Size boardSize) {
    final normalized = location.toNormalizedScreenPoint(
      kayaEnd: widget.kayaEnd,
    );
    return Offset(
      normalized.x * boardSize.width,
      normalized.y * boardSize.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      key: const ValueKey('court-panel'),
      padding: EdgeInsets.all(widget.compact ? 9 : KayaSpace.md),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              _SectionLabel(
                icon: Icons.sports_volleyball_rounded,
                label: widget.compact ? 'COURT' : 'LIVE COURT',
                color: KayaColors.olive,
              ),
              const SizedBox(width: 9),
              AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.18),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _RotationPill(
                  key: ValueKey(widget.rotation),
                  rotation: widget.rotation,
                  rotationTurns: widget.rotationTurns,
                  compact: widget.compact,
                  reduceMotion: reduceMotion,
                ),
              ),
              const Spacer(),
              _ServeIndicator(
                kayaServing: widget.kayaServing,
                compact: widget.compact,
              ),
              const SizedBox(width: 7),
              _SwapEndsButton(
                compact: widget.compact,
                kayaEnd: widget.kayaEnd,
                onPressed: widget.onSwapEnds,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Expanded(
            child: widget.compact
                ? _buildCourtBoard()
                : Center(
                    child: AspectRatio(
                      aspectRatio: 2,
                      child: _buildCourtBoard(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourtBoard() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardSize = Size(constraints.maxWidth, constraints.maxHeight);
        final tokenSize = math
            .min(
              62.0,
              math.max(
                42.0,
                math.min(boardSize.height * 0.24, boardSize.width * 0.095),
              ),
            )
            .toDouble();
        final positions = <int, Offset>{
          1: const Offset(0.13, 0.76),
          2: const Offset(0.42, 0.76),
          3: const Offset(0.42, 0.50),
          4: const Offset(0.42, 0.24),
          5: const Offset(0.13, 0.24),
          6: const Offset(0.13, 0.50),
        };
        if (widget.kayaEnd == CourtEnd.right) {
          positions.updateAll(
            (_, position) => Offset(1 - position.dx, 1 - position.dy),
          );
        }

        return ClipRRect(
          key: const ValueKey('court-surface-clip'),
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(child: CustomPaint(painter: _WoodCourtPainter())),
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('court-surface'),
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) =>
                      _placeMarker(details.localPosition, boardSize),
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: _CourtTeamLabel(
                            widget.kayaEnd == CourtEnd.left ? 'KAYA' : 'RIVAL',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _CourtTeamLabel(
                            widget.kayaEnd == CourtEnd.left ? 'RIVAL' : 'KAYA',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              for (
                var index = 0;
                index < widget.playersAtPositions.length;
                index++
              )
                _positionPlayer(
                  player: widget.playersAtPositions[index],
                  positionNumber: index + 1,
                  position: positions[index + 1]!,
                  boardSize: boardSize,
                  tokenSize: tokenSize,
                  serving: widget.kayaServing && index == 0,
                  selected:
                      widget.playersAtPositions[index].number ==
                      widget.selectedPlayerNumber,
                  reduceMotion: reduceMotion,
                ),
              Positioned(
                left: 8,
                bottom: 7,
                child: IgnorePointer(
                  child: _CourtLegend(
                    pendingPlay: widget.pendingMarker != null,
                    selectedPlayerNumber: widget.selectedPlayerNumber,
                    compact: widget.compact,
                  ),
                ),
              ),
              if (widget.pendingMarker case final marker?)
                _PendingBallMarker(
                  key: ValueKey('pending-ball-${marker.id}'),
                  position: _screenPosition(marker.location, boardSize),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _positionPlayer({
    required CourtPlayer player,
    required int positionNumber,
    required Offset position,
    required Size boardSize,
    required double tokenSize,
    required bool serving,
    required bool selected,
    required bool reduceMotion,
  }) {
    return AnimatedPositioned(
      key: ValueKey('court-player-${player.number}'),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 560),
      curve: Curves.easeInOutCubic,
      left: position.dx * boardSize.width - tokenSize / 2,
      top: position.dy * boardSize.height - tokenSize / 2,
      width: tokenSize,
      height: tokenSize,
      child: _PlayerToken(
        player: player,
        positionNumber: positionNumber,
        serving: serving,
        selected: selected,
        reduceMotion: reduceMotion,
        onTap: () => widget.onPlayerSelected(player.number),
      ),
    );
  }
}

class _PlayerToken extends StatelessWidget {
  const _PlayerToken({
    required this.player,
    required this.positionNumber,
    required this.serving,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final CourtPlayer player;
  final int positionNumber;
  final bool serving;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${selected ? 'Deselect' : 'Select'} ${player.name} #${player.number}, ${player.role}, position $positionNumber',
      child: Tooltip(
        message: selected
            ? 'Tap to deselect ${player.name}'
            : 'Select ${player.name} #${player.number} for the next event',
        child: GestureDetector(
          key: ValueKey('select-player-${player.number}'),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: KayaColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? KayaColors.blue
                    : serving
                    ? KayaColors.orange
                    : Colors.white,
                width: selected || serving ? 3 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: KayaColors.ink.withValues(alpha: 0.22),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${player.number}',
                        style: const TextStyle(
                          color: KayaColors.ink,
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        player.role,
                        style: const TextStyle(
                          color: KayaColors.muted,
                          fontSize: 8,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -3,
                  left: -3,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: KayaColors.canvas,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$positionNumber',
                      style: const TextStyle(
                        color: KayaColors.ink,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                if (serving)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      key: ValueKey('serving-player-${player.number}'),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: KayaColors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WoodCourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(bounds, const Radius.circular(15));
    canvas.save();
    canvas.clipRRect(outer);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KayaColors.courtWoodLight,
            KayaColors.courtWood,
            KayaColors.courtWoodDark,
          ],
        ).createShader(bounds),
    );

    final woodSeam = Paint()
      ..color = const Color(0xFF6D452A).withValues(alpha: 0.10)
      ..strokeWidth = 0.7;
    final woodHighlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..strokeWidth = 0.7;
    final plankHeight = math.max(15.0, size.height / 12);
    var plank = 0;
    for (var y = plankHeight; y < size.height; y += plankHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), woodSeam);
      canvas.drawLine(
        Offset(0, y + 1.5),
        Offset(size.width, y + 1.5),
        woodHighlight,
      );
      final jointOffset = plank.isEven ? size.width * 0.18 : size.width * 0.36;
      for (var x = jointOffset; x < size.width; x += size.width * 0.36) {
        canvas.drawLine(Offset(x, y), Offset(x, y + plankHeight), woodSeam);
      }
      plank++;
    }

    canvas.drawRect(
      Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height),
      Paint()..color = KayaColors.ink.withValues(alpha: 0.035),
    );

    final lines = Paint()
      ..color = KayaColors.courtLine.withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
        const Radius.circular(13),
      ),
      lines,
    );
    canvas.drawLine(
      Offset(size.width * 0.29, 0),
      Offset(size.width * 0.29, size.height),
      lines..strokeWidth = 1.8,
    );
    canvas.drawLine(
      Offset(size.width * 0.71, 0),
      Offset(size.width * 0.71, size.height),
      lines..strokeWidth = 1.8,
    );

    final net = Paint()
      ..color = KayaColors.courtLine.withValues(alpha: 0.96)
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      net,
    );
    final mesh = Paint()
      ..color = KayaColors.ink.withValues(alpha: 0.21)
      ..strokeWidth = 0.6;
    for (var y = 7.0; y < size.height; y += 11) {
      canvas.drawLine(
        Offset(size.width / 2 - 3, y),
        Offset(size.width / 2 + 3, y),
        mesh,
      );
    }
    for (var x = size.width / 2 - 2; x < size.width / 2 + 3; x += 2) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), mesh);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PendingBallMarker extends StatelessWidget {
  const _PendingBallMarker({required this.position, super.key});

  final Offset position;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedPositioned(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      left: position.dx - 23,
      top: position.dy - 23,
      width: 46,
      height: 46,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.25, end: 1),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: Container(
            key: const ValueKey('pending-ball-marker'),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: KayaColors.orange, width: 2),
              boxShadow: [
                BoxShadow(
                  color: KayaColors.ink.withValues(alpha: 0.23),
                  blurRadius: 13,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.sports_volleyball_rounded,
              color: KayaColors.ink,
              size: 25,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: KayaColors.ink,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.85,
          ),
        ),
      ],
    );
  }
}

class _RotationPill extends StatelessWidget {
  const _RotationPill({
    required this.rotation,
    required this.rotationTurns,
    required this.compact,
    required this.reduceMotion,
    super.key,
  });

  final int rotation;
  final int rotationTurns;
  final bool compact;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: KayaColors.blueSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        key: const ValueKey('rotation-indicator'),
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedRotation(
            turns: rotationTurns / 6,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 520),
            curve: Curves.easeInOutCubic,
            child: const Icon(
              Icons.sync_alt_rounded,
              color: KayaColors.blue,
              size: 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            compact ? 'R$rotation' : 'ROTATION $rotation',
            style: TextStyle(
              color: KayaColors.blue,
              fontSize: compact ? 8 : 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServeIndicator extends StatelessWidget {
  const _ServeIndicator({required this.kayaServing, required this.compact});

  final bool kayaServing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = kayaServing ? 'KAYA SERVING' : 'RIVAL SERVING';
    return Tooltip(
      message: kayaServing ? 'Kaya is serving' : 'Rival is serving',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 8,
          vertical: compact ? 7 : 6,
        ),
        decoration: BoxDecoration(
          color: kayaServing ? const Color(0xFFFFF0E9) : KayaColors.surfaceTint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_volleyball_rounded,
              color: kayaServing ? KayaColors.orange : KayaColors.muted,
              size: 13,
            ),
            if (!compact) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: kayaServing ? KayaColors.orange : KayaColors.muted,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SwapEndsButton extends StatelessWidget {
  const _SwapEndsButton({
    required this.compact,
    required this.kayaEnd,
    required this.onPressed,
  });

  final bool compact;
  final CourtEnd kayaEnd;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message:
          'Swap court ends. Kaya currently occupies the ${kayaEnd == CourtEnd.left ? 'left' : 'right'} side.',
      child: Material(
        color: KayaColors.ink,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('swap-court-ends'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: compact ? 44 : null,
            height: compact ? 40 : null,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 0 : 10,
                  vertical: compact ? 0 : 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.swap_horiz_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 5),
                      const Text(
                        'ENDS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.65,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CourtTeamLabel extends StatelessWidget {
  const _CourtTeamLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: KayaColors.ink.withValues(alpha: 0.72),
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _CourtLegend extends StatelessWidget {
  const _CourtLegend({
    required this.pendingPlay,
    required this.selectedPlayerNumber,
    required this.compact,
  });

  final bool pendingPlay;
  final int? selectedPlayerNumber;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final playerName = playerNameForNumber(selectedPlayerNumber);
    final instruction = pendingPlay
        ? playerName == null
              ? 'BALL PLACED · CHOOSE AN EVENT · SCORE CHANGES ON COMMIT'
              : 'BALL PLACED · ${playerName.toUpperCase()} SELECTED'
        : playerName == null
        ? 'TAP COURT TO PLACE BALL · TAP PLAYER TO SELECT'
        : '${playerName.toUpperCase()} SELECTED · PLACE BALL, THEN CHOOSE EVENT';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.91),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        instruction,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: KayaColors.ink.withValues(alpha: 0.84),
          fontSize: compact ? 7 : 8,
          fontWeight: FontWeight.w900,
          letterSpacing: compact ? 0.2 : 0.45,
        ),
      ),
    );
  }
}

BoxDecoration _panelDecoration() => BoxDecoration(
  color: KayaColors.surface,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: KayaColors.line),
  boxShadow: [
    BoxShadow(
      color: KayaColors.ink.withValues(alpha: 0.035),
      blurRadius: 16,
      offset: const Offset(0, 5),
    ),
  ],
);
