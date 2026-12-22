import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final root = Platform.script.resolve('../');
  final config = jsonDecode(
    File.fromUri(root.resolve('tool/schema.json')).readAsStringSync(),
  ) as Map<String, dynamic>;
  final version = config['schemaVersion'];
  if (version is! int || version < 1) {
    throw FormatException('schemaVersion pozitif int olmalı');
  }
  final expected =
      '// tool/generate.dart üretti; elle düzenleme.\n'
      'const schemaVersion = $version;\n';
  final output = File.fromUri(root.resolve('lib/src/generated/schema.dart'));
  if (args.contains('--check')) {
    if (!output.existsSync() || output.readAsStringSync() != expected) {
      stderr.writeln('generated drift');
      exitCode = 2;
      return;
    }
    print('generated güncel');
    return;
  }
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(expected);
  print('generated yazıldı');
}
