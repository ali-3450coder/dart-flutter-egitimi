import 'dart:io';

import 'application.dart';

void main(List<String> args) {
  exitCode = runCli(
    args,
    writeOut: stdout.write,
    writeError: stderr.write,
    analyze: (request) {
      stderr.write('ANALYSIS_NOT_IMPLEMENTED\n');
      return 3;
    },
  );
}
