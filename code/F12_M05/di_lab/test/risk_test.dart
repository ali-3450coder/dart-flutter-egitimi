import 'package:flutter_test/flutter_test.dart';
import 'package:di_lab/catalog_controller.dart';
import 'package:di_lab/catalog_repository.dart';
import 'package:di_lab/test_doubles.dart';

class ThrowingRepository implements CatalogRepository {
  @override
  List<String> readNames() => throw StateError('Kaynak kullanılamıyor.');
}

void main() {
  test('snapshot ve stub girdisi dış değişimden korunur', () {
    final input = ['Özgün'];
    final stub = StubCatalogRepository(input);
    input.clear();
    final model = CatalogController(repository: stub)..load();
    expect(model.names, ['Özgün']);
    expect(() => model.names.clear(), throwsUnsupportedError);
  });

  test('iki nesne grafiği birbirinin verisini paylaşmaz', () {
    final first = CatalogController(repository: StubCatalogRepository(['A']));
    final second = CatalogController(repository: StubCatalogRepository(['B']));
    first.load();
    second.load();
    expect(first.names, ['A']);
    expect(second.names, ['B']);
  });

  test('bağımlılık hatası sessiz başarıya çevrilmez', () {
    final model = CatalogController(repository: ThrowingRepository());
    expect(model.load, throwsStateError);
    expect(model.names, isEmpty);
  });
}
