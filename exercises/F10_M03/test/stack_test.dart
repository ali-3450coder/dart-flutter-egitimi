import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stack_lab/main.dart';

void main() {
  testWidgets('katman boyutu konumu ve kırpma etkileşimi', (tester) async {
    await tester.pumpWidget(const StackApp());
    final stack = find.byKey(const ValueKey('stack'));
    final aligned = find.byKey(const ValueKey('aligned'));
    final strip = find.byKey(const ValueKey('strip'));
    final badge = find.byKey(const ValueKey('badge'));
    expect(tester.getSize(stack), const Size(240, 160));
    expect(tester.getSize(aligned), const Size(80, 40));
    expect(
      tester.getTopLeft(aligned) - tester.getTopLeft(stack),
      const Offset(160, 120),
    );
    expect(tester.getSize(strip), const Size(200, 30));
    expect(
      tester.getTopLeft(strip) - tester.getTopLeft(stack),
      const Offset(20, 10),
    );
    expect(
      tester.getTopLeft(badge) - tester.getTopLeft(stack),
      const Offset(200, 120),
    );
    expect(tester.widget<Stack>(stack).clipBehavior, Clip.hardEdge);
    await tester.tap(find.text('Kırpmayı değiştir'));
    await tester.pump();
    expect(find.text('Kırpma kapalı'), findsOneWidget);
    expect(tester.widget<Stack>(stack).clipBehavior, Clip.none);
    expect(tester.getSize(stack), const Size(240, 160));
    expect(tester.getSize(badge), const Size(60, 60));
    await tester.tap(find.text('Kırpmayı değiştir'));
    await tester.pump();
    expect(tester.widget<Stack>(stack).clipBehavior, Clip.hardEdge);
    expect(tester.takeException(), isNull);
  });

  testWidgets('konumlu çocuk Stack boyutunu büyütmez', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: Stack(
            key: ValueKey('small'),
            children: [
              SizedBox(width: 100, height: 80),
              Positioned(
                left: 90,
                top: 70,
                width: 60,
                height: 60,
                child: ColoredBox(color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('small'))),
      const Size(100, 80),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Align koordinatı kullanılmayan alan üzerinden hesaplanır', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            height: 120,
            child: Align(
              alignment: Alignment(0.5, -0.5),
              child: SizedBox(key: ValueKey('child'), width: 40, height: 20),
            ),
          ),
        ),
      ),
    );
    final align = find.byType(Align).last;
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('child'))) -
          tester.getTopLeft(align),
      const Offset(120, 25),
    );
    expect(tester.takeException(), isNull);
  });
}
