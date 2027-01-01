import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';

class CourtPanel extends StatefulWidget {
  const CourtPanel({
    required this.playersAtPositions,
    required this.benchPlayers,
    required this.rivalTeamName,
    required this.rotation,
    required this.rotationTurns,
    required this.kayaServing,
    required this.playerChangesUsed,
    required this.maximumPlayerChanges,
    required this.timeoutsUsed,
    required this.maximumTimeouts,
    required this.timeoutActive,
    required this.kayaEnd,
    required this.pendingMarker,
    required this.selectedPlayerNumber,
    required this.compact,
    required this.onSwapEnds,
    required this.onChangePlayers,
    required this.onTimeout,
    required this.canCancelMatch,
    required this.onCancelMatch,
    required this.onUnavailableAction,
    required this.onCourtTap,
    required this.onPlayerSelected,
    super.key,
  });

  final List<CourtPlayer> playersAtPositions;
  final List<CourtPlayer> benchPlayers;
  final String rivalTeamName;
  final int rotation;
  final int rotationTurns;
  final bool kayaServing;
  final int playerChangesUsed;
  final int maximumPlayerChanges;
  final int timeoutsUsed;
  final int maximumTimeouts;
  final bool timeoutActive;
  final CourtEnd kayaEnd;
  final PendingCourtMarker? pendingMarker;
  final int? selectedPlayerNumber;
  final bool compact;
  final VoidCallback onSwapEnds;
  final VoidCallback onChangePlayers;
  final VoidCallback onTimeout;
  final bool canCancelMatch;
  final VoidCallback onCancelMatch;
  final VoidCallback onUnavailableAction;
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
              _ChangePlayerButton(
                compact: widget.compact,
                canUseMatchActions: widget.canCancelMatch,
                enabled:
                    widget.benchPlayers.isNotEmpty &&
                    widget.playerChangesUsed < widget.maximumPlayerChanges,
                playerChangesUsed: widget.playerChangesUsed,
                maximumPlayerChanges: widget.maximumPlayerChanges,
                onPressed: widget.onChangePlayers,
                onUnavailable: widget.onUnavailableAction,
              ),
              const SizedBox(width: 6),
              _TimeoutButton(
                compact: widget.compact,
                canUseMatchActions: widget.canCancelMatch,
                enabled:
                    !widget.timeoutActive &&
                    widget.timeoutsUsed < widget.maximumTimeouts,
                timeoutActive: widget.timeoutActive,
                timeoutsUsed: widget.timeoutsUsed,
                maximumTimeouts: widget.maximumTimeouts,
                onPressed: widget.onTimeout,
                onUnavailable: widget.onUnavailableAction,
              ),
              const SizedBox(width: 6),
              _CancelMatchButton(
                compact: widget.compact,
                enabled: widget.canCancelMatch,
                onPressed: widget.onCancelMatch,
                onUnavailable: widget.onUnavailableAction,
              ),
              const SizedBox(width: 6),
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
          const SizedBox(height: 5),
          _BenchStrip(
            players: widget.benchPlayers,
            compact: widget.compact,
            playerChangesUsed: widget.playerChangesUsed,
            maximumPlayerChanges: widget.maximumPlayerChanges,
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
        final tokenWidth = math
            .min(120.0, math.max(54.0, boardSize.width * 0.17))
            .toDouble();
        final tokenDiameter = math
            .min(44.0, math.max(28.0, boardSize.height * 0.2))
            .toDouble();
        final tokenHeight = tokenDiameter + 15;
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
                            widget.kayaEnd == CourtEnd.left
                                ? 'KAYA'
                                : widget.rivalTeamName,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _CourtTeamLabel(
                            widget.kayaEnd == CourtEnd.left
                                ? widget.rivalTeamName
                                : 'KAYA',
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
                  tokenWidth: tokenWidth,
                  tokenHeight: tokenHeight,
                  tokenDiameter: tokenDiameter,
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
                    players: widget.playersAtPositions,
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
    required double tokenWidth,
    required double tokenHeight,
    required double tokenDiameter,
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
      left: position.dx * boardSize.width - tokenWidth / 2,
      top: position.dy * boardSize.height - tokenHeight / 2,
      width: tokenWidth,
      height: tokenHeight,
      child: _PlayerToken(
        player: player,
        positionNumber: positionNumber,
        serving: serving,
        selected: selected,
        reduceMotion: reduceMotion,
        tokenDiameter: tokenDiameter,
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
    required this.tokenDiameter,
    required this.onTap,
  });

  final CourtPlayer player;
  final int positionNumber;
  final bool serving;
  final bool selected;
  final bool reduceMotion;
  final double tokenDiameter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${player.name} #${player.number}, position $positionNumber',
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
              color: selected
                  ? KayaColors.blue.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: tokenDiameter,
                        height: tokenDiameter,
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
                        alignment: Alignment.center,
                        child: Text(
                          '${player.number}',
                          style: TextStyle(
                            color: KayaColors.ink,
                            fontSize: math.max(12, tokenDiameter * 0.42),
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        player.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: tokenDiameter < 34 ? 6.5 : 8,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          shadows: const [
                            Shadow(color: Colors.black87, blurRadius: 3),
                          ],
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

class _BenchStrip extends StatelessWidget {
  const _BenchStrip({
    required this.players,
    required this.compact,
    required this.playerChangesUsed,
    required this.maximumPlayerChanges,
  });

  final List<CourtPlayer> players;
  final bool compact;
  final int playerChangesUsed;
  final int maximumPlayerChanges;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 40 : 48,
      child: Row(
        children: [
          Icon(
            Icons.groups_2_outlined,
            color: KayaColors.muted,
            size: compact ? 13 : 15,
          ),
          const SizedBox(width: 4),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BENCH',
                style: TextStyle(
                  color: KayaColors.muted,
                  fontSize: compact ? 7 : 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.35,
                ),
              ),
              Text(
                '$playerChangesUsed/$maximumPlayerChanges CHANGES',
                style: TextStyle(
                  color: KayaColors.muted,
                  fontSize: compact ? 6 : 7,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(width: 7),
          Expanded(
            child: players.isEmpty
                ? const Text(
                    'No substitutes',
                    style: TextStyle(
                      color: KayaColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: players.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 6),
                    itemBuilder: (context, index) =>
                        _BenchPlayerChip(player: players[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BenchPlayerChip extends StatelessWidget {
  const _BenchPlayerChip({required this.player});

  final CourtPlayer player;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('bench-player-${player.number}'),
      width: 100,
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: KayaColors.line),
      ),
      child: Row(
        children: [
          Text(
            '#${player.number}',
            style: const TextStyle(
              color: KayaColors.blue,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KayaColors.ink,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePlayerButton extends StatelessWidget {
  const _ChangePlayerButton({
    required this.compact,
    required this.canUseMatchActions,
    required this.enabled,
    required this.playerChangesUsed,
    required this.maximumPlayerChanges,
    required this.onPressed,
    required this.onUnavailable,
  });

  final bool compact;
  final bool canUseMatchActions;
  final bool enabled;
  final int playerChangesUsed;
  final int maximumPlayerChanges;
  final VoidCallback onPressed;
  final VoidCallback onUnavailable;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    return Tooltip(
      message: !canUseMatchActions
          ? 'Create a new match to use this control'
          : enabled
          ? 'Substitute a player · $playerChangesUsed of $maximumPlayerChanges changes used'
          : playerChangesUsed >= maximumPlayerChanges
          ? 'Player-change limit reached for this set'
          : 'Bench is empty',
      child: Material(
        color: canUseMatchActions && enabled
            ? KayaColors.blue
            : KayaColors.muted,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('change-players'),
          onTap: !canUseMatchActions
              ? onUnavailable
              : enabled
              ? onPressed
              : null,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: compact ? 40 : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? (phone ? 6 : 8) : 10,
                vertical: compact ? 0 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                    size: compact ? 14 : 16,
                  ),
                  if (!phone) ...[
                    const SizedBox(width: 3),
                    Text(
                      'CHANGE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 7 : 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.35,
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

class _TimeoutButton extends StatelessWidget {
  const _TimeoutButton({
    required this.compact,
    required this.canUseMatchActions,
    required this.enabled,
    required this.timeoutActive,
    required this.timeoutsUsed,
    required this.maximumTimeouts,
    required this.onPressed,
    required this.onUnavailable,
  });

  final bool compact;
  final bool canUseMatchActions;
  final bool enabled;
  final bool timeoutActive;
  final int timeoutsUsed;
  final int maximumTimeouts;
  final VoidCallback onPressed;
  final VoidCallback onUnavailable;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    final message = !canUseMatchActions
        ? 'Create a new match to use this control'
        : timeoutActive
        ? 'Timeout in progress'
        : timeoutsUsed >= maximumTimeouts
        ? 'Timeout limit reached for this set'
        : 'Call a timeout · $timeoutsUsed of $maximumTimeouts used';
    return Tooltip(
      message: message,
      child: Material(
        color: canUseMatchActions && enabled
            ? KayaColors.orange
            : KayaColors.muted,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('call-timeout'),
          onTap: !canUseMatchActions
              ? onUnavailable
              : enabled
              ? onPressed
              : null,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: compact ? 40 : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 10,
                vertical: compact ? 0 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    color: Colors.white,
                    size: compact ? 14 : 16,
                  ),
                  if (!phone) ...[
                    const SizedBox(width: 3),
                    Text(
                      'TIMEOUT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 7 : 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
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

class _CancelMatchButton extends StatelessWidget {
  const _CancelMatchButton({
    required this.compact,
    required this.enabled,
    required this.onPressed,
    required this.onUnavailable,
  });

  final bool compact;
  final bool enabled;
  final VoidCallback onPressed;
  final VoidCallback onUnavailable;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    return Tooltip(
      message: enabled
          ? 'Cancel and archive this match'
          : 'Create a new match to use this control',
      child: Material(
        color: enabled ? KayaColors.red : KayaColors.muted,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('cancel-match'),
          onTap: enabled ? onPressed : onUnavailable,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: compact ? 40 : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 10,
                vertical: compact ? 0 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cancel_outlined,
                    color: Colors.white,
                    size: compact ? 14 : 16,
                  ),
                  if (!phone) ...[
                    const SizedBox(width: 3),
                    Text(
                      'CANCEL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 7 : 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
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
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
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
    required this.players,
    required this.compact,
  });

  final bool pendingPlay;
  final int? selectedPlayerNumber;
  final List<CourtPlayer> players;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final playerName = playerNameForNumber(
      selectedPlayerNumber,
      players: players,
    );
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
