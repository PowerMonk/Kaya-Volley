import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';

class SetOutcomePanel extends StatefulWidget {
  const SetOutcomePanel({
    required this.setNumber,
    required this.matchSetCount,
    required this.kayaPoints,
    required this.rivalPoints,
    required this.kayaSets,
    required this.rivalSets,
    required this.setWinner,
    required this.matchWinner,
    required this.nextSetFirstServer,
    required this.nextSetKayaEnd,
    required this.onStartNextSet,
    required this.onViewHistory,
    super.key,
  });

  final int setNumber;
  final int matchSetCount;
  final int kayaPoints;
  final int rivalPoints;
  final int kayaSets;
  final int rivalSets;
  final MatchTeam setWinner;
  final MatchTeam? matchWinner;
  final MatchTeam nextSetFirstServer;
  final CourtEnd nextSetKayaEnd;
  final void Function(MatchTeam firstServer, CourtEnd kayaEnd) onStartNextSet;
  final VoidCallback onViewHistory;

  @override
  State<SetOutcomePanel> createState() => _SetOutcomePanelState();
}

class _SetOutcomePanelState extends State<SetOutcomePanel> {
  late MatchTeam _firstServer;
  late CourtEnd _kayaEnd;

  @override
  void initState() {
    super.initState();
    _firstServer = widget.nextSetFirstServer;
    _kayaEnd = widget.nextSetKayaEnd;
  }

  @override
  void didUpdateWidget(covariant SetOutcomePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nextSetFirstServer != widget.nextSetFirstServer ||
        oldWidget.nextSetKayaEnd != widget.nextSetKayaEnd) {
      _firstServer = widget.nextSetFirstServer;
      _kayaEnd = widget.nextSetKayaEnd;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.shortestSide < 600 || size.width < 760;
    final finished = widget.matchWinner != null;
    final nextSetNumber = widget.setNumber + 1;
    final decidingSet = nextSetNumber == widget.matchSetCount;
    final winnerName = _teamName(widget.setWinner);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 18 : 28),
          decoration: BoxDecoration(
            color: KayaColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: KayaColors.line),
            boxShadow: [
              BoxShadow(
                color: KayaColors.ink.withValues(alpha: 0.06),
                blurRadius: 22,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E9),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  finished ? Icons.emoji_events_rounded : Icons.flag_rounded,
                  color: KayaColors.orange,
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                finished
                    ? '${_teamName(widget.matchWinner!)} WINS MATCH'
                    : '$winnerName WINS SET ${widget.setNumber}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: KayaColors.ink,
                  fontSize: compact ? 17 : 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.kayaPoints}  —  ${widget.rivalPoints}',
                style: TextStyle(
                  color: KayaColors.blue,
                  fontSize: compact ? 25 : 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'SETS  ${widget.kayaSets} : ${widget.rivalSets}',
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              if (!finished) ...[
                const SizedBox(height: 18),
                if (decidingSet) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'DECIDING SET TOSS',
                      style: TextStyle(
                        color: KayaColors.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  SegmentedButton<MatchTeam>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: MatchTeam.kaya,
                        label: Text('KAYA SERVES FIRST'),
                      ),
                      ButtonSegment(
                        value: MatchTeam.rival,
                        label: Text('RIVAL SERVES FIRST'),
                      ),
                    ],
                    selected: {_firstServer},
                    onSelectionChanged: (value) =>
                        setState(() => _firstServer = value.first),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<CourtEnd>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: CourtEnd.left,
                        label: Text('KAYA STARTS LEFT'),
                      ),
                      ButtonSegment(
                        value: CourtEnd.right,
                        label: Text('KAYA STARTS RIGHT'),
                      ),
                    ],
                    selected: {_kayaEnd},
                    onSelectionChanged: (value) =>
                        setState(() => _kayaEnd = value.first),
                  ),
                ] else
                  Text(
                    'Set $nextSetNumber · ${_teamName(_firstServer)} serves first · court ends swap',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: KayaColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    key: const ValueKey('start-next-set'),
                    onPressed: () => widget.onStartNextSet(
                      _firstServer,
                      decidingSet ? _kayaEnd : widget.nextSetKayaEnd,
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      decidingSet
                          ? 'START DECIDING SET'
                          : 'START SET $nextSetNumber',
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                const Text(
                  'Match complete. Review the saved observations or undo the final rally if needed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    key: const ValueKey('return-to-match-history'),
                    onPressed: widget.onViewHistory,
                    icon: const Icon(Icons.history_rounded),
                    label: const Text('BACK TO MATCH HISTORY'),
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

String _teamName(MatchTeam team) => team == MatchTeam.kaya ? 'KAYA' : 'RIVAL';
