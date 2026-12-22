import 'dart:io';

import 'echo.dart';
import 'main.dart';

void require(bool condition, String label) {
  if (!condition) throw StateError(label);
}

void verify() {
  final request = parseEcho(['--word', 'çalışma', '--repeat', '2']);
  require(request?.word == 'çalışma' && request?.repeat == 2, 'word/repeat');
  require(
    parseEcho(['--repeat', '3', '--word', '-'])?.repeat == 3,
    'sıra/dash',
  );
  require(parseEcho(['--word', 'a=b'])?.repeat == 1, 'varsayılan');
  require(parseEcho(['--help']) == null, 'help');
  final bad = <List<String>>[
    [],
    ['--word'],
    ['--word', ''],
    ['--word', '--repeat', '2'],
    ['--word=x'],
    ['-w', 'x'],
    ['x'],
    ['--unknown', 'x'],
    ['--word', 'x', '--word', 'x'],
    ['--word', 'x', '--repeat', '2', '--repeat', '3'],
    ['--word', 'x', '--repeat', '0'],
    ['--word', 'x', '--repeat', '4'],
    ['--word', 'x', '--repeat', '01'],
    ['--word', 'a\nb'],
    ['--word', 'a\rb'],
    ['--help', '--word', 'x'],
  ];
  var calls = 0;
  for (final args in bad) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = runEcho(
      args,
      writeOut: out.write,
      writeError: err.write,
      perform: (_) {
        calls++;
      },
    );
    require(
      code == 2 && out.isEmpty && err.toString() == 'USAGE\n',
      'ret kanalı',
    );
  }
  final out = StringBuffer();
  final err = StringBuffer();
  require(
    runEcho(
          ['--help'],
          writeOut: out.write,
          writeError: err.write,
          perform: (_) {
            calls++;
          },
        ) ==
        0,
    'help kodu',
  );
  require(
    out.toString() == echoUsage && err.isEmpty && calls == 0,
    'help/sınır',
  );
  final args = ['--word', 'koru'];
  parseEcho(args);
  require(
    args.length == 2 && args[0] == '--word' && args[1] == 'koru',
    'girdi korunumu',
  );
}

void main() {
  try {
    verify();
    print('GREEN: bağımsız echo grameri ve sınır');
  } on StateError catch (error) {
    print('RED: $error');
    exitCode = 1;
  }
}
