import 'package:flutter_test/flutter_test.dart';
import 'package:catalog_lab/catalog_service.dart';
import 'package:catalog_lab/catalog_repository.dart';

void main() {
  test('bütçe sınırı dahil ve kaynak aynı kalır', () {
    final repository = CatalogRepository(MemoryCatalogService());
    expect(repository.readProductsAtMost(8).map((p) => p.name), ['Kalem']);
    expect(repository.readProductsAtMost(0), isEmpty);
    expect(repository.readProductsAtMost(12.5).length, 2);
    expect(repository.readProducts().length, 2);
    expect(
      () => repository.readProductsAtMost(8).clear(),
      throwsUnsupportedError,
    );
  });
}
