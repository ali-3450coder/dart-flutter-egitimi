import 'dart:typed_data';

Uint8List encodeCounter(int value) {
  if (value < 0 || value > 65535) {
    throw RangeError.range(value, 0, 65535, 'value');
  }
  final bytes = Uint8List(2);
  ByteData.sublistView(bytes).setUint16(0, value, Endian.little);
  return bytes;
}

void main() {
  final bytes = encodeCounter(4660);
  print('little byte: $bytes');
  print('geri: ${ByteData.sublistView(bytes).getUint16(0, Endian.little)}');
}
