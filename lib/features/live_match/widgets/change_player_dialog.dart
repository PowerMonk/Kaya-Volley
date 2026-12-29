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

class _ChangePlayerDialogState extends State<ChangePlayerDialog> {
  late List<CourtPlayer> _playersAtPositions;
  late List<CourtPlayer> _benchPlayers;
  int? _playerLeavingNumber;
  int? _playerEnteringNumber;
  int? _swappingOutNumber;
  int? _swappingInNumber;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _playersAtPositions = List.of(widget.playersAtPositions);
    _benchPlayers = List.of(widget.benchPlayers);
  }

  void _confirm() {
    if (_isApplying) return;
    final playerLeavingNumber = _playerLeavingNumber;
    final playerEnteringNumber = _playerEnteringNumber;
    if (playerLeavingNumber == null || playerEnteringNumber == null) return;

    final courtIndex = _playersAtPositions.indexWhere(
      (player) => player.number == playerLeavingNumber,
    );
    final benchIndex = _benchPlayers.indexWhere(
      (player) => player.number == playerEnteringNumber,
    );
    if (courtIndex < 0 || benchIndex < 0) return;
    final playerLeaving = _playersAtPositions[courtIndex];
    final playerEntering = _benchPlayers[benchIndex];

    setState(() {
      _isApplying = true;
      _swappingOutNumber = playerLeaving.number;
      _swappingInNumber = playerEntering.number;
      _playersAtPositions[courtIndex] = playerEntering;
      _benchPlayers.removeAt(benchIndex);
      _benchPlayers.add(playerLeaving);
      _playerLeavingNumber = playerEntering.number;
      _playerEnteringNumber = playerLeaving.number;
    });
    Future<void>.delayed(const Duration(milliseconds: 560), () {
      if (!mounted) return;
      Navigator.of(context).pop(
        CourtSubstitution(
          playerLeavingNumber: playerLeaving.number,
          playerEnteringNumber: playerEntering.number,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 560;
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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  _isApplying
                      ? 'Sending #$_swappingInNumber to court · #$_swappingOutNumber to bench'
                      : 'Choose one player on court and one from the bench. ${widget.playerChangesUsed}/${widget.maxPlayerChanges} changes used.',
                  key: ValueKey(_isApplying),
                  style: const TextStyle(color: KayaColors.muted, fontSize: 10),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.14, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: _PlayerPickerList(
                          key: ValueKey(
                            'court-${_playersAtPositions.map((player) => player.number).join('-')}',
                          ),
                          title: 'ON COURT',
                          emptyLabel: 'No players on court.',
                          players: _playersAtPositions,
                          selectedNumber: _playerLeavingNumber,
                          positionLabel: (index) => 'POS ${index + 1}',
                          enabled: !_isApplying,
                          onSelected: (number) =>
                              setState(() => _playerLeavingNumber = number),
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 8 : 12),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(-0.14, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: _PlayerPickerList(
                          key: ValueKey(
                            'bench-${_benchPlayers.map((player) => player.number).join('-')}',
                          ),
                          title: 'BENCH',
                          emptyLabel: 'No bench players.',
                          players: _benchPlayers,
                          selectedNumber: _playerEnteringNumber,
                          positionLabel: (_) => 'RESERVE',
                          enabled: !_isApplying,
                          onSelected: (number) =>
                              setState(() => _playerEnteringNumber = number),
                        ),
                      ),
                    ),
                  ],
                ),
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

class _PlayerPickerList extends StatelessWidget {
  const _PlayerPickerList({
    required this.title,
    required this.emptyLabel,
    required this.players,
    required this.selectedNumber,
    required this.positionLabel,
    required this.enabled,
    required this.onSelected,
    super.key,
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
