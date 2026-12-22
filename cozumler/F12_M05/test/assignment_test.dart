import 'package:flutter_test/flutter_test.dart';
import 'package:di_lab/catalog_controller.dart';
import 'package:di_lab/validated_fake.dart';

void main() {
  test('bağımsız ödev kabulü', () {
    final fake = ValidatedFakeCatalogRepository()..add(' Ürün ');
    final model = CatalogController(repository: fake)..load();
    expect(model.names, ['Ürün']);
    expect(() => fake.add('   '), throwsArgumentError);
    expect(fake.readNames(), ['Ürün']);
    expect(() => fake.readNames().clear(), throwsUnsupportedError);
    final other = ValidatedFakeCatalogRepository();
    expect(other.readNames(), isEmpty);
  });
}
