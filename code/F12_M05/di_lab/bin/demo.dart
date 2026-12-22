// Konsol eğitim örneğinin gözlenebilir çıktısıdır.
// ignore_for_file: avoid_print

import 'package:di_lab/catalog_controller.dart';
import 'package:di_lab/catalog_repository.dart';
import 'package:di_lab/test_doubles.dart';

void main() {
  final production = CatalogController(repository: MemoryCatalogRepository());
  production.load();
  print('Üretim: ${production.names.join(', ')}');

  final fake = FakeCatalogRepository()..add('Deneme');
  final spy = SpyCatalogRepository(fake);
  final controlled = CatalogController(repository: spy);
  controlled.load();
  fake.add('İkinci');
  print('İlk snapshot: ${controlled.names.join(', ')}');
  controlled.load();
  print('Yeni snapshot: ${controlled.names.join(', ')}');
  print('Okuma sayısı: ${spy.reads}');
}
