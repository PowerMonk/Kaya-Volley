import 'package:flutter/material.dart';

import '../../app/kaya_theme.dart';
import 'domain/live_match.dart';
import 'models/match_settings.dart';
import 'widgets/match_roster_editor.dart';

class MatchSettingsScreen extends StatefulWidget {
  const MatchSettingsScreen({
    required this.initialSettings,
    required this.initialRoster,
    required this.initialStartingLineup,
    required this.currentSetHasEvents,
    required this.reservedJerseyNumbers,
    super.key,
  });

  final MatchSettings initialSettings;
  final List<CourtPlayer> initialRoster;
  final List<CourtPlayer> initialStartingLineup;
  final bool currentSetHasEvents;
  final Set<int> reservedJerseyNumbers;

  @override
  State<MatchSettingsScreen> createState() => _MatchSettingsScreenState();
}

class _MatchSettingsScreenState extends State<MatchSettingsScreen> {
  late MatchSettings _settings;
  final _rosterEditorKey = GlobalKey<MatchRosterEditorState>();

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  void _update({
    int? regularSetPoints,
    int? decidingSetPoints,
    bool? winByTwo,
    int? maxExtraPoints,
    int? maxPlayerChanges,
    int? maxTimeoutsPerSet,
    int? timeoutSeconds,
    int? matchSetCount,
    bool clearExtraPointLimit = false,
  }) {
    setState(() {
      _settings = MatchSettings(
        regularSetPoints: regularSetPoints ?? _settings.regularSetPoints,
        decidingSetPoints: decidingSetPoints ?? _settings.decidingSetPoints,
        winByTwo: winByTwo ?? _settings.winByTwo,
        maxExtraPoints: clearExtraPointLimit
            ? null
            : maxExtraPoints ?? _settings.maxExtraPoints,
        maxPlayerChanges: maxPlayerChanges ?? _settings.maxPlayerChanges,
        maxTimeoutsPerSet: maxTimeoutsPerSet ?? _settings.maxTimeoutsPerSet,
        timeoutSeconds: timeoutSeconds ?? _settings.timeoutSeconds,
        matchSetCount: matchSetCount ?? _settings.matchSetCount,
      );
    });
  }

  void _apply() {
    final selection = _rosterEditorKey.currentState?.validateSelection();
    if (selection == null) return;
    Navigator.of(context).pop(
      MatchSettingsResult(
        settings: _settings,
        roster: selection.roster,
        startingLineup: selection.startingLineup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.shortestSide < 600 || size.width < 760;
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
                      tooltip: 'Back to match',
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
                            'MATCH SETTINGS',
                            style: TextStyle(
                              color: KayaColors.ink,
                              fontSize: compact ? 12 : 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.75,
                            ),
                          ),
                          const Text(
                            'Match format, set rules & timeouts',
                            style: TextStyle(
                              color: KayaColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900 && !compact;
                  final scoreSettings = _SetPointSettingsCard(
                    matchSetCount: _settings.matchSetCount,
                    regularSetPoints: _settings.regularSetPoints,
                    decidingSetPoints: _settings.decidingSetPoints,
                    onMatchSetCountChanged: (value) =>
                        _update(matchSetCount: value),
                    onRegularChanged: (value) =>
                        _update(regularSetPoints: value),
                    onDecidingChanged: (value) =>
                        _update(decidingSetPoints: value),
                  );
                  final overtimeSettings = _OvertimeSettingsCard(
                    winByTwo: _settings.winByTwo,
                    maxExtraPoints: _settings.maxExtraPoints,
                    onWinByTwoChanged: (value) => _update(winByTwo: value),
                    onUnlimitedChanged: (unlimited) => _update(
                      maxExtraPoints: unlimited ? null : 4,
                      clearExtraPointLimit: unlimited,
                    ),
                    onExtraPointsChanged: (value) =>
                        _update(maxExtraPoints: value),
                  );
                  final interruptionSettings = _TimeoutAndChangesSettingsCard(
                    maxTimeoutsPerSet: _settings.maxTimeoutsPerSet,
                    timeoutSeconds: _settings.timeoutSeconds,
                    maxPlayerChanges: _settings.maxPlayerChanges,
                    onTimeoutsChanged: (value) =>
                        _update(maxTimeoutsPerSet: value),
                    onTimeoutDurationChanged: (value) =>
                        _update(timeoutSeconds: value),
                    onPlayerChangesChanged: (value) =>
                        _update(maxPlayerChanges: value),
                  );

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 14 : 22,
                      compact ? 2 : 8,
                      compact ? 14 : 22,
                      18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: scoreSettings),
                              const SizedBox(width: 14),
                              Expanded(child: overtimeSettings),
                            ],
                          )
                        else ...[
                          scoreSettings,
                          const SizedBox(height: 12),
                          overtimeSettings,
                        ],
                        const SizedBox(height: 12),
                        if (wide)
                          Row(
                            children: [
                              Expanded(child: interruptionSettings),
                              const Expanded(child: SizedBox.shrink()),
                            ],
                          )
                        else
                          interruptionSettings,
                        const SizedBox(height: 12),
                        _RulesPreview(settings: _settings),
                        const SizedBox(height: 12),
                        MatchRosterEditor(
                          key: _rosterEditorKey,
                          initialRoster: widget.initialRoster,
                          initialStartingLineup: widget.initialStartingLineup,
                          currentSetHasEvents: widget.currentSetHasEvents,
                          reservedJerseyNumbers: widget.reservedJerseyNumbers,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 22,
                8,
                compact ? 14 : 22,
                compact ? 10 : 16,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const ValueKey('apply-match-settings'),
                  onPressed: _apply,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('APPLY MATCH SETTINGS'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetPointSettingsCard extends StatelessWidget {
  const _SetPointSettingsCard({
    required this.matchSetCount,
    required this.regularSetPoints,
    required this.decidingSetPoints,
    required this.onMatchSetCountChanged,
    required this.onRegularChanged,
    required this.onDecidingChanged,
  });

  final int matchSetCount;
  final int regularSetPoints;
  final int decidingSetPoints;
  final ValueChanged<int> onMatchSetCountChanged;
  final ValueChanged<int> onRegularChanged;
  final ValueChanged<int> onDecidingChanged;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      icon: Icons.scoreboard_rounded,
      title: 'Match format & set points',
      subtitle: 'Choose a best-of format and normal/deciding set targets.',
      child: Column(
        children: [
          _PointStepper(
            keyPrefix: 'match-set-count',
            label: 'Sets in match (best of)',
            value: matchSetCount,
            minimum: 1,
            maximum: 9,
            step: 2,
            onChanged: onMatchSetCountChanged,
          ),
          const Divider(height: 1),
          _PointStepper(
            keyPrefix: 'regular-set-points',
            label: 'Regular sets',
            value: regularSetPoints,
            minimum: 1,
            maximum: 50,
            onChanged: onRegularChanged,
          ),
          const Divider(height: 1),
          _PointStepper(
            keyPrefix: 'deciding-set-points',
            label: 'Deciding set',
            value: decidingSetPoints,
            minimum: 1,
            maximum: 50,
            onChanged: onDecidingChanged,
          ),
        ],
      ),
    );
  }
}

class _OvertimeSettingsCard extends StatelessWidget {
  const _OvertimeSettingsCard({
    required this.winByTwo,
    required this.maxExtraPoints,
    required this.onWinByTwoChanged,
    required this.onUnlimitedChanged,
    required this.onExtraPointsChanged,
  });

  final bool winByTwo;
  final int? maxExtraPoints;
  final ValueChanged<bool> onWinByTwoChanged;
  final ValueChanged<bool> onUnlimitedChanged;
  final ValueChanged<int> onExtraPointsChanged;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      icon: Icons.more_time_rounded,
      title: 'Overtime / deuce',
      subtitle: 'Choose how a tied set is extended.',
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Win by two'),
              subtitle: const Text('At the target, require a two-point lead.'),
              value: winByTwo,
              onChanged: onWinByTwoChanged,
            ),
          ),
          const Divider(height: 1),
          Material(
            color: Colors.transparent,
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Unlimited overtime'),
              subtitle: Text(
                maxExtraPoints == null
                    ? 'Continue until one team leads by two.'
                    : 'Use a maximum extra-point cap instead.',
              ),
              value: maxExtraPoints == null,
              onChanged: winByTwo ? onUnlimitedChanged : null,
            ),
          ),
          if (winByTwo && maxExtraPoints != null) ...[
            const Divider(height: 1),
            _PointStepper(
              keyPrefix: 'max-extra-points',
              label: 'Maximum extra points',
              value: maxExtraPoints!,
              minimum: 0,
              maximum: 20,
              onChanged: onExtraPointsChanged,
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'At the cap, the first team to reach it wins, even with a one-point lead.',
                  style: TextStyle(
                    color: KayaColors.muted,
                    fontSize: 10,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeoutAndChangesSettingsCard extends StatelessWidget {
  const _TimeoutAndChangesSettingsCard({
    required this.maxTimeoutsPerSet,
    required this.timeoutSeconds,
    required this.maxPlayerChanges,
    required this.onTimeoutsChanged,
    required this.onTimeoutDurationChanged,
    required this.onPlayerChangesChanged,
  });

  final int maxTimeoutsPerSet;
  final int timeoutSeconds;
  final int maxPlayerChanges;
  final ValueChanged<int> onTimeoutsChanged;
  final ValueChanged<int> onTimeoutDurationChanged;
  final ValueChanged<int> onPlayerChangesChanged;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      icon: Icons.timer_outlined,
      title: 'Timeouts & player changes',
      subtitle: 'FIVB indoor defaults: two 30-second timeouts and six changes per set.',
      child: Column(
        children: [
          _PointStepper(
            keyPrefix: 'max-timeouts-per-set',
            label: 'Timeouts per set',
            value: maxTimeoutsPerSet,
            minimum: 0,
            maximum: 5,
            onChanged: onTimeoutsChanged,
          ),
          const Divider(height: 1),
          _PointStepper(
            keyPrefix: 'timeout-duration-seconds',
            label: 'Time per timeout (seconds)',
            value: timeoutSeconds,
            minimum: 15,
            maximum: 120,
            step: 15,
            onChanged: onTimeoutDurationChanged,
          ),
          const Divider(height: 1),
          _PointStepper(
            keyPrefix: 'max-player-changes',
            label: 'Player changes per set',
            value: maxPlayerChanges,
            minimum: 0,
            maximum: 15,
            onChanged: onPlayerChangesChanged,
          ),
        ],
      ),
    );
  }
}

class _RulesPreview extends StatelessWidget {
  const _RulesPreview({required this.settings});

  final MatchSettings settings;

  @override
  Widget build(BuildContext context) {
    final regularDeuce = settings.regularSetPoints - 1;
    final extraLimit = settings.maxExtraPoints;
    final summary = !settings.winByTwo
        ? 'First to ${settings.regularSetPoints} wins. No overtime.'
        : extraLimit == null
        ? 'At $regularDeuce–$regularDeuce, continue until a two-point lead.'
        : 'At $regularDeuce–$regularDeuce, continue to a cap of ${settings.regularSetPoints + extraLimit}. First to the cap wins.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KayaColors.blueSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.rule_rounded, color: KayaColors.blue, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RULE PREVIEW',
                  style: TextStyle(
                    color: KayaColors.blue,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Best of ${settings.matchSetCount} · first to ${settings.setsToWin} sets. $summary Regular set target: ${settings.regularSetPoints}; deciding set target: ${settings.decidingSetPoints}. Timeouts: ${settings.maxTimeoutsPerSet} × ${settings.timeoutSeconds}s. Player changes: ${settings.maxPlayerChanges} per set.',
                  style: const TextStyle(
                    color: KayaColors.ink,
                    fontSize: 11,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PointStepper extends StatelessWidget {
  const _PointStepper({
    required this.keyPrefix,
    required this.label,
    required this.value,
    required this.minimum,
    required this.maximum,
    required this.onChanged,
    this.step = 1,
  });

  final String keyPrefix;
  final String label;
  final int value;
  final int minimum;
  final int maximum;
  final ValueChanged<int> onChanged;
  final int step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: KayaColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton.filledTonal(
            key: ValueKey('$keyPrefix-decrease'),
            tooltip: 'Decrease $label',
            onPressed: value - step >= minimum
                ? () => onChanged(value - step)
                : null,
            icon: const Icon(Icons.remove_rounded),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 44,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Text(
                '$value',
                key: ValueKey('$keyPrefix-value-$value'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: KayaColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          IconButton.filledTonal(
            key: ValueKey('$keyPrefix-increase'),
            tooltip: 'Increase $label',
            onPressed: value + step <= maximum
                ? () => onChanged(value + step)
                : null,
            icon: const Icon(Icons.add_rounded),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: KayaColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KayaColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: KayaColors.blue, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: KayaColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: KayaColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
