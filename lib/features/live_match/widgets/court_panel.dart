import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';

class CourtPanel extends StatelessWidget {
  const CourtPanel({
    required this.playersAtPositions,
    required this.rotation,
    required this.rotationTurns,
    required this.kayaServing,
    required this.selectedPlayerNumber,
    required this.onRotate,
    required this.onPlayerSelected,
    super.key,
  });

  final List<CourtPlayer> playersAtPositions;
  final int rotation;
  final int rotationTurns;
  final bool kayaServing;
  final int? selectedPlayerNumber;
  final VoidCallback onRotate;
  final ValueChanged<int> onPlayerSelected;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      padding: EdgeInsets.all(compact ? 10 : KayaSpace.md),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              _SectionLabel(
                icon: Icons.sports_volleyball_rounded,
                label: compact ? 'COURT' : 'LIVE COURT',
                color: KayaColors.olive,
              ),
              const SizedBox(width: 10),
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
                  compact: compact,
                  key: ValueKey(rotation),
                  rotation: rotation,
                ),
              ),
              const Spacer(),
              _ServeIndicator(kayaServing: kayaServing, compact: compact),
              const SizedBox(width: 8),
              _RotateButton(
                turns: rotationTurns,
                compact: compact,
                reduceMotion: reduceMotion,
                onPressed: onRotate,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final courtSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                final tokenSize = math.min(
                  66.0,
                  math.max(
                    43.0,
                    math.min(courtSize.height * 0.22, courtSize.width * 0.15),
                  ),
                );
                final positions = <int, Offset>{
                  1: const Offset(0.13, 0.76),
                  2: const Offset(0.42, 0.76),
                  3: const Offset(0.42, 0.50),
                  4: const Offset(0.42, 0.24),
                  5: const Offset(0.13, 0.24),
                  6: const Offset(0.13, 0.50),
                };

                return ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _CourtPainter()),
                      ),
                      const Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: _CourtTeamLabel(label: 'KAYA'),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: _CourtTeamLabel(label: 'RIVAL'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (
                        var index = 0;
                        index < playersAtPositions.length;
                        index++
                      )
                        _positionPlayer(
                          player: playersAtPositions[index],
                          positionNumber: index + 1,
                          position: positions[index + 1]!,
                          boardSize: courtSize,
                          tokenSize: tokenSize,
                          serving: kayaServing && index == 0,
                          selected:
                              playersAtPositions[index].number ==
                              selectedPlayerNumber,
                          reduceMotion: reduceMotion,
                        ),
                      Positioned(
                        left: 8,
                        bottom: 7,
                        child: _CourtLegend(
                          selected: selectedPlayerNumber != null,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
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
        onTap: () => onPlayerSelected(player.number),
        reduceMotion: reduceMotion,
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
    required this.onTap,
    required this.reduceMotion,
  });

  final CourtPlayer player;
  final int positionNumber;
  final bool serving;
  final bool selected;
  final VoidCallback onTap;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label:
          '#${player.number} ${player.name}, ${player.role}, position $positionNumber${serving ? ', serving' : ''}',
      child: Tooltip(
        message: '${player.name} · #${player.number} · ${player.role}',
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedScale(
            scale: selected ? 1.08 : 1,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                color: selected ? KayaColors.ink : KayaColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: serving
                      ? KayaColors.orange
                      : selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.78),
                  width: selected || serving ? 2.5 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: KayaColors.ink.withValues(alpha: 0.16),
                    blurRadius: selected ? 12 : 7,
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
                          style: TextStyle(
                            color: selected ? Colors.white : KayaColors.ink,
                            fontSize: 18,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          player.role,
                          style: TextStyle(
                            color: selected
                                ? Colors.white.withValues(alpha: 0.76)
                                : KayaColors.muted,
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
                    child: AnimatedContainer(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: selected ? KayaColors.orange : KayaColors.canvas,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$positionNumber',
                        style: TextStyle(
                          color: selected ? Colors.white : KayaColors.ink,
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
      ),
    );
  }
}

class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(bounds, const Radius.circular(15));
    canvas.drawRRect(outer, Paint()..color = KayaColors.court);
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height),
      Paint()..color = KayaColors.courtDeep.withValues(alpha: 0.25),
    );

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
        const Radius.circular(14),
      ),
      line,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      line..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(size.width * 0.29, 0),
      Offset(size.width * 0.29, size.height),
      line..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(size.width * 0.71, 0),
      Offset(size.width * 0.71, size.height),
      line..strokeWidth = 1.5,
    );

    final net = Paint()
      ..color = Colors.white.withValues(alpha: 0.56)
      ..strokeWidth = 1;
    for (var y = 8.0; y < size.height; y += 11) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + 5, size.height)),
        net,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
            letterSpacing: 1.05,
          ),
        ),
      ],
    );
  }
}

class _RotationPill extends StatelessWidget {
  const _RotationPill({
    required this.rotation,
    required this.compact,
    super.key,
  });

  final int rotation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('rotation-pill-content'),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: KayaColors.blueSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        compact ? 'R$rotation' : 'ROTATION $rotation',
        key: const ValueKey('rotation-indicator'),
        style: TextStyle(
          color: KayaColors.blue,
          fontSize: compact ? 8 : 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.65,
        ),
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

class _RotateButton extends StatelessWidget {
  const _RotateButton({
    required this.turns,
    required this.compact,
    required this.reduceMotion,
    required this.onPressed,
  });

  final int turns;
  final bool compact;
  final bool reduceMotion;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KayaColors.ink,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('rotate-lineup'),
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
                  AnimatedRotation(
                    turns: turns / 6,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 500),
                    curve: Curves.easeInOutCubic,
                    child: const Icon(
                      Icons.rotate_right_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 5),
                    const Text(
                      'ROTATE',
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
    );
  }
}

class _CourtTeamLabel extends StatelessWidget {
  const _CourtTeamLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: KayaColors.ink.withValues(alpha: 0.58),
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      ),
    );
  }
}

class _CourtLegend extends StatelessWidget {
  const _CourtLegend({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Text(
        selected
            ? 'PLAYER SELECTED · TAP AN EVENT'
            : 'TAP A PLAYER TO ADD CONTEXT',
        key: ValueKey(selected),
        style: TextStyle(
          color: KayaColors.ink.withValues(alpha: 0.65),
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.55,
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
