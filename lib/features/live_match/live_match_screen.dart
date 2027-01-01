import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/kaya_theme.dart';
import 'application/match_engine.dart';
import 'data/match_repository.dart';
import 'domain/live_match.dart';
import 'domain/match_state.dart';
import 'models/match_settings.dart';
import 'match_heatmap_screen.dart';
import 'match_history_screen.dart';
import 'match_stats_screen.dart';
import 'match_settings_screen.dart';
import 'widgets/change_player_dialog.dart';
import 'widgets/court_panel.dart';
import 'widgets/new_match_dialog.dart';
import 'widgets/quick_event_panel.dart';
import 'widgets/set_outcome_panel.dart';
import 'widgets/timeout_countdown_overlay.dart';

class LiveMatchScreen extends StatefulWidget {
  const LiveMatchScreen({required this.repository, super.key});

  final MatchRepository repository;

  @override
  State<LiveMatchScreen> createState() => _LiveMatchScreenState();
}

class _LiveMatchScreenState extends State<LiveMatchScreen> {
  late final MatchEngine _engine;
  late final MatchRepository _repository;
  int? _matchId;
  String _opponentTeamName = 'Rival';
  Future<void> _pendingSave = Future<void>.value();
  bool _isReady = false;
  String? _persistenceError;
  bool _fullCourtMode = false;
  bool _showMatchWonPanel = true;
  bool _showTimeoutOverlay = false;
  Timer? _timeoutTicker;
  Timer? _inactiveToastResetTimer;
  int _inactiveActionToastsShown = 0;
  MatchState get _state => _engine.state;
  int get _kayaPoints => _state.kayaPoints;
  int get _rivalPoints => _state.rivalPoints;
  int get _kayaSets => _state.kayaSets;
  int get _rivalSets => _state.rivalSets;
  int get _setNumber => _state.setNumber;
  int get _rotation => _state.rotation;
  int get _rotationTurns => _state.rotationTurns;
  int get _timeoutsUsed => _state.timeoutsUsed;
  bool get _timeoutActive => _state.timeoutEndsAtMilliseconds != null;
  int get _remainingTimeoutSeconds {
    final endsAt = _state.timeoutEndsAtMilliseconds;
    if (endsAt == null) return 0;
    final milliseconds = endsAt - DateTime.now().millisecondsSinceEpoch;
    if (milliseconds <= 0) return 0;
    return (milliseconds + 999) ~/ 1000;
  }

  double get _timeoutRemainingFraction {
    final endsAt = _state.timeoutEndsAtMilliseconds;
    if (endsAt == null) return 0;
    final startedAt =
        _state.timeoutStartedAtMilliseconds ??
        endsAt - _settings.timeoutSeconds * 1000;
    final totalMilliseconds = endsAt - startedAt;
    if (totalMilliseconds <= 0) return 0;
    final remainingMilliseconds =
        endsAt - DateTime.now().millisecondsSinceEpoch;
    return (remainingMilliseconds / totalMilliseconds)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  CourtEnd get _kayaEnd => _state.kayaEnd;
  MatchSettings get _settings => _state.settings;
  MatchTeam get _firstServeTeamInSet => _state.firstServeTeamInSet;
  MatchTeam? get _completedSetWinner => _state.completedSetWinner;
  MatchTeam? get _matchWinner => _state.matchWinner;
  PendingCourtMarker? get _pendingMarker => _state.pendingMarker;
  int? get _selectedPlayerNumber => _state.selectedPlayerNumber;
  bool get _kayaServing => _state.kayaServing;
  List<CourtPlayer> get _playersAtPositions => _state.playersAtPositions;
  List<CourtPlayer> get _benchPlayers {
    final onCourtNumbers = _playersAtPositions.map((player) => player.number);
    return _state.roster
        .where((player) => !onCourtNumbers.contains(player.number))
        .toList();
  }

  List<MatchEvent> get _events => _state.events;
  MatchEvent? get _lastEvent => _state.lastEvent;
  bool get _canUndo => _engine.canUndo;

  @override
  void initState() {
    super.initState();
    _engine = MatchEngine(
      initialState: MatchState.newMatch(
        settings: const MatchSettings(),
        roster: mockStartingLineup,
        startingLineup: mockStartingLineup,
      ),
    );
    _repository = widget.repository;
    unawaited(_restoreMatch());
  }

  @override
  void dispose() {
    _timeoutTicker?.cancel();
    _inactiveToastResetTimer?.cancel();
    super.dispose();
  }

  void _showNoActiveMatchToast() {
    if (!mounted || _inactiveActionToastsShown >= 3) return;
    _inactiveActionToastsShown++;
    _inactiveToastResetTimer?.cancel();
    _inactiveToastResetTimer = Timer(const Duration(seconds: 4), () {
      _inactiveActionToastsShown = 0;
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Create a new match to use this control.'),
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _restoreMatch() async {
    try {
      final saved = await _repository.loadActive();
      if (saved != null) {
        _matchId = saved.summary.id;
        _opponentTeamName = saved.summary.opponentTeamName;
        _engine.restore(saved.snapshot);
      }
      _resumeTimeoutIfActive();
    } catch (error) {
      _persistenceError = error.toString();
    } finally {
      if (mounted) {
        setState(() => _isReady = true);
        if (_persistenceError != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Kaya could not load the saved match. Current changes may not be saved.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          });
        }
      }
    }
  }

  void _persistMatch() {
    final snapshot = _engine.snapshot();
    final matchId = _matchId;
    if (matchId == null) return;
    _pendingSave = _pendingSave
        .then((_) => _repository.saveSnapshot(matchId, snapshot))
        .catchError((Object error, StackTrace stackTrace) {
          if (!mounted) return;
          setState(() => _persistenceError = error.toString());
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Match save failed. Keep Kaya open and try again.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        });
  }

  void _placeCourtMarker(CourtLocation location) {
    if (_matchWinner != null) return;
    HapticFeedback.selectionClick();
    setState(() => _engine.placeCourtMarker(location));
    _persistMatch();
  }

  void _selectPlayer(int number) {
    if (_matchWinner != null) return;
    HapticFeedback.selectionClick();
    setState(() => _engine.togglePlayerSelection(number));
    _persistMatch();
  }

  void _recordEvent(MatchEventType type) {
    if (_matchWinner != null) return;
    HapticFeedback.selectionClick();
    var changed = false;
    setState(() => changed = _engine.recordEvent(type));
    if (changed) _persistMatch();
  }

  void _swapCourtEnds() {
    if (_matchWinner != null) return;
    setState(_engine.swapCourtEnds);
    _persistMatch();
  }

  Future<void> _changePlayer() async {
    if (_matchWinner != null) return;
    final substitution = await showDialog<CourtSubstitution>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangePlayerDialog(
        playersAtPositions: List.unmodifiable(_playersAtPositions),
        benchPlayers: List.unmodifiable(_benchPlayers),
        playerChangesUsed: _state.playerChangesUsed,
        maxPlayerChanges: _settings.maxPlayerChanges,
      ),
    );
    if (!mounted || substitution == null) return;
    HapticFeedback.selectionClick();
    var changed = false;
    setState(() {
      changed = _engine.substitutePlayer(
        playerOnCourtNumber: substitution.playerLeavingNumber,
        substituteNumber: substitution.playerEnteringNumber,
      );
    });
    if (changed) {
      _persistMatch();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The player-change limit for this set has been reached.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _requestTimeout() async {
    if (_matchWinner != null) return;
    if (_timeoutActive || _timeoutsUsed >= _settings.maxTimeoutsPerSet) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Start timeout?'),
        content: Text(
          'Start a ${_settings.timeoutSeconds}-second timeout? '
          'This will use timeout ${_timeoutsUsed + 1} of '
          '${_settings.maxTimeoutsPerSet} for this set.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cancel-timeout'),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('NO'),
          ),
          FilledButton(
            key: const ValueKey('confirm-timeout'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('YES'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    var started = false;
    setState(() {
      started = _engine.startTimeout(startedAt: DateTime.now());
      if (started) {
        _showTimeoutOverlay = true;
      }
    });
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The timeout limit for this set has been reached.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    _startTimeoutTicker();
    _persistMatch();
  }

  Future<void> _startNewMatch() async {
    await _pendingSave;
    if (!mounted) return;
    final opponentName = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => NewMatchDialog(
        settings: _settings,
        currentMatchInProgress: _matchId != null && _matchWinner == null,
      ),
    );
    if (!mounted || opponentName == null) return;

    final roster = List<CourtPlayer>.of(_state.roster);
    final startingLineup = List<CourtPlayer>.of(_state.startingLineup);
    final freshState = MatchState.newMatch(
      settings: _settings,
      roster: roster,
      startingLineup: startingLineup,
    );
    final initialSnapshot = MatchEngine(initialState: freshState).snapshot();
    final startingPositionByNumber = {
      for (var index = 0; index < startingLineup.length; index++)
        startingLineup[index].number: index + 1,
    };

    try {
      final matchId = await _repository.createMatch(
        NewMatchDraft(
          name: 'Kaya vs $opponentName',
          teams: [
            MatchTeamDraft(
              side: MatchTeam.kaya,
              name: 'Kaya',
              players: [
                for (final player in roster)
                  MatchPlayerDraft(
                    player: player,
                    startingPosition: startingPositionByNumber[player.number],
                  ),
              ],
            ),
            MatchTeamDraft(side: MatchTeam.rival, name: opponentName),
          ],
          initialSnapshot: initialSnapshot,
          createdAt: DateTime.now(),
          initialKayaSets: 0,
          initialRivalSets: 0,
          historyScope: 'full_from_zero',
          trackingStartKayaPoints: 0,
          trackingStartRivalPoints: 0,
        ),
      );
      if (!mounted) return;
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      setState(() {
        _engine.restore(initialSnapshot);
        _matchId = matchId;
        _opponentTeamName = opponentName;
        _inactiveActionToastsShown = 0;
        _showTimeoutOverlay = false;
        _showMatchWonPanel = true;
        _fullCourtMode = false;
        _persistenceError = null;
      });
    } catch (error) {
      debugPrint('Could not start new match: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not start a new match. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _cancelMatch() async {
    final matchId = _matchId;
    if (matchId == null || _matchWinner != null) return;
    await _pendingSave;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this match?'),
        content: Text(
          'The Kaya vs $_opponentTeamName match and its current score and logs will be archived in Match History. You can delete it there later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('KEEP MATCH'),
          ),
          FilledButton(
            key: const ValueKey('confirm-cancel-match'),
            style: FilledButton.styleFrom(backgroundColor: KayaColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('CANCEL & ARCHIVE'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    try {
      await _pendingSave;
      if (!mounted) return;
      await _repository.archiveMatch(matchId);
      if (!mounted) return;
      final freeBoard = MatchEngine(
        initialState: MatchState.newMatch(
          settings: _settings,
          roster: _state.roster,
          startingLineup: _state.startingLineup,
        ),
      ).snapshot();
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      setState(() {
        _engine.restore(freeBoard);
        _matchId = null;
        _opponentTeamName = 'Rival';
        _inactiveActionToastsShown = 0;
        _showTimeoutOverlay = false;
        _showMatchWonPanel = true;
        _fullCourtMode = false;
      });
    } catch (error) {
      debugPrint('Could not archive cancelled match: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not cancel this match. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _backToCourt() {
    if (!_showMatchWonPanel) return;
    setState(() => _showMatchWonPanel = false);
  }

  void _resumeTimeoutIfActive() {
    if (!_timeoutActive) return;
    final remaining = _remainingTimeoutSeconds;
    if (remaining <= 0) {
      _engine.finishTimeout();
      _persistMatch();
      return;
    }
    _showTimeoutOverlay = true;
    _startTimeoutTicker();
  }

  void _startTimeoutTicker() {
    _timeoutTicker?.cancel();
    _timeoutTicker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _refreshTimeout(),
    );
  }

  void _refreshTimeout() {
    if (!mounted) return;
    if (!_timeoutActive) {
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      return;
    }
    final remaining = _remainingTimeoutSeconds;
    if (remaining <= 0) {
      setState(() {
        _engine.finishTimeout();
        _showTimeoutOverlay = false;
      });
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      _persistMatch();
    } else if (_showTimeoutOverlay) {
      setState(() {});
    }
  }

  void _dismissTimeoutOverlay() {
    if (!_showTimeoutOverlay) return;
    setState(() => _showTimeoutOverlay = false);
  }

  void _startNextSet(MatchTeam firstServer, CourtEnd kayaEnd) {
    var changed = false;
    setState(() {
      changed = _engine.startNextSet(firstServer, kayaEnd);
      if (changed) _showTimeoutOverlay = false;
    });
    if (changed) {
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      _persistMatch();
    }
  }

  Future<void> _openSettings() async {
    final matchId = _matchId;
    Set<int> reservedJerseyNumbers = {};
    if (matchId != null) {
      try {
        reservedJerseyNumbers = await _repository.reservedJerseyNumbers(
          matchId,
        );
      } catch (error) {
        debugPrint('Could not load match settings data: $error');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load match settings. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }
    if (!mounted) return;
    final update = await Navigator.of(context).push<MatchSettingsResult>(
      MaterialPageRoute(
        builder: (context) => MatchSettingsScreen(
          initialSettings: _settings,
          initialRoster: List.unmodifiable(_state.roster),
          initialStartingLineup: List.unmodifiable(_state.startingLineup),
          reservedJerseyNumbers: reservedJerseyNumbers,
          currentSetHasEvents:
              _kayaPoints > 0 ||
              _rivalPoints > 0 ||
              _events.any((event) => event.setNumber == _setNumber),
        ),
      ),
    );
    if (!mounted || update == null) return;
    setState(
      () => _engine.updateConfiguration(
        settings: update.settings,
        roster: update.roster,
        startingLineup: update.startingLineup,
      ),
    );
    _persistMatch();
  }

  void _undo() {
    if (!_engine.canUndo) return;
    HapticFeedback.lightImpact();
    setState(_engine.undo);
    _persistMatch();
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
          logEntries: List.unmodifiable(_state.logEntries),
          undoneEventIds: _state.undoneEventIds,
          players: List.unmodifiable(_playersAtPositions),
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

  Future<void> _openMatchHistory() async {
    await _pendingSave;
    if (!mounted) return;
    final matchToResume = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => MatchHistoryScreen(repository: _repository),
      ),
    );
    if (!mounted || matchToResume == null) return;
    await _resumeArchivedMatch(matchToResume);
  }

  Future<void> _resumeArchivedMatch(int matchId) async {
    await _pendingSave;
    if (!mounted) return;
    StoredMatch? currentActiveMatch;
    var currentMatchWasArchived = false;
    try {
      final archivedMatch = await _repository.loadMatch(matchId);
      if (!mounted) return;
      if (archivedMatch == null ||
          archivedMatch.summary.status != StoredMatchStatus.archived ||
          archivedMatch.snapshot.state.matchWinner != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This match is no longer available to resume.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final currentMatchId = _matchId;
      if (currentMatchId != null &&
          currentMatchId != matchId &&
          _matchWinner == null) {
        currentActiveMatch = await _repository.loadMatch(currentMatchId);
        if (currentActiveMatch != null) {
          if (!mounted) return;
          final switchConfirmed = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Switch to this match?'),
              content: Text(
                '“${currentActiveMatch!.summary.name}” will be archived with its current score and logs. You can resume it later from Match History.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('KEEP CURRENT MATCH'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('ARCHIVE & RESUME'),
                ),
              ],
            ),
          );
          if (!mounted || switchConfirmed != true) return;
        }
      }

      if (currentActiveMatch != null) {
        await _repository.archiveMatch(currentActiveMatch.summary.id);
        currentMatchWasArchived = true;
      }
      await _repository.saveSnapshot(matchId, archivedMatch.snapshot);
      if (!mounted) return;
      _timeoutTicker?.cancel();
      _timeoutTicker = null;
      setState(() {
        _engine.restore(archivedMatch.snapshot);
        _matchId = matchId;
        _opponentTeamName = archivedMatch.summary.opponentTeamName;
        _inactiveActionToastsShown = 0;
        _showTimeoutOverlay = false;
        _showMatchWonPanel = true;
        _fullCourtMode = false;
        _persistenceError = null;
      });
      _resumeTimeoutIfActive();
    } catch (error) {
      if (currentMatchWasArchived && currentActiveMatch != null) {
        try {
          await _repository.saveSnapshot(
            currentActiveMatch.summary.id,
            currentActiveMatch.snapshot,
          );
        } catch (_) {
          // Keep the original error visible; a rollback retry may also fail.
        }
      }
      debugPrint('Could not resume archived match: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not resume this match. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final showSetOutcome = _matchWinner != null
        ? _showMatchWonPanel
        : _completedSetWinner != null;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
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
                      rivalName: _opponentTeamName,
                      canUndo: _canUndo,
                      onUndo: _undo,
                      onStats: _openStats,
                      onHeatmap: _openHeatmap,
                      onMatchHistory: _openMatchHistory,
                      onNewMatch: _startNewMatch,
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
                        child: showSetOutcome
                            ? SetOutcomePanel(
                                setNumber: _setNumber,
                                matchSetCount: _settings.matchSetCount,
                                kayaPoints: _kayaPoints,
                                rivalPoints: _rivalPoints,
                                kayaSets: _kayaSets,
                                rivalSets: _rivalSets,
                                setWinner: _completedSetWinner ?? _matchWinner!,
                                matchWinner: _matchWinner,
                                nextSetFirstServer:
                                    _firstServeTeamInSet.opposite,
                                nextSetKayaEnd: _kayaEnd.opposite,
                                onStartNextSet: _startNextSet,
                                onBackToCourt: _backToCourt,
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
                                        benchPlayers: _benchPlayers,
                                        rivalTeamName: _opponentTeamName,
                                        rotation: _rotation,
                                        rotationTurns: _rotationTurns,
                                        kayaServing: _kayaServing,
                                        playerChangesUsed:
                                            _state.playerChangesUsed,
                                        maximumPlayerChanges:
                                            _settings.maxPlayerChanges,
                                        timeoutsUsed: _timeoutsUsed,
                                        maximumTimeouts:
                                            _settings.maxTimeoutsPerSet,
                                        timeoutActive: _timeoutActive,
                                        kayaEnd: _kayaEnd,
                                        pendingMarker: _pendingMarker,
                                        selectedPlayerNumber:
                                            _selectedPlayerNumber,
                                        compact: false,
                                        onSwapEnds: _swapCourtEnds,
                                        onChangePlayers: _changePlayer,
                                        onTimeout: _requestTimeout,
                                        canCancelMatch:
                                            _matchId != null &&
                                            _matchWinner == null,
                                        onCancelMatch: _cancelMatch,
                                        onUnavailableAction:
                                            _showNoActiveMatchToast,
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
                                          players: _state.roster,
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
                                      benchPlayers: _benchPlayers,
                                      rivalTeamName: _opponentTeamName,
                                      rotation: _rotation,
                                      rotationTurns: _rotationTurns,
                                      kayaServing: _kayaServing,
                                      playerChangesUsed:
                                          _state.playerChangesUsed,
                                      maximumPlayerChanges:
                                          _settings.maxPlayerChanges,
                                      timeoutsUsed: _timeoutsUsed,
                                      maximumTimeouts:
                                          _settings.maxTimeoutsPerSet,
                                      timeoutActive: _timeoutActive,
                                      kayaEnd: _kayaEnd,
                                      pendingMarker: _pendingMarker,
                                      selectedPlayerNumber:
                                          _selectedPlayerNumber,
                                      compact: true,
                                      onSwapEnds: _swapCourtEnds,
                                      onChangePlayers: _changePlayer,
                                      onTimeout: _requestTimeout,
                                      canCancelMatch:
                                          _matchId != null &&
                                          _matchWinner == null,
                                      onCancelMatch: _cancelMatch,
                                      onUnavailableAction:
                                          _showNoActiveMatchToast,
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
                                        players: _state.roster,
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
                                      benchPlayers: _benchPlayers,
                                      rivalTeamName: _opponentTeamName,
                                      rotation: _rotation,
                                      rotationTurns: _rotationTurns,
                                      kayaServing: _kayaServing,
                                      playerChangesUsed:
                                          _state.playerChangesUsed,
                                      maximumPlayerChanges:
                                          _settings.maxPlayerChanges,
                                      timeoutsUsed: _timeoutsUsed,
                                      maximumTimeouts:
                                          _settings.maxTimeoutsPerSet,
                                      timeoutActive: _timeoutActive,
                                      kayaEnd: _kayaEnd,
                                      pendingMarker: _pendingMarker,
                                      selectedPlayerNumber:
                                          _selectedPlayerNumber,
                                      compact: true,
                                      onSwapEnds: _swapCourtEnds,
                                      onChangePlayers: _changePlayer,
                                      onTimeout: _requestTimeout,
                                      canCancelMatch:
                                          _matchId != null &&
                                          _matchWinner == null,
                                      onCancelMatch: _cancelMatch,
                                      onUnavailableAction:
                                          _showNoActiveMatchToast,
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
                                        players: _state.roster,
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
                                      benchPlayers: _benchPlayers,
                                      rivalTeamName: _opponentTeamName,
                                      rotation: _rotation,
                                      rotationTurns: _rotationTurns,
                                      kayaServing: _kayaServing,
                                      playerChangesUsed:
                                          _state.playerChangesUsed,
                                      maximumPlayerChanges:
                                          _settings.maxPlayerChanges,
                                      timeoutsUsed: _timeoutsUsed,
                                      maximumTimeouts:
                                          _settings.maxTimeoutsPerSet,
                                      timeoutActive: _timeoutActive,
                                      kayaEnd: _kayaEnd,
                                      pendingMarker: _pendingMarker,
                                      selectedPlayerNumber:
                                          _selectedPlayerNumber,
                                      compact: false,
                                      onSwapEnds: _swapCourtEnds,
                                      onChangePlayers: _changePlayer,
                                      onTimeout: _requestTimeout,
                                      canCancelMatch:
                                          _matchId != null &&
                                          _matchWinner == null,
                                      onCancelMatch: _cancelMatch,
                                      onUnavailableAction:
                                          _showNoActiveMatchToast,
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
                                        players: _state.roster,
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
            if (_showTimeoutOverlay && _remainingTimeoutSeconds > 0)
              Positioned.fill(
                child: TimeoutCountdownOverlay(
                  remainingSeconds: _remainingTimeoutSeconds,
                  remainingFraction: _timeoutRemainingFraction,
                  onDismiss: _dismissTimeoutOverlay,
                ),
              ),
          ],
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
    required this.rivalName,
    required this.canUndo,
    required this.onUndo,
    required this.onStats,
    required this.onHeatmap,
    required this.onMatchHistory,
    required this.onNewMatch,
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
  final String rivalName;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onStats;
  final VoidCallback onHeatmap;
  final VoidCallback onMatchHistory;
  final VoidCallback onNewMatch;
  final VoidCallback onSettings;
  final bool showCourtLayoutToggle;
  final bool fullCourtMode;
  final VoidCallback onToggleCourtLayout;

  @override
  Widget build(BuildContext context) {
    final actions = Row(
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
        _HistoryButton(compact: compact, onPressed: onMatchHistory),
        SizedBox(width: compact ? 0 : 7),
        _NewMatchButton(compact: compact, onPressed: onNewMatch),
        SizedBox(width: compact ? 0 : 7),
        _SettingsButton(compact: compact, onPressed: onSettings),
      ],
    );
    return SizedBox(
      height: compact ? 62 : 76,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 22),
        child: Row(
          children: [
            Expanded(
              flex: compact ? 3 : 2,
              child: _KayaBrand(compact: compact),
            ),
            Expanded(
              flex: compact ? 6 : 4,
              child: Center(
                child: _ScoreBoard(
                  kayaPoints: kayaPoints,
                  rivalPoints: rivalPoints,
                  kayaSets: kayaSets,
                  rivalSets: rivalSets,
                  setNumber: setNumber,
                  rivalName: rivalName,
                  compact: compact,
                ),
              ),
            ),
            Expanded(
              flex: compact ? 3 : 7,
              child: compact
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      physics: const BouncingScrollPhysics(),
                      child: actions,
                    )
                  : actions,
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
    required this.rivalName,
    required this.compact,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final String rivalName;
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
          name: rivalName.toUpperCase(),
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Open completed match history',
      child: Material(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('open-match-history'),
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
                  Icons.history_rounded,
                  color: KayaColors.ink,
                  size: 17,
                ),
                if (!compact) ...[
                  const SizedBox(width: 5),
                  const Text(
                    'HISTORY',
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
      ),
    );
  }
}

class _NewMatchButton extends StatelessWidget {
  const _NewMatchButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Start a new match',
      child: Material(
        color: KayaColors.blue,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('open-new-match'),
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
                const Icon(Icons.add_rounded, color: Colors.white, size: 17),
                if (!compact) ...[
                  const SizedBox(width: 5),
                  const Text(
                    'NEW MATCH',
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
