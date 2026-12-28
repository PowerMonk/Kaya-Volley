import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';

enum StatsSection { team, players, rotations, log }

class StatsSectionSelector extends StatelessWidget {
  const StatsSectionSelector({
    required this.selected,
    required this.onSelected,
    required this.compact,
    super.key,
  });

  final StatsSection selected;
  final ValueChanged<StatsSection> onSelected;
  final bool compact;

  static const _sections = <StatsSection>[
    StatsSection.team,
    StatsSection.players,
    StatsSection.rotations,
    StatsSection.log,
  ];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      key: const ValueKey('stats-section-selector'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        border: Border.all(color: KayaColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: SizedBox(
        height: compact ? 40 : 46,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sectionWidth = constraints.maxWidth / _sections.length;
            final alignmentX = _sections.length == 1
                ? 0.0
                : -1 + 2 * _sections.indexOf(selected) / (_sections.length - 1);
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: AnimatedAlign(
                    key: const ValueKey('stats-sliding-align'),
                    alignment: Alignment(alignmentX, 0),
                    curve: Curves.easeInOutCubic,
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    child: SizedBox(
                      width: sectionWidth,
                      height: constraints.maxHeight,
                      child: DecoratedBox(
                        key: const ValueKey('stats-sliding-indicator'),
                        decoration: BoxDecoration(
                          color: KayaColors.blueSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: KayaColors.blue.withValues(alpha: 0.22),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final section in _sections)
                      Expanded(
                        child: _StatsSectionOption(
                          section: section,
                          selected: section == selected,
                          compact: compact,
                          onTap: () => onSelected(section),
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

class _StatsSectionOption extends StatelessWidget {
  const _StatsSectionOption({
    required this.section,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final StatsSection section;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = switch (section) {
      StatsSection.team => 'TEAM',
      StatsSection.players => 'PLAYERS',
      StatsSection.rotations => 'ROTATIONS',
      StatsSection.log => 'LOG',
    };
    final icon = switch (section) {
      StatsSection.team => Icons.groups_2_outlined,
      StatsSection.players => Icons.person_outline_rounded,
      StatsSection.rotations => Icons.sync_alt_rounded,
      StatsSection.log => Icons.receipt_long_outlined,
    };

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('stats-section-${section.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: compact ? 14 : 16,
                  color: selected ? KayaColors.blue : KayaColors.muted,
                ),
                SizedBox(width: compact ? 3 : 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? KayaColors.blue : KayaColors.muted,
                      fontSize: compact ? 8 : 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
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
