import 'package:flutter_test/flutter_test.dart';
import 'package:catalog_lab/catalog_service.dart';
import 'package:catalog_lab/catalog_repository.dart';

void main() {
  test('kaynak formatı dönüşür ve dışarıdan liste değiştirilemez', () {
    final input = <CatalogRow>[const CatalogRow(' Ürün ', 1234)];
    final service = MemoryCatalogService(rows: input);
    input.clear();
    final repository = CatalogRepository(service);
    final products = repository.readProducts();
    expect(products.single.name, 'Ürün');
    expect(products.single.priceLira, 12.34);
    expect(() => products.clear(), throwsUnsupportedError);
    expect(() => service.readRows().clear(), throwsUnsupportedError);
    expect(repository.readProducts().length, 1);
  });

  test('boş kaynak geçerlidir bozuk kayıt sessizce gösterilmez', () {
    expect(
      CatalogRepository(MemoryCatalogService(rows: [])).readProducts(),
      isEmpty,
    );
    for (final row in const [CatalogRow('  ', 1), CatalogRow('Ürün', -1)]) {
      final repository = CatalogRepository(MemoryCatalogService(rows: [row]));
      expect(repository.readProducts, throwsFormatException);
    }
  });
}
