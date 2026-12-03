import 'package:explain/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Zero-scroll 1280x720 storybook starts at Linear Preservation, toggles dark/light, shows hints & watermark',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1280, 720),
          disableAnimations: true,
        ),
        child: ExplainApp(),
      ),
    );
    await tester.pump();

    // Starts on Slide 1: Linear Algebra -> Straight Lines Stay Straight (Dark Mode default)
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFF0F1D1C));
    expect(find.text('STRAIGHT LINES STAY STRAIGHT'), findsOneWidget);

    // Toggle to Warm Paper Light Mode
    await tester.tap(find.byKey(const Key('theme-toggle-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, const Color(0xFFF7F3E9));

    // Permanent bottom-right watermark visible without scrolling
    expect(
      find.textContaining('EXPLāiN by Tlatoāni', findRichText: true),
      findsOneWidget,
    );

    // Click Mācron & Tlatoāni for floating friendly hints
    await tester.tap(find.byKey(const Key('hint-macron-button')));
    await tester.pump();
    expect(find.textContaining('every straight road stays straight'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hint-tlatoani-button')));
    await tester.pump();
    expect(find.textContaining('Slide the Stretch/Spin slider'), findsOneWidget);

    // Open Tlatoāni's Notes
    await tester.tap(find.text('Tlatoāni’s Notes'));
    await tester.pump();
    expect(find.text('TLATOĀNI’S NOTES'), findsOneWidget);
    expect(find.text('UNDER THE HOOD (FORMAL INTUITION)'), findsOneWidget);
  });

  testWidgets(
      'Playable Linear Preservation -> Matrix Warp -> 3 Kids x 3 Lunchbags -> Shuffling Unit Sphere',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1280, 720),
          disableAnimations: true,
        ),
        child: ExplainApp(),
      ),
    );
    await tester.pump();

    // No generic "Next" button before solving Slide 1
    expect(find.text('Next'), findsNothing);
    expect(find.text('Step into Matrices as Machines →'), findsNothing);

    // Solve Slide 1 via Watch Tlatoāni try -> floating golden portal unlocks!
    await tester.tap(find.text('Watch Tlatoāni try'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Step into Matrices as Machines →'), findsOneWidget);

    await tester.tap(find.text('Step into Matrices as Machines →'));
    await tester.pump();
    expect(find.text('A MATRIX IS A GRID MACHINE'), findsOneWidget);

    // Jump via Hamburger Menu to 3 Kids × 3 Lunchbags (Slide 10)
    await tester.tap(find.byTooltip('Open full navigation menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final drawerScroll = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    final kidsItem = find.text('10. 3 KIDS × 3 LUNCHBAGS');
    await tester.scrollUntilVisible(kidsItem, 180, scrollable: drawerScroll);
    await tester.ensureVisible(kidsItem);
    await tester.pump();
    await tester.tap(kidsItem);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('3 KIDS × 3 LUNCHBAGS'), findsOneWidget);

    // Jump via Hamburger Menu to Noisy Unit Sphere (Slide 12)
    await tester.tap(find.byTooltip('Open full navigation menu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final sphereItem = find.text('12. NOISE → ORDER-BY DIALS');
    await tester.scrollUntilVisible(sphereItem, 180, scrollable: drawerScroll);
    await tester.ensureVisible(sphereItem);
    await tester.pump();
    await tester.tap(sphereItem);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('NOISE → ORDER-BY DIALS'), findsOneWidget);
    expect(find.text('ORDER BY 1'), findsOneWidget);
  });
}
