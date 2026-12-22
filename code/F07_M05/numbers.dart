import 'dart:typed_data';

void main() {
  final bytes = Uint8List(4);
  final data = ByteData.sublistView(bytes);
  data.setUint16(0, 0x1234, Endian.big);
  data.setUint16(2, 0x1234, Endian.little);
  print('byte: $bytes');
  print('big: ${data.getUint16(0, Endian.big)}');
  print('little: ${data.getUint16(0, Endian.little)}');
  print('default: ${data.getUint16(0)}');
  final truncated = Uint8List.fromList([0, 255, 256, -1]);
  print('alt8: $truncated');
}
