import 'package:flutter/foundation.dart';

import 'catalog_repository.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this._repository);
  final CatalogRepository _repository;
  List<Product> _products = const [];
  List<Product> get products => _products;

  void readCatalog() {
    _products = _repository.readProducts();
    notifyListeners();
  }
}
