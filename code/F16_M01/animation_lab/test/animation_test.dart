import 'package:animation_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('implicit target changes over time', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
    final fade = find.descendant(
      of: find.byKey(const ValueKey('implicit')),
      matching: find.byType(FadeTransition),
    );
    double opacity() => tester.widget<FadeTransition>(fade).opacity.value;

    expect(opacity(), 1);
    await tester.tap(find.text('Örtük geçiş'));
    await tester.pump();
    expect(opacity(), 1);
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), closeTo(1 - Curves.easeIn.transform(0.5), 0.001));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), 0);
  });

  testWidgets('explicit timing and direction', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
    final fade = find.byKey(const ValueKey('explicit'));
    double opacity() => tester.widget<FadeTransition>(fade).opacity.value;

    expect(opacity(), 1);
    await tester.tap(find.text('Açık geçiş'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), closeTo(0.5, 0.001), reason: 'explicit_halfway');
    await tester.pump(const Duration(milliseconds: 400));
    expect(opacity(), 0);
    await tester.tap(find.text('Açık geçiş'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(opacity(), 1);
  });

  testWidgets('unmount disposes an active ticker', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
    await tester.tap(find.text('Açık geçiş'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final fade = tester.widget<FadeTransition>(
      find.byKey(const ValueKey('explicit')),
    );
    expect(fade.opacity.value, allOf(greaterThan(0), lessThan(1)));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('retriggering mid-flight restarts from the current value', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AnimationPage()));
    double width() => tester.getSize(find.byKey(const ValueKey('tween'))).width;

    expect(width(), 80);
    await tester.tap(find.text('Genişlik geçişi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final midFlight = width();
    expect(midFlight, closeTo(120, 1));

    await tester.tap(find.text('Genişlik geçişi'));
    await tester.pump();
    expect(
      width(),
      closeTo(midFlight, 0.01),
      reason: 'tween_restart_has_no_jump',
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(width(), lessThan(midFlight));
    await tester.pump(const Duration(milliseconds: 700));
    expect(width(), 80);
  });
}
