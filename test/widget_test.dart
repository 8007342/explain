import 'package:explain/data/curriculum.dart';
import 'package:explain/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Zero-scroll 1280x720 storybook defaults to dark mode, toggles light, shows hints, notes & watermark',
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

    // Verify all 16 curriculum slides are playable!
    expect(kExplainCurriculum.length, 16);
    expect(kExplainCurriculum.every((s) => s.isPlayable), isTrue);

    // Starts on Slide 1 in Dark Mode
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

    // Click Mācron & Tlatoāni for floating friendly zero-shame hints
    await tester.tap(find.byKey(const Key('hint-macron-button')));
    await tester.pump();
    expect(
      find.textContaining('every straight road stays straight'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('hint-tlatoani-button')));
    await tester.pump();
    expect(
      find.textContaining('Slide the Stretch/Spin slider'),
      findsOneWidget,
    );

    // Open Tlatoāni's Notes
    await tester.tap(find.text('Tlatoāni’s Notes'));
    await tester.pump();
    expect(find.text('TLATOĀNI’S NOTES'), findsOneWidget);
    expect(find.text('UNDER THE HOOD (FORMAL INTUITION)'), findsOneWidget);
  });

  testWidgets(
      'End-to-end playable audit walks ALL 16 slides at 1280x720 via Concept-as-Portal with ZERO overflow',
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

    for (var i = 0; i < kExplainCurriculum.length; i++) {
      final slide = kExplainCurriculum[i];
      // Verify current slide breadcrumb & zero generic "Next" button
      expect(find.text(slide.subsubtopic), findsOneWidget);
      expect(find.text('Next'), findsNothing);
      expect(
        find.textContaining('EXPLāiN by Tlatoāni', findRichText: true),
        findsOneWidget,
      );

      // Solve the slide's concept via accessible "Watch Tlatoāni try"
      await tester.tap(find.text('Watch Tlatoāni try'));
      await tester.pump();
      await tester.pump();

      // Tap the unlocked golden Concept-as-Portal pill (identified by auto_awesome icon)
      final portalIcon = find.byIcon(Icons.auto_awesome);
      expect(
        portalIcon,
        findsOneWidget,
        reason: 'Slide ${i + 1} (${slide.id}) should unlock its golden portal!',
      );
      await tester.tap(portalIcon);
      await tester.pump();
      await tester.pump();
    }

    // After Slide 16's portal, cleanly loops back to Slide 1!
    expect(find.text(kExplainCurriculum.first.subsubtopic), findsOneWidget);
  });

  testWidgets('Compact laptop viewport (1024x680) renders all 16 slides with ZERO overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 680);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(1024, 680),
          disableAnimations: true,
        ),
        child: ExplainApp(),
      ),
    );
    await tester.pump();

    for (var i = 0; i < kExplainCurriculum.length; i++) {
      await tester.tap(find.text('Watch Tlatoāni try'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byIcon(Icons.auto_awesome));
      await tester.pump();
      await tester.pump();
    }
    expect(find.text(kExplainCurriculum.first.subsubtopic), findsOneWidget);
  });
}
