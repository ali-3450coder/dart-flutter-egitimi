import 'catalog_service.dart';

class Product {
  const Product(this.name, this.priceLira);
  final String name;
  final double priceLira;
}

class CatalogRepository {
  CatalogRepository(this._service);
  final MemoryCatalogService _service;

  List<Product> readProducts() {
    final products = <Product>[];
    for (final row in _service.readRows()) {
      final name = row.rawName.trim();
      if (name.isEmpty || row.priceCents < 0) {
        throw const FormatException('Ürün adı boş veya fiyat negatif.');
      }
      products.add(Product(name, row.priceCents / 100));
    }
    return List<Product>.unmodifiable(products);
  }

  List<Product> readProductsAtMost(double limitLira) {
    return List<Product>.unmodifiable(
      readProducts().where((product) => product.priceLira <= limitLira),
    );
  }
}
