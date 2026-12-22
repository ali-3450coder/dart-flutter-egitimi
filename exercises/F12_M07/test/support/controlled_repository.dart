import 'dart:async';

import 'package:async_catalog_lab/catalog_repository.dart';

class ControlledRepository implements CatalogRepository {
  final List<Completer<List<String>>> requests = [];

  @override
  Future<List<String>> readNames(DemoScenario scenario) {
    final request = Completer<List<String>>();
    requests.add(request);
    return request.future;
  }
}
