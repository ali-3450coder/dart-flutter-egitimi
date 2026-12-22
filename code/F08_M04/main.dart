import 'dart:io';

import 'runner.dart';

Future<void> main(List<String> args) async {
  exitCode = await execute(
    args,
    open: (path) => File(path).openRead(),
    writeOut: stdout.write,
    writeError: stderr.write,
  );
}
