import 'dart:ffi';

List<int> readReversed(
  DynamicLibrary library,
  int length, {
  bool failAfterAllocation = false,
}) {
  // TODO: F07_M07 bağımsız ödev sözleşmesini kendi adaptörünle uygula.
  throw UnimplementedError(
    'FFI ömür yönetimini öğrenci kopyasında uygula',
  );
}

void main(List<String> args) {
  final library = DynamicLibrary.open(args.single);
  print('ters byte kopyası: ${readReversed(library, 4)}');
}
