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
          LayoutBuilder(
            builder: (context, constraints) {
              final lineupCourt = _StartingSixCourt(
                startingNumbers: _startingNumbers,
                roster: _roster,
                onPositionTap: _choosePlayerForPosition,
              );
              final benchPanel = _RosterList(
                title: 'BENCH / RESERVES',
                countLabel: '${bench.length}',
                players: bench,
                onAssignToPosition: _choosePositionForPlayer,
                onRemovePlayer: _removePlayer,
              );
              if (constraints.maxWidth >= 820) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: lineupCourt),
                    const SizedBox(width: 12),
                    Expanded(flex: 5, child: benchPanel),
                  ],
                );
              }
              return Column(
                children: [lineupCourt, const SizedBox(height: 10), benchPanel],
              );
            },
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
      1: Offset(0.28, 0.78),
      2: Offset(0.70, 0.78),
      3: Offset(0.70, 0.50),
      4: Offset(0.70, 0.22),
      5: Offset(0.28, 0.22),
      6: Offset(0.28, 0.50),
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
            aspectRatio: 1.02,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final markerDiameter = math.min(
                  88.0,
                  math.min(
                    constraints.maxWidth * 0.22,
                    constraints.maxHeight * 0.18,
                  ),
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
                            markerDiameter / 2,
                        top:
                            positionPoints[index + 1]!.dy *
                                constraints.maxHeight -
                            markerDiameter / 2,
                        width: markerDiameter,
                        height: markerDiameter,
                        child: Material(
                          color: KayaColors.surface,
                          shape: const CircleBorder(),
                          elevation: 5,
                          shadowColor: KayaColors.ink.withValues(alpha: 0.24),
                          child: InkWell(
                            key: ValueKey('starting-position-${index + 1}'),
                            onTap: () => onPositionTap(index),
                            customBorder: const CircleBorder(),
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: KayaColors.line.withValues(alpha: 0.7),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'POSITION ${index + 1}',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: KayaColors.blue,
                                      fontSize: 7,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '#${playerByNumber[startingNumbers[index]]!.number} ${playerByNumber[startingNumbers[index]]!.name}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: KayaColors.ink,
                                      fontSize: 8,
                                      height: 1.1,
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
    final courtBounds = Rect.fromLTRB(
      size.width * 0.045,
      size.height * 0.055,
      size.width * 0.91,
      size.height * 0.945,
    );
    final court = RRect.fromRectAndRadius(
      courtBounds,
      const Radius.circular(12),
    );
    canvas.drawRRect(
      court,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            KayaColors.courtWoodLight,
            KayaColors.courtWood,
            KayaColors.courtWoodDark,
          ],
        ).createShader(courtBounds),
    );
    final lines = Paint()
      ..color = Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(court, lines);
    canvas.drawLine(
      Offset(courtBounds.center.dx, courtBounds.top),
      Offset(courtBounds.center.dx, courtBounds.bottom),
      lines,
    );

    final netWidth = (size.width * 0.026).clamp(10.0, 17.0).toDouble();
    final netBounds = Rect.fromCenter(
      center: Offset(size.width * 0.925, courtBounds.center.dy),
      width: netWidth,
      height: courtBounds.height,
    );
    final net = RRect.fromRectAndRadius(
      netBounds,
      Radius.circular(netWidth / 2),
    );
    canvas.drawRRect(net, Paint()..color = KayaColors.ink);

    final mesh = Paint()
      ..color = Colors.white.withValues(alpha: 0.82)
      ..strokeWidth = 0.8;
    for (var y = netBounds.top + 6; y < netBounds.bottom - 3; y += 8) {
      canvas.drawLine(
        Offset(netBounds.left + 2, y),
        Offset(netBounds.right - 2, y),
        mesh,
      );
    }
    for (
      var x = netBounds.left + netWidth / 3;
      x < netBounds.right;
      x += netWidth / 3
    ) {
      canvas.drawLine(
        Offset(x, netBounds.top + 2),
        Offset(x, netBounds.bottom - 2),
        mesh,
      );
    }

    final post = Paint()..color = KayaColors.ink;
    canvas.drawCircle(Offset(netBounds.center.dx, netBounds.top), 5, post);
    canvas.drawCircle(Offset(netBounds.center.dx, netBounds.bottom), 5, post);

    final netLabel = TextPainter(
      text: const TextSpan(
        text: 'NET',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(netBounds.center.dx, netBounds.center.dy);
    canvas.rotate(math.pi / 2);
    netLabel.paint(canvas, Offset(-netLabel.width / 2, -netLabel.height / 2));
    canvas.restore();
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
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 540
                    ? 3
                    : constraints.maxWidth >= 360
                    ? 2
                    : 1;
                final itemWidth =
                    (constraints.maxWidth - (columns - 1) * 6) / columns;
                return Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final player in players)
                      SizedBox(
                        width: itemWidth,
                        child: _RosterPlayerCard(
                          player: player,
                          onAssign: () => onAssignToPosition(player),
                          onRemove: () => onRemovePlayer(player.number),
                        ),
                      ),
                  ],
                );
              },
            ),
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
    return Material(
      color: KayaColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('roster-assign-position-${player.number}'),
        onTap: onAssign,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: KayaColors.line),
          ),
          child: Row(
            children: [
              Text(
                '#${player.number}',
                style: const TextStyle(
                  color: KayaColors.muted,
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
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.swap_vert_rounded,
                color: KayaColors.blue,
                size: 16,
              ),
              IconButton(
                key: ValueKey('roster-remove-${player.number}'),
                tooltip: 'Remove ${player.name} from this match roster',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 28,
                  height: 28,
                ),
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 15),
              ),
            ],
          ),
        ),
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
