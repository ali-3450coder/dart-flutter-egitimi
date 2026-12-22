import 'dart:convert';

import 'main.dart';
import 'parser.dart';

void main() {
  final store = <String, Event>{};
  importInto(
    store,
    utf8.encode('{"id":"demo-1","source":"worker","level":"info"}'),
  );
  print('1. aktarım sonrası: ${store.length}');

  try {
    importInto(
      store,
      utf8.encode(
        '{"id":"demo-2","source":"service","level":"warning"}\n'
        '{"id":"demo-1","source":"worker","level":"info"}',
      ),
    );
  } on FormatException catch (error) {
    print(
      '2. aktarım reddedildi: ${error.message}, depo hâlâ: ${store.length}',
    );
  }

  importInto(
    store,
    utf8.encode('{"id":"demo-2","source":"service","level":"warning"}'),
  );
  print('3. aktarım sonrası: ${store.length}');
}
