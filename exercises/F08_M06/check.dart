import 'dart:io';

import 'main.dart';

void main() {
  Probe probe(
    String name, {
    int code = 0,
    String out = 'ok\n',
    String err = '',
  }) => Probe(
    name: name,
    expectedExit: 0,
    actualExit: code,
    expectedOut: 'ok\n',
    actualOut: out,
    expectedError: '',
    actualError: err,
  );
  final input = [
    probe('clean'),
    probe('exit', code: 1),
    probe('LF', out: 'ok'),
    probe('privacy', err: 'SECRET'),
    probe('both', code: 3, out: ''),
  ];
  final result = failedProbes(input);
  final valid =
      result.join(',') == 'exit,LF,privacy,both' &&
      input.length == 5 &&
      failedProbes([]).isEmpty &&
      failedProbes([probe('clean')]).isEmpty;
  print(
    valid
        ? 'GREEN: exit/stdout/stderr; LF; order; input; empty'
        : 'RED: exit/stdout/stderr; LF; order; input; empty',
  );
  if (!valid) exitCode = 1;
}
