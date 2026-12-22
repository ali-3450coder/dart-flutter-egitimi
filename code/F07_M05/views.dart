import 'dart:typed_data';

void main() {
  final storage = Uint8List.fromList([170, 187, 18, 52, 204]);
  final part = Uint8List.view(storage.buffer, 2, 2);
  final wrong = ByteData.view(part.buffer, 0, part.lengthInBytes);
  final right = ByteData.view(
    part.buffer,
    part.offsetInBytes,
    part.lengthInBytes,
  );
  final automatic = ByteData.sublistView(part);
  final copy = Uint8List.fromList(part);
  print(
    'yanlış=${wrong.getUint16(0)} doğru=${right.getUint16(0)} '
    'otomatik=${automatic.getUint16(0)}',
  );
  part[0] = 255;
  print('kaynak: $storage');
  print('görünüm: $part kopya: $copy');
  print('paylaşılan okuma: ${automatic.getUint16(0)}');
}
