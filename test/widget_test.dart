import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/app/kaya_theme.dart';
import 'package:kaya_volley/features/live_match/data/match_repository.dart';
import 'package:kaya_volley/features/live_match/live_match_screen.dart';
import 'package:kaya_volley/features/live_match/models/live_match.dart';
import 'package:kaya_volley/features/live_match/match_heatmap_screen.dart';
import 'package:kaya_volley/features/live_match/match_settings_screen.dart';
import 'package:kaya_volley/features/live_match/match_stats_screen.dart';
import 'package:kaya_volley/features/live_match/widgets/set_outcome_panel.dart';
import 'package:kaya_volley/features/live_match/widgets/stats_section_selector.dart';

void main() {
  testWidgets('court tap places a marker without awarding a point', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    // Choosing an event before placing a marker is intentionally a no-op.
    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pump();
    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);

    final court = tester.getRect(find.byKey(const ValueKey('court-surface')));
    await tester.tapAt(
      Offset(court.left + court.width * 0.20, court.top + court.height * 0.62),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('pending-ball-marker')), findsOneWidget);
    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
    expect(_score(tester, 'rival-score', '10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('marked court half determines which team scored', (tester) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await _tapCourt(tester, x: 0.23, y: 0.61);
    expect(find.byKey(const ValueKey('pending-ball-marker')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pumpAndSettle();

    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
    expect(_score(tester, 'rival-score', '11'), findsOneWidget);
    expect(find.byKey(const ValueKey('pending-ball-marker')), findsNothing);
    expect(find.text('ROTATION 1'), findsOneWidget);
    expect(find.text('RIVAL SERVING'), findsOneWidget);
    expect(find.byKey(const ValueKey('serving-player-1')), findsNothing);

    await _tapCourt(tester, x: 0.77, y: 0.61);
    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pumpAndSettle();
    expect(_score(tester, 'kaya-score', '13'), findsOneWidget);
    expect(_score(tester, 'rival-score', '11'), findsOneWidget);
    expect(find.text('ROTATION 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('serving-player-4')), findsOneWidget);
    expect(find.textContaining('Kaya · Kill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'non-scoring play logs a selected player without changing score',
    (tester) async {
      _useViewport(tester, const Size(1280, 800));
      await _pumpLiveMatch(tester);

      await tester.tap(find.byKey(const ValueKey('select-player-4')));
      await tester.pump();
      await _tapCourt(tester, x: 0.22, y: 0.61);
      await tester.tap(find.byKey(const ValueKey('event-pass')));
      await tester.pumpAndSettle();

      expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
      expect(_score(tester, 'rival-score', '10'), findsOneWidget);
      expect(find.textContaining('Pass · Valeria'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('generic point actions explicitly award their named side', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await _tapCourt(tester, x: 0.77, y: 0.62);
    await tester.tap(find.byKey(const ValueKey('event-rivalPoint')));
    await tester.pumpAndSettle();

    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
    expect(_score(tester, 'rival-score', '11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a serving-team point keeps the same server and does not rotate',
    (tester) async {
      _useViewport(tester, const Size(1280, 800));
      await _pumpLiveMatch(tester);

      expect(find.text('ROTATION 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('serving-player-1')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('event-kayaPoint')));
      await tester.pumpAndSettle();

      expect(_score(tester, 'kaya-score', '13'), findsOneWidget);
      expect(find.text('ROTATION 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('serving-player-1')), findsOneWidget);
    },
  );

  testWidgets('selected player enables events without a court marker', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await tester.tap(find.byKey(const ValueKey('select-player-4')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('event-block')));
    await tester.pumpAndSettle();

    expect(_score(tester, 'kaya-score', '13'), findsOneWidget);
    expect(find.textContaining('Kaya · Block point · Valeria'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected player can be credited on an explicit rival point', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await tester.tap(find.byKey(const ValueKey('select-player-4')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('event-rivalPoint')));
    await tester.pumpAndSettle();

    expect(_score(tester, 'rival-score', '11'), findsOneWidget);
    expect(find.textContaining('Rival · Rival +1 · Valeria'), findsOneWidget);
  });

  testWidgets('undo removes a pending marker without changing score', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await _tapCourt(tester, x: 0.24, y: 0.62);
    expect(find.byKey(const ValueKey('pending-ball-marker')), findsOneWidget);
    await tester.tap(find.byTooltip('Undo last action'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('pending-ball-marker')), findsNothing);
    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'side-out rotation and its score/service changes undo atomically',
    (tester) async {
      _useViewport(tester, const Size(1280, 800));
      await _pumpLiveMatch(tester);

      expect(find.text('ROTATION 1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('event-rivalPoint')));
      await tester.pumpAndSettle();
      expect(_score(tester, 'rival-score', '11'), findsOneWidget);
      expect(find.text('RIVAL SERVING'), findsOneWidget);
      expect(find.text('ROTATION 1'), findsOneWidget);

      await _tapCourt(tester, x: 0.77, y: 0.61);
      await tester.tap(find.byKey(const ValueKey('event-kill')));
      await tester.pumpAndSettle();

      expect(_score(tester, 'kaya-score', '13'), findsOneWidget);
      expect(find.text('ROTATION 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('serving-player-4')), findsOneWidget);
      expect(find.textContaining('Kaya · Kill'), findsOneWidget);

      await tester.tap(find.byTooltip('Undo last action'));
      await tester.pumpAndSettle();

      expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
      expect(_score(tester, 'rival-score', '11'), findsOneWidget);
      expect(find.text('ROTATION 1'), findsOneWidget);
      expect(find.text('RIVAL SERVING'), findsOneWidget);
      expect(find.byKey(const ValueKey('pending-ball-marker')), findsOneWidget);
      expect(find.byKey(const ValueKey('serving-player-4')), findsNothing);
      expect(find.textContaining('Rival +1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('court coordinates stay team-relative when ends switch', () {
    final beforeSwitch = CourtLocation.fromNormalizedScreenPoint(
      screenPosition: const CourtCoordinate(0.25, 0.25),
      kayaEnd: CourtEnd.left,
    );
    final afterSwitch = CourtLocation.fromNormalizedScreenPoint(
      screenPosition: const CourtCoordinate(0.75, 0.75),
      kayaEnd: CourtEnd.right,
    );

    expect(beforeSwitch.team, MatchTeam.kaya);
    expect(beforeSwitch.position.x, closeTo(0.5, 0.0001));
    expect(beforeSwitch.position.y, closeTo(0.25, 0.0001));
    expect(afterSwitch.team, MatchTeam.kaya);
    expect(afterSwitch.position.x, closeTo(beforeSwitch.position.x, 0.0001));
    expect(afterSwitch.position.y, closeTo(beforeSwitch.position.y, 0.0001));
    expect(beforeSwitch.teamEndAtCapture, CourtEnd.left);
    expect(afterSwitch.teamEndAtCapture, CourtEnd.right);
    expect(
      beforeSwitch.toNormalizedScreenPoint(kayaEnd: CourtEnd.right).x,
      closeTo(0.75, 0.0001),
    );
    expect(
      beforeSwitch.toNormalizedScreenPoint(kayaEnd: CourtEnd.right).y,
      closeTo(0.75, 0.0001),
    );
  });

  testWidgets('swap-ends control changes court team orientation', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    final initialCourt = tester.getRect(
      find.byKey(const ValueKey('court-surface')),
    );
    await _tapCourt(tester, x: 0.25, y: 0.25);
    await tester.pumpAndSettle();
    final markerBefore = tester.getCenter(
      find.byKey(const ValueKey('pending-ball-marker')),
    );
    expect(markerBefore.dx, lessThan(initialCourt.center.dx));

    await tester.tap(find.byKey(const ValueKey('swap-court-ends')));
    await tester.pumpAndSettle();
    final currentCourt = tester.getRect(
      find.byKey(const ValueKey('court-surface')),
    );
    final markerAfter = tester.getCenter(
      find.byKey(const ValueKey('pending-ball-marker')),
    );
    expect(markerAfter.dx, greaterThan(currentCourt.center.dx));
    expect(markerAfter.dy, greaterThan(currentCourt.center.dy));

    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pumpAndSettle();
    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);
    expect(_score(tester, 'rival-score', '11'), findsOneWidget);
    expect(find.textContaining('Rival · Kill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stats and heatmap buttons open separate screens', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    expect(find.byType(MatchStatsScreen), findsNothing);
    await tester.tap(find.byKey(const ValueKey('open-stats')));
    await tester.pumpAndSettle();
    expect(find.byType(MatchStatsScreen), findsOneWidget);
    expect(find.byType(MatchHeatmapScreen), findsNothing);
    expect(find.text('MATCH OBSERVATIONS'), findsOneWidget);
    expect(find.text('Reception is turning into points'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('stats-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-heatmap')));
    await tester.pumpAndSettle();
    expect(find.byType(MatchStatsScreen), findsNothing);
    expect(find.byType(MatchHeatmapScreen), findsOneWidget);
    expect(find.text('POINT HEATMAP'), findsOneWidget);
    expect(find.text('2 Plotted'), findsOneWidget);
    expect(find.text('0 Unlocated'), findsOneWidget);
    expect(find.text('KAYA HALF'), findsOneWidget);
    expect(find.text('RIVAL HALF'), findsOneWidget);
    expect(find.text('NET'), findsOneWidget);
    expect(find.text('BACK ROW'), findsNWidgets(2));
    expect(find.text('FRONT ROW · 3M'), findsNWidgets(2));
    expect(
      tester.getRect(find.byKey(const ValueKey('heatmap-team-switch'))).height,
      greaterThanOrEqualTo(60),
    );

    final court = tester.getRect(
      find.byKey(const ValueKey('point-heatmap-court')),
    );
    expect(tester.getRect(find.text('KAYA HALF')).left, court.left);
    expect(tester.getRect(find.text('RIVAL HALF')).right, court.right);
    await tester.tapAt(
      Offset(court.left + court.width * 0.60, court.top + court.height * 0.83),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Kaya points · Rival court · Zone 4 · 1 point'),
      findsOneWidget,
    );

    final indicatorStart = tester.getRect(
      find.byKey(const ValueKey('heatmap-sliding-indicator')),
    );
    expect(
      tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
      const Duration(milliseconds: 320),
    );
    await tester.tap(find.byKey(const ValueKey('heatmap-team-rival')));
    await tester.pumpAndSettle();
    final indicatorEnd = tester.getRect(
      find.byKey(const ValueKey('heatmap-sliding-indicator')),
    );
    expect(indicatorEnd.left, greaterThan(indicatorStart.left));
    await tester.tapAt(
      Offset(court.left + court.width * 0.15, court.top + court.height * 0.15),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Rival points · Kaya court · Zone 5 · 0 points'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stats log audits undo and its selected indicator slides', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await _tapCourt(tester, x: 0.23, y: 0.61);
    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Undo last action'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-stats')));
    await tester.pumpAndSettle();

    final indicatorStart = tester.getRect(
      find.byKey(const ValueKey('stats-sliding-indicator')),
    );
    expect(
      tester
          .widget<AnimatedAlign>(
            find.byKey(const ValueKey('stats-sliding-align')),
          )
          .duration,
      const Duration(milliseconds: 300),
    );
    await tester.tap(find.byKey(const ValueKey('stats-section-players')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .widget<StatsSectionSelector>(find.byType(StatsSectionSelector))
          .selected,
      StatsSection.players,
    );
    expect(
      tester
          .widget<AnimatedAlign>(
            find.byKey(const ValueKey('stats-sliding-align')),
          )
          .alignment
          .resolve(TextDirection.ltr)
          .x,
      closeTo(-1 / 3, 0.0001),
    );
    await tester.pumpAndSettle();
    final indicatorEnd = tester.getRect(
      find.byKey(const ValueKey('stats-sliding-indicator')),
    );
    expect(indicatorEnd.left, greaterThan(indicatorStart.left));

    await tester.tap(find.byKey(const ValueKey('stats-section-log')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('match-log-panel')), findsOneWidget);
    expect(find.text('Rival point · Kill'), findsOneWidget);
    expect(find.text('Undo · Rival point · Kill'), findsOneWidget);
    expect(find.text('UNDONE'), findsOneWidget);
    expect(find.textContaining('on Kaya court'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings update the set target and detect a winner', (
    tester,
  ) async {
    _useViewport(tester, const Size(1280, 800));
    await _pumpLiveMatch(tester);

    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(MatchSettingsScreen), findsOneWidget);

    for (var index = 0; index < 13; index++) {
      await tester.tap(
        find.byKey(const ValueKey('regular-set-points-decrease')),
      );
      await tester.pumpAndSettle();
    }
    expect(
      find.byKey(const ValueKey('regular-set-points-value-12')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('apply-match-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SetOutcomePanel), findsOneWidget);
    expect(find.text('KAYA WINS SET 2'), findsOneWidget);
    expect(_score(tester, 'kaya-score', '12'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('start-next-set')));
    await tester.pumpAndSettle();
    expect(find.byType(SetOutcomePanel), findsNothing);
    expect(find.text('RIVAL SERVING'), findsOneWidget);
    expect(find.text('ROTATION 1'), findsOneWidget);
    final setNumber = tester.widget<Text>(
      find.byKey(const ValueKey('current-set-number')),
    );
    expect(setNumber.data, '3');
  });

  testWidgets('settings screen fits a landscape phone', (tester) async {
    _useViewport(tester, const Size(667, 375));
    await _pumpLiveMatch(tester);

    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pumpAndSettle();

    expect(find.text('MATCH SETTINGS'), findsOneWidget);
    expect(find.byKey(const ValueKey('apply-match-settings')), findsOneWidget);

    for (var index = 0; index < 13; index++) {
      await tester.tap(
        find.byKey(const ValueKey('regular-set-points-decrease')),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('apply-match-settings')));
    await tester.pumpAndSettle();
    expect(find.byType(SetOutcomePanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone landscape uses a 75-percent court and right icon rail', (
    tester,
  ) async {
    _useViewport(tester, const Size(667, 375));
    await _pumpLiveMatch(tester);
    await tester.pumpAndSettle();

    final court = tester.getRect(find.byKey(const ValueKey('court-surface')));
    final rail = tester.getRect(find.byKey(const ValueKey('event-rail-phone')));
    expect(rail.left, greaterThanOrEqualTo(court.right));
    expect(court.width, greaterThanOrEqualTo(667 * 0.75));
    final eventGrid = tester.widget<GridView>(
      find.byKey(const ValueKey('event-grid-phoneRail')),
    );
    expect(
      (eventGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      2,
    );
    expect(find.byKey(const ValueKey('event-grid-phoneRail')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'phone layout toggle switches between rail and scrollable court',
    (tester) async {
      _useViewport(tester, const Size(667, 375));
      await _pumpLiveMatch(tester);

      await tester.tap(find.byKey(const ValueKey('toggle-court-layout')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('phone-full-court-scroll')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('event-rail-phone')), findsNothing);
      expect(
        find.byKey(const ValueKey('event-bar-full-court')),
        findsOneWidget,
      );
      final fullCourtGrid = tester.widget<GridView>(
        find.byKey(const ValueKey('event-grid-fullCourtBar')),
      );
      expect(
        (fullCourtGrid.gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        6,
      );

      await tester.tap(find.byKey(const ValueKey('toggle-court-layout')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('event-rail-phone')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('iPad mini landscape puts the court above the event bar', (
    tester,
  ) async {
    _useViewport(tester, const Size(1024, 768));
    await _pumpLiveMatch(tester);
    await tester.pumpAndSettle();

    final court = tester.getRect(find.byKey(const ValueKey('court-panel')));
    final eventBar = tester.getRect(
      find.byKey(const ValueKey('event-bar-bottom')),
    );
    expect(eventBar.top, greaterThanOrEqualTo(court.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone heatmap fits the compact viewport', (tester) async {
    const phoneSize = Size(667, 375);
    _useViewport(tester, phoneSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: KayaTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: phoneSize,
            textScaler: TextScaler.linear(1.2),
          ),
          child: LiveMatchScreen(repository: InMemoryMatchRepository()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-heatmap')));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('point-heatmap-court')), findsOneWidget);
    expect(find.text('KAYA POINTS'), findsOneWidget);
    expect(find.text('RIVAL POINTS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large tablet heatmap is capped to fit its viewport', (
    tester,
  ) async {
    const tabletSize = Size(1848, 1200);
    _useViewport(tester, tabletSize);
    await _pumpLiveMatch(tester);
    await tester.tap(find.byKey(const ValueKey('open-heatmap')));
    await tester.pumpAndSettle();

    final court = tester.getRect(
      find.byKey(const ValueKey('point-heatmap-court')),
    );
    expect(court.height, lessThanOrEqualTo(tabletSize.height * 0.56));
    expect(tester.takeException(), isNull);
  });
}

void _useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpLiveMatch(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: KayaTheme.light(),
      home: LiveMatchScreen(repository: InMemoryMatchRepository()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapCourt(
  WidgetTester tester, {
  required double x,
  required double y,
}) async {
  final court = tester.getRect(find.byKey(const ValueKey('court-surface')));
  await tester.tapAt(
    Offset(court.left + court.width * x, court.top + court.height * y),
  );
  await tester.pump();
}

Finder _score(WidgetTester tester, String key, String value) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(value));
