import 'dart:convert';

import 'analyzer.dart';
import 'application.dart';
import 'events.dart';
import 'failure.dart';
import 'wrong.dart';

void require(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Stream<List<int>> chunks(List<int> bytes, int size) async* {
  for (var start = 0; start < bytes.length; start += size) {
    final end = start + size < bytes.length ? start + size : bytes.length;
    yield bytes.sublist(start, end);
  }
}

Future<void> rejects(List<int> bytes, String diagnostic) async {
  try {
    await analyzeEvents(chunks(bytes, 1));
    throw StateError('ret bekleniyordu: $diagnostic');
  } on InputFailure catch (error) {
    require(error.diagnostic == diagnostic, 'yanlış tanı: ${error.diagnostic}');
  }
}

String row(String level, String message) =>
    jsonEncode({'level': level, 'message': message});

Future<void> main() async {
  final split = <List<int>>[
    [195],
    [167],
  ];
  try {
    await wrongChunks(Stream.fromIterable(split)).drain<void>();
    throw StateError('UTF8 chunk kusuru yakalanmadı');
  } on FormatException catch (error) {
    require(
      error.message == 'Unfinished UTF-8 octet sequence',
      'özgül UTF8 hatası',
    );
    print('RED: ${error.message}');
  }
  final clean =
      '${row('info', 'çalışma')}\r\n${row('error', '😀')}\n${row('warning', 'son')}';
  for (final size in [1, 2, 3, 7, 4096]) {
    final report = await analyzeEvents(
      chunks(utf8.encode(clean), size),
      level: 'error',
    );
    require(
      jsonEncode(report) == '{"accepted":3,"rejected":0,"matched":1,"levels":{"info":0,"warning":0,"error":1}}',
      'R01/R05 chunk=$size',
    );
  }
  final empty = await analyzeEvents(const Stream<List<int>>.empty());
  require(
    jsonEncode(empty) == '{"accepted":0,"rejected":0,"matched":0,"levels":{"info":0,"warning":0,"error":0}}',
    'boş dosya',
  );
  final all = await analyzeEvents(chunks(utf8.encode(clean), 1));
  require(all['accepted'] == 3 && all['matched'] == 3, 'filtresiz');
  final none = await analyzeEvents(
    chunks(utf8.encode(row('info', 'x')), 1),
    level: 'error',
  );
  require(none['accepted'] == 1 && none['matched'] == 0, 'eşleşme yok');
  for (final suffix in ['', '\n', '\r\n']) {
    final report = await analyzeEvents(
      chunks(utf8.encode(row('info', 'x') + suffix), 1),
    );
    require(report['accepted'] == 1, 'sonlandırıcı');
  }
  final invalid = [
    '',
    ' ',
    '{}',
    '[]',
    'null',
    '1',
    '{',
    '{"level":"info"}',
    '{"level":"info","message":"x","extra":1}',
    '{"level":1,"message":"x"}',
    '{"level":"INFO","message":"x"}',
    '{"level":"info","message":null}',
    row('info', ''),
    row('info', 'x' * 257),
    row('info', '\n'),
    row('info', '\r'),
    row('info', '\t'),
    row('info', '\u007f'),
    r'{"level":"info","message":"\ud800"}',
    r'{"level":"info","message":"\udfff"}',
  ];
  for (final text in invalid) {
    // LF, boş string'i de boş fiziksel kayda dönüştürür.
    await rejects(utf8.encode('$text\n'), 'INVALID_RECORD line=1');
  }
  for (final message in ['x' * 256, '😀' * 256, 'Türkçe', '\ufeff']) {
    require(
      parseEvent(utf8.encode(row('warning', message)), 1).level == 'warning',
      'scalar kabul',
    );
  }
  require(
    parseEvent(
          utf8.encode(r'{"level":"info","level":"error","message":"x"}'),
          1,
        ).level ==
        'error',
    'v1 duplicate son değer',
  );
  await rejects([239, 187, 191, ...utf8.encode(row('info', 'x'))], 'ENCODING');
  await rejects(
    utf8.encode('${row('info', 'x')}\n\ufeff${row('info', 'x')}'),
    'ENCODING',
  );
  await rejects([195, 10], 'ENCODING');
  await rejects([255], 'ENCODING');
  await rejects([237, 160, 128], 'ENCODING');
  await rejects(utf8.encode('${row('info', 'x')}\r'), 'INVALID_RECORD line=1');
  await rejects(
    utf8.encode('${row('info', 'x')}\r${row('error', 'x')}'),
    'INVALID_RECORD line=1',
  );
  await rejects(
    utf8.encode('${row('info', 'x')}\n\n'),
    'INVALID_RECORD line=2',
  );
  var calls = 0;
  final err = StringBuffer();
  final code = await runCli(
    ['--input'],
    writeOut: (_) => throw StateError('erken stdout'),
    writeError: err.write,
    analyze: (_) async {
      calls++;
      return 0;
    },
  );
  require(
    code == 2 && calls == 0 && err.toString() == 'USAGE\n',
    'async IO sınırı',
  );
  var released = false;
  Stream<List<int>> observedSource() async* {
    try {
      yield utf8.encode('{}\n');
      throw StateError('ilk kusurdan sonra kaynak tüketildi');
    } finally {
      released = true;
    }
  }

  try {
    await analyzeEvents(observedSource());
    throw StateError('ilk kusur kabul edildi');
  } on InputFailure catch (error) {
    require(error.diagnostic == 'INVALID_RECORD line=1', 'iptal tanısı');
  }
  require(released, 'upstream finally çalışmadı');
  print('GREEN: 5 chunk boyu; CRLF/UTF8 sınırları; R01/R05');
  print(
    'SCHEMA: 20 ret; scalar/BOM/bareCR/boş satır; async IO 0; kaynak finally',
  );
}
