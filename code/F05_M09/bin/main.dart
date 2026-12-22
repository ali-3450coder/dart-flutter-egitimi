import 'dart:io';

import 'package:level_checks/levels.dart';

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln('Kullanım: main <0..100>');
    exitCode = 64;
    return;
  }
  try {
    print(parseLevel(arguments.single));
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 65;
  } on RangeError {
    stderr.writeln('Aralık: 0..100');
    exitCode = 65;
  }
}
