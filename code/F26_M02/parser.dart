import 'dart:convert';

typedef Event = ({String id, String source, String level});

List<Event> parseBatch(List<int> bytes) {
  if (bytes.length > 1024) throw const FormatException('Gövde sınırı.');
  final events = <Event>[];
  final ids = <String>{};
  for (final line in const LineSplitter().convert(utf8.decode(bytes))) {
    if (events.length >= 5 || utf8.encode(line).length > 180) {
      throw const FormatException('Satır veya kayıt sınırı.');
    }
    final Object? value = jsonDecode(line);
    if (value is! Map<String, dynamic> || value.length != 3) {
      throw const FormatException('Olay şeması geçersiz.');
    }
    final Object? id = value['id'];
    final Object? source = value['source'];
    final Object? level = value['level'];
    if (id is! String ||
        id.trim().isEmpty ||
        id.length > 40 ||
        source is! String ||
        !{'service', 'worker'}.contains(source) ||
        level is! String ||
        !{'info', 'warning'}.contains(level) ||
        !ids.add(id)) {
      throw const FormatException('Olay alanları geçersiz.');
    }
    events.add((id: id, source: source, level: level));
  }
  if (events.isEmpty) throw const FormatException('Kayıt gerekli.');
  return List.unmodifiable(events);
}
