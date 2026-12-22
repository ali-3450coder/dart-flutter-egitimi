import 'dart:convert';
import 'dart:typed_data';

void main() {
  const text = 'Ç😀';
  final bytes = Uint8List.fromList(utf8.encode(text));
  print(
    'UTF16=${text.length} kodNoktası=${text.runes.length} '
    'byte=${bytes.length}',
  );
  print('UTF8: $bytes');
  print('metin: ${utf8.decode(bytes, allowMalformed: false)}');
  for (final broken in <List<int>>[
    [255],
    [195],
  ]) {
    try {
      utf8.decode(broken, allowMalformed: false);
      throw StateError('bozuk veri kabul edildi');
    } on FormatException catch (error) {
      print('reddedildi: ${error.message}');
    }
  }
  print('kayıplı: ${utf8.decode([195], allowMalformed: true)}');
}
