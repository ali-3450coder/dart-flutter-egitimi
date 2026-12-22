import 'dart:io';

import 'label.dart';

bool rejects(String body) {
  try {
    parseLabel(body);
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  if (parseLabel('{"label":" çay "}') != 'çay' ||
      !rejects('{"label":" "}') ||
      !rejects('{"label":4}') ||
      !rejects('{"label":"a","publish":true}') ||
      !rejects('{}') ||
      !rejects('{')) {
    print('Etiket doğrulaması başarısız.');
    exitCode = 1;
    return;
  }
  print('Etiket doğrulaması geçti.');
}
