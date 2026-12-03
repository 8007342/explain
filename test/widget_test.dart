import 'package:explain/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'EXPLāiN defaults to dark mode, toggles theme, navigates via hamburger, shows hints & watermark',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1280, 960),
          disableAnimations: true,
        ),
        child: ExplainApp(),
      ),
    );
    await tester.pump();

    // Verify Dark Theme is enabled by default
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFF0F1D1C));

    // Toggle to Warm Paper Light Theme and verify (advance AnimatedTheme 250ms)
    await tester.tap(find.byKey(const Key('theme-toggle-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, const Color(0xFFF7F3E9));

    // Verify permanent bottom-right watermark
    expect(find.textContaining('EXPLāiN by Tlatoāni', findRichText: true),
        findsOneWidget);

    // Click Mācron & Tlatoāni for gentle zero-shame hints
    await tester.tap(find.byKey(const Key('hint-macron-button')));
    await tester.pump();
    expect(find.textContaining('Look! Numbers!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hint-tlatoani-button')));
    await tester.pump();
    expect(find.textContaining('Take your time!'), findsOneWidget);

    // Open Tlatoāni's Notes on wide desktop and check misconception & citations
    await tester.tap(find.text('Tlatoāni’s Notes'));
    await tester.pump();
    expect(find.text('TLATOĀNI’S NOTES'), findsOneWidget);
    expect(find.text('PRECISION & MISCONCEPTION CHECK'), findsOneWidget);

    // Open Hamburger menu and jump directly to SQL Planes 3D slide
    await tester.tap(find.byTooltip('Open full navigation menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('SQL PLANES & INNER JOIN'), findsOneWidget);

    await tester.tap(find.text('SQL PLANES & INNER JOIN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('SQL Queries as 3D Planes & Intersections'), findsOneWidget);
    expect(find.text('TABLES TO ATTENTION'), findsOneWidget);
  });

  testWidgets('Playable slide unlocks Concept-as-Portal via Watch Tlatoāni try',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1280, 960),
          disableAnimations: true,
        ),
        child: ExplainApp(),
      ),
    );
    await tester.pump();

    // No generic "Next" button before solving
    expect(find.text('Next'), findsNothing);
    expect(find.text('Ride [4, 2] into Vector Addition →'), findsNothing);

    // Trigger accessible "Watch Tlatoāni try" under reduced motion (instant solve)
    await tester.tap(find.text('Watch Tlatoāni try'));
    await tester.pump();
    await tester.pump();

    // Solved concept transforms into the portal advancing to Tip-to-Tail Vectors
    expect(find.text('Ride [4, 2] into Vector Addition →'), findsOneWidget);
    await tester.tap(find.text('Ride [4, 2] into Vector Addition →'));
    await tester.pump();

    expect(find.text('Adding Arrows: [arrow₁, arrow₂, ...]'), findsOneWidget);
  });
}
