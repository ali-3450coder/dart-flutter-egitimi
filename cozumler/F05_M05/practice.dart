import 'dart:convert';

void main() {
  const bytes = [0xc3, 0x28];
  try {
    print(utf8.decode(bytes, allowMalformed: false));
  } on FormatException {
    print('Ret: bozuk UTF-8');
  }
}
