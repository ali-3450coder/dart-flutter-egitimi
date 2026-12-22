abstract interface class CatalogRepository {
  List<String> readNames();
}

class MemoryCatalogRepository implements CatalogRepository {
  @override
  List<String> readNames() => const ['Defter', 'Kalem'];
}
