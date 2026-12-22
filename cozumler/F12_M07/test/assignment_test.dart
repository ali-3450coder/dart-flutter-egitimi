import 'package:flutter_test/flutter_test.dart';
import 'package:async_catalog_lab/catalog_model.dart';
import 'package:async_catalog_lab/catalog_repository.dart';

import 'support/controlled_repository.dart';

void main() {
  for (final fail in [false, true]) {
    test('reset bekleyen sonucu geçersiz kılar fail=$fail', () async {
      final repo = ControlledRepository();
      final model = CatalogModel(repo);
      final pending = model.load(DemoScenario.data);
      model.reset();
      expect(model.status, CatalogStatus.initial);
      expect(model.names, isEmpty);
      expect(model.errorMessage, isEmpty);
      if (fail) {
        repo.requests[0].completeError(const FormatException('ESKI'));
      } else {
        repo.requests[0].complete(['Eski']);
      }
      await pending;
      expect(model.status, CatalogStatus.initial);
      final fresh = model.load(DemoScenario.data);
      repo.requests[1].complete(['Yeni']);
      await fresh;
      expect(model.names, ['Yeni']);
      model.dispose();
      model.reset();
    });
  }
}
