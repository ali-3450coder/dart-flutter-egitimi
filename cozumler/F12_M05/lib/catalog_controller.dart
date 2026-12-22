import 'catalog_repository.dart';

class CatalogController {
  CatalogController({required this.repository});

  final CatalogRepository repository;
  List<String> _names = const [];
  List<String> get names => _names;

  void load() {
    _names = List<String>.unmodifiable(repository.readNames());
  }
}
