import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaya_volley/app/kaya_theme.dart';
import 'package:kaya_volley/features/live_match/live_match_screen.dart';

void main() {
  testWidgets('records a quick event and updates the score', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: KayaTheme.light(), home: const LiveMatchScreen()),
    );

    expect(find.text('12'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('event-kill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('kaya-score')),
        matching: find.text('13'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('rotation advances the lineup with a visible rotation state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: KayaTheme.light(), home: const LiveMatchScreen()),
    );

    expect(find.text('ROTATION 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rotate-lineup')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('ROTATION 2'), findsOneWidget);
  });

  testWidgets('insights are opened only from the coach action', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: KayaTheme.light(), home: const LiveMatchScreen()),
    );

    expect(find.text('Match opportunities'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('open-insights')));
    await tester.pumpAndSettle();

    expect(find.text('Match opportunities'), findsOneWidget);
    expect(find.text('SAMPLE DATA'), findsOneWidget);
  });

  testWidgets('compact landscape layout fits a phone viewport', (tester) async {
    tester.view.physicalSize = const Size(667, 375);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: KayaTheme.light(), home: const LiveMatchScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rotate-lineup')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-insights')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
