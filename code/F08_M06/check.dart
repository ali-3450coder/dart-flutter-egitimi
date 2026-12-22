import 'dart:convert';
import 'dart:io';

import 'runner.dart';

void require(bool value, String label) {
  if (!value) throw StateError(label);
}

String row(String level) =>
    jsonEncode({'level': level, 'message': 'Türkçe 😀'});
Stream<List<int>> chunks(String text, int size) async* {
  final bytes = utf8.encode(text);
  for (var i = 0; i < bytes.length; i += size) {
    yield bytes.sublist(i, i + size < bytes.length ? i + size : bytes.length);
  }
}

Future<void> main() async {
  Future<void> check(
    Stream<List<int>> Function() source,
    int code,
    String output,
    String error,
  ) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final actual = await execute(
      ['--input', 'synthetic', '--level', 'error'],
      open: (_) => source(),
      writeOut: out.write,
      writeError: err.write,
    );
    require(
      actual == code && out.toString() == output && err.toString() == error,
      'expected=$code actual=$actual out=$out err=$err',
    );
  }

  const report =
      '{"accepted":2,"rejected":1,"matched":1,"levels":{"info":0,"warning":0,"error":1}}\n';
  for (final size in [1, 2, 7, 4096]) {
    await check(
      () => chunks('${row('info')}\n{}\n${row('error')}', size),
      1,
      report,
      'INVALID_RECORD line=2\n',
    );
  }
  for (final count in [19, 20, 21, 25]) {
    final diagnostics =
        [
          for (var i = 1; i <= (count < 20 ? count : 20); i++)
            'INVALID_RECORD line=$i\n',
        ].join() +
        (count > 20 ? 'DIAGNOSTICS_TRUNCATED\n' : '');
    await check(
      () => chunks('{}\n' * count, 3),
      1,
      '{"accepted":0,"rejected":$count,"matched":0,"levels":{"info":0,"warning":0,"error":0}}\n',
      diagnostics,
    );
  }
  var released = false;
  Stream<List<int>> fail(Object error) async* {
    try {
      yield utf8.encode('${row('info')}\n{}\n');
      throw error;
    } finally {
      released = true;
    }
  }

  await check(
    () => fail(const FileSystemException('SECRET/path')),
    3,
    '',
    'INVALID_RECORD line=2\nIO\n',
  );
  require(released, 'finally');
  await check(
    () => fail(StateError('SECRET/token')),
    3,
    '',
    'INVALID_RECORD line=2\nINTERNAL\n',
  );
  await check(
    () async* {
      yield utf8.encode('{}\n');
      yield [255];
    },
    3,
    '',
    'INVALID_RECORD line=1\nENCODING\n',
  );
  await check(
    () => chunks('{}\n${'x' * 4097}', 11),
    3,
    '',
    'INVALID_RECORD line=1\nLIMIT\n',
  );
  await check(
    () => chunks('${row('info')}\rX\n${row('error')}\r\n', 1),
    1,
    '{"accepted":1,"rejected":1,"matched":1,"levels":{"info":0,"warning":0,"error":1}}\n',
    'INVALID_RECORD line=1\n',
  );
  var calls = 0;
  final err = StringBuffer();
  final code = await execute(
    ['--input'],
    open: (_) {
      calls++;
      throw StateError('IO');
    },
    writeOut: (_) => throw StateError('stdout'),
    writeError: err.write,
  );
  require(
    code == 2 && calls == 0 && err.toString() == 'USAGE\n',
    'usage priority',
  );
  print(
    'GREEN: partial/filter/chunks; tanı19/20/21/25; IO/INTERNAL/ENCODING/LIMIT; cleanup; usage',
  );
}
