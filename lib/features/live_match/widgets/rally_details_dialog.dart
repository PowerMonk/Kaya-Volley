import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';
import 'match_event_presentation.dart';
import 'rally_court_map.dart';

class RallyDetailsDialog extends StatelessWidget {
  const RallyDetailsDialog({
    required this.selectedEvent,
    required this.rallyEvents,
    required this.undoneEventIds,
    required this.players,
    super.key,
  });

  final MatchEvent selectedEvent;
  final List<MatchEvent> rallyEvents;
  final Set<int> undoneEventIds;
  final List<CourtPlayer> players;

  @override
  Widget build(BuildContext context) {
    final pointEvents = rallyEvents
        .where((event) => event.pointWinner != null)
        .toList();
    final scoringEvent =
        pointEvents
            .where((event) => !undoneEventIds.contains(event.id))
            .lastOrNull ??
        pointEvents.lastOrNull;
    final resultEvent = scoringEvent ?? selectedEvent;
    final mapEvent = resultEvent.courtLocation != null
        ? resultEvent
        : selectedEvent;
    final pointUndone =
        scoringEvent != null && undoneEventIds.contains(scoringEvent.id);
    final pointLabel = pointUndone
        ? 'This point was undone'
        : switch (resultEvent.pointWinner) {
            MatchTeam.kaya => 'Kaya scored the point',
            MatchTeam.rival => 'Rival scored the point',
            null => 'No point was awarded by this event',
          };
    final score =
        resultEvent.kayaPointsAfter == null ||
            resultEvent.rivalPointsAfter == null
        ? 'Score unavailable for this imported event'
        : 'Score ${resultEvent.kayaPointsAfter}–${resultEvent.rivalPointsAfter}';
    final playerName = playerNameForNumber(
      resultEvent.playerNumber,
      players: players,
    );
    final actor = playerName == null
        ? null
        : '$playerName · #${resultEvent.playerNumber}';
    final location = mapEvent.courtLocation;
    final mapIsScoringLocation =
        location != null && scoringEvent?.courtLocation != null;
    final courtSide = location == null
        ? 'No court marker recorded for this rally'
        : '${location.team == MatchTeam.kaya ? 'Kaya' : 'Rival'} court · '
              '${mapIsScoringLocation ? 'point location' : 'selected event location'} · '
              'captured at ${location.teamEndAtCapture.name} end';
    final rotationContext =
        'Kaya rotation ${resultEvent.kayaRotationAtStart} · '
        'Rival rotation ${resultEvent.rivalRotationAtStart} · '
        '${resultEvent.servingTeamAtStart == MatchTeam.kaya ? 'Kaya' : 'Rival'} serving';

    return Dialog(
      key: const ValueKey('rally-details-dialog'),
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'SET ${selectedEvent.setNumber} · RALLY ${selectedEvent.rallyNumber}',
                      style: const TextStyle(
                        color: KayaColors.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close rally details',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${resultEvent.type.label} · $pointLabel',
                style: const TextStyle(
                  color: KayaColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                [score, ?actor].join(' · '),
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                courtSide,
                style: const TextStyle(
                  color: KayaColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                rotationContext,
                style: const TextStyle(
                  color: KayaColors.blue,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                key: ValueKey('rally-court-fade-${selectedEvent.id}'),
                tween: Tween<double>(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 360),
                curve: Curves.easeOutCubic,
                builder: (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: RallyCourtMap(location: location),
              ),
              const SizedBox(height: 16),
              const Text(
                'RALLY EVENTS',
                style: TextStyle(
                  color: KayaColors.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.65,
                ),
              ),
              const SizedBox(height: 7),
              for (final event in rallyEvents)
                _RallyEventLine(
                  event: event,
                  players: players,
                  undone: undoneEventIds.contains(event.id),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('CLOSE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RallyEventLine extends StatelessWidget {
  const _RallyEventLine({
    required this.event,
    required this.players,
    required this.undone,
  });

  final MatchEvent event;
  final List<CourtPlayer> players;
  final bool undone;

  @override
  Widget build(BuildContext context) {
    final player = playerNameForNumber(event.playerNumber, players: players);
    final score =
        event.kayaPointsAfter == null || event.rivalPointsAfter == null
        ? 'score unavailable'
        : '${event.kayaPointsAfter}–${event.rivalPointsAfter}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(event.type.icon, size: 15, color: event.type.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              [
                event.type.label,
                if (player != null) '$player #${event.playerNumber}',
              ].join(' · '),
              style: TextStyle(
                color: KayaColors.ink,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                decoration: undone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Text(
            score,
            style: const TextStyle(
              color: KayaColors.muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (undone) ...[
            const SizedBox(width: 7),
            const Text(
              'UNDONE',
              style: TextStyle(
                color: KayaColors.orange,
                fontSize: 7,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
