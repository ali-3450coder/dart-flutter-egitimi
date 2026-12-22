import 'dart:io';

import 'parser.dart';

void importInto(Map<String, Event> store, List<int> bytes) {
  final batch = parseBatch(bytes);
  if (batch.any((event) => store.containsKey(event.id))) {
    throw const FormatException('Kayıt zaten var.');
  }
  store.addEntries(batch.map((event) => MapEntry(event.id, event)));
}

void main() {
  final store = <String, Event>{};
  importInto(store, File('fixtures.jsonl').readAsBytesSync());
  print('Alınan kayıt: ${store.length}');
}
