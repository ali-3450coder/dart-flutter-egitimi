import 'package:flutter_test/flutter_test.dart';
import 'package:listenable_lab/main.dart';

void main() {
  testWidgets('model ve yerel notifier bağımsız günceller', (tester) async {
    await tester.pumpWidget(const ListenableLab());
    await tester.tap(find.text('Artır'));
    await tester.pump();
    expect(find.text('Adet: 1'), findsOneWidget);
    await tester.tap(find.text('İpucunu aç/kapat'));
    await tester.pump();
    expect(find.text('Sayaç 0 ile 3 arasındadır.'), findsOneWidget);
    await tester.tap(find.text('Temizle'));
    await tester.pump();
    expect(find.text('Adet: 0'), findsOneWidget);
    expect(find.text('Sayaç 0 ile 3 arasındadır.'), findsOneWidget);
  });
}
