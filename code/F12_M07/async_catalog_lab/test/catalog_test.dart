import 'package:flutter_test/flutter_test.dart';
import 'package:async_catalog_lab/main.dart';
import 'package:async_catalog_lab/catalog_model.dart';
import 'package:async_catalog_lab/catalog_repository.dart';

import 'support/controlled_repository.dart';

void main() {
  testWidgets('initial loading success empty error ve recovery', (
    tester,
  ) async {
    final demo = ManualCatalogRepository();
    await tester.pumpWidget(
      AsyncCatalogApp(repository: demo, completeDemo: demo.complete),
    );
    expect(find.text('Henüz istek yok'), findsOneWidget);
    for (final label in [
      'Örnek veri',
      'Boş sonuç',
      'Hata dene',
      'Örnek veri',
    ]) {
      await tester.tap(find.text(label));
      await tester.pump();
      expect(find.text('Yükleniyor…'), findsOneWidget);
      await tester.tap(find.text('Yanıtı tamamla'));
      await tester.pump();
      final expected = switch (label) {
        'Boş sonuç' => 'Kayıt yok',
        'Hata dene' => 'Veri alınamadı. Yeniden deneyin.',
        _ => 'Ürünler: Defter, Kalem',
      };
      expect(find.text(expected), findsOneWidget);
    }
  });

  test('eski başarı yeni isteğin sonucunu ezmez', () async {
    final repo = ControlledRepository();
    final model = CatalogModel(repo);
    final old = model.load(DemoScenario.data);
    final current = model.load(DemoScenario.empty);
    repo.requests[1].complete([]);
    await current;
    repo.requests[0].complete(['Eski']);
    await old;
    expect(model.status, CatalogStatus.empty);
    expect(model.names, isEmpty);
    model.dispose();
  });
}
