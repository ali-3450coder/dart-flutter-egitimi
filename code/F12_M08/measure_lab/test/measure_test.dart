import 'package:flutter_test/flutter_test.dart';
import 'package:measure_lab/main.dart';
import 'package:measure_lab/panels.dart';

void main() {
  testWidgets('model güncellemelerinde watch ve select deltaları', (
    tester,
  ) async {
    final meter = BuildMeter();
    await tester.pumpWidget(MeasureApp(meter: meter));
    var broad = meter.broad;
    var selected = meter.selected;
    await tester.tap(find.text('İkincili artır'));
    await tester.pump();
    expect(meter.broad - broad, 1);
    expect(meter.selected - selected, 0);
    expect(find.textContaining('Geniş P:0 S:1'), findsOneWidget);
    broad = meter.broad;
    selected = meter.selected;
    await tester.tap(find.text('Birincili artır'));
    await tester.pump();
    expect(meter.broad - broad, 1);
    expect(meter.selected - selected, 1);
    expect(find.textContaining('Dar P:1'), findsOneWidget);
    broad = meter.broad;
    selected = meter.selected;
    await tester.tap(find.text('Aynı değerler'));
    await tester.pump();
    expect(meter.broad - broad, 0);
    expect(meter.selected - selected, 0);
  });

  testWidgets('parent rebuild seçili değer aynı olsa da panel kurabilir', (
    tester,
  ) async {
    final meter = BuildMeter();
    await tester.pumpWidget(MeasureApp(meter: meter));
    final broad = meter.broad;
    final selected = meter.selected;
    await tester.tap(find.text('Üst ağacı yeniden kur'));
    await tester.pump();
    expect(meter.broad - broad, 1);
    expect(meter.selected - selected, 1);
    expect(find.text('Üst sürüm: 1'), findsOneWidget);
  });
}
