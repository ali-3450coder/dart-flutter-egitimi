import 'dart:ffi';

class NativeBuffer {
  NativeBuffer(String path) : library = DynamicLibrary.open(path);

  final DynamicLibrary library;
  late final _create = library
      .lookupFunction<
        Pointer<Uint8> Function(Uint32),
        Pointer<Uint8> Function(int)
      >('buffer_create');
  late final _destroy = library
      .lookupFunction<
        Void Function(Pointer<Uint8>),
        void Function(Pointer<Uint8>)
      >('buffer_destroy');
  late final _live = library.lookupFunction<Int32 Function(), int Function()>(
    'buffer_live',
  );

  int get liveCount => _live();

  List<int> read(int length, {bool failAfterAllocation = false}) {
    if (length < 1 || length > 16) {
      throw RangeError.range(length, 1, 16, 'length');
    }
    // Serbest bırakma sembolünü tahsisten önce çöz: lookup hatası sızıntı yapmasın.
    final destroy = _destroy;
    final pointer = _create(length);
    if (pointer == nullptr) throw StateError('native allocation failed');
    try {
      if (failAfterAllocation) throw StateError('işleme hatası');
      final view = pointer.asTypedList(length);
      return List<int>.of(view);
    } finally {
      destroy(pointer);
    }
  }
}
