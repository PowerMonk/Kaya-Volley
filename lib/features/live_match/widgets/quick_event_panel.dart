import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';
import '../models/live_match.dart';

class QuickEventPanel extends StatelessWidget {
  const QuickEventPanel({
    required this.lastEvent,
    required this.onEventSelected,
    super.key,
  });

  final MatchEvent? lastEvent;
  final ValueChanged<MatchEventType> onEventSelected;

  static const _events = <MatchEventType>[
    MatchEventType.kill,
    MatchEventType.ace,
    MatchEventType.block,
    MatchEventType.opponentError,
    MatchEventType.pass,
    MatchEventType.dig,
    MatchEventType.set,
    MatchEventType.attackError,
    MatchEventType.serveError,
    MatchEventType.opponentPoint,
  ];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 900;

    return Container(
      padding: EdgeInsets.all(compact ? 10 : KayaSpace.md),
      decoration: _panelDecoration(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final headingHeight = compact ? 28.0 : 34.0;
          final gridGap = compact ? 6.0 : 8.0;
          final availableForTiles =
              constraints.maxHeight - headingHeight - (compact ? 7 : 10);
          final tileHeight = ((availableForTiles - 4 * gridGap) / 5)
              .clamp(compact ? 38.0 : 46.0, 68.0)
              .toDouble();

          return Column(
            children: [
              SizedBox(
                height: headingHeight,
                child: Row(
                  children: [
                    const Expanded(child: _QuickEntryHeading(compact: true)),
                    if (lastEvent != null)
                      Flexible(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 190),
                          switchInCurve: Curves.easeOutCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.12),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: _LastEventLabel(
                            event: lastEvent!,
                            key: ValueKey(lastEvent!.recordedAt),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: compact ? 7 : 10),
              SizedBox(
                height: tileHeight * 5 + gridGap * 4,
                child: GridView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _events.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisExtent: tileHeight,
                    crossAxisSpacing: gridGap,
                    mainAxisSpacing: gridGap,
                  ),
                  itemBuilder: (context, index) {
                    final event = _events[index];
                    return _EventButton(
                      event: event,
                      onTap: () => onEventSelected(event),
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

class _QuickEntryHeading extends StatelessWidget {
  const _QuickEntryHeading({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.bolt_rounded, color: KayaColors.orange, size: 16),
        const SizedBox(width: 5),
        Text(
          compact ? 'QUICK ENTRY' : 'QUICK EVENT ENTRY',
          style: const TextStyle(
            color: KayaColors.ink,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _LastEventLabel extends StatelessWidget {
  const _LastEventLabel({required this.event, super.key});

  final MatchEvent event;

  @override
  Widget build(BuildContext context) {
    final playerName = playerNameForNumber(event.playerNumber);
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: KayaColors.canvas,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        playerName == null
            ? event.type.label
            : '$playerName · ${event.type.label}',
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

class _EventButton extends StatefulWidget {
  const _EventButton({required this.event, required this.onTap});

  final MatchEventType event;
  final VoidCallback onTap;

  @override
  State<_EventButton> createState() => _EventButtonState();
}

class _EventButtonState extends State<_EventButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    return Semantics(
      button: true,
      label: 'Record ${event.label}',
      child: GestureDetector(
        key: ValueKey('event-${event.name}'),
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: event.tint,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: event.color.withValues(alpha: _pressed ? 0.28 : 0.12),
              ),
              boxShadow: _pressed
                  ? const []
                  : [
                      BoxShadow(
                        color: event.color.withValues(alpha: 0.055),
                        blurRadius: 7,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(event.icon, color: event.color, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    event.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: event.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.05,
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

BoxDecoration _panelDecoration() => BoxDecoration(
  color: KayaColors.surface,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: KayaColors.line),
  boxShadow: [
    BoxShadow(
      color: KayaColors.ink.withValues(alpha: 0.035),
      blurRadius: 16,
      offset: const Offset(0, 5),
    ),
  ],
);
