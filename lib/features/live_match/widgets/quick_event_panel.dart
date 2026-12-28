import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';
import 'match_event_presentation.dart';

enum EventPadLayout { phoneRail, sidePanel, bottomBar, fullCourtBar }

class QuickEventPanel extends StatelessWidget {
  const QuickEventPanel({
    required this.layout,
    required this.lastEvent,
    required this.pendingPlay,
    required this.selectedPlayerName,
    required this.onEventSelected,
    super.key,
  });

  final EventPadLayout layout;
  final MatchEvent? lastEvent;
  final bool pendingPlay;
  final String? selectedPlayerName;
  final ValueChanged<MatchEventType> onEventSelected;

  static const _events = <MatchEventType>[
    MatchEventType.kill,
    MatchEventType.ace,
    MatchEventType.block,
    MatchEventType.blockTouch,
    MatchEventType.opponentError,
    MatchEventType.pass,
    MatchEventType.dig,
    MatchEventType.set,
    MatchEventType.attackError,
    MatchEventType.serveError,
    MatchEventType.kayaPoint,
    MatchEventType.rivalPoint,
  ];

  @override
  Widget build(BuildContext context) {
    final bottomBar =
        layout == EventPadLayout.bottomBar ||
        layout == EventPadLayout.fullCourtBar;
    final phoneRail = layout == EventPadLayout.phoneRail;
    return Container(
      key: ValueKey(switch (layout) {
        EventPadLayout.bottomBar => 'event-bar-bottom',
        EventPadLayout.fullCourtBar => 'event-bar-full-court',
        EventPadLayout.phoneRail => 'event-rail-phone',
        EventPadLayout.sidePanel => 'event-panel-side',
      }),
      padding: EdgeInsets.all(
        phoneRail
            ? 5
            : bottomBar
            ? 7
            : KayaSpace.md,
      ),
      decoration: _panelDecoration(phoneRail: phoneRail, bottomBar: bottomBar),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = switch (layout) {
            EventPadLayout.bottomBar => 4,
            EventPadLayout.fullCourtBar => 6,
            EventPadLayout.phoneRail || EventPadLayout.sidePanel => 2,
          };
          final rows = (_events.length / columns).ceil();
          final showHeading =
              !phoneRail && (!bottomBar || constraints.maxHeight > 136);
          final headingHeight = phoneRail
              ? 0.0
              : bottomBar
              ? 18.0
              : 32.0;
          final headingGap = showHeading ? (bottomBar ? 5.0 : 8.0) : 0.0;
          final gridGap = phoneRail
              ? 4.0
              : bottomBar
              ? 5.0
              : 8.0;
          final availableForGrid =
              constraints.maxHeight -
              (showHeading ? headingHeight + headingGap : 0);
          final tileHeight = ((availableForGrid - gridGap * (rows - 1)) / rows)
              .clamp(
                bottomBar || phoneRail ? 34.0 : 44.0,
                bottomBar
                    ? 60.0
                    : phoneRail
                    ? 48.0
                    : 72.0,
              )
              .toDouble();
          final phoneCellWidth = (constraints.maxWidth - gridGap) / columns;
          final iconOnly = phoneRail && phoneCellWidth < 62;

          return Column(
            children: [
              if (showHeading) ...[
                SizedBox(
                  height: headingHeight,
                  child: bottomBar
                      ? _BottomBarHeading(
                          pendingPlay: pendingPlay,
                          selectedPlayerName: selectedPlayerName,
                        )
                      : _SidePanelHeading(
                          pendingPlay: pendingPlay,
                          selectedPlayerName: selectedPlayerName,
                          lastEvent: lastEvent,
                        ),
                ),
                SizedBox(height: headingGap),
              ],
              SizedBox(
                height: tileHeight * rows + gridGap * (rows - 1),
                child: GridView.builder(
                  key: ValueKey('event-grid-${layout.name}'),
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _events.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: tileHeight,
                    crossAxisSpacing: gridGap,
                    mainAxisSpacing: gridGap,
                  ),
                  itemBuilder: (context, index) {
                    final event = _events[index];
                    return _EventButton(
                      event: event,
                      enabled:
                          pendingPlay ||
                          selectedPlayerName != null ||
                          event.isExplicitPoint,
                      pendingPlay: pendingPlay,
                      iconOnly: iconOnly,
                      layout: layout,
                      onTap:
                          pendingPlay ||
                              selectedPlayerName != null ||
                              event.isExplicitPoint
                          ? () => onEventSelected(event)
                          : null,
                    );
                  },
                ),
              ),
              const Spacer(),
            ],
          );
        },
      ),
    );
  }
}

class _SidePanelHeading extends StatelessWidget {
  const _SidePanelHeading({
    required this.pendingPlay,
    required this.selectedPlayerName,
    required this.lastEvent,
  });

  final bool pendingPlay;
  final String? selectedPlayerName;
  final MatchEvent? lastEvent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          pendingPlay
              ? Icons.sports_volleyball_rounded
              : Icons.touch_app_rounded,
          color: pendingPlay ? KayaColors.orange : KayaColors.muted,
          size: 16,
        ),
        const SizedBox(width: 5),
        Text(
          pendingPlay
              ? 'CHOOSE EVENT'
              : selectedPlayerName != null
              ? 'PLAYER SELECTED · CHOOSE EVENT'
              : 'TAP COURT TO MARK',
          style: const TextStyle(
            color: KayaColors.ink,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.65,
          ),
        ),
        const Spacer(),
        if (selectedPlayerName != null)
          _EventStatusChip(label: selectedPlayerName!, color: KayaColors.blue)
        else if (!pendingPlay && lastEvent != null)
          Flexible(child: _LastEventLabel(event: lastEvent!)),
      ],
    );
  }
}

class _BottomBarHeading extends StatelessWidget {
  const _BottomBarHeading({
    required this.pendingPlay,
    required this.selectedPlayerName,
  });

  final bool pendingPlay;
  final String? selectedPlayerName;

  @override
  Widget build(BuildContext context) {
    final instruction = !pendingPlay && selectedPlayerName == null
        ? 'TAP COURT TO PLACE MARKER'
        : selectedPlayerName == null
        ? 'MARKER READY · CHOOSE EVENT'
        : pendingPlay
        ? 'MARKER READY · ${selectedPlayerName!.toUpperCase()}'
        : 'PLAYER SELECTED · ${selectedPlayerName!.toUpperCase()}';
    return Row(
      children: [
        Icon(
          pendingPlay
              ? Icons.sports_volleyball_rounded
              : Icons.touch_app_rounded,
          color: pendingPlay ? KayaColors.orange : KayaColors.muted,
          size: 14,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            instruction,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: KayaColors.ink,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Text(
          'SCORE CHANGES ON EVENT',
          style: TextStyle(
            color: KayaColors.muted,
            fontSize: 7,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.25,
          ),
        ),
      ],
    );
  }
}

class _LastEventLabel extends StatelessWidget {
  const _LastEventLabel({required this.event});

  final MatchEvent event;

  @override
  Widget build(BuildContext context) {
    final playerName = playerNameForNumber(event.playerNumber);
    final side = switch (event.pointWinner) {
      MatchTeam.kaya => 'Kaya',
      MatchTeam.rival => 'Rival',
      null => null,
    };
    final summary = [?side, event.type.label, ?playerName].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        summary,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: KayaColors.muted,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EventStatusChip extends StatelessWidget {
  const _EventStatusChip({required this.label, required this.color});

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
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _EventButton extends StatelessWidget {
  const _EventButton({
    required this.event,
    required this.enabled,
    required this.pendingPlay,
    required this.iconOnly,
    required this.layout,
    required this.onTap,
  });

  final MatchEventType event;
  final bool enabled;
  final bool pendingPlay;
  final bool iconOnly;
  final EventPadLayout layout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact =
        layout == EventPadLayout.phoneRail ||
        layout == EventPadLayout.bottomBar;
    final color = enabled ? event.color : KayaColors.muted;
    final background = enabled ? event.tint : KayaColors.canvas;
    final scoreDetail = event.isExplicitPoint
        ? ', scores ${event.defaultPointWinner == MatchTeam.kaya ? 'Kaya' : 'Rival'}'
        : event.scoreFromCourtHalf && pendingPlay
        ? ', awards the team opposite the marked half'
        : event.scoreFromCourtHalf && event.defaultPointWinner != null
        ? ', awards ${event.defaultPointWinner == MatchTeam.kaya ? 'Kaya' : 'Rival'} when logged to a player'
        : '';
    final label = enabled
        ? 'Record ${event.label}$scoreDetail'
        : 'Select a player or tap the court to place a marker before choosing ${event.label}';

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Tooltip(
        message: event.label,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.58,
          duration: const Duration(milliseconds: 150),
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(compact ? 10 : 13),
            child: InkWell(
              key: ValueKey('event-${event.name}'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(compact ? 10 : 13),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(compact ? 10 : 13),
                  border: Border.all(
                    color: event.color.withValues(alpha: 0.13),
                  ),
                ),
                child: Center(
                  child: iconOnly
                      ? Icon(event.icon, color: color, size: 19)
                      : Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 3 : 7,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                event.icon,
                                color: color,
                                size: compact ? 14 : 16,
                              ),
                              SizedBox(width: compact ? 3 : 6),
                              Flexible(
                                child: Text(
                                  event.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: compact ? 8 : 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _panelDecoration({
  required bool phoneRail,
  required bool bottomBar,
}) => BoxDecoration(
  color: phoneRail ? Colors.transparent : KayaColors.surface,
  borderRadius: BorderRadius.circular(
    phoneRail
        ? 14
        : bottomBar
        ? 16
        : 20,
  ),
  border: phoneRail ? null : Border.all(color: KayaColors.line),
  boxShadow: phoneRail
      ? const []
      : [
          BoxShadow(
            color: KayaColors.ink.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
);
