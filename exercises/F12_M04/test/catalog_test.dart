import 'package:flutter_test/flutter_test.dart';
import 'package:catalog_lab/main.dart';

void main() {
  testWidgets('kullanıcı okur tekrar okuma ürünleri çoğaltmaz', (tester) async {
    await tester.pumpWidget(const CatalogLab());
    expect(find.text('Görünen ürün: 0'), findsOneWidget);
    await tester.tap(find.text('Kataloğu oku'));
    await tester.pump();
    expect(find.text('Görünen ürün: 2'), findsOneWidget);
    expect(find.text('Defter: 12.50 TL'), findsOneWidget);
    expect(find.text('Kalem: 8.00 TL'), findsOneWidget);
    await tester.tap(find.text('Kataloğu oku'));
    await tester.pump();
    expect(find.text('Görünen ürün: 2'), findsOneWidget);
    expect(find.text('Defter: 12.50 TL'), findsOneWidget);
  });
}
