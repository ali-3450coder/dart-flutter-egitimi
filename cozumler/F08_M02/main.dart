import 'dart:io';

import 'echo.dart';

const echoUsage = 'Usage: echo-plan --word <text> [--repeat 1|2|3]\n';

int runEcho(
  List<String> args, {
  required void Function(String) writeOut,
  required void Function(String) writeError,
  required void Function(EchoRequest) perform,
}) {
  final EchoRequest? request;
  try {
    request = parseEcho(args);
  } on EchoUsageError {
    writeError('USAGE\n');
    return 2;
  }
  if (request == null) {
    writeOut(echoUsage);
    return 0;
  }
  perform(request);
  return 0;
}

void main(List<String> args) {
  exitCode = runEcho(
    args,
    writeOut: stdout.write,
    writeError: stderr.write,
    perform: (request) {
      for (var index = 0; index < request.repeat; index++) {
        stdout.write('${request.word}\n');
      }
    },
  );
}
