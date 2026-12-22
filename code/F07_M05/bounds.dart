import 'dart:typed_data';

void main() {
  final data = ByteData(2);
  try {
    print(data.getUint16(1, Endian.big));
  } on RangeError catch (error) {
    print('RangeError: ${error.message}');
  }
  data.setUint16(0, 65535, Endian.big);
  print('geçerli: ${data.getUint16(0, Endian.big)}');
}
