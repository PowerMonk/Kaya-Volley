import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/kaya_theme.dart';
import 'models/live_match.dart';
import 'models/match_settings.dart';
import 'match_heatmap_screen.dart';
import 'match_stats_screen.dart';
import 'match_settings_screen.dart';
import 'widgets/court_panel.dart';
import 'widgets/quick_event_panel.dart';
import 'widgets/set_outcome_panel.dart';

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
  int _rivalRotation = 1;
  int _rallyCounter = 22;
  int? _activeRallyNumber;
  CourtEnd _kayaEnd = CourtEnd.left;
  MatchSettings _settings = const MatchSettings();
  MatchTeam _firstServeTeamInSet = MatchTeam.kaya;
  bool _decidingSetEndsChanged = false;
  MatchTeam? _completedSetWinner;
  MatchTeam? _matchWinner;
  List<CompletedSetResult> _completedSets = [];
  bool _fullCourtMode = false;
  PendingCourtMarker? _pendingMarker;
  int _markerSequence = 0;
  int? _selectedPlayerNumber;
  bool _kayaServing = true;
  List<CourtPlayer> _playersAtPositions = List.of(mockStartingLineup);
  List<MatchEvent> _events = [
    MatchEvent(
      type: MatchEventType.kill,
      rallyNumber: 22,
      setNumber: 2,
      kayaRotationAtStart: 1,
      rivalRotationAtStart: 1,
      servingTeamAtStart: MatchTeam.kaya,
      serverNumberAtStart: 1,
      actorTeam: MatchTeam.kaya,
      pointWinner: MatchTeam.kaya,
      recordedAt: DateTime(2026, 5, 14, 18, 31),
      playerNumber: 4,
      courtLocation: const CourtLocation(
        team: MatchTeam.rival,
        position: Offset(0.82, 0.24),
        teamEndAtCapture: CourtEnd.right,
      ),
    ),
    MatchEvent(
      type: MatchEventType.pass,
      rallyNumber: 21,
      setNumber: 2,
      kayaRotationAtStart: 1,
      rivalRotationAtStart: 1,
      servingTeamAtStart: MatchTeam.rival,
      serverNumberAtStart: null,
      actorTeam: MatchTeam.kaya,
      pointWinner: null,
      recordedAt: DateTime(2026, 5, 14, 18, 30),
      playerNumber: 9,
    ),
    MatchEvent(
      type: MatchEventType.ace,
      rallyNumber: 20,
      setNumber: 2,
      kayaRotationAtStart: 1,
      rivalRotationAtStart: 1,
      servingTeamAtStart: MatchTeam.kaya,
      serverNumberAtStart: 1,
      actorTeam: MatchTeam.kaya,
      pointWinner: MatchTeam.kaya,
      recordedAt: DateTime(2026, 5, 14, 18, 29),
      playerNumber: 4,
      courtLocation: const CourtLocation(
        team: MatchTeam.rival,
        position: Offset(0.35, 0.72),
        teamEndAtCapture: CourtEnd.right,
      ),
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
        rivalRotation: _rivalRotation,
        rallyCounter: _rallyCounter,
        activeRallyNumber: _activeRallyNumber,
        kayaEnd: _kayaEnd,
        settings: _settings,
        firstServeTeamInSet: _firstServeTeamInSet,
        decidingSetEndsChanged: _decidingSetEndsChanged,
        completedSetWinner: _completedSetWinner,
        matchWinner: _matchWinner,
        completedSets: List.of(_completedSets),
        pendingMarker: _pendingMarker,
        selectedPlayerNumber: _selectedPlayerNumber,
        kayaServing: _kayaServing,
        playersAtPositions: List.of(_playersAtPositions),
        events: List.of(_events),
      ),
    );
  }

  void _placeCourtMarker(CourtLocation location) {
    HapticFeedback.selectionClick();
    setState(
      () => _pendingMarker = PendingCourtMarker(
        id: ++_markerSequence,
        location: location,
      ),
    );
  }

  void _selectPlayer(int number) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPlayerNumber = _selectedPlayerNumber == number ? null : number;
    });
  }

  void _recordEvent(MatchEventType type) {
    if (_completedSetWinner != null || _matchWinner != null) return;
    final hasPlayer = _selectedPlayerNumber != null;
    final isExplicitPoint = type.isExplicitPoint;
    if (_pendingMarker == null && !hasPlayer && !isExplicitPoint) return;
    HapticFeedback.selectionClick();
    setState(() {
      _saveSnapshot();
      final servingTeamAtStart = _kayaServing
          ? MatchTeam.kaya
          : MatchTeam.rival;
      final rallyNumber = _activeRallyNumber ?? ++_rallyCounter;
      final pointWinner = type.scoreFromCourtHalf && _pendingMarker != null
          ? (_pendingMarker!.location.team == MatchTeam.kaya
                ? MatchTeam.rival
                : MatchTeam.kaya)
          : type.defaultPointWinner;
      final actorTeam = _selectedPlayerNumber != null
          ? MatchTeam.kaya
          : type.defaultActorTeam;

      _events = [
        MatchEvent(
          type: type,
          rallyNumber: rallyNumber,
          setNumber: _setNumber,
          kayaRotationAtStart: _rotation,
          rivalRotationAtStart: _rivalRotation,
          servingTeamAtStart: servingTeamAtStart,
          serverNumberAtStart: servingTeamAtStart == MatchTeam.kaya
              ? _playersAtPositions.first.number
              : null,
          actorTeam: actorTeam,
          faultingTeam: type.defaultFaultingTeam,
          pointWinner: pointWinner,
          recordedAt: DateTime.now(),
          playerNumber: _selectedPlayerNumber,
          courtLocation: _pendingMarker?.location,
        ),
        ..._events,
      ];

      if (pointWinner == MatchTeam.kaya) {
        _kayaPoints++;
        if (servingTeamAtStart != MatchTeam.kaya) {
          _rotateKayaLineup();
        }
        _kayaServing = true;
        _activeRallyNumber = null;
      } else if (pointWinner == MatchTeam.rival) {
        _rivalPoints++;
        if (servingTeamAtStart != MatchTeam.rival) {
          _rivalRotation = _rivalRotation % 6 + 1;
        }
        _kayaServing = false;
        _activeRallyNumber = null;
      } else {
        _activeRallyNumber = rallyNumber;
      }
      if (pointWinner != null) {
        _applyDecidingSetEndChange();
        _evaluateSetCompletion();
      }
      _pendingMarker = null;
      _selectedPlayerNumber = null;
    });
  }

  void _rotateKayaLineup() {
    _playersAtPositions = [
      ..._playersAtPositions.skip(1),
      _playersAtPositions.first,
    ];
    _rotation = _rotation % 6 + 1;
    _rotationTurns++;
  }

  void _swapCourtEnds() {
    setState(() {
      _saveSnapshot();
      _kayaEnd = _kayaEnd.opposite;
    });
  }

  void _applyDecidingSetEndChange() {
    if (_setNumber != 5 || _decidingSetEndsChanged) return;
    if (_kayaPoints >= 8 || _rivalPoints >= 8) {
      _kayaEnd = _kayaEnd.opposite;
      _decidingSetEndsChanged = true;
    }
  }

  void _evaluateSetCompletion() {
    if (_completedSetWinner != null || _matchWinner != null) return;
    final winner = _settings.winnerForSet(
      setNumber: _setNumber,
      kayaPoints: _kayaPoints,
      rivalPoints: _rivalPoints,
    );
    if (winner == null) return;

    _completedSetWinner = winner;
    _completedSets = [
      ..._completedSets,
      CompletedSetResult(
        setNumber: _setNumber,
        kayaPoints: _kayaPoints,
        rivalPoints: _rivalPoints,
        winner: winner,
        firstServingTeam: _firstServeTeamInSet,
        kayaEnd: _kayaEnd,
      ),
    ];
    if (winner == MatchTeam.kaya) {
      _kayaSets++;
      if (_kayaSets >= 3) _matchWinner = MatchTeam.kaya;
    } else {
      _rivalSets++;
      if (_rivalSets >= 3) _matchWinner = MatchTeam.rival;
    }
  }

  void _startNextSet(MatchTeam firstServer, CourtEnd kayaEnd) {
    if (_completedSetWinner == null || _matchWinner != null) return;
    setState(() {
      _saveSnapshot();
      _setNumber++;
      _kayaPoints = 0;
      _rivalPoints = 0;
      _rotation = 1;
      _rotationTurns = 0;
      _rivalRotation = 1;
      _playersAtPositions = List.of(mockStartingLineup);
      _kayaServing = firstServer == MatchTeam.kaya;
      _firstServeTeamInSet = firstServer;
      _kayaEnd = kayaEnd;
      _decidingSetEndsChanged = false;
      _completedSetWinner = null;
      _activeRallyNumber = null;
      _pendingMarker = null;
      _selectedPlayerNumber = null;
    });
  }

  Future<void> _openSettings() async {
    final updatedSettings = await Navigator.of(context).push<MatchSettings>(
      MaterialPageRoute(
        builder: (context) => MatchSettingsScreen(initialSettings: _settings),
      ),
    );
    if (!mounted || updatedSettings == null) return;
    setState(() {
      _saveSnapshot();
      _settings = updatedSettings;
      _applyDecidingSetEndChange();
      _evaluateSetCompletion();
    });
  }

  void _undo() {
    if (_pendingMarker != null) {
      HapticFeedback.lightImpact();
      setState(() => _pendingMarker = null);
      return;
    }
    if (_selectedPlayerNumber != null) {
      HapticFeedback.lightImpact();
      setState(() => _selectedPlayerNumber = null);
      return;
    }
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
      _rivalRotation = previous.rivalRotation;
      _rallyCounter = previous.rallyCounter;
      _activeRallyNumber = previous.activeRallyNumber;
      _kayaEnd = previous.kayaEnd;
      _settings = previous.settings;
      _firstServeTeamInSet = previous.firstServeTeamInSet;
      _decidingSetEndsChanged = previous.decidingSetEndsChanged;
      _completedSetWinner = previous.completedSetWinner;
      _matchWinner = previous.matchWinner;
      _completedSets = List.of(previous.completedSets);
      _pendingMarker = previous.pendingMarker;
      _selectedPlayerNumber = previous.selectedPlayerNumber;
      _kayaServing = previous.kayaServing;
      _playersAtPositions = List.of(previous.playersAtPositions);
      _events = List.of(previous.events);
    });
  }

  Future<void> _openStats() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MatchStatsScreen(
          kayaPoints: _kayaPoints,
          rivalPoints: _rivalPoints,
          kayaSets: _kayaSets,
          rivalSets: _rivalSets,
          setNumber: _setNumber,
        ),
      ),
    );
  }

  Future<void> _openHeatmap() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MatchHeatmapScreen(
          kayaPoints: _kayaPoints,
          rivalPoints: _rivalPoints,
          kayaSets: _kayaSets,
          rivalSets: _rivalSets,
          setNumber: _setNumber,
          events: _events,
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
            final courtFirst = constraints.maxWidth <= 1180;
            final phone = MediaQuery.sizeOf(context).shortestSide < 600;
            final showCourtLayoutToggle = constraints.maxWidth <= 1180;
            final compact = phone || constraints.maxWidth <= 1180;
            return Column(
              children: [
                _MatchHeader(
                  compact: compact,
                  kayaPoints: _kayaPoints,
                  rivalPoints: _rivalPoints,
                  kayaSets: _kayaSets,
                  rivalSets: _rivalSets,
                  setNumber: _setNumber,
                  canUndo:
                      _undoStack.isNotEmpty ||
                      _pendingMarker != null ||
                      _selectedPlayerNumber != null,
                  onUndo: _undo,
                  onStats: _openStats,
                  onHeatmap: _openHeatmap,
                  onSettings: _openSettings,
                  showCourtLayoutToggle: showCourtLayoutToggle,
                  fullCourtMode: _fullCourtMode,
                  onToggleCourtLayout: () =>
                      setState(() => _fullCourtMode = !_fullCourtMode),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 12 : 20,
                      0,
                      compact ? 12 : 20,
                      compact ? 12 : 18,
                    ),
                    child: _matchWinner != null || _completedSetWinner != null
                        ? SetOutcomePanel(
                            setNumber: _setNumber,
                            kayaPoints: _kayaPoints,
                            rivalPoints: _rivalPoints,
                            kayaSets: _kayaSets,
                            rivalSets: _rivalSets,
                            setWinner: _completedSetWinner ?? _matchWinner!,
                            matchWinner: _matchWinner,
                            nextSetFirstServer: _firstServeTeamInSet.opposite,
                            nextSetKayaEnd: _kayaEnd.opposite,
                            onStartNextSet: _startNextSet,
                          )
                        : showCourtLayoutToggle && _fullCourtMode
                        ? SingleChildScrollView(
                            key: const ValueKey('phone-full-court-scroll'),
                            child: Column(
                              children: [
                                SizedBox(
                                  height:
                                      constraints.maxHeight -
                                      (compact ? 62 : 76) -
                                      (compact ? 12 : 18),
                                  child: CourtPanel(
                                    playersAtPositions: _playersAtPositions,
                                    rotation: _rotation,
                                    rotationTurns: _rotationTurns,
                                    kayaServing: _kayaServing,
                                    kayaEnd: _kayaEnd,
                                    pendingMarker: _pendingMarker,
                                    selectedPlayerNumber: _selectedPlayerNumber,
                                    compact: false,
                                    onSwapEnds: _swapCourtEnds,
                                    onCourtTap: _placeCourtMarker,
                                    onPlayerSelected: _selectPlayer,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 170,
                                  child: QuickEventPanel(
                                    layout: EventPadLayout.fullCourtBar,
                                    lastEvent: _lastEvent,
                                    pendingPlay: _pendingMarker != null,
                                    selectedPlayerName: playerNameForNumber(
                                      _selectedPlayerNumber,
                                    ),
                                    onEventSelected: _recordEvent,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : phone
                        ? Row(
                            key: const ValueKey('phone-court-layout'),
                            children: [
                              Expanded(
                                flex: 5,
                                child: CourtPanel(
                                  playersAtPositions: _playersAtPositions,
                                  rotation: _rotation,
                                  rotationTurns: _rotationTurns,
                                  kayaServing: _kayaServing,
                                  kayaEnd: _kayaEnd,
                                  pendingMarker: _pendingMarker,
                                  selectedPlayerNumber: _selectedPlayerNumber,
                                  compact: true,
                                  onSwapEnds: _swapCourtEnds,
                                  onCourtTap: _placeCourtMarker,
                                  onPlayerSelected: _selectPlayer,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 1,
                                child: QuickEventPanel(
                                  layout: EventPadLayout.phoneRail,
                                  lastEvent: _lastEvent,
                                  pendingPlay: _pendingMarker != null,
                                  selectedPlayerName: playerNameForNumber(
                                    _selectedPlayerNumber,
                                  ),
                                  onEventSelected: _recordEvent,
                                ),
                              ),
                            ],
                          )
                        : courtFirst
                        ? Column(
                            key: const ValueKey('tablet-court-layout'),
                            children: [
                              Expanded(
                                flex: 13,
                                child: CourtPanel(
                                  playersAtPositions: _playersAtPositions,
                                  rotation: _rotation,
                                  rotationTurns: _rotationTurns,
                                  kayaServing: _kayaServing,
                                  kayaEnd: _kayaEnd,
                                  pendingMarker: _pendingMarker,
                                  selectedPlayerNumber: _selectedPlayerNumber,
                                  compact: true,
                                  onSwapEnds: _swapCourtEnds,
                                  onCourtTap: _placeCourtMarker,
                                  onPlayerSelected: _selectPlayer,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                flex: 7,
                                child: QuickEventPanel(
                                  layout: EventPadLayout.bottomBar,
                                  lastEvent: _lastEvent,
                                  pendingPlay: _pendingMarker != null,
                                  selectedPlayerName: playerNameForNumber(
                                    _selectedPlayerNumber,
                                  ),
                                  onEventSelected: _recordEvent,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                flex: 11,
                                child: CourtPanel(
                                  playersAtPositions: _playersAtPositions,
                                  rotation: _rotation,
                                  rotationTurns: _rotationTurns,
                                  kayaServing: _kayaServing,
                                  kayaEnd: _kayaEnd,
                                  pendingMarker: _pendingMarker,
                                  selectedPlayerNumber: _selectedPlayerNumber,
                                  compact: false,
                                  onSwapEnds: _swapCourtEnds,
                                  onCourtTap: _placeCourtMarker,
                                  onPlayerSelected: _selectPlayer,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 9,
                                child: QuickEventPanel(
                                  layout: EventPadLayout.sidePanel,
                                  lastEvent: _lastEvent,
                                  pendingPlay: _pendingMarker != null,
                                  selectedPlayerName: playerNameForNumber(
                                    _selectedPlayerNumber,
                                  ),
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
    required this.onStats,
    required this.onHeatmap,
    required this.onSettings,
    required this.showCourtLayoutToggle,
    required this.fullCourtMode,
    required this.onToggleCourtLayout,
  });

  final bool compact;
  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onStats;
  final VoidCallback onHeatmap;
  final VoidCallback onSettings;
  final bool showCourtLayoutToggle;
  final bool fullCourtMode;
  final VoidCallback onToggleCourtLayout;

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
                    compact: compact,
                    onPressed: canUndo ? onUndo : null,
                  ),
                  if (showCourtLayoutToggle) ...[
                    SizedBox(width: compact ? 0 : 7),
                    _CourtLayoutToggle(
                      fullCourtMode: fullCourtMode,
                      compact: compact,
                      onPressed: onToggleCourtLayout,
                    ),
                  ],
                  SizedBox(width: compact ? 0 : 7),
                  _StatsButton(compact: compact, onPressed: onStats),
                  SizedBox(width: compact ? 0 : 7),
                  _HeatmapButton(compact: compact, onPressed: onHeatmap),
                  SizedBox(width: compact ? 0 : 7),
                  _SettingsButton(compact: compact, onPressed: onSettings),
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
                text: TextSpan(
                  style: TextStyle(
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.1,
                  ),
                  children: const [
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
    final scoreSize = compact ? 24.0 : 32.0;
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
              key: const ValueKey('current-set-number'),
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
    required this.compact,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool compact;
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
            width: compact ? 34 : 40,
            height: compact ? 36 : 40,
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

class _StatsButton extends StatelessWidget {
  const _StatsButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KayaColors.blue,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('open-stats'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 14,
            vertical: compact ? 9 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.insights_rounded, color: Colors.white, size: 17),
              if (!compact) ...[
                const SizedBox(width: 7),
                const Text(
                  'STATS',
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

class _HeatmapButton extends StatelessWidget {
  const _HeatmapButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Open point heatmap',
      child: Material(
        color: KayaColors.ink,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('open-heatmap'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 6 : 12,
              vertical: compact ? 9 : 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.grid_4x4_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  const Text(
                    'HEATMAP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CourtLayoutToggle extends StatelessWidget {
  const _CourtLayoutToggle({
    required this.fullCourtMode,
    required this.compact,
    required this.onPressed,
  });

  final bool fullCourtMode;
  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: fullCourtMode
          ? 'Show the event rail'
          : 'Show full court; scroll for event buttons',
      child: Material(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('toggle-court-layout'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: compact ? 34 : 40,
            height: compact ? 36 : 40,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 170),
              child: Icon(
                fullCourtMode
                    ? Icons.view_sidebar_outlined
                    : Icons.fullscreen_rounded,
                key: ValueKey(fullCourtMode),
                color: KayaColors.ink,
                size: 19,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KayaColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('open-settings'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 12,
            vertical: compact ? 9 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.settings_rounded,
                color: KayaColors.ink,
                size: 17,
              ),
              if (!compact) ...[
                const SizedBox(width: 5),
                const Text(
                  'SETTINGS',
                  style: TextStyle(
                    color: KayaColors.ink,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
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
    required this.rivalRotation,
    required this.rallyCounter,
    required this.activeRallyNumber,
    required this.kayaEnd,
    required this.settings,
    required this.firstServeTeamInSet,
    required this.decidingSetEndsChanged,
    required this.completedSetWinner,
    required this.matchWinner,
    required this.completedSets,
    required this.pendingMarker,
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
  final int rivalRotation;
  final int rallyCounter;
  final int? activeRallyNumber;
  final CourtEnd kayaEnd;
  final MatchSettings settings;
  final MatchTeam firstServeTeamInSet;
  final bool decidingSetEndsChanged;
  final MatchTeam? completedSetWinner;
  final MatchTeam? matchWinner;
  final List<CompletedSetResult> completedSets;
  final PendingCourtMarker? pendingMarker;
  final int? selectedPlayerNumber;
  final bool kayaServing;
  final List<CourtPlayer> playersAtPositions;
  final List<MatchEvent> events;
}
