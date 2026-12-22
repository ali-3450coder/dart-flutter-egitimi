import 'dart:async';

Future<int> readScore(String input) {
  return Future<String>.value(input).then<int>((text) {
    final value = int.parse(text);
    if (value < 0 || value > 100) {
      throw RangeError.range(value, 0, 100, 'score');
    }
    return value;
  });
}

Future<void> showScore(String input) {
  return readScore(input)
      .catchError(
        (Object error) => 0,
        test: (Object error) {
          return error is FormatException;
        },
      )
      .then<void>(
        (value) => print('Puan: $value'),
        onError: (Object error, StackTrace stack) {
          print('Reddedildi: ${error.runtimeType}');
        },
      )
      .whenComplete(() => print('Deneme bitti'));
}

Future<void> main() {
  return showScore('42')
      .then<void>((_) => showScore('bozuk'))
      .then<void>((_) => showScore('101'));
}
