import 'dart:convert';
import 'dart:io';

import 'analyzer.dart';
import 'application.dart';
import 'failure.dart';

Future<int> execute(
  List<String> args, {
  required Stream<List<int>> Function(String) open,
  required void Function(String) writeOut,
  required void Function(String) writeError,
}) async {
  return runCli(
    args,
    writeOut: writeOut,
    writeError: writeError,
    analyze: (request) async {
      final Map<String, Object> report;
      try {
        report = await analyzeEvents(
          open(request.input),
          level: request.level,
          diagnose: writeError,
        );
      } on InputFailure catch (error) {
        writeError('${error.code}\n');
        return 3;
      } on FileSystemException {
        writeError('IO\n');
        return 3;
      } catch (_) {
        writeError('INTERNAL\n');
        return 3;
      }
      writeOut('${jsonEncode(report)}\n');
      return report['rejected'] == 0 ? 0 : 1;
    },
  );
}
