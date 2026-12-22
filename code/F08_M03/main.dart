import 'dart:convert';
import 'dart:io';

import 'analyzer.dart';
import 'application.dart';
import 'failure.dart';

Future<void> main(List<String> args) async {
  exitCode = await runCli(
    args,
    writeOut: stdout.write,
    writeError: stderr.write,
    analyze: (request) async {
      try {
        final report = await analyzeEvents(
          File(request.input).openRead(),
          level: request.level,
        );
        stdout.write('${jsonEncode(report)}\n');
        return 0;
      } on InputFailure catch (error) {
        stderr.write('${error.diagnostic}\n');
        return 3;
      } on FileSystemException {
        stderr.write('IO\n');
        return 3;
      }
    },
  );
}
