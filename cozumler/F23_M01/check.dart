import 'dart:convert';
import 'dart:io';

import 'encode.dart';

void main() {
  final encoded = encodeText('çay');
  if (encoded != 'w6dheQ==' ||
      utf8.decode(base64Decode(encoded)) != 'çay' ||
      encodeText('abc') != 'YWJj' ||
      encodeText('') != '') {
    print('UTF-8 taşıma kontrolü başarısız.');
    exitCode = 1;
    return;
  }
  print('UTF-8 taşıma kontrolü geçti.');
}
