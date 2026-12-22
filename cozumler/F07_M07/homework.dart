import 'dart:ffi';

List<int> readReversed(
  DynamicLibrary library,
  int length, {
  bool failAfterAllocation = false,
}) {
  if (length < 1 || length > 16) {
    throw RangeError.range(length, 1, 16, 'length');
  }
  final destroy = library
      .lookupFunction<
        Void Function(Pointer<Uint8>),
        void Function(Pointer<Uint8>)
      >('buffer_destroy');
  final create = library
      .lookupFunction<
        Pointer<Uint8> Function(Uint32),
        Pointer<Uint8> Function(int)
      >('buffer_create');
  final pointer = create(length);
  if (pointer == nullptr) throw StateError('native allocation failed');
  try {
    if (failAfterAllocation) throw StateError('işleme hatası');
    final view = pointer.asTypedList(length);
    final copy = <int>[];
    for (var index = length - 1; index >= 0; index--) {
      copy.add(view[index]);
    }
    return copy;
  } finally {
    destroy(pointer);
  }
}

void main(List<String> args) {
  final library = DynamicLibrary.open(args.single);
  print('ters byte kopyası: ${readReversed(library, 4)}');
}
