import 'dart:io';

import 'count.dart';

bool rejectsNegativeLimit() {
  try {
    relevantCount([], {}, -1);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  if (relevantCount(['a', 'b', 'c'], {'b', 'c'}, 2) != 1 ||
      relevantCount(['a', 'a', 'b'], {'a', 'b'}, 2) != 1 ||
      relevantCount(['a', 'c'], {'a', 'c'}, 5) != 2 ||
      relevantCount(['a'], {'a'}, 0) != 0 ||
      relevantCount([], {'a'}, 3) != 0 ||
      !rejectsNegativeLimit()) {
    print('İlgili sonuç sayısı yanlış.');
    exitCode = 1;
    return;
  }
  print('İlgili sonuç sayısı doğrulandı.');
}
