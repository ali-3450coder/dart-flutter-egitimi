import 'package:canvas_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const surface = ValueKey('target_canvas');

  test('geometry_boundary', () {
    const painter = TargetPainter(false);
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
}
