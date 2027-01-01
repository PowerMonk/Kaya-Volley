import 'package:flutter/material.dart';

import '../../app/kaya_theme.dart';
import 'data/match_repository.dart';
import 'domain/live_match.dart';
import 'domain/match_state.dart';
import 'match_heatmap_screen.dart';
import 'widgets/match_event_presentation.dart';
import 'widgets/rally_court_map.dart';

class MatchHistoryScreen extends StatefulWidget {
  const MatchHistoryScreen({required this.repository, super.key});

  final MatchRepository repository;

  @override
  State<MatchHistoryScreen> createState() => _MatchHistoryScreenState();
}

class _MatchHistoryScreenState extends State<MatchHistoryScreen> {
  List<MatchSummary> _matches = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    try {
      final matches = await widget.repository.listMatches(
        includeArchived: true,
      );
      if (!mounted) return;
      setState(() {
        _matches = matches
            .where((match) => match.status != StoredMatchStatus.inProgress)
            .toList();
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openMatch(MatchSummary summary) async {
    final match = await widget.repository.loadMatch(summary.id);
    if (!mounted) return;
    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This match could not be loaded.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final matchToResume = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => MatchHistoryDetailScreen(match: match),
      ),
    );
    if (!mounted || matchToResume == null) return;
    Navigator.of(context).pop(matchToResume);
  }

  Future<void> _confirmDelete(MatchSummary summary) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Delete this match?'),
        content: Text(
          '“${summary.name}” and all of its sets, event logs, and court markers will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('KEEP MATCH'),
          ),
          FilledButton(
            key: ValueKey('confirm-delete-match-${summary.id}'),
            style: FilledButton.styleFrom(backgroundColor: KayaColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('DELETE PERMANENTLY'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.repository.deleteMatch(summary.id);
      await _loadMatches();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete the match. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _HistoryPageHeader(
              compact: compact,
              title: 'MATCH HISTORY',
              subtitle: 'Completed and cancelled matches · ${_matches.length}',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? _HistoryMessage(
                      icon: Icons.error_outline_rounded,
                      title: 'History unavailable',
                      message: 'Could not load match history. Try again.',
                      action: FilledButton.tonal(
                        onPressed: () {
                          setState(() => _isLoading = true);
                          _loadMatches();
                        },
                        child: const Text('RETRY'),
                      ),
                    )
                  : _matches.isEmpty
                  ? const _HistoryMessage(
                      icon: Icons.history_rounded,
                      title: 'No saved matches yet',
                      message: 'Completed and cancelled matches will appear here with their sets and rally timelines.',
                    )
                  : RefreshIndicator(
                      onRefresh: _loadMatches,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 1200
                              ? 3
                              : constraints.maxWidth >= 760
                              ? 2
                              : 1;
                          final horizontalPadding = compact ? 14.0 : 22.0;
                          final spacing = 12.0;
                          final itemWidth =
                              (constraints.maxWidth -
                                  horizontalPadding * 2 -
                                  spacing * (columns - 1)) /
                              columns;
                          return GridView.builder(
                            padding: EdgeInsets.all(horizontalPadding),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: spacing,
                                  mainAxisSpacing: spacing,
                                  mainAxisExtent: 118,
                                ),
                            itemCount: _matches.length,
                            itemBuilder: (context, index) => SizedBox(
                              width: itemWidth,
                              child: _CompletedMatchCard(
                                summary: _matches[index],
                                onTap: () => _openMatch(_matches[index]),
                                onDelete: () => _confirmDelete(_matches[index]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryPageHeader extends StatelessWidget {
  const _HistoryPageHeader({
    required this.compact,
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final bool compact;
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 56 : 68,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 22),
        child: Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Back to match',
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            SizedBox(width: compact ? 8 : 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: KayaColors.ink,
                      fontSize: compact ? 12 : 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: KayaColors.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: KayaColors.blueSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(icon, color: KayaColors.blue, size: 31),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: KayaColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}

class _CompletedMatchCard extends StatelessWidget {
  const _CompletedMatchCard({
    required this.summary,
    required this.onTap,
    required this.onDelete,
  });

  final MatchSummary summary;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final archived = summary.status == StoredMatchStatus.archived;
    return Container(
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                key: ValueKey('completed-match-${summary.id}'),
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: archived
                              ? const Color(0xFFFFF0E9)
                              : KayaColors.blueSoft,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          archived
                              ? Icons.cancel_outlined
                              : Icons.sports_volleyball_rounded,
                          color: archived ? KayaColors.orange : KayaColors.blue,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: KayaColors.ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${summary.trackedTeamName}  ${summary.kayaSets}–${summary.rivalSets}  ${summary.opponentTeamName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: KayaColors.blue,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Text(
                                  _dateLabel(summary.createdAt),
                                  style: const TextStyle(
                                    color: KayaColors.muted,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (archived) ...[
                                  const SizedBox(width: 8),
                                  const Text(
                                    'CANCELLED',
                                    style: TextStyle(
                                      color: KayaColors.orange,
                                      fontSize: 7,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: KayaColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('delete-history-match-${summary.id}'),
            tooltip: 'Delete match permanently',
            onPressed: onDelete,
            color: KayaColors.red,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class MatchHistoryDetailScreen extends StatefulWidget {
  const MatchHistoryDetailScreen({required this.match, super.key});

  final StoredMatch match;

  @override
  State<MatchHistoryDetailScreen> createState() =>
      _MatchHistoryDetailScreenState();
}

class _MatchHistoryDetailScreenState extends State<MatchHistoryDetailScreen> {
  late final List<int> _setNumbers;
  late int _selectedSet;
  int _selectedEventIndex = 0;
  bool _isResuming = false;
  final ScrollController _timelineController = ScrollController();

  MatchState get _state => widget.match.snapshot.state;

  @override
  void initState() {
    super.initState();
    _setNumbers = {
      ..._state.completedSets.map((set) => set.setNumber),
      for (final entry in _state.logEntries)
        if (entry.kind == MatchLogEntryKind.rallyEvent) entry.event!.setNumber,
    }.toList()..sort();
    if (_setNumbers.isEmpty) _setNumbers.add(_state.setNumber);
    _selectedSet = _setNumbers.last;
  }

  @override
  void dispose() {
    _timelineController.dispose();
    super.dispose();
  }

  List<_HistoryEvent> get _eventsForSet {
    final undoneIds = _state.undoneEventIds;
    return _state.logEntries
        .where(
          (entry) =>
              entry.kind == MatchLogEntryKind.rallyEvent &&
              entry.event!.setNumber == _selectedSet,
        )
        .map(
          (entry) => _HistoryEvent(
            event: entry.event!,
            undone: undoneIds.contains(entry.id),
          ),
        )
        .toList()
      ..sort((first, second) => first.event.id.compareTo(second.event.id));
  }

  _HistoryEvent? get _selectedEvent {
    final events = _eventsForSet;
    if (_selectedEventIndex < 0 || _selectedEventIndex >= events.length) {
      return null;
    }
    return events[_selectedEventIndex];
  }

  void _selectSet(int setNumber) {
    setState(() {
      _selectedSet = setNumber;
      _selectedEventIndex = 0;
    });
    if (_timelineController.hasClients) _timelineController.jumpTo(0);
  }

  Future<void> _openSetHeatmap() async {
    final events = _eventsForSet
        .where((item) => !item.undone)
        .map((item) => item.event)
        .toList(growable: false);
    final result = _setResultFor(_selectedSet);
    final lastEvent = events.lastOrNull;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MatchHeatmapScreen(
          kayaPoints: result?.kayaPoints ?? lastEvent?.kayaPointsAfter ?? 0,
          rivalPoints: result?.rivalPoints ?? lastEvent?.rivalPointsAfter ?? 0,
          kayaSets: widget.match.summary.kayaSets,
          rivalSets: widget.match.summary.rivalSets,
          setNumber: _selectedSet,
          events: events,
        ),
      ),
    );
  }

  void _selectEvent(int index) {
    if (index < 0 || index >= _eventsForSet.length) return;
    setState(() => _selectedEventIndex = index);
  }

  void _stepEvent(int delta) {
    _selectEvent(_selectedEventIndex + delta);
  }

  Future<void> _resumeMatch() async {
    if (_isResuming) return;
    setState(() => _isResuming = true);
    Navigator.of(context).pop(widget.match.summary.id);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    final wide = MediaQuery.sizeOf(context).width >= 900 && !compact;
    final events = _eventsForSet;
    final selected = _selectedEvent;
    final setResult = _setResultFor(_selectedSet);
    final score = setResult == null
        ? _scoreFromEvents(events)
        : '${setResult.kayaPoints}–${setResult.rivalPoints}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _HistoryPageHeader(
              compact: compact,
              title: widget.match.summary.name,
              subtitle: [
                '${widget.match.summary.trackedTeamName} vs ${widget.match.summary.opponentTeamName}',
                if (widget.match.summary.status == StoredMatchStatus.archived)
                  'CANCELLED',
              ].join(' · '),
              onBack: () => Navigator.of(context).pop(),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 22,
                2,
                compact ? 14 : 22,
                10,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final setNumber in _setNumbers) ...[
                            ChoiceChip(
                              key: ValueKey('history-set-$setNumber'),
                              label: Text(
                                'SET $setNumber${_scoreForSet(setNumber)}',
                              ),
                              selected: setNumber == _selectedSet,
                              onSelected: (_) => _selectSet(setNumber),
                            ),
                            const SizedBox(width: 7),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    score,
                    style: const TextStyle(
                      color: KayaColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.match.summary.status == StoredMatchStatus.archived &&
                widget.match.snapshot.state.matchWinner == null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 22,
                  0,
                  compact ? 14 : 22,
                  9,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    key: const ValueKey('resume-archived-match'),
                    onPressed: _isResuming ? null : _resumeMatch,
                    icon: _isResuming
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow_rounded),
                    label: const Text('RESUME MATCH'),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 22,
                  0,
                  compact ? 14 : 22,
                  compact ? 12 : 18,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _CourtEventPanel(
                              selected: selected,
                              onHeatmap: _openSetHeatmap,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 5,
                            child: _TimelinePanel(
                              events: events,
                              selectedIndex: _selectedEventIndex,
                              players: _state.roster,
                              controller: _timelineController,
                              onSelect: _selectEvent,
                              onPrevious: () => _stepEvent(-1),
                              onNext: () => _stepEvent(1),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          SizedBox(
                            height: 260,
                            child: _CourtEventPanel(
                              selected: selected,
                              onHeatmap: _openSetHeatmap,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Expanded(
                            child: _TimelinePanel(
                              events: events,
                              selectedIndex: _selectedEventIndex,
                              players: _state.roster,
                              controller: _timelineController,
                              onSelect: _selectEvent,
                              onPrevious: () => _stepEvent(-1),
                              onNext: () => _stepEvent(1),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  CompletedSetResult? _setResultFor(int setNumber) {
    for (final result in _state.completedSets) {
      if (result.setNumber == setNumber) return result;
    }
    return null;
  }

  String _scoreForSet(int setNumber) {
    final result = _setResultFor(setNumber);
    if (result != null) return ' · ${result.kayaPoints}–${result.rivalPoints}';
    final events = _state.logEntries
        .where(
          (entry) =>
              entry.kind == MatchLogEntryKind.rallyEvent &&
              entry.event!.setNumber == setNumber,
        )
        .map((entry) => entry.event!)
        .toList();
    final scoreEvent = events.lastOrNull;
    if (scoreEvent?.kayaPointsAfter case final kaya?) {
      final rival = scoreEvent!.rivalPointsAfter;
      if (rival != null) return ' · $kaya–$rival';
    }
    return '';
  }

  String _scoreFromEvents(List<_HistoryEvent> events) {
    if (events.isEmpty) return '—';
    final scoreEvent = events.last.event;
    if (scoreEvent.kayaPointsAfter == null ||
        scoreEvent.rivalPointsAfter == null) {
      return '—';
    }
    return '${scoreEvent.kayaPointsAfter}–${scoreEvent.rivalPointsAfter}';
  }
}

class _HistoryEvent {
  const _HistoryEvent({required this.event, required this.undone});

  final MatchEvent event;
  final bool undone;
}

class _CourtEventPanel extends StatelessWidget {
  const _CourtEventPanel({required this.selected, required this.onHeatmap});

  final _HistoryEvent? selected;
  final VoidCallback onHeatmap;

  @override
  Widget build(BuildContext context) {
    final event = selected?.event;
    final location = event?.courtLocation;
    return Container(
      key: const ValueKey('history-court-panel'),
      padding: const EdgeInsets.all(12),
      decoration: _historyPanelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: _HistoryPanelTitle(
                  icon: Icons.sports_volleyball_rounded,
                  title: 'POINT LOCATION',
                ),
              ),
              const Text(
                'HEATMAP',
                style: TextStyle(
                  color: KayaColors.muted,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(width: 3),
              IconButton.filledTonal(
                key: const ValueKey('history-open-set-heatmap'),
                tooltip: 'Open heatmap for this set',
                visualDensity: VisualDensity.compact,
                onPressed: onHeatmap,
                icon: const Icon(Icons.grid_4x4_rounded, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _HistoryScoreboard(event: event),
          const SizedBox(height: 8),
          Expanded(
            child: Center(child: RallyCourtMap(location: location)),
          ),
          const SizedBox(height: 7),
          Text(
            event == null
                ? 'Select an event from the timeline.'
                : location == null
                ? 'No court marker was recorded for this event.'
                : '${location.team == MatchTeam.kaya ? 'KAYA' : 'RIVAL'} COURT · ${event.pointWinner == null ? 'RALLY EVENT' : 'POINT LOCATION'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: KayaColors.muted,
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryScoreboard extends StatelessWidget {
  const _HistoryScoreboard({required this.event});

  final MatchEvent? event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _HistoryScoreValue(
              teamLabel: 'KAYA',
              score: event?.kayaPointsAfter,
              color: KayaColors.olive,
              alignEnd: false,
            ),
          ),
          Container(width: 1, height: 34, color: KayaColors.line),
          Expanded(
            child: _HistoryScoreValue(
              teamLabel: 'RIVAL',
              score: event?.rivalPointsAfter,
              color: KayaColors.orange,
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryScoreValue extends StatelessWidget {
  const _HistoryScoreValue({
    required this.teamLabel,
    required this.score,
    required this.color,
    required this.alignEnd,
  });

  final String teamLabel;
  final int? score;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          teamLabel,
          style: TextStyle(
            color: color,
            fontSize: 7,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.28),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            score?.toString() ?? '—',
            key: ValueKey('$teamLabel-${score ?? 'none'}'),
            style: TextStyle(
              color: color,
              fontSize: 19,
              height: 1,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelinePanel extends StatelessWidget {
  const _TimelinePanel({
    required this.events,
    required this.selectedIndex,
    required this.players,
    required this.controller,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
  });

  final List<_HistoryEvent> events;
  final int selectedIndex;
  final List<CourtPlayer> players;
  final ScrollController controller;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final selected = events.isEmpty ? null : events[selectedIndex];
    final progress = events.isEmpty ? 0.0 : (selectedIndex + 1) / events.length;
    return Container(
      key: const ValueKey('history-timeline-panel'),
      padding: const EdgeInsets.all(12),
      decoration: _historyPanelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.timeline_rounded,
                color: KayaColors.blue,
                size: 17,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'RALLY TIMELINE',
                  style: TextStyle(
                    color: KayaColors.ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('history-previous-event'),
                tooltip: 'Previous event',
                visualDensity: VisualDensity.compact,
                onPressed: selectedIndex > 0 ? onPrevious : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Text(
                  events.isEmpty
                      ? '0 / 0'
                      : '${selectedIndex + 1} / ${events.length}',
                  style: const TextStyle(
                    color: KayaColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('history-next-event'),
                tooltip: 'Next event',
                visualDensity: VisualDensity.compact,
                onPressed: selectedIndex + 1 < events.length ? onNext : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: KayaColors.line,
            color: KayaColors.blue,
          ),
          const SizedBox(height: 9),
          if (selected == null)
            const Expanded(
              child: _HistoryMessage(
                icon: Icons.sports_volleyball_outlined,
                title: 'No rally events recorded',
                message: 'This set has no point or player events to display.',
              ),
            )
          else ...[
            _SelectedEventSummary(item: selected, players: players),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1),
            ),
            const Text(
              'EVENTS · SELECT TO MOVE THE COURT MARKER',
              style: TextStyle(
                color: KayaColors.muted,
                fontSize: 7,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.35,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.separated(
                controller: controller,
                itemCount: events.length,
                separatorBuilder: (context, index) => const SizedBox(height: 3),
                itemBuilder: (context, index) => _HistoryEventTile(
                  item: events[index],
                  players: players,
                  index: index,
                  selected: index == selectedIndex,
                  onTap: () => onSelect(index),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SelectedEventSummary extends StatelessWidget {
  const _SelectedEventSummary({required this.item, required this.players});

  final _HistoryEvent item;
  final List<CourtPlayer> players;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final playerName = playerNameForNumber(
      event.playerNumber,
      players: players,
    );
    final outcome = switch (event.pointWinner) {
      MatchTeam.kaya => 'Kaya won the point',
      MatchTeam.rival => 'Rival won the point',
      null => 'No point on this event',
    };
    final score =
        event.kayaPointsAfter == null || event.rivalPointsAfter == null
        ? 'Score unavailable'
        : '${event.kayaPointsAfter}–${event.rivalPointsAfter}';
    final outcomeColor = _pointDescriptionColor(event.pointWinner, item.undone);
    final serverName = playerNameForNumber(
      event.serverNumberAtStart,
      players: players,
    );
    final rotationContext =
        '${event.servingTeamAtStart == MatchTeam.kaya ? 'Kaya' : 'Rival'} serving'
        '${serverName == null ? '' : ' · $serverName #${event.serverNumberAtStart}'}'
        ' · Rotations ${event.kayaRotationAtStart}/${event.rivalRotationAtStart}';
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: event.type.tint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(event.type.icon, color: event.type.color, size: 17),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  event.type.label,
                  if (playerName != null) '$playerName #${event.playerNumber}',
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: KayaColors.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Rally ${event.rallyNumber} · $outcome · $score${item.undone ? ' · UNDONE' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: outcomeColor,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                rotationContext,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${event.recordedAt.hour.toString().padLeft(2, '0')}:${event.recordedAt.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(
            color: KayaColors.muted,
            fontSize: 8,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HistoryEventTile extends StatelessWidget {
  const _HistoryEventTile({
    required this.item,
    required this.players,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final _HistoryEvent item;
  final List<CourtPlayer> players;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final playerName = playerNameForNumber(
      event.playerNumber,
      players: players,
    );
    final subtitle = [
      'Rally ${event.rallyNumber}',
      if (playerName != null) '$playerName #${event.playerNumber}',
      if (event.pointWinner != null)
        event.pointWinner == MatchTeam.kaya ? 'Kaya point' : 'Rival point',
      if (item.undone) 'Undone',
    ].join(' · ');
    final eventColor = _pointDescriptionColor(event.pointWinner, item.undone);
    return Material(
      color: selected ? KayaColors.blueSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey('history-event-${event.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '${index + 1}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? KayaColors.blue : KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(event.type.icon, color: event.type.color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.type.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: event.pointWinner == null
                            ? KayaColors.ink
                            : eventColor,
                        fontSize: 8,
                        fontWeight: selected
                            ? FontWeight.w900
                            : FontWeight.w700,
                        decoration: item.undone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: event.pointWinner == null
                            ? KayaColors.muted
                            : eventColor,
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: KayaColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _historyPanelDecoration() => BoxDecoration(
  color: KayaColors.surface,
  borderRadius: BorderRadius.circular(17),
  border: Border.all(color: KayaColors.line),
);

Color _pointDescriptionColor(MatchTeam? winner, bool undone) {
  if (undone) return KayaColors.muted;
  return switch (winner) {
    MatchTeam.kaya => KayaColors.olive,
    MatchTeam.rival => KayaColors.orange,
    null => KayaColors.muted,
  };
}

class _HistoryPanelTitle extends StatelessWidget {
  const _HistoryPanelTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: KayaColors.blue, size: 15),
      const SizedBox(width: 6),
      Text(
        title,
        style: const TextStyle(
          color: KayaColors.ink,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.55,
        ),
      ),
    ],
  );
}

String _dateLabel(DateTime dateTime) {
  final local = dateTime.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}
