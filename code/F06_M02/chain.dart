import 'dart:async';

Future<String> describeLevel(String input) {
  return Future<String>.value(input)
      .then<int>((text) => int.parse(text))
      .then<String>((value) => Future<String>.value('Seviye: $value'))
      .catchError((Object error, StackTrace stack) {
        return 'Geçersiz sayı';
      }, test: (Object error) => error is FormatException)
      .whenComplete(() => print('zincir tamamlandı'));
}

Future<void> main() {
  print('kayıt başladı');
  final result = describeLevel('42');
  print('kayıt bitti');
  return result
      .then<void>((value) => print(value))
      .then<String>((_) => describeLevel('bozuk'))
      .then<void>((value) => print(value));
}
