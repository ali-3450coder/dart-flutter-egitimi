import 'dart:io';

import 'level.dart';

void main() {
  final values = acceptedLevels(['info', 'warning', 'warning', 'debug']);
  if (values.length != 2 ||
      !values.contains('info') ||
      !values.contains('warning') ||
      acceptedLevels(['x']).isNotEmpty ||
      acceptedLevels([]).isNotEmpty) {
    print('Seviye sözleşmesi başarısız.');
    exitCode = 1;
    return;
  }
  print('Seviye sözleşmesi geçti.');
}
