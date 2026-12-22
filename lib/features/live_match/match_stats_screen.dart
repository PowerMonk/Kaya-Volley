import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/kaya_theme.dart';
import 'models/live_match.dart';
import 'models/point_heatmap.dart';
import 'widgets/point_heatmap_court.dart';

class MatchStatsScreen extends StatefulWidget {
  const MatchStatsScreen({
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setNumber,
    required this.events,
    super.key,
  });

  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final int setNumber;
  final List<MatchEvent> events;

  @override
  State<MatchStatsScreen> createState() => _MatchStatsScreenState();
}

class _MatchStatsScreenState extends State<MatchStatsScreen> {
  MatchTeam _selectedTeam = MatchTeam.kaya;
  PointHeatmapZone? _selectedZone;

  PointHeatmapStats get _stats => PointHeatmapStats.fromEvents(
    events: widget.events,
    setNumber: widget.setNumber,
    scoringTeam: _selectedTeam,
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.shortestSide < 600 || size.width < 760;
    final stats = _stats;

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
                            'POINT HEATMAP',
                            style: TextStyle(
                              color: KayaColors.ink,
                              fontSize: compact ? 12 : 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.75,
                            ),
                          ),
                          Text(
                            'Set ${widget.setNumber} · score locations by zone',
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
                8,
              ),
              child: SegmentedButton<MatchTeam>(
                key: const ValueKey('heatmap-team-switch'),
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: WidgetStateProperty.all(
                    TextStyle(
                      fontSize: compact ? 9 : 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  padding: WidgetStateProperty.all(
                    EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 24,
                      vertical: compact ? 8 : 10,
                    ),
                  ),
                ),
                segments: const [
                  ButtonSegment(
                    value: MatchTeam.kaya,
                    icon: Icon(Icons.groups_2_outlined, size: 16),
                    label: Text('KAYA POINTS'),
                  ),
                  ButtonSegment(
                    value: MatchTeam.rival,
                    icon: Icon(Icons.groups_2_outlined, size: 16),
                    label: Text('RIVAL POINTS'),
                  ),
                ],
                selected: {_selectedTeam},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedTeam = selection.first;
                    _selectedZone = null;
                  });
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 22,
                  2,
                  compact ? 14 : 22,
                  compact ? 12 : 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      children: [
                        _HeatmapSummaryRow(stats: stats, compact: compact),
                        SizedBox(height: compact ? 7 : 10),
                        _CourtHalfLabels(compact: compact),
                        const SizedBox(height: 4),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final courtWidth = math.min(
                                constraints.maxWidth,
                                constraints.maxHeight * 2,
                              );
                              return Center(
                                child: SizedBox(
                                  width: courtWidth,
                                  height: courtWidth / 2,
                                  child: PointHeatmapCourt(
                                    stats: stats,
                                    selectedZone: _selectedZone,
                                    onZoneSelected: (zone) =>
                                        setState(() => _selectedZone = zone),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: compact ? 7 : 10),
                        _SelectedZoneSummary(
                          team: _selectedTeam,
                          zone: _selectedZone,
                          count: _selectedZone == null
                              ? null
                              : stats.countFor(_selectedZone!),
                          compact: compact,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatmapSummaryRow extends StatelessWidget {
  const _HeatmapSummaryRow({required this.stats, required this.compact});

  final PointHeatmapStats stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final summary = stats.pointEventCount == 0
        ? 'No point events recorded in this set'
        : '${stats.plottedPointCount} plotted · ${stats.unlocatedPointCount} unlocated';

    return Row(
      children: [
        Icon(
          Icons.place_outlined,
          size: compact ? 14 : 16,
          color: KayaColors.blue,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: KayaColors.muted,
              fontSize: compact ? 8 : 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: compact ? 7 : 12),
        _HeatmapLegend(compact: compact),
      ],
    );
  }
}

class _HeatmapLegend extends StatelessWidget {
  const _HeatmapLegend({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final barWidth = compact ? 48.0 : 84.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'LOW',
          style: TextStyle(
            color: KayaColors.muted,
            fontSize: compact ? 6 : 7,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: barWidth,
          height: 7,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            gradient: const LinearGradient(
              colors: pointHeatmapPalette,
              stops: pointHeatmapPaletteStops,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'HIGH',
          style: TextStyle(
            color: KayaColors.muted,
            fontSize: compact ? 6 : 7,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _CourtHalfLabels extends StatelessWidget {
  const _CourtHalfLabels({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: KayaColors.muted,
      fontSize: compact ? 7 : 8,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.7,
    );
    return Row(
      children: [
        Expanded(
          child: Center(child: Text('KAYA HALF', style: style)),
        ),
        Text('NET', style: style.copyWith(color: KayaColors.blue)),
        Expanded(
          child: Center(child: Text('RIVAL HALF', style: style)),
        ),
      ],
    );
  }
}

class _SelectedZoneSummary extends StatelessWidget {
  const _SelectedZoneSummary({
    required this.team,
    required this.zone,
    required this.count,
    required this.compact,
  });

  final MatchTeam team;
  final PointHeatmapZone? zone;
  final int? count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final teamName = team == MatchTeam.kaya ? 'Kaya' : 'Rival';
    final text = zone == null
        ? 'Tap a zone to inspect its point count'
        : '$teamName points · ${zone!.courtTeam == MatchTeam.kaya ? 'Kaya' : 'Rival'} court · Zone ${zone!.number} · $count ${count == 1 ? 'point' : 'points'}';

    return Container(
      key: const ValueKey('selected-zone-summary'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KayaColors.line),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: zone == null ? KayaColors.muted : KayaColors.ink,
          fontSize: compact ? 9 : 10,
          fontWeight: FontWeight.w800,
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
          const _TeamDot(),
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
          const _TeamDot(rival: true),
        ],
      ),
    );
  }
}

class _TeamDot extends StatelessWidget {
  const _TeamDot({this.rival = false});

  final bool rival;

  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(
      color: rival ? KayaColors.orange : KayaColors.blue,
      shape: BoxShape.circle,
    ),
  );
}
