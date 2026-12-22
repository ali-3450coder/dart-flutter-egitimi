import 'dart:ffi';

import 'homework.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main(List<String> args) {
  final library = DynamicLibrary.open(args.single);
  final live = library.lookupFunction<Int32 Function(), int Function()>(
    'buffer_live',
  );
  final create = library
      .lookupFunction<
        Pointer<Uint8> Function(Uint32),
        Pointer<Uint8> Function(int)
      >('buffer_create');
  check(create(0) == nullptr && live() == 0, 'native null sözleşmesi');
  for (final length in [1, 4, 16]) {
    final result = readReversed(library, length);
    check(result.length == length, 'uzunluk');
    for (var index = 0; index < length; index++) {
      check(result[index] == length - index, 'ters sıra');
    }
    check(live() == 0, 'başarı yolunda canlı blok');
    result[0] = 99;
    check(readReversed(library, length)[0] == length, 'bağımsız kopya');
  }
  for (final invalid in [-1, 0, 17, 4294967296]) {
    var rejected = false;
    try {
      readReversed(library, invalid);
    } on RangeError {
      rejected = true;
    }
    check(rejected && live() == 0, 'guard');
  }
  var failed = false;
  try {
    readReversed(library, 4, failAfterAllocation: true);
  } on StateError catch (error) {
    failed = error.message == 'işleme hatası';
  }
  check(failed && live() == 0, 'hata yolunda cleanup');
  print('FFI ödevi: ters kopya, 1/4/16, guard, null ve iki yolda canlı0');
}
