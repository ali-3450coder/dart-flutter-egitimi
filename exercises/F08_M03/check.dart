import 'dart:convert';
import 'dart:io';

import 'main.dart';

void require(bool condition, String label) {
  if (!condition) throw StateError(label);
}

Stream<List<int>> chunks(List<int> bytes, int size) async* {
  for (var start = 0; start < bytes.length; start += size) {
    final end = start + size < bytes.length ? start + size : bytes.length;
    yield bytes.sublist(start, end);
  }
}

Future<void> rejected(List<int> bytes, String expected) async {
  try {
    await summarize(chunks(bytes, 1));
    throw StateError('ret yok: $expected');
  } on FormatException catch (error) {
    require(error.message == expected, 'tanı: ${error.message}');
  }
}

Future<void> verify() async {
  const text =
      '{"label":"çay","units":2}\n{"label":"kalem","units":3}\n{"label":"çay","units":4}';
  for (final size in [1, 2, 7, 4096]) {
    final report = await summarize(
      chunks(utf8.encode(text), size),
      label: 'çay',
    );
    require(
      jsonEncode(report) == '{"accepted":3,"matched":2,"total":6}',
      'stream/schema/filter',
    );
  }
  require(
    (await summarize(const Stream<List<int>>.empty()))['accepted'] == 0,
    'boş',
  );
  final noMatch = await summarize(chunks(utf8.encode(text), 1), label: 'silgi');
  require(
    noMatch['accepted'] == 3 &&
        noMatch['matched'] == 0 &&
        noMatch['total'] == 0,
    'eşleşme yok',
  );
  for (final value in [
    '\n',
    '{}\n',
    '[]\n',
    '{"label":"çay","units":1.0}\n',
    '{"label":"","units":2}\n',
    '{"label":"x","units":0}\n',
    '{"label":"x","units":10}\n',
    '{"label":"x","units":2,"extra":1}\n',
    '{"label":"x","units":2}\r\n',
    r'{"label":"\ud800","units":1}',
    r'{"label":"\n","units":1}',
    '{"label":"${'x' * 21}","units":1}',
  ]) {
    await rejected(utf8.encode(value), 'INVALID');
  }
  await rejected([255], 'ENCODING');
  await rejected([
    239,
    187,
    191,
    ...utf8.encode('{"label":"x","units":1}'),
  ], 'ENCODING');
  final wide = '{"label":"x","units":1}'.padRight(127, ' ');
  final exactFile = '$wide\n' * 32;
  require(
    (await summarize(chunks(utf8.encode(exactFile), 3)))['accepted'] == 32,
    '4096byte dosya',
  );
  require(
    (await summarize(
          chunks(utf8.encode(exactFile.substring(0, exactFile.length - 1)), 1),
        ))['accepted'] ==
        32,
    '4095byte dosya',
  );
  await rejected(utf8.encode('${exactFile}x'), 'LIMIT');
  for (final count in [99, 100]) {
    require(
      (await summarize(
            chunks(utf8.encode('{"label":"x","units":1}\n' * count), 7),
          ))['accepted'] ==
          count,
      'satır sayısı sınırı',
    );
  }
  final base = '{"label":"x","units":1}';
  final atLimit = base.padRight(128, ' ');
  require(
    (await summarize(chunks(utf8.encode('$atLimit\n'), 1)))['accepted'] == 1,
    '128byte',
  );
  await rejected(utf8.encode('$atLimit '), 'LIMIT');
  await rejected(utf8.encode('${'$base\n' * 101}'), 'LIMIT');
}

Future<void> main() async {
  try {
    await verify();
    print('GREEN: bağımsız streaming/schema/filter ve sınırlar');
  } on StateError catch (error) {
    print('RED: ${error.message}');
    exitCode = 1;
  }
}
