class CatalogRow {
  const CatalogRow(this.rawName, this.priceCents);
  final String rawName;
  final int priceCents;
}

class MemoryCatalogService {
  MemoryCatalogService({List<CatalogRow>? rows})
    : _rows = List<CatalogRow>.unmodifiable(
        rows ?? const [CatalogRow(' Defter ', 1250), CatalogRow('Kalem', 800)],
      );

  final List<CatalogRow> _rows;

  List<CatalogRow> readRows() => _rows;
}
