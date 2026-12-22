import 'dart:convert';
import 'dart:io';

import 'runner.dart';

Future<void> main() async {
  var released = false;
  Stream<List<int>> source() async* {
    try {
      yield utf8.encode('{}\n' * 1000);
      throw const FileSystemException('SECRET/path');
    } finally {
      released = true;
    }
  }

  final out = StringBuffer();
  final err = StringBuffer();
  final code = await execute(
    ['--input', 'SECRET/path'],
    open: (_) => source(),
    writeOut: out.write,
    writeError: err.write,
  );
  final expected =
      [for (var i = 1; i <= 20; i++) 'INVALID_RECORD line=$i\n'].join() +
      'DIAGNOSTICS_TRUNCATED\nIO\n';
  if (code != 3 || out.isNotEmpty || err.toString() != expected || !released) {
    throw StateError('bounded diagnostic/fatal/cleanup');
  }
  for (final error in [
    const FileSystemException('SECRET'),
    StateError('SECRET'),
  ]) {
    final output = StringBuffer();
    final diagnostic = StringBuffer();
    final actual = await execute(
      ['--input', 'SECRET'],
      open: (_) => throw error,
      writeOut: output.write,
      writeError: diagnostic.write,
    );
    final expectedCode = error is FileSystemException ? 'IO\n' : 'INTERNAL\n';
    if (actual != 3 ||
        output.isNotEmpty ||
        diagnostic.toString() != expectedCode) {
      throw StateError('synchronous open ownership');
    }
  }
  print(
    'RISK: 1000 bozuk ardından IO; sınırlı tanı22satır; boş stdout; cleanup; senkron IO/INTERNAL',
  );
}
