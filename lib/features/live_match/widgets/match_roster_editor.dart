import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';

class MatchRosterSelection {
  const MatchRosterSelection({
    required this.roster,
    required this.startingLineup,
  });

  final List<CourtPlayer> roster;
  final List<CourtPlayer> startingLineup;
}

class MatchRosterEditor extends StatefulWidget {
  const MatchRosterEditor({
    required this.initialRoster,
    required this.initialStartingLineup,
    required this.currentSetHasEvents,
    required this.reservedJerseyNumbers,
    super.key,
  });

  final List<CourtPlayer> initialRoster;
  final List<CourtPlayer> initialStartingLineup;
  final bool currentSetHasEvents;
  final Set<int> reservedJerseyNumbers;

  @override
  MatchRosterEditorState createState() => MatchRosterEditorState();
}

class MatchRosterEditorState extends State<MatchRosterEditor> {
  late List<CourtPlayer> _roster;
  late List<int> _startingNumbers;
  late final Set<int> _reservedNumbers;
  String? _error;

  @override
  void initState() {
    super.initState();
    _roster = List.of(widget.initialRoster);
    _startingNumbers = [
      for (final player in widget.initialStartingLineup) player.number,
    ];
    _reservedNumbers = Set.of(widget.reservedJerseyNumbers)
      ..addAll(_roster.map((player) => player.number));
  }

  MatchRosterSelection? validateSelection() {
    if (_startingNumbers.length != 6) {
      setState(() => _error = 'Select exactly six starting players.');
      return null;
    }
    final rosterByNumber = {
      for (final player in _roster) player.number: player,
    };
    return MatchRosterSelection(
      roster: List.unmodifiable(_roster),
      startingLineup: List.unmodifiable([
        for (final number in _startingNumbers) rosterByNumber[number]!,
      ]),
    );
  }

  Future<void> _addPlayer() async {
    final player = await showGeneralDialog<CourtPlayer>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Add player to roster',
      barrierColor: KayaColors.ink.withValues(alpha: 0.42),
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const _AddPlayerDialog(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
    if (!mounted || player == null) return;
    if (_reservedNumbers.contains(player.number)) {
      setState(() {
        _error = 'That jersey number was already used in this match. Choose another.';
      });
      return;
    }
    setState(() {
      _error = null;
      _reservedNumbers.add(player.number);
      _roster = [..._roster, player];
    });
  }

  Future<void> _choosePlayerForPosition(int position) async {
    final selectedNumber = await showDialog<int>(
      context: context,
      builder: (context) => _PlayerChoiceDialog(
        title: 'Choose player for position ${position + 1}',
        players: _roster,
        selectedNumber: _startingNumbers[position],
      ),
    );
    if (!mounted || selectedNumber == null) return;
    _assignPlayerToPosition(selectedNumber, position);
  }

  Future<void> _choosePositionForPlayer(CourtPlayer player) async {
    final position = await showDialog<int>(
      context: context,
      builder: (context) => _PositionChoiceDialog(
        player: player,
        startingNumbers: _startingNumbers,
      ),
    );
    if (!mounted || position == null) return;
    _assignPlayerToPosition(player.number, position);
  }

  void _assignPlayerToPosition(int number, int position) {
    setState(() {
      final currentPosition = _startingNumbers.indexOf(number);
      if (currentPosition >= 0) {
        final displacedNumber = _startingNumbers[position];
        _startingNumbers[position] = number;
        _startingNumbers[currentPosition] = displacedNumber;
      } else {
        _startingNumbers[position] = number;
      }
      _error = null;
    });
  }

  void _removePlayer(int number) {
    if (_startingNumbers.contains(number)) {
      setState(
        () => _error =
            'Assign a replacement to this position before removing the player.',
      );
      return;
    }
    setState(() {
      _error = null;
      _roster = _roster.where((player) => player.number != number).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    final bench = _roster
        .where((player) => !_startingNumbers.contains(player.number))
        .toList();

    return Container(
      key: const ValueKey('match-roster-editor'),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: KayaColors.blueSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.groups_2_outlined,
                  color: KayaColors.blue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TEAM ROSTER & MATCH LINEUP',
                      style: TextStyle(
                        color: KayaColors.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.45,
                      ),
                    ),
                    Text(
                      widget.currentSetHasEvents
                          ? 'Tap a position to assign or swap players. This updates the current court and next set.'
                          : 'Tap a position to assign or swap players. Changes apply to the court now.',
                      style: const TextStyle(
                        color: KayaColors.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('add-roster-player'),
                onPressed: _addPlayer,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('ADD PLAYER'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: KayaColors.blue,
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.35,
                  ),
                  side: BorderSide(
                    color: KayaColors.blue.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              key: const ValueKey('roster-validation-error'),
              style: const TextStyle(
                color: KayaColors.red,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _StartingSixCourt(
            startingNumbers: _startingNumbers,
            roster: _roster,
            onPositionTap: _choosePlayerForPosition,
          ),
          const SizedBox(height: 10),
          _RosterList(
            title: 'BENCH / RESERVES',
            countLabel: '${bench.length}',
            players: bench,
            onAssignToPosition: _choosePositionForPlayer,
            onRemovePlayer: _removePlayer,
          ),
        ],
      ),
    );
  }
}

class _StartingSixCourt extends StatelessWidget {
  const _StartingSixCourt({
    required this.startingNumbers,
    required this.roster,
    required this.onPositionTap,
  });

  final List<int> startingNumbers;
  final List<CourtPlayer> roster;
  final ValueChanged<int> onPositionTap;

  @override
  Widget build(BuildContext context) {
    final playerByNumber = {for (final player in roster) player.number: player};
    const positionPoints = <int, Offset>{
      1: Offset(0.82, 0.74),
      2: Offset(0.82, 0.31),
      3: Offset(0.50, 0.31),
      4: Offset(0.18, 0.31),
      5: Offset(0.18, 0.74),
      6: Offset(0.50, 0.74),
    };

    return Container(
      key: const ValueKey('starting-six-court'),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(5, 1, 5, 7),
            child: Text(
              'STARTING SIX · TAP A SLOT TO CHANGE OR REORDER',
              style: TextStyle(
                color: KayaColors.muted,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.45,
              ),
            ),
          ),
          AspectRatio(
            aspectRatio: 2.25,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slotWidth = math.min(
                  126.0,
                  math.max(76.0, constraints.maxWidth * 0.28),
                );
                final slotHeight = math.min(
                  48.0,
                  math.max(40.0, constraints.maxHeight * 0.31),
                );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _StartingCourtPainter()),
                    ),
                    for (var index = 0; index < 6; index++)
                      Positioned(
                        left:
                            positionPoints[index + 1]!.dx *
                                constraints.maxWidth -
                            slotWidth / 2,
                        top:
                            positionPoints[index + 1]!.dy *
                                constraints.maxHeight -
                            slotHeight / 2,
                        width: slotWidth,
                        height: slotHeight,
                        child: Material(
                          color: KayaColors.surface,
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                            key: ValueKey('starting-position-${index + 1}'),
                            onTap: () => onPositionTap(index),
                            borderRadius: BorderRadius.circular(11),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: KayaColors.blue.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'POSITION ${index + 1}',
                                    style: const TextStyle(
                                      color: KayaColors.blue,
                                      fontSize: 7,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '#${playerByNumber[startingNumbers[index]]!.number}  ${playerByNumber[startingNumbers[index]]!.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: KayaColors.ink,
                                      fontSize: 8,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StartingCourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final court = RRect.fromRectAndRadius(
      Rect.fromLTWH(3, 5, size.width - 6, size.height - 10),
      const Radius.circular(12),
    );
    canvas.drawRRect(court, Paint()..color = KayaColors.courtWoodLight);
    final lines = Paint()
      ..color = KayaColors.courtLine.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(court, lines);
    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.5),
      Offset(size.width * 0.94, size.height * 0.5),
      lines,
    );
    final net = Paint()
      ..color = KayaColors.ink.withValues(alpha: 0.72)
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.12),
      Offset(size.width * 0.94, size.height * 0.12),
      net,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RosterList extends StatelessWidget {
  const _RosterList({
    required this.title,
    required this.countLabel,
    required this.players,
    required this.onAssignToPosition,
    required this.onRemovePlayer,
  });

  final String title;
  final String countLabel;
  final List<CourtPlayer> players;
  final ValueChanged<CourtPlayer> onAssignToPosition;
  final ValueChanged<int> onRemovePlayer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 2, 5, 7),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: KayaColors.muted,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Text(
                  countLabel,
                  style: const TextStyle(
                    color: KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (players.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'No bench players. Add a reserve or move a starter here.',
                style: TextStyle(color: KayaColors.muted, fontSize: 10),
              ),
            )
          else
            for (final player in players) ...[
              _RosterPlayerCard(
                player: player,
                onAssign: () => onAssignToPosition(player),
                onRemove: () => onRemovePlayer(player.number),
              ),
              const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }
}

class _RosterPlayerCard extends StatelessWidget {
  const _RosterPlayerCard({
    required this.player,
    required this.onAssign,
    required this.onRemove,
  });

  final CourtPlayer player;
  final VoidCallback onAssign;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('roster-player-${player.number}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KayaColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: KayaColors.canvas,
              shape: BoxShape.circle,
            ),
            child: Text(
              '#${player.number}',
              style: const TextStyle(
                color: KayaColors.ink,
                fontSize: 9,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: KayaColors.ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  player.role.isEmpty ? 'Position not set' : player.role,
                  style: const TextStyle(
                    color: KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            key: ValueKey('roster-assign-position-${player.number}'),
            onPressed: onAssign,
            style: TextButton.styleFrom(
              foregroundColor: KayaColors.blue,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              minimumSize: const Size(56, 30),
            ),
            icon: const Icon(Icons.swap_vert_rounded, size: 12),
            label: const Text(
              'COURT',
              style: TextStyle(fontSize: 7, fontWeight: FontWeight.w900),
            ),
          ),
          IconButton(
            key: ValueKey('roster-remove-${player.number}'),
            tooltip: 'Remove ${player.name} from this match roster',
            visualDensity: VisualDensity.compact,
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 16),
          ),
        ],
      ),
    );
  }
}

class _PlayerChoiceDialog extends StatelessWidget {
  const _PlayerChoiceDialog({
    required this.title,
    required this.players,
    required this.selectedNumber,
  });

  final String title;
  final List<CourtPlayer> players;
  final int selectedNumber;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Text(title),
      children: [
        for (final player in players)
          SimpleDialogOption(
            key: ValueKey('choose-player-${player.number}'),
            onPressed: () => Navigator.pop(context, player.number),
            child: Row(
              children: [
                Expanded(child: Text('#${player.number}  ${player.name}')),
                if (player.number == selectedNumber)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: KayaColors.blue,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PositionChoiceDialog extends StatelessWidget {
  const _PositionChoiceDialog({
    required this.player,
    required this.startingNumbers,
  });

  final CourtPlayer player;
  final List<int> startingNumbers;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: Text('Place ${player.name} on court'),
      children: [
        for (var index = 0; index < startingNumbers.length; index++)
          SimpleDialogOption(
            key: ValueKey('choose-position-${index + 1}'),
            onPressed: () => Navigator.pop(context, index),
            child: Text(
              'Position ${index + 1} · replaces #${startingNumbers[index]}',
            ),
          ),
      ],
    );
  }
}

Future<CourtPlayer?> showAddPlayerDialog(BuildContext context) {
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<CourtPlayer>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Add player to roster',
    barrierColor: KayaColors.ink.withValues(alpha: 0.42),
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240),
    pageBuilder: (context, animation, secondaryAnimation) =>
        const _AddPlayerDialog(),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AddPlayerDialog extends StatefulWidget {
  const _AddPlayerDialog();

  @override
  State<_AddPlayerDialog> createState() => _AddPlayerDialogState();
}

class _AddPlayerDialogState extends State<_AddPlayerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _nameController = TextEditingController();
  final _positionController = TextEditingController();

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CourtPlayer(
        number: int.parse(_numberController.text.trim()),
        name: _nameController.text.trim(),
        role: _positionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const ValueKey('add-player-dialog'),
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ADD PLAYER',
                  style: TextStyle(
                    color: KayaColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.65,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Add a player to this match roster.',
                  style: TextStyle(color: KayaColors.muted, fontSize: 10),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('new-player-number'),
                  controller: _numberController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jersey number',
                    prefixIcon: Icon(Icons.tag_rounded),
                  ),
                  validator: (value) {
                    final number = int.tryParse(value?.trim() ?? '');
                    if (number == null || number < 0 || number > 99) {
                      return 'Enter a number from 0 to 99.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 11),
                TextFormField(
                  key: const ValueKey('new-player-name'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Player name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a player name.'
                      : null,
                ),
                const SizedBox(height: 11),
                TextFormField(
                  key: const ValueKey('new-player-position'),
                  controller: _positionController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Position / role (optional)',
                    hintText: 'S, OH, MB, OPP…',
                    prefixIcon: Icon(Icons.sports_volleyball_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('CANCEL'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      key: const ValueKey('save-new-player'),
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('ADD PLAYER'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
