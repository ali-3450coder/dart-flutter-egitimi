import 'application.dart';

void main() {
  final payloads = [
    '--secret=token',
    'çalışma\nSAHTE_TANI',
    '\u001b[31m',
    'mail@example.invalid',
  ];
  var cases = 0;
  for (final payload in payloads) {
    final out = StringBuffer();
    final err = StringBuffer();
    var ioCalls = 0;
    final code = runCli(
      ['--input', payload, '--input', 'second'],
      writeOut: out.write,
      writeError: err.write,
      analyze: (_) {
        ioCalls++;
        return 0;
      },
    );
    if (code != 2 ||
        out.isNotEmpty ||
        err.toString() != 'USAGE\n' ||
        ioCalls != 0) {
      throw StateError('ham argüman sızıntısı veya erken IO');
    }
    cases++;
  }
  print('RISK: $cases güvenilmeyen argüman; sabit tanı, IO 0');
}
