import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';

class CourtSubstitution {
  const CourtSubstitution({
    required this.playerLeavingNumber,
    required this.playerEnteringNumber,
  });

  final int playerLeavingNumber;
  final int playerEnteringNumber;
}

class ChangePlayerDialog extends StatefulWidget {
  const ChangePlayerDialog({
    required this.playersAtPositions,
    required this.benchPlayers,
    required this.playerChangesUsed,
    required this.maxPlayerChanges,
    super.key,
  });

  final List<CourtPlayer> playersAtPositions;
  final List<CourtPlayer> benchPlayers;
  final int playerChangesUsed;
  final int maxPlayerChanges;

  @override
  State<ChangePlayerDialog> createState() => _ChangePlayerDialogState();
}

class _ChangePlayerDialogState extends State<ChangePlayerDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _exchangeController;
  int? _playerLeavingNumber;
  int? _playerEnteringNumber;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _exchangeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
  }

  @override
  void dispose() {
    _exchangeController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_isApplying) return;
    final playerLeavingNumber = _playerLeavingNumber;
    final playerEnteringNumber = _playerEnteringNumber;
    if (playerLeavingNumber == null || playerEnteringNumber == null) return;
    setState(() => _isApplying = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _exchangeController.duration = Duration.zero;
    }
    await _exchangeController.forward();
    if (!mounted) return;
    Navigator.of(context).pop(
      CourtSubstitution(
        playerLeavingNumber: playerLeavingNumber,
        playerEnteringNumber: playerEnteringNumber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 560;
    final playerLeaving = _playerForNumber(
      widget.playersAtPositions,
      _playerLeavingNumber,
    );
    final playerEntering = _playerForNumber(
      widget.benchPlayers,
      _playerEnteringNumber,
    );
    return Dialog(
      key: const ValueKey('change-player-dialog'),
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CHANGE PLAYER',
                style: TextStyle(
                  color: KayaColors.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isApplying
                    ? 'Switching #${playerLeaving?.number} with #${playerEntering?.number}…'
                    : 'Choose one player on court and one from the bench. ${widget.playerChangesUsed}/${widget.maxPlayerChanges} changes used.',
                style: const TextStyle(color: KayaColors.muted, fontSize: 10),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _PlayerPickerList(
                        title: 'ON COURT',
                        emptyLabel: 'No players on court.',
                        players: widget.playersAtPositions,
                        selectedNumber: _playerLeavingNumber,
                        positionLabel: (index) => 'POS ${index + 1}',
                        enabled: !_isApplying,
                        onSelected: (number) =>
                            setState(() => _playerLeavingNumber = number),
                      ),
                    ),
                    SizedBox(width: compact ? 8 : 12),
                    Expanded(
                      child: _PlayerPickerList(
                        title: 'BENCH',
                        emptyLabel: 'No bench players.',
                        players: widget.benchPlayers,
                        selectedNumber: _playerEnteringNumber,
                        positionLabel: (_) => 'RESERVE',
                        enabled: !_isApplying,
                        onSelected: (number) =>
                            setState(() => _playerEnteringNumber = number),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _PlayerExchangePreview(
                playerLeaving: playerLeaving,
                playerEntering: playerEntering,
                animation: _exchangeController,
                switching: _isApplying,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isApplying
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('CANCEL'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const ValueKey('confirm-player-change'),
                    onPressed:
                        !_isApplying &&
                            _playerLeavingNumber != null &&
                            _playerEnteringNumber != null
                        ? _confirm
                        : null,
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(_isApplying ? 'CHANGING…' : 'CHANGE'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

CourtPlayer? _playerForNumber(List<CourtPlayer> players, int? number) {
  if (number == null) return null;
  for (final player in players) {
    if (player.number == number) return player;
  }
  return null;
}

class _PlayerExchangePreview extends StatelessWidget {
  const _PlayerExchangePreview({
    required this.playerLeaving,
    required this.playerEntering,
    required this.animation,
    required this.switching,
  });

  final CourtPlayer? playerLeaving;
  final CourtPlayer? playerEntering;
  final Animation<double> animation;
  final bool switching;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('player-exchange-preview'),
      height: 100,
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(13),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final leaving = playerLeaving;
          final entering = playerEntering;
          if (leaving == null || entering == null) {
            return const Center(
              child: Text(
                'Select both players to preview the exchange.',
                style: TextStyle(
                  color: KayaColors.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          final cardWidth = math.min(
            210.0,
            math.max(120.0, constraints.maxWidth * 0.4),
          );
          final oppositeSide = constraints.maxWidth - cardWidth;
          final topLine = 16.0;
          final bottomLine = 54.0;

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              const Positioned(
                left: 8,
                top: 3,
                child: Text(
                  'ON COURT',
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const Positioned(
                right: 8,
                top: 3,
                child: Text(
                  'BENCH',
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    final progress = animation.value;
                    final arc = math.sin(math.pi * progress) * 20;
                    return Stack(
                      children: [
                        Positioned(
                          left: oppositeSide * progress,
                          top:
                              topLine + (bottomLine - topLine) * progress - arc,
                          width: cardWidth,
                          height: 36,
                          child: _ExchangeNameCard(
                            key: ValueKey('exchange-out-${leaving.number}'),
                            player: leaving,
                            destination: switching ? 'BENCH' : 'ON COURT',
                          ),
                        ),
                        Positioned(
                          left: oppositeSide * (1 - progress),
                          top:
                              bottomLine -
                              (bottomLine - topLine) * progress +
                              arc,
                          width: cardWidth,
                          height: 36,
                          child: _ExchangeNameCard(
                            key: ValueKey('exchange-in-${entering.number}'),
                            player: entering,
                            destination: switching ? 'ON COURT' : 'BENCH',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExchangeNameCard extends StatelessWidget {
  const _ExchangeNameCard({
    required this.player,
    required this.destination,
    super.key,
  });

  final CourtPlayer player;
  final String destination;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: KayaColors.blue.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: KayaColors.ink.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            '#${player.number}',
            style: const TextStyle(
              color: KayaColors.blue,
              fontSize: 9,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KayaColors.ink,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            destination,
            style: const TextStyle(
              color: KayaColors.muted,
              fontSize: 6,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerPickerList extends StatelessWidget {
  const _PlayerPickerList({
    required this.title,
    required this.emptyLabel,
    required this.players,
    required this.selectedNumber,
    required this.positionLabel,
    required this.enabled,
    required this.onSelected,
  });

  final String title;
  final String emptyLabel;
  final List<CourtPlayer> players;
  final int? selectedNumber;
  final String Function(int index) positionLabel;
  final bool enabled;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 6),
            child: Text(
              title,
              style: const TextStyle(
                color: KayaColors.muted,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.45,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: players.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        emptyLabel,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: KayaColors.muted,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      final selected = player.number == selectedNumber;
                      return Material(
                        color: selected
                            ? KayaColors.blueSoft
                            : Colors.transparent,
                        child: InkWell(
                          key: ValueKey(
                            '${title.toLowerCase()}-player-${player.number}',
                          ),
                          onTap: enabled
                              ? () => onSelected(player.number)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: KayaColors.surface,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    '${player.number}',
                                    style: const TextStyle(
                                      color: KayaColors.ink,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        player.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: KayaColors.ink,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        positionLabel(index),
                                        style: const TextStyle(
                                          color: KayaColors.muted,
                                          fontSize: 7,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: KayaColors.blue,
                                    size: 15,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
