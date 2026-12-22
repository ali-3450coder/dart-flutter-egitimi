import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final fixture = Platform.script.resolve('sql_fixture.py').toFilePath();
  final result = await Process.run(
    'python',
    ['-X', 'utf8', '-B', fixture, ...args],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  exitCode = result.exitCode;
}
