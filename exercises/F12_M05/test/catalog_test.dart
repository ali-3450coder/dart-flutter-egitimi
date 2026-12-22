import 'package:flutter_test/flutter_test.dart';
import 'package:di_lab/catalog_controller.dart';
import 'package:di_lab/test_doubles.dart';

void main() {
  test('enjekte edilen stub cevabı kullanılır', () {
    final model = CatalogController(
      repository: StubCatalogRepository(['Kontrollü']),
    );
    model.load();
    expect(model.names, ['Kontrollü']);
  });

  test('boş cevap geçerlidir', () {
    final model = CatalogController(repository: StubCatalogRepository([]));
    model.load();
    expect(model.names, isEmpty);
  });

  test('fake değişince ancak yeniden okumada yeni snapshot gelir', () {
    final fake = FakeCatalogRepository()..add('Bir');
    final model = CatalogController(repository: fake);
    model.load();
    fake.add('İki');
    expect(model.names, ['Bir']);
    model.load();
    expect(model.names, ['Bir', 'İki']);
    model.load();
    expect(model.names, ['Bir', 'İki']);
  });

  test('her load bağımlılığı bir kez çağırır', () {
    final spy = SpyCatalogRepository(StubCatalogRepository(['A']));
    final model = CatalogController(repository: spy);
    expect(spy.reads, 0);
    model.load();
    model.load();
    expect(spy.reads, 2);
    expect(model.names, ['A']);
  });
}
