import 'dart:async';

enum DemoScenario { data, empty, failure }

abstract interface class CatalogRepository {
  Future<List<String>> readNames(DemoScenario scenario);
}

// Yalnız ders kaynağı: yanıtı kullanıcı düğmeyle tamamlar; I/O yok.
class ManualCatalogRepository implements CatalogRepository {
  Completer<List<String>>? _pending;
  DemoScenario _scenario = DemoScenario.data;

  @override
  Future<List<String>> readNames(DemoScenario scenario) {
    if (_pending != null) {
      throw StateError('Demo kaynağı aynı anda tek istek kabul eder.');
    }
    _scenario = scenario;
    final pending = Completer<List<String>>();
    _pending = pending;
    return pending.future;
  }

  void complete() {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    switch (_scenario) {
      case DemoScenario.data:
        pending.complete(const ['Defter', 'Kalem']);
      case DemoScenario.empty:
        pending.complete(const []);
      case DemoScenario.failure:
        pending.completeError(const FormatException('DEMO_SOURCE_REJECTED'));
    }
  }
}
