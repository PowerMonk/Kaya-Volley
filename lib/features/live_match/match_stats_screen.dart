import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/kaya_theme.dart';
import 'domain/live_match.dart';
import 'widgets/match_log_panel.dart';
import 'widgets/rally_details_dialog.dart';
import 'widgets/stats_section_selector.dart';

class MatchStatsScreen extends StatefulWidget {
  const MatchStatsScreen({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.logEntries,
    required this.undoneEventIds,
    required this.players,
    super.key,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final List<MatchLogEntry> logEntries;
  final Set<int> undoneEventIds;
  final List<CourtPlayer> players;

  @override
  State<MatchStatsScreen> createState() => _MatchStatsScreenState();
}

class _MatchStatsScreenState extends State<MatchStatsScreen> {
  StatsSection _selectedSection = StatsSection.team;

  void _openRallyDetails(MatchEvent selectedEvent) {
    final events =
        widget.logEntries
            .where(
              (entry) =>
                  entry.kind == MatchLogEntryKind.rallyEvent &&
                  entry.event!.setNumber == selectedEvent.setNumber &&
                  entry.event!.rallyNumber == selectedEvent.rallyNumber,
            )
            .map((entry) => entry.event!)
            .toList()
          ..sort((first, second) => first.id.compareTo(second.id));

    showDialog<void>(
      context: context,
      builder: (context) => RallyDetailsDialog(
        selectedEvent: selectedEvent,
        rallyEvents: events,
        undoneEventIds: widget.undoneEventIds,
        players: widget.players,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.shortestSide < 600 || size.width < 760;
    final tablet = size.shortestSide >= 600;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: compact ? 54 : 68,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 22),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      key: const ValueKey('stats-back'),
                      tooltip: 'Back to live match',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    SizedBox(width: compact ? 8 : 13),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedSection == StatsSection.log
                                ? 'MATCH LOG'
                                : 'MATCH OBSERVATIONS',
                            style: TextStyle(
                              color: KayaColors.ink,
                              fontSize: compact ? 12 : 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.75,
                            ),
                          ),
                          Text(
                            _selectedSection == StatsSection.log
                                ? 'Rallies and corrections · complete timeline'
                                : 'Set ${widget.setNumber} · evidence for the next timeout',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: KayaColors.muted,
                              fontSize: compact ? 9 : 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _ScoreSummary(
                      kayaPoints: widget.kayaPoints,
                      rivalPoints: widget.rivalPoints,
                      kayaSets: widget.kayaSets,
                      rivalSets: widget.rivalSets,
                      compact: compact,
                    ),
                  ],
                ),
              ),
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
                    child: StatsSectionSelector(
                      selected: _selectedSection,
                      compact: compact,
                      onSelected: (section) =>
                          setState(() => _selectedSection = section),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const _SampleDataTag(),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 22,
                  0,
                  compact ? 14 : 22,
                  compact ? 12 : 20,
                ),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.025, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: _selectedSection == StatsSection.log
                      ? Padding(
                          key: const ValueKey('stats-log-view'),
                          padding: const EdgeInsets.only(top: 2),
                          child: MatchLogPanel(
                            entries: widget.logEntries,
                            undoneEventIds: widget.undoneEventIds,
                            players: widget.players,
                            onEventTap: _openRallyDetails,
                            compact: compact,
                          ),
                        )
                      : LayoutBuilder(
                          key: ValueKey(
                            'stats-observations-${_selectedSection.name}',
                          ),
                          builder: (context, constraints) {
                            final observations = _observationsFor(
                              _selectedSection,
                            );
                            final cardWidth = (constraints.maxWidth * 0.31)
                                .clamp(compact ? 230.0 : 270.0, 360.0)
                                .toDouble();
                            final cardHeight = tablet
                                ? math.min(
                                    constraints.maxHeight,
                                    MediaQuery.sizeOf(context).height * 0.5,
                                  )
                                : constraints.maxHeight;
                            return Center(
                              child: SizedBox(
                                height: cardHeight,
                                child: ListView.separated(
                                  key: ValueKey(
                                    'observations-${_selectedSection.name}',
                                  ),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: observations.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, index) => SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: _ObservationCard(
                                      observation: observations[index],
                                      compact: !tablet,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_Observation> _observationsFor(StatsSection group) {
    return switch (group) {
      StatsSection.team => const [
        _Observation(
          category: 'SIDE-OUT',
          title: 'Reception is turning into points',
          value: '67%',
          valueLabel: 'side-out rate',
          description:
              'Kaya won 4 of the last 6 rallies after receiving serve.',
          evidence: '4 / 6 rallies · set 2',
          confidence: 'EARLY SIGNAL',
          icon: Icons.trending_up_rounded,
          accent: KayaColors.blue,
        ),
        _Observation(
          category: 'SERVE PRESSURE',
          title: 'The serve is creating pressure',
          value: '3',
          valueLabel: 'point events in 7 serves',
          description:
              'Aces and opponent errors are contributing to Kaya’s run.',
          evidence: '3 / 7 serves · this set',
          confidence: 'DEMO THRESHOLD MET',
          icon: Icons.sports_volleyball_rounded,
          accent: KayaColors.orange,
        ),
        _Observation(
          category: 'POINT SOURCE',
          title: 'Errors are worth tracking',
          value: '4',
          valueLabel: 'points from rival errors',
          description:
              'Keep distinguishing forced pressure from unforced errors.',
          evidence: '4 points · set 2',
          confidence: 'SAMPLE DATA',
          icon: Icons.fact_check_outlined,
          accent: KayaColors.olive,
        ),
      ],
      StatsSection.players => const [
        _Observation(
          category: 'SERVE',
          title: 'Valeria · #4',
          value: '3',
          valueLabel: 'point events',
          description: '2 aces and 1 opponent error across her last 7 serves.',
          evidence: '7 serves · this set',
          confidence: 'DEMO THRESHOLD MET',
          icon: Icons.sports_volleyball_rounded,
          accent: KayaColors.orange,
        ),
        _Observation(
          category: 'ATTACK',
          title: 'Daniela · #13',
          value: '5',
          valueLabel: 'kills in set 2',
          description: 'Three came from the left pin in the sample log.',
          evidence: '5 kills · 8 attempts',
          confidence: 'SMALL SAMPLE',
          icon: Icons.north_east_rounded,
          accent: KayaColors.blue,
        ),
        _Observation(
          category: 'RECEPTION',
          title: 'Lucía · #9',
          value: '2.6',
          valueLabel: 'pass average',
          description: 'Her last five receptions have stayed playable.',
          evidence: '5 receptions · set 2',
          confidence: 'SAMPLE DATA',
          icon: Icons.back_hand_outlined,
          accent: KayaColors.olive,
        ),
      ],
      StatsSection.rotations => const [
        _Observation(
          category: 'STRONG ROTATION',
          title: 'Rotation 1 is scoring',
          value: '4 / 6',
          valueLabel: 'rallies won',
          description: 'This is Kaya’s most productive recent rotation.',
          evidence: '6 rallies · set 2',
          confidence: 'EARLY SIGNAL',
          icon: Icons.trending_up_rounded,
          accent: KayaColors.blue,
        ),
        _Observation(
          category: 'ROTATION WATCH',
          title: 'Rotation 5 is under pressure',
          value: '3 / 4',
          valueLabel: 'rallies conceded',
          description:
              'Check the matchup and reception pattern before the next serve.',
          evidence: '4 rallies · set 2',
          confidence: 'SMALL SAMPLE',
          icon: Icons.sync_problem_rounded,
          accent: KayaColors.orange,
        ),
        _Observation(
          category: 'SIDE-OUT',
          title: 'Rotation 2 holds serve',
          value: '75%',
          valueLabel: 'side-out rate',
          description: 'A steady rotation in the sample match data.',
          evidence: '6 / 8 rallies · set 2',
          confidence: 'SAMPLE DATA',
          icon: Icons.shield_outlined,
          accent: KayaColors.olive,
        ),
      ],
      StatsSection.log => const [],
    };
  }
}

class _Observation {
  const _Observation({
    required this.category,
    required this.title,
    required this.value,
    required this.valueLabel,
    required this.description,
    required this.evidence,
    required this.confidence,
    required this.icon,
    required this.accent,
  });

  final String category;
  final String title;
  final String value;
  final String valueLabel;
  final String description;
  final String evidence;
  final String confidence;
  final IconData icon;
  final Color accent;
}

class _ObservationCard extends StatefulWidget {
  const _ObservationCard({required this.observation, required this.compact});

  final _Observation observation;
  final bool compact;

  @override
  State<_ObservationCard> createState() => _ObservationCardState();
}

class _ObservationCardState extends State<_ObservationCard> {
  bool? _useful;

  @override
  Widget build(BuildContext context) {
    final observation = widget.observation;
    final compact = widget.compact;
    return Container(
      key: ValueKey('observation-card-${observation.title}'),
      padding: EdgeInsets.all(compact ? 11 : 16),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KayaColors.line),
        boxShadow: [
          BoxShadow(
            color: KayaColors.ink.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 30 : 36,
                height: compact ? 30 : 36,
                decoration: BoxDecoration(
                  color: observation.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(compact ? 10 : 12),
                ),
                child: Icon(
                  observation.icon,
                  color: observation.accent,
                  size: compact ? 16 : 19,
                ),
              ),
              const Spacer(),
              _ObservationTag(
                label: observation.category,
                color: observation.accent,
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 17),
          Text(
            observation.title,
            maxLines: compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: KayaColors.ink,
              fontSize: compact ? 12 : 15,
              height: 1.15,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: compact ? 8 : 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  observation.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: observation.accent,
                    fontSize: compact ? 24 : 30,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    observation.valueLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: KayaColors.muted,
                      fontSize: compact ? 8 : 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          if (compact)
            Text(
              observation.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KayaColors.muted,
                fontSize: 9,
                height: 1.25,
              ),
            )
          else
            Expanded(
              child: Text(
                observation.description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          Divider(height: compact ? 10 : 1, color: KayaColors.line),
          SizedBox(height: compact ? 5 : 10),
          Row(
            children: [
              Icon(
                Icons.fact_check_outlined,
                size: compact ? 12 : 14,
                color: KayaColors.muted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  observation.evidence,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: KayaColors.ink,
                    fontSize: compact ? 8 : 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!compact) ...[
                const SizedBox(width: 6),
                Text(
                  observation.confidence,
                  maxLines: 1,
                  style: const TextStyle(
                    color: KayaColors.muted,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.25,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: compact ? 4 : 8),
          Row(
            children: [
              if (!compact)
                const Text(
                  'USEFUL?',
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.45,
                  ),
                ),
              const Spacer(),
              _ObservationFeedback(
                label: 'Yes',
                icon: Icons.thumb_up_alt_outlined,
                selected: _useful == true,
                color: KayaColors.green,
                compact: compact,
                onTap: () =>
                    setState(() => _useful = _useful == true ? null : true),
              ),
              const SizedBox(width: 6),
              _ObservationFeedback(
                label: 'No',
                icon: Icons.thumb_down_alt_outlined,
                selected: _useful == false,
                color: KayaColors.red,
                compact: compact,
                onTap: () =>
                    setState(() => _useful = _useful == false ? null : false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ObservationFeedback extends StatelessWidget {
  const _ObservationFeedback({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.10) : KayaColors.surface,
        border: Border.all(
          color: selected ? color.withValues(alpha: 0.4) : KayaColors.line,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 7,
            vertical: compact ? 3 : 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: compact ? 10 : 12,
                color: selected ? color : KayaColors.muted,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected ? color : KayaColors.muted,
                  fontSize: compact ? 7 : 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObservationTag extends StatelessWidget {
  const _ObservationTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.45,
        ),
      ),
    );
  }
}

class _ScoreSummary extends StatelessWidget {
  const _ScoreSummary({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.compact,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KayaColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _TeamDot(color: KayaColors.blue),
          const SizedBox(width: 5),
          Text(
            '$kayaPoints',
            style: const TextStyle(
              color: KayaColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$kayaSets : $rivalSets',
              style: const TextStyle(
                color: KayaColors.muted,
                fontSize: 8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Text(
            '$rivalPoints',
            style: const TextStyle(
              color: KayaColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 5),
          const _TeamDot(color: KayaColors.orange),
        ],
      ),
    );
  }
}

class _TeamDot extends StatelessWidget {
  const _TeamDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _SampleDataTag extends StatelessWidget {
  const _SampleDataTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'SAMPLE',
        style: TextStyle(
          color: KayaColors.orange,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.65,
        ),
      ),
    );
  }
}
