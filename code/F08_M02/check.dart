import 'application.dart';
import 'parser.dart';
import 'wrong.dart';

void require(bool condition, String message) {
  if (!condition) throw StateError(message);
}

final invalidArgs = <List<String>>[
  [],
  ['--input'],
  ['--input', ''],
  ['--input', '-'],
  ['--input', '--level', 'error'],
  ['--input', '--secret'],
  ['--input=x'],
  ['--input', 'a', '--level=error'],
  ['-i', 'a'],
  ['file.jsonl'],
  ['--unknown', 'a'],
  ['--INPUT', 'a'],
  ['--level', 'info'],
  ['--input', 'a', '--level'],
  ['--input', 'a', '--level', ''],
  ['--input', 'a', '--level', 'INFO'],
  ['--input', 'a', '--level', 'debug'],
  ['--input', 'a', '--input', 'a'],
  ['--input', 'a', '--input', 'b'],
  ['--input', 'a', '--level', 'info', '--level', 'info'],
  ['--help', '--input', 'a'],
  ['--input', 'a', '--help'],
  ['--help', '--help'],
  ['--input', 'a', 'extra'],
];

void main() {
  try {
    final request = wrongParse(['--input', 'a', '--input', 'b']);
    throw StateError('yinelenen --input kabul edildi: ${request.input}');
  } on StateError catch (error) {
    if (error.message != 'yinelenen --input kabul edildi: b') rethrow;
    print('RED: $error');
  }
  var valid = 0;
  for (final level in [null, 'info', 'warning', 'error']) {
    final args = ['--input', 'çalışma verisi.jsonl'];
    if (level != null) args.addAll(['--level', level]);
    final copy = List<String>.of(args);
    final request = parseArgs(args)!;
    require(request.input == 'çalışma verisi.jsonl', 'path korunmadı');
    require(request.level == level, 'level değişti');
    require(args.join('|') == copy.join('|'), 'argümanlar değiştirildi');
    valid++;
    if (level != null) {
      final reverse = parseArgs(['--level', level, '--input', 'a'])!;
      require(reverse.input == 'a' && reverse.level == level, 'seçenek sırası');
      valid++;
    }
  }
  for (final path in ['-draft.jsonl', 'a=b', ' ']) {
    require(parseArgs(['--input', path])!.input == path, 'literal path');
    valid++;
  }
  var ioCalls = 0;
  final out = StringBuffer();
  final err = StringBuffer();
  for (final args in invalidArgs) {
    out.clear();
    err.clear();
    final code = runCli(
      args,
      writeOut: out.write,
      writeError: err.write,
      analyze: (_) {
        ioCalls++;
        throw StateError('kullanım hatasında IO sınırı çağrıldı');
      },
    );
    require(code == 2 && out.isEmpty && err.toString() == 'USAGE\n', 'R04');
  }
  out.clear();
  err.clear();
  require(
    runCli(
          ['--help'],
          writeOut: out.write,
          writeError: err.write,
          analyze: (_) {
            ioCalls++;
            throw StateError('help IO sınırı çağırdı');
          },
        ) ==
        0,
    'help kodu',
  );
  require(
    out.toString() == usage && err.isEmpty && ioCalls == 0,
    'help kanalı',
  );
  final validCode = runCli(
    ['--input', 'çalışma verisi.jsonl', '--level', 'error'],
    writeOut: (_) => throw StateError('uygulama erken stdout yazdı'),
    writeError: (_) => throw StateError('uygulama erken stderr yazdı'),
    analyze: (request) {
      ioCalls++;
      require(request.input == 'çalışma verisi.jsonl', 'IO path');
      require(request.level == 'error', 'IO level');
      return 73;
    },
  );
  require(ioCalls == 1 && validCode == 73, 'analiz sonucu aktarımı');
  print('GREEN: $valid geçerli, ${invalidArgs.length} hatalı gramer; help');
  print('IO sınırı: kullanım/help 0; geçerli analiz 1; dönüş 73');
}
