import 'dart:io';

import 'sources.dart';

void main() {
  if (!sourcesAllowed(['b', 'a'], {'a', 'b'}) ||
      sourcesAllowed([], {'a'}) ||
      sourcesAllowed(['a', 'x'], {'a'}) ||
      sourcesAllowed(['a', 'a'], {'a'})) {
    print('Kaynak kararı başarısız.');
    exitCode = 1;
    return;
  }
  print('Kaynak kararı geçti.');
}
