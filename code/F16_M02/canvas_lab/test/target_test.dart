import 'package:canvas_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const surface = ValueKey('target_canvas');

  test('geometry_boundary', () {
    final painter = TargetPainter(false, PaintCounter());
    expect(painter.hitTest(const Offset(180, 120)), isTrue);
    expect(painter.hitTest(const Offset(181, 120)), isFalse);
    expect(painter.hitTest(const Offset(0, 0)), isFalse);
  });

  testWidgets('center_toggles', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TargetPage()));
    final canvas = find.byKey(surface);
    final center = tester.getCenter(canvas);
    await tester.tapAt(center);
    await tester.pump();
    expect(find.text('Seçildi'), findsOneWidget);
    await tester.tapAt(center);
    await tester.pump();
    expect(find.text('Seçim yok'), findsOneWidget);
  });

  testWidgets('bounding_box_corner_misses', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TargetPage()));
    final origin = tester.getTopLeft(find.byKey(surface));
    await tester.tapAt(origin + const Offset(170, 170));
    await tester.pump();
    expect(find.text('Seçim yok'), findsOneWidget);
  });

  testWidgets('unrelated_rebuild_skips_repaint', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TargetPage()));
    final state = tester.state<State<TargetPage>>(find.byType(TargetPage));
    int count() => (state as dynamic).counter.count as int;

    expect(count(), 1, reason: 'initial_paint');
    await tester.tap(find.text('İlgisiz yeniden kurulum'));
    await tester.pump();
    expect(find.text('İlgisiz tetikleme: 1'), findsOneWidget);
    expect(count(), 1, reason: 'unrelated_rebuild_no_repaint');

    await tester.tapAt(tester.getCenter(find.byKey(surface)));
    await tester.pump();
    expect(count(), 2, reason: 'selection_change_repaints');
  });
}
