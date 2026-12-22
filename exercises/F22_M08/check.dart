import 'dart:io';

import 'minimize.dart';

bool rejects(Map<String, String> form) {
  try {
    minimize(form);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final request = minimize({'task': ' Özet ', 'note': 'sentetik'});
  if (request.length != 1 ||
      request['task'] != 'Özet' ||
      !rejects({}) ||
      !rejects({'task': ' '})) {
    print('Minimizasyon kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('Minimizasyon kontrolü geçti.');
}
