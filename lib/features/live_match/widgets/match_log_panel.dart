import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../domain/live_match.dart';
import 'match_event_presentation.dart';

class MatchLogPanel extends StatelessWidget {
  const MatchLogPanel({
    required this.entries,
    required this.undoneEventIds,
    required this.players,
    required this.onEventTap,
    required this.compact,
    super.key,
  });

  final List<MatchLogEntry> entries;
  final Set<int> undoneEventIds;
  final List<CourtPlayer> players;
  final ValueChanged<MatchEvent> onEventTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final newestFirst = entries.reversed.toList(growable: false);
    final eventsById = <int, MatchEvent>{};
    for (final entry in entries) {
      final event = entry.event;
      if (event != null) eventsById[entry.id] = event;
    }

    return Container(
      key: const ValueKey('match-log-panel'),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 12 : 16,
              compact ? 9 : 12,
              compact ? 12 : 16,
              compact ? 7 : 10,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: KayaColors.blue,
                  size: 16,
                ),
                const SizedBox(width: 7),
                const Text(
                  'MATCH LOG',
                  style: TextStyle(
                    color: KayaColors.ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                const Spacer(),
                Text(
                  '${entries.length} ${entries.length == 1 ? 'ENTRY' : 'ENTRIES'}',
                  style: const TextStyle(
                    color: KayaColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.35,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: KayaColors.line),
          Expanded(
            child: newestFirst.isEmpty
                ? const Center(
                    child: Text(
                      'No match events recorded yet.',
                      style: TextStyle(color: KayaColors.muted, fontSize: 11),
                    ),
                  )
                : ListView.separated(
                    key: const ValueKey('match-log-list'),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 12,
                      vertical: 5,
                    ),
                    itemCount: newestFirst.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: 31,
                      color: KayaColors.line.withValues(alpha: 0.8),
                    ),
                    itemBuilder: (context, index) => _MatchLogRow(
                      entry: newestFirst[index],
                      entriesById: eventsById,
                      undoneEventIds: undoneEventIds,
                      players: players,
                      onEventTap: onEventTap,
                      compact: compact,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MatchLogRow extends StatelessWidget {
  const _MatchLogRow({
    required this.entry,
    required this.entriesById,
    required this.undoneEventIds,
    required this.players,
    required this.onEventTap,
    required this.compact,
  });

  final MatchLogEntry entry;
  final Map<int, MatchEvent> entriesById;
  final Set<int> undoneEventIds;
  final List<CourtPlayer> players;
  final ValueChanged<MatchEvent> onEventTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final event = entry.event;
    final isUndo = entry.kind == MatchLogEntryKind.undo;
    final isUndone = event != null && undoneEventIds.contains(event.id);
    final icon = isUndo ? Icons.undo_rounded : event!.type.icon;
    final accent = isUndo
        ? KayaColors.orange
        : event!.pointWinner == MatchTeam.rival
        ? KayaColors.orange
        : event.pointWinner == MatchTeam.kaya
        ? KayaColors.blue
        : event.type.color;

    return Opacity(
      opacity: isUndone ? 0.55 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: event == null ? null : () => onEventTap(event),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 5 : 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 25,
                  height: 25,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 14, color: accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUndo
                            ? _undoDescription(entry, entriesById)
                            : _eventHeadline(event!),
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: KayaColors.ink,
                          fontSize: compact ? 9 : 11,
                          fontWeight: FontWeight.w800,
                          decoration: isUndone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (event != null)
                        Text(
                          _eventDetails(event, players),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: KayaColors.muted,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _timeLabel(event?.recordedAt ?? entry.recordedAt!),
                      style: const TextStyle(
                        color: KayaColors.muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isUndone)
                      const Text(
                        'UNDONE',
                        style: TextStyle(
                          color: KayaColors.orange,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.35,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _eventHeadline(MatchEvent event) {
  final team = switch (event.pointWinner) {
    MatchTeam.kaya => 'Kaya point',
    MatchTeam.rival => 'Rival point',
    null => 'No point',
  };
  return '$team · ${event.type.label}';
}

String _eventDetails(MatchEvent event, List<CourtPlayer> players) {
  final location = event.courtLocation;
  final side = location == null
      ? 'No court location'
      : 'on ${location.team == MatchTeam.kaya ? 'Kaya' : 'Rival'} court';
  final player = playerNameForNumber(event.playerNumber, players: players);
  final actor = player == null ? '' : ' · $player #${event.playerNumber}';
  final score = event.kayaPointsAfter == null || event.rivalPointsAfter == null
      ? 'score unavailable'
      : 'score ${event.kayaPointsAfter}–${event.rivalPointsAfter}';
  return 'Set ${event.setNumber} · Rally ${event.rallyNumber} · $score · $side$actor';
}

String _undoDescription(MatchLogEntry entry, Map<int, MatchEvent> eventsById) {
  final target = entry.undoTarget;
  if (target == MatchUndoTarget.rallyEvent) {
    final event = eventsById[entry.targetId];
    if (event != null) return 'Undo · ${_eventHeadline(event)}';
  }
  final description = switch (target) {
    MatchUndoTarget.rallyEvent => 'last rally event',
    MatchUndoTarget.courtMarker => 'court marker',
    MatchUndoTarget.playerSelection => 'player selection',
    MatchUndoTarget.courtEnds => 'court-end change',
    MatchUndoTarget.settings => 'match settings change',
    MatchUndoTarget.nextSet => 'next-set transition',
    MatchUndoTarget.substitution => 'player substitution',
    null => 'last action',
  };
  return 'Undo · $description';
}

String _timeLabel(DateTime dateTime) =>
    '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
