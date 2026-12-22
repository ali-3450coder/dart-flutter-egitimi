import 'catalog_repository.dart';

// Stub: önceden belirlenen cevabı döndürür.
class StubCatalogRepository implements CatalogRepository {
  StubCatalogRepository(List<String> answer)
    : _answer = List<String>.unmodifiable(answer);
  final List<String> _answer;

  @override
  List<String> readNames() => _answer;
}

// Fake: gerçek depolama yerine basit bellek davranışı sunar.
class FakeCatalogRepository implements CatalogRepository {
  final List<String> _names = [];

  void add(String name) => _names.add(name);

  @override
  List<String> readNames() => List<String>.unmodifiable(_names);
}

// Spy: çağrıyı kaydeder ve verilen bağımlılığa iletir.
class SpyCatalogRepository implements CatalogRepository {
  SpyCatalogRepository(this._inner);
  final CatalogRepository _inner;
  int reads = 0;

  @override
  List<String> readNames() {
    reads++;
    return _inner.readNames();
  }
}
