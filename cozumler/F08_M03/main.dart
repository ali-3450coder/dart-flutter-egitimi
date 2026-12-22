import 'dart:convert';

Stream<List<int>> _lines(Stream<List<int>> source) async* {
  var total = 0;
  var completed = 0;
  var buffer = <int>[];
  await for (final chunk in source) {
    for (final byte in chunk) {
      total++;
      if (total > 4096 || completed >= 100) {
        throw const FormatException('LIMIT');
      }
      if (byte == 13) throw const FormatException('INVALID');
      if (byte == 10) {
        completed++;
        final complete = buffer;
        buffer = <int>[];
        yield complete;
      } else {
        if (buffer.length >= 128) throw const FormatException('LIMIT');
        buffer.add(byte);
      }
    }
  }
  if (buffer.isNotEmpty) yield buffer;
}

Future<Map<String, int>> summarize(
  Stream<List<int>> source, {
  String? label,
}) async {
  var accepted = 0;
  var matched = 0;
  var total = 0;
  await for (final bytes in _lines(source)) {
    if (bytes.length >= 3 &&
        bytes[0] == 239 &&
        bytes[1] == 187 &&
        bytes[2] == 191) {
      throw const FormatException('ENCODING');
    }
    final String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw const FormatException('ENCODING');
    }
    final dynamic value;
    try {
      value = jsonDecode(text);
    } on FormatException {
      throw const FormatException('INVALID');
    }
    if (value is! Map<String, dynamic> ||
        value.length != 2 ||
        !value.containsKey('label') ||
        !value.containsKey('units')) {
      throw const FormatException('INVALID');
    }
    final name = value['label'];
    final units = value['units'];
    if (name is! String || units is! int || units < 1 || units > 9) {
      throw const FormatException('INVALID');
    }
    var count = 0;
    for (final scalar in name.runes) {
      count++;
      if (scalar < 32 ||
          scalar == 127 ||
          (scalar >= 0xD800 && scalar <= 0xDFFF)) {
        throw const FormatException('INVALID');
      }
    }
    if (count < 1 || count > 20) throw const FormatException('INVALID');
    accepted++;
    if (label == null || name == label) {
      matched++;
      total += units;
    }
  }
  return {'accepted': accepted, 'matched': matched, 'total': total};
}
