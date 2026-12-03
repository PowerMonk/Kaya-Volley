import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/kaya_theme.dart';
import 'models/live_match.dart';
import 'widgets/court_panel.dart';
import 'widgets/insights_sheet.dart';
import 'widgets/quick_event_panel.dart';

class LiveMatchScreen extends StatefulWidget {
  const LiveMatchScreen({super.key});

  @override
  State<LiveMatchScreen> createState() => _LiveMatchScreenState();
}

class _LiveMatchScreenState extends State<LiveMatchScreen> {
  int _kayaPoints = 12;
  int _rivalPoints = 10;
  int _kayaSets = 1;
  int _rivalSets = 0;
  int _setNumber = 2;
  int _rotation = 1;
  int _rotationTurns = 0;
  int? _selectedPlayerNumber;
  bool _kayaServing = true;
  List<CourtPlayer> _playersAtPositions = List.of(mockStartingLineup);
  List<MatchEvent> _events = [
    MatchEvent(
      type: MatchEventType.kill,
      recordedAt: DateTime(2026, 5, 14, 18, 31),
      playerNumber: 4,
    ),
    MatchEvent(
      type: MatchEventType.pass,
      recordedAt: DateTime(2026, 5, 14, 18, 30),
      playerNumber: 9,
    ),
    MatchEvent(
      type: MatchEventType.ace,
      recordedAt: DateTime(2026, 5, 14, 18, 29),
      playerNumber: 4,
    ),
  ];
  final List<_MatchSnapshot> _undoStack = [];

  MatchEvent? get _lastEvent => _events.isEmpty ? null : _events.first;

  void _saveSnapshot() {
    _undoStack.add(
      _MatchSnapshot(
        kayaPoints: _kayaPoints,
        rivalPoints: _rivalPoints,
        kayaSets: _kayaSets,
        rivalSets: _rivalSets,
        setNumber: _setNumber,
        rotation: _rotation,
        rotationTurns: _rotationTurns,
        selectedPlayerNumber: _selectedPlayerNumber,
        kayaServing: _kayaServing,
        playersAtPositions: List.of(_playersAtPositions),
        events: List.of(_events),
      ),
    );
  }

  void _recordEvent(MatchEventType type) {
    HapticFeedback.selectionClick();
    setState(() {
      _saveSnapshot();

      if (type.awardsKayaPoint) {
        _kayaPoints++;
        _kayaServing = true;
      } else if (type.awardsRivalPoint) {
        _rivalPoints++;
        _kayaServing = false;
      }

      _events = [
        MatchEvent(
          type: type,
          recordedAt: DateTime.now(),
          playerNumber: _selectedPlayerNumber,
        ),
        ..._events,
      ].take(4).toList();
      _selectedPlayerNumber = null;
    });
  }

  void _rotateLineup() {
    HapticFeedback.mediumImpact();
    setState(() {
      _saveSnapshot();
      _playersAtPositions = [
        ..._playersAtPositions.skip(1),
        _playersAtPositions.first,
      ];
      _rotation = _rotation == 6 ? 1 : _rotation + 1;
      _rotationTurns++;
      _kayaServing = true;
      _selectedPlayerNumber = null;
    });
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      final previous = _undoStack.removeLast();
      _kayaPoints = previous.kayaPoints;
      _rivalPoints = previous.rivalPoints;
      _kayaSets = previous.kayaSets;
      _rivalSets = previous.rivalSets;
      _setNumber = previous.setNumber;
      _rotation = previous.rotation;
      _rotationTurns = previous.rotationTurns;
      _selectedPlayerNumber = previous.selectedPlayerNumber;
      _kayaServing = previous.kayaServing;
      _playersAtPositions = List.of(previous.playersAtPositions);
      _events = List.of(previous.events);
    });
  }

  Future<void> _openInsights() async {
    final size = MediaQuery.sizeOf(context);
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: KayaColors.ink.withValues(alpha: 0.30),
      builder: (context) => FractionallySizedBox(
        heightFactor: size.height < 500 ? 0.97 : 0.88,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: const InsightsSheet(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 900;
            return Column(
              children: [
                _MatchHeader(
                  compact: compact,
                  kayaPoints: _kayaPoints,
                  rivalPoints: _rivalPoints,
                  kayaSets: _kayaSets,
                  rivalSets: _rivalSets,
                  setNumber: _setNumber,
                  canUndo: _undoStack.isNotEmpty,
                  onUndo: _undo,
                  onInsights: _openInsights,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 12 : 20,
                      0,
                      compact ? 12 : 20,
                      compact ? 12 : 18,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: compact ? 1 : 11,
                          child: CourtPanel(
                            playersAtPositions: _playersAtPositions,
                            rotation: _rotation,
                            rotationTurns: _rotationTurns,
                            kayaServing: _kayaServing,
                            selectedPlayerNumber: _selectedPlayerNumber,
                            onRotate: _rotateLineup,
                            onPlayerSelected: (number) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedPlayerNumber =
                                    _selectedPlayerNumber == number
                                    ? null
                                    : number;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: compact ? 10 : 14),
                        Expanded(
                          flex: compact ? 1 : 9,
                          child: QuickEventPanel(
                            lastEvent: _lastEvent,
                            onEventSelected: _recordEvent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MatchHeader extends StatelessWidget {
  const _MatchHeader({
    required this.compact,
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.canUndo,
    required this.onUndo,
    required this.onInsights,
  });

  final bool compact;
  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onInsights;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 62 : 76,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 22),
        child: Row(
          children: [
            Expanded(
              flex: compact ? 3 : 4,
              child: _KayaBrand(compact: compact),
            ),
            Expanded(
              flex: compact ? 6 : 5,
              child: Center(
                child: _ScoreBoard(
                  kayaPoints: kayaPoints,
                  rivalPoints: rivalPoints,
                  kayaSets: kayaSets,
                  rivalSets: rivalSets,
                  setNumber: setNumber,
                  compact: compact,
                ),
              ),
            ),
            Expanded(
              flex: compact ? 3 : 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _HeaderIconButton(
                    icon: Icons.undo_rounded,
                    tooltip: 'Undo last action',
                    onPressed: canUndo ? onUndo : null,
                  ),
                  const SizedBox(width: 7),
                  _InsightsButton(compact: compact, onPressed: onInsights),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KayaBrand extends StatelessWidget {
  const _KayaBrand({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: compact ? 32 : 38,
          height: compact ? 32 : 38,
          decoration: BoxDecoration(
            color: const Color(0xFFFFECE4),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.sports_volleyball_rounded,
            color: KayaColors.orange,
            size: 22,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                maxLines: 1,
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.1,
                  ),
                  children: [
                    TextSpan(
                      text: 'KAYA ',
                      style: TextStyle(color: KayaColors.ink),
                    ),
                    TextSpan(
                      text: 'VOLLEY',
                      style: TextStyle(color: KayaColors.blue),
                    ),
                  ],
                ),
              ),
              if (!compact)
                const Text(
                  'MATCH CONTROL',
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.15,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.compact,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scoreSize = compact ? 27.0 : 32.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TeamScore(
          name: 'KAYA',
          sets: kayaSets,
          points: kayaPoints,
          scoreSize: scoreSize,
          alignEnd: true,
        ),
        SizedBox(width: compact ? 8 : 13),
        _ScoreDigit(
          score: kayaPoints,
          fontSize: scoreSize,
          key: const ValueKey('kaya-score'),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
          child: Container(
            width: 1,
            height: compact ? 32 : 40,
            color: KayaColors.line,
            child: const SizedBox.shrink(),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SET',
              style: TextStyle(
                color: KayaColors.muted,
                fontSize: compact ? 8 : 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            Text(
              '$setNumber',
              style: TextStyle(
                color: KayaColors.ink,
                fontSize: compact ? 12 : 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
          child: Container(
            width: 1,
            height: compact ? 32 : 40,
            color: KayaColors.line,
            child: const SizedBox.shrink(),
          ),
        ),
        _ScoreDigit(
          score: rivalPoints,
          fontSize: scoreSize,
          key: const ValueKey('rival-score'),
        ),
        SizedBox(width: compact ? 8 : 13),
        _TeamScore(
          name: 'RIVAL',
          sets: rivalSets,
          points: rivalPoints,
          scoreSize: scoreSize,
          alignEnd: false,
        ),
      ],
    );
  }
}

class _TeamScore extends StatelessWidget {
  const _TeamScore({
    required this.name,
    required this.sets,
    required this.points,
    required this.scoreSize,
    required this.alignEnd,
  });

  final String name;
  final int sets;
  final int points;
  final double scoreSize;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            color: KayaColors.ink,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
        Text(
          '$sets ${sets == 1 ? 'set' : 'sets'}',
          style: const TextStyle(
            color: KayaColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ScoreDigit extends StatelessWidget {
  const _ScoreDigit({required this.score, required this.fontSize, super.key});

  final int score;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.22),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        '$score',
        key: ValueKey(score),
        style: TextStyle(
          color: KayaColors.ink,
          fontSize: fontSize,
          height: 1,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.5,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 19,
              color: onPressed == null ? KayaColors.muted : KayaColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightsButton extends StatelessWidget {
  const _InsightsButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KayaColors.blue,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('open-insights'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.insights_rounded, color: Colors.white, size: 17),
              if (!compact) ...[
                const SizedBox(width: 7),
                const Text(
                  'INSIGHTS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.55,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchSnapshot {
  const _MatchSnapshot({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.rotation,
    required this.rotationTurns,
    required this.selectedPlayerNumber,
    required this.kayaServing,
    required this.playersAtPositions,
    required this.events,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final int rotation;
  final int rotationTurns;
  final int? selectedPlayerNumber;
  final bool kayaServing;
  final List<CourtPlayer> playersAtPositions;
  final List<MatchEvent> events;
}
