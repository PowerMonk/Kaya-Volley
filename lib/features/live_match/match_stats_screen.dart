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
                compact ? 8 : 12,
              ),
              child: _HeatmapControls(
                stats: stats,
                selectedTeam: _selectedTeam,
                compact: compact,
                onTeamSelected: (team) => setState(() {
                  _selectedTeam = team;
                  _selectedZone = null;
                }),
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
                    constraints: const BoxConstraints(maxWidth: 1480),
                    child: Column(
                      children: [
                        _CourtHalfLabels(
                          selectedTeam: _selectedTeam,
                          compact: compact,
                        ),
                        SizedBox(height: compact ? 5 : 8),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final courtHeight = math.min(
                                math.min(
                                  constraints.maxHeight,
                                  MediaQuery.sizeOf(context).height * 0.56,
                                ),
                                constraints.maxWidth / 2,
                              );
                              return Center(
                                child: SizedBox(
                                  width: courtHeight * 2,
                                  height: courtHeight,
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
                          stats: stats,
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

class _HeatmapControls extends StatelessWidget {
  const _HeatmapControls({
    required this.stats,
    required this.selectedTeam,
    required this.compact,
    required this.onTeamSelected,
  });

  final PointHeatmapStats stats;
  final MatchTeam selectedTeam;
  final bool compact;
  final ValueChanged<MatchTeam> onTeamSelected;

  @override
  Widget build(BuildContext context) {
    final landscapeCompact = compact && MediaQuery.sizeOf(context).width >= 620;
    final teamSwitch = _TeamHeatmapSwitch(
      selectedTeam: selectedTeam,
      compact: compact,
      onSelected: onTeamSelected,
    );
    final summary = _PointEventSummary(stats: stats, compact: compact);
    final legend = _HeatmapLegend(compact: compact);

    if (compact && !landscapeCompact) {
      return Column(
        children: [
          teamSwitch,
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: summary),
              const SizedBox(width: 8),
              legend,
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(flex: landscapeCompact ? 2 : 1, child: summary),
        SizedBox(width: compact ? 8 : 16),
        if (landscapeCompact)
          Expanded(flex: 3, child: teamSwitch)
        else
          teamSwitch,
        if (!landscapeCompact) const Spacer(),
        if (landscapeCompact) const SizedBox(width: 8),
        legend,
      ],
    );
  }
}

class _TeamHeatmapSwitch extends StatelessWidget {
  const _TeamHeatmapSwitch({
    required this.selectedTeam,
    required this.compact,
    required this.onSelected,
  });

  final MatchTeam selectedTeam;
  final bool compact;
  final ValueChanged<MatchTeam> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('heatmap-team-switch'),
      width: compact ? double.infinity : 390,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        border: Border.all(color: KayaColors.line),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: KayaColors.ink.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _TeamHeatmapOption(
              team: MatchTeam.kaya,
              selected: selectedTeam == MatchTeam.kaya,
              compact: compact,
              onTap: () => onSelected(MatchTeam.kaya),
            ),
          ),
          Expanded(
            child: _TeamHeatmapOption(
              team: MatchTeam.rival,
              selected: selectedTeam == MatchTeam.rival,
              compact: compact,
              onTap: () => onSelected(MatchTeam.rival),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamHeatmapOption extends StatelessWidget {
  const _TeamHeatmapOption({
    required this.team,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final MatchTeam team;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final teamName = team == MatchTeam.kaya ? 'KAYA' : 'RIVAL';
    return Semantics(
      button: true,
      selected: selected,
      label: 'Show $teamName points heatmap',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? KayaColors.blueSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? KayaColors.blue.withValues(alpha: 0.25)
                : Colors.transparent,
          ),
        ),
        child: InkWell(
          key: ValueKey('heatmap-team-${team.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: compact ? 46 : 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.groups_2_outlined,
                  size: compact ? 18 : 20,
                  color: selected ? KayaColors.blue : KayaColors.muted,
                ),
                SizedBox(width: compact ? 7 : 9),
                Flexible(
                  child: Text(
                    '$teamName POINTS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? KayaColors.ink : KayaColors.muted,
                      fontSize: compact ? 11 : 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PointEventSummary extends StatelessWidget {
  const _PointEventSummary({required this.stats, required this.compact});

  final PointHeatmapStats stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final summary = stats.pointEventCount == 0
        ? 'No point events logged'
        : '${stats.plottedPointCount} plotted · ${stats.unlocatedPointCount} unlocated';
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 9 : 12,
      ),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        border: Border.all(color: KayaColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.place_outlined,
            size: compact ? 17 : 19,
            color: KayaColors.blue,
          ),
          SizedBox(width: compact ? 6 : 8),
          Flexible(
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: KayaColors.ink,
                fontSize: compact ? 10 : 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatmapLegend extends StatelessWidget {
  const _HeatmapLegend({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final barWidth = compact ? 58.0 : 82.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 12,
        vertical: compact ? 9 : 12,
      ),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        border: Border.all(color: KayaColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'LOW',
            style: TextStyle(
              color: KayaColors.muted,
              fontSize: compact ? 8 : 9,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: barWidth,
            height: 9,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(
                colors: pointHeatmapPalette,
                stops: pointHeatmapPaletteStops,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'HIGH',
            style: TextStyle(
              color: KayaColors.muted,
              fontSize: compact ? 8 : 9,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CourtHalfLabels extends StatelessWidget {
  const _CourtHalfLabels({required this.selectedTeam, required this.compact});

  final MatchTeam selectedTeam;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: KayaColors.ink,
      fontSize: compact ? 10 : 14,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.7,
    );
    final subStyle = TextStyle(
      color: KayaColors.muted,
      fontSize: compact ? 8 : 10,
      fontWeight: FontWeight.w600,
    );
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              const _HalfMarker(color: KayaColors.blue),
              SizedBox(width: compact ? 6 : 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KAYA HALF', style: style),
                  Text(
                    selectedTeam == MatchTeam.kaya
                        ? 'Defense side'
                        : 'Attack side',
                    style: subStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 5 : 7,
          ),
          decoration: BoxDecoration(
            color: KayaColors.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.grid_4x4_rounded,
                size: compact ? 11 : 13,
                color: const Color(0xFF9DE1D5),
              ),
              const SizedBox(width: 5),
              Text(
                'NET',
                style: style.copyWith(
                  color: Colors.white,
                  fontSize: compact ? 8 : 9,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('RIVAL HALF', style: style),
                  Text(
                    selectedTeam == MatchTeam.rival
                        ? 'Defense side'
                        : 'Attack side',
                    style: subStyle,
                  ),
                ],
              ),
              SizedBox(width: compact ? 6 : 9),
              const _HalfMarker(color: KayaColors.orange),
            ],
          ),
        ),
      ],
    );
  }
}

class _HalfMarker extends StatelessWidget {
  const _HalfMarker({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _SelectedZoneSummary extends StatelessWidget {
  const _SelectedZoneSummary({
    required this.team,
    required this.zone,
    required this.count,
    required this.stats,
    required this.compact,
  });

  final MatchTeam team;
  final PointHeatmapZone? zone;
  final int? count;
  final PointHeatmapStats stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final teamName = team == MatchTeam.kaya ? 'Kaya' : 'Rival';
    final courtName = zone?.courtTeam == MatchTeam.kaya ? 'Kaya' : 'Rival';
    final countLabel = count == 1 ? 'point' : 'points';
    final share = count == null || stats.plottedPointCount == 0
        ? 0
        : (count! * 100 / stats.plottedPointCount).round();
    final text = zone == null
        ? 'Tap any zone to see its point count'
        : '$teamName points · $courtName court · Zone ${zone!.number} · $count $countLabel';

    return Container(
      key: const ValueKey('selected-zone-summary'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 8 : 11,
      ),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
        boxShadow: [
          BoxShadow(
            color: KayaColors.ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            zone == null ? Icons.touch_app_outlined : Icons.circle,
            size: compact ? 15 : 17,
            color: zone == null ? KayaColors.blue : KayaColors.ink,
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: KayaColors.ink,
                fontSize: compact ? 10 : 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 9 : 12,
              vertical: compact ? 5 : 7,
            ),
            decoration: BoxDecoration(
              color: KayaColors.canvas,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              zone == null ? 'TAP A ZONE' : '$share% OF PLOTTED POINTS',
              style: TextStyle(
                color: KayaColors.muted,
                fontSize: compact ? 7 : 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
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
