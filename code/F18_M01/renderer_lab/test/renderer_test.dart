import 'package:flutter_test/flutter_test.dart';
import 'package:renderer_lab/main.dart';

void main() {
  testWidgets('etiket ve sayac etkilesimi', (tester) async {
    await tester.pumpWidget(
      const RendererLab(target: 'Dart: Wasm', language: 'tr-TR'),
    );
    expect(find.text('Dart: Wasm'), findsOneWidget);
    expect(find.text('Tarayıcı dili: tr-TR'), findsOneWidget);
    expect(find.text('Sayaç: 0'), findsOneWidget);
    await tester.tap(find.text('Sayacı artır'));
    await tester.pump();
    expect(find.text('Sayaç: 1'), findsOneWidget);
  });
}
