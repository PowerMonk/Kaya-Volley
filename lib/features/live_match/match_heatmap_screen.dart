import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/kaya_theme.dart';
import 'models/live_match.dart';
import 'models/point_heatmap.dart';
import 'widgets/point_heatmap_court.dart';

class MatchHeatmapScreen extends StatefulWidget {
  const MatchHeatmapScreen({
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
  State<MatchHeatmapScreen> createState() => _MatchHeatmapScreenState();
}

class _MatchHeatmapScreenState extends State<MatchHeatmapScreen> {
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
                          _HeatmapSubtitle(
                            setNumber: widget.setNumber,
                            stats: stats,
                            compact: compact,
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
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final labelsHeight = compact ? 40.0 : 48.0;
                        final summaryHeight = compact ? 40.0 : 50.0;
                        final spaces = compact ? 11.0 : 16.0;
                        final contentHeight = math.max(
                          1.0,
                          constraints.maxHeight -
                              labelsHeight -
                              summaryHeight -
                              spaces,
                        );
                        final courtHeight = math.min(
                          contentHeight,
                          math.min(
                            MediaQuery.sizeOf(context).height * 0.56,
                            constraints.maxWidth / 2,
                          ),
                        );
                        final courtWidth = courtHeight * 2;

                        return Center(
                          child: SizedBox(
                            width: courtWidth,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: labelsHeight,
                                  child: _CourtHalfLabels(
                                    selectedTeam: _selectedTeam,
                                    compact: compact,
                                  ),
                                ),
                                SizedBox(height: compact ? 4 : 6),
                                SizedBox(
                                  width: courtWidth,
                                  height: courtHeight,
                                  child: AnimatedSwitcher(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 340),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        ),
                                    child: PointHeatmapCourt(
                                      key: ValueKey(
                                        'heatmap-court-${_selectedTeam.name}',
                                      ),
                                      stats: stats,
                                      selectedZone: _selectedZone,
                                      onZoneSelected: (zone) =>
                                          setState(() => _selectedZone = zone),
                                    ),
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
                        );
                      },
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
    required this.selectedTeam,
    required this.compact,
    required this.onTeamSelected,
  });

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
    final legend = _HeatmapLegend(compact: compact);

    if (compact && !landscapeCompact) {
      return Column(
        children: [
          teamSwitch,
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: legend),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final switchWidth = compact
            ? math.min(360.0, constraints.maxWidth * 0.56)
            : 390.0;
        return SizedBox(
          height: compact ? 56 : 64,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: SizedBox(width: switchWidth, child: teamSwitch),
              ),
              Align(alignment: Alignment.centerRight, child: legend),
            ],
          ),
        );
      },
    );
  }
}

class _HeatmapSubtitle extends StatelessWidget {
  const _HeatmapSubtitle({
    required this.setNumber,
    required this.stats,
    required this.compact,
  });

  final int setNumber;
  final PointHeatmapStats stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: KayaColors.muted,
      fontSize: compact ? 9 : 11,
      fontWeight: FontWeight.w600,
    );
    return Wrap(
      spacing: compact ? 6 : 9,
      runSpacing: 1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Set $setNumber · score locations by zone', style: style),
        _InlinePointCount(
          icon: Icons.place_outlined,
          count: stats.plottedPointCount,
          label: 'Plotted',
          color: KayaColors.blue,
          compact: compact,
        ),
        _InlinePointCount(
          icon: Icons.warning_amber_rounded,
          count: stats.unlocatedPointCount,
          label: 'Unlocated',
          color: KayaColors.orange,
          compact: compact,
        ),
      ],
    );
  }
}

class _InlinePointCount extends StatelessWidget {
  const _InlinePointCount({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.compact,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: compact ? 11 : 13, color: color),
        const SizedBox(width: 3),
        Text(
          '$count $label',
          style: TextStyle(
            color: KayaColors.muted,
            fontSize: compact ? 9 : 10,
            fontWeight: FontWeight.w600,
          ),
        ),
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
      child: SizedBox(
        height: compact ? 46 : 54,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: AnimatedAlign(
                    alignment: selectedTeam == MatchTeam.kaya
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeInOutCubic,
                    child: SizedBox(
                      width: constraints.maxWidth / 2,
                      height: constraints.maxHeight,
                      child: DecoratedBox(
                        key: const ValueKey('heatmap-sliding-indicator'),
                        decoration: BoxDecoration(
                          color: KayaColors.blueSoft,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: KayaColors.blue.withValues(alpha: 0.22),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: KayaColors.blue.withValues(alpha: 0.12),
                              blurRadius: 9,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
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
              ],
            );
          },
        ),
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
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    color: selected ? KayaColors.ink : KayaColors.muted,
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.55,
                  ),
                  child: Text(
                    '$teamName POINTS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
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
      fontSize: compact ? 11 : 16,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.8,
    );
    final subStyle = TextStyle(
      color: KayaColors.muted,
      fontSize: compact ? 9 : 11,
      fontWeight: FontWeight.w700,
    );
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KAYA HALF', maxLines: 1, style: style),
                Text(
                  selectedTeam == MatchTeam.kaya
                      ? 'Defense side'
                      : 'Attack side',
                  maxLines: 1,
                  style: subStyle,
                ),
              ],
            ),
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
          child: Align(
            alignment: Alignment.centerRight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('RIVAL HALF', maxLines: 1, style: style),
                Text(
                  selectedTeam == MatchTeam.rival
                      ? 'Defense side'
                      : 'Attack side',
                  maxLines: 1,
                  style: subStyle,
                ),
              ],
            ),
          ),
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
