// Bu dosya `dart test` ile değil `python -X utf8 code/F07_M06/check.py behavior`
// komutuyla koşar; package:test bağımlılığı kasıtlı olarak eklenmez; sözleşme dış paket olmadan yalnız SDK ile sınanır.
import 'package:portable_magnitude/portable_magnitude.dart';

import '../lib/src/engine_stub.dart' as stub;

void check(bool ok, String label) {
  if (!ok) throw StateError(label);
}

void main() {
  for (final value in [-1000000, -7, 0, 7, 1000000]) {
    final expected = value < 0 ? -value : value;
    check(magnitude(value) == expected, 'değer');
  }
  for (final value in [-1000001, 1000001]) {
    var rejected = false;
    try {
      magnitude(value);
    } on RangeError {
      rejected = true;
    }
    check(rejected, 'sınır reddi');
  }
  var unsupported = false;
  try {
    stub.platformMagnitude(1);
  } on UnsupportedError {
    unsupported = true;
  }
  check(unsupported && schemaVersion == 1, 'stub/şema');
  print('sözleşme: $platformName doğrulandı');
}
