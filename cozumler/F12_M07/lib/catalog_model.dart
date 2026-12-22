import 'package:flutter/foundation.dart';

import 'catalog_repository.dart';

enum CatalogStatus { initial, loading, empty, error, success }

class CatalogModel extends ChangeNotifier {
  CatalogModel(this._repository);
  final CatalogRepository _repository;
  CatalogStatus _status = CatalogStatus.initial;
  List<String> _names = const [];
  String _errorMessage = '';
  int _requestId = 0;
  bool _disposed = false;

  CatalogStatus get status => _status;
  List<String> get names => _names;
  String get errorMessage => _errorMessage;

  Future<void> load(DemoScenario scenario) async {
    if (_disposed) return;
    final id = ++_requestId;
    _status = CatalogStatus.loading;
    _names = const [];
    _errorMessage = '';
    notifyListeners();

    try {
      final names = await _repository.readNames(scenario);
      if (_disposed || id != _requestId) return;
      _names = List<String>.unmodifiable(names);
      _status = names.isEmpty ? CatalogStatus.empty : CatalogStatus.success;
    } on Exception {
      if (_disposed || id != _requestId) return;
      _status = CatalogStatus.error;
      _errorMessage = 'Veri alınamadı. Yeniden deneyin.';
    }
    notifyListeners();
  }

  void reset() {
    if (_disposed) return;
    _requestId++;
    _status = CatalogStatus.initial;
    _names = const [];
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;
    super.dispose();
  }
}
