import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paint_lab/main.dart';

Future<List<int>> measureMovement(WidgetTester tester, String button) async {
  final counts = SceneCounts();
  await tester.pumpWidget(MaterialApp(home: PaintPage(counts: counts)));
  await tester.tap(find.text(button));
  await tester.pump();
  final before = counts.snapshot();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  final after = counts.snapshot();
  await tester.pumpWidget(const SizedBox.shrink());
  return [for (var i = 0; i < after.length; i++) after[i] - before[i]];
}

void main() {
  testWidgets('widget_motion_rebuilds_and_repaints', (tester) async {
    final counts = await measureMovement(tester, 'Widget koşusu');
    expect(counts[0], greaterThan(0));
    expect(counts[1], greaterThan(0));
    expect(counts[2], greaterThan(0));
  });

  testWidgets('listenable_skips_motion_rebuild', (tester) async {
    final counts = await measureMovement(tester, 'Çizim koşusu');
    expect(counts[0], 0);
    expect(counts[1], greaterThan(0));
    expect(counts[2], greaterThan(0));
  });

  testWidgets('boundary_keeps_backdrop_unpainted', (tester) async {
    final counts = await measureMovement(tester, 'Sınır koşusu');
    expect(counts[0], 0);
    expect(counts[1], 0);
    expect(counts[2], greaterThan(0));
  });
}
