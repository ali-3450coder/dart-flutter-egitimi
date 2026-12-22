import 'catalog_repository.dart';

class ValidatedFakeCatalogRepository implements CatalogRepository {
  final List<String> _names = [];

  void add(String rawName) {
    final name = rawName.trim();
    if (name.isEmpty) {
      throw ArgumentError('Ad boş olamaz.');
    }
    _names.add(name);
  }

  @override
  List<String> readNames() => List<String>.unmodifiable(_names);
}
