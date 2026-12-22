import 'catalog_repository.dart';

class CatalogController {
  CatalogController({required CatalogRepository repository})
    : _repository = MemoryCatalogRepository(); // TODO: verilen nesneyi kullan.

  final CatalogRepository _repository;
  List<String> _names = const [];
  List<String> get names => _names;

  void load() {
    _names = List<String>.unmodifiable(_repository.readNames());
  }
}
