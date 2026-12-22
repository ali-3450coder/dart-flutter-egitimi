import 'dart:convert';

import 'main.dart';
import 'parser.dart';

String row(String id) => '{"id":"$id","source":"worker","level":"info"}';

void main() {
  final store = <String, Event>{};
  importInto(store, utf8.encode(row('first')));
  final original = store['first'];
  for (final body in [
    '${row('new')}\n{}',
    '${row('new')}\n${row('first')}',
    '${row('new')}\n${row('new')}',
    List.generate(6, (i) => row('id-$i')).join('\n'),
    row('new') + ' ' * 181,
    'x' * 1025,
    '',
  ]) {
    try {
      importInto(store, utf8.encode(body));
      throw StateError('Geçersiz aktarım kabul edildi.');
    } on FormatException {
      if (store.length != 1 || store['first'] != original) {
        throw StateError('Kısmi yazma oluştu.');
      }
    }
  }
  print('Aktarım sınırları ve kısmi yazma reddi doğrulandı.');
}
