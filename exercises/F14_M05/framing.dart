import 'dart:convert';

class Event {
  final String id;
  final String type;
  final String data;
  const Event(this.id, this.type, this.data);
}

// Sonlu öğretim yanıtı: tüm HTTP gövdesi en fazla 4096 byte.
Stream<Event> parseEvents(
  Stream<List<int>> bytes, {
  String lastId = '',
}) async* {
  var total = 0;
  Stream<List<int>> bounded() async* {
    await for (final chunk in bytes) {
      total += chunk.length;
      if (total > 4096) throw const FormatException('body_limit');
      yield chunk;
    }
  }

  var id = lastId;
  var type = '';
  var first = true;
  final data = <String>[];
  await for (var line
      in bounded().transform(utf8.decoder).transform(const LineSplitter())) {
    if (first && line.startsWith('\uFEFF')) line = line.substring(1);
    first = false;
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        yield Event(id, type.isEmpty ? 'message' : type, data.join('\n'));
      }
      data.clear();
      type = '';
      continue;
    }
    if (line.startsWith(':')) continue;
    final colon = line.indexOf(':');
    final field = colon < 0 ? line : line.substring(0, colon);
    var value = colon < 0 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);
    switch (field) {
      case 'data':
        data.add(value);
      case 'event':
        type = value;
      case 'id':
        if (!value.contains('\u0000')) id = value;
      // retry ve bilinmeyen alanlar bu manuel istemcide kullanılmaz.
    }
  }
  // EOF boş satır değildir: yarım event yayımlanmaz.
}

class SequenceGate {
  int last = 0;
  bool accept(int id) {
    if (id < 1 || id > 100) throw const FormatException('id_range');
    if (id <= last) return true; // Kasıtlı hata: tekrar yeni veri sayılıyor.
    if (id != last + 1) throw const FormatException('sequence_gap');
    last = id;
    return true;
  }
}
