import 'dart:ffi';

import 'buffer.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main(List<String> args) {
  final buffer = NativeBuffer(args.single);
  for (final length in [1, 4, 16]) {
    final copy = buffer.read(length);
    check(copy.length == length, 'uzunluk');
    for (var index = 0; index < length; index++) {
      check(copy[index] == index + 1, 'byte içeriği');
    }
    check(buffer.liveCount == 0, 'başarılı yolda sızıntı');
    copy[0] = 99;
    check(buffer.read(length)[0] == 1, 'Dart kopyası bağımsız olmalı');
  }
  for (final invalid in [-1, 0, 17, 4294967296]) {
    var rejected = false;
    try {
      buffer.read(invalid);
    } on RangeError {
      rejected = true;
    }
    check(rejected && buffer.liveCount == 0, 'sınır reddi');
  }
  var failed = false;
  try {
    buffer.read(4, failAfterAllocation: true);
  } on StateError catch (error) {
    failed = error.message == 'işleme hatası';
  }
  check(failed && buffer.liveCount == 0, 'hata yolunda sızıntı');
  final create = buffer.library
      .lookupFunction<
        Pointer<Uint8> Function(Uint32),
        Pointer<Uint8> Function(int)
      >('buffer_create');
  check(
    create(0) == nullptr && buffer.liveCount == 0,
    'native null sözleşmesi',
  );
  check(!buffer.library.providesSymbol('buffer_missing'), 'eksik sembol');
  var missingRejected = false;
  try {
    buffer.library.lookup<NativeFunction<Int32 Function()>>('buffer_missing');
  } on ArgumentError {
    missingRejected = true;
  }
  check(missingRejected, 'lookup eksik sembolü reddetmeli');
  print(
    'davranış: 1/4/16, bağımsız kopya, guard, null, finally ve sembol reddi',
  );
}
