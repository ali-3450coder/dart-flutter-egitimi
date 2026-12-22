import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:async_catalog_lab/catalog_model.dart';
import 'package:async_catalog_lab/catalog_repository.dart';
import 'package:async_catalog_lab/main.dart';

import 'support/controlled_repository.dart';

class SyncFailureRepository implements CatalogRepository {
  @override
  Future<List<String>> readNames(DemoScenario scenario) {
    throw const FormatException('SENKRON_HATA');
  }
}

void main() {
  test('Future dönmeden atılan Exception da error durumuna çevrilir', () async {
    final model = CatalogModel(SyncFailureRepository());
    await model.load(DemoScenario.failure);
    expect(model.status, CatalogStatus.error);
    expect(model.errorMessage, 'Veri alınamadı. Yeniden deneyin.');
    model.dispose();
  });

  test('initial ve loading sonucu temizler, snapshot değiştirilemez', () async {
    final repo = ControlledRepository();
    final model = CatalogModel(repo);
    expect(model.status, CatalogStatus.initial);
    final first = model.load(DemoScenario.data);
    expect(model.status, CatalogStatus.loading);
    final input = ['Yeni'];
    repo.requests[0].complete(input);
    await first;
    input.clear();
    expect(model.names, ['Yeni']);
    expect(() => model.names.clear(), throwsUnsupportedError);
    final next = model.load(DemoScenario.empty);
    expect(model.names, isEmpty);
    expect(model.errorMessage, isEmpty);
    repo.requests[1].complete([]);
    await next;
    model.dispose();
  });

  test('eski hata yeni başarıyı ezmez', () async {
    final repo = ControlledRepository();
    final model = CatalogModel(repo);
    final old = model.load(DemoScenario.failure);
    final current = model.load(DemoScenario.data);
    repo.requests[1].complete(['Yeni']);
    await current;
    repo.requests[0].completeError(const FormatException('ESKI'));
    await old;
    expect(model.status, CatalogStatus.success);
    expect(model.errorMessage, isEmpty);
    expect(model.names, ['Yeni']);
    model.dispose();
  });

  for (final fail in [false, true]) {
    test('dispose sonrası tamamlanma fail=$fail bildirim üretmez', () async {
      final repo = ControlledRepository();
      final model = CatalogModel(repo);
      var notices = 0;
      model.addListener(() => notices++);
      final pending = model.load(DemoScenario.data);
      expect(notices, 1);
      model.dispose();
      if (fail) {
        repo.requests.single.completeError(const FormatException('GEC'));
      } else {
        repo.requests.single.complete(['Geç']);
      }
      await pending;
      expect(notices, 1);
      await model.load(DemoScenario.data);
      expect(repo.requests.length, 1);
    });
  }

  testWidgets('scope kapanınca bekleyen yanıt güvenle yoksayılır', (
    tester,
  ) async {
    final repo = ControlledRepository();
    await tester.pumpWidget(
      AsyncCatalogApp(repository: repo, completeDemo: () {}),
    );
    await tester.tap(find.text('Örnek veri'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    repo.requests.single.complete(['Geç']);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
