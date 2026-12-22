import 'dart:io';

import 'fixture_source.dart';
import 'runner.dart';

Future<void> main(List<String> args) async {
  final source = FixtureSource(Directory.fromUri(Platform.script.resolve('.')));
  exitCode = await execute(
    args,
    open: source.open,
    writeOut: stdout.write,
    writeError: stderr.write,
  );
}
