import 'dart:async';

Future<int> readScore(String input) {
  return Future<String>.value(input).then<int>((text) => int.parse(text));
}

Future<void> main() {
  return readScore('42').then<void>((value) => print('Puan: $value'));
}
