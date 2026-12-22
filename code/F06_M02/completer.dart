import 'dart:async';

Future<String> receive(bool fail) {
  final completer = Completer<String>();
  Timer.run(() {
    if (fail) {
      completer.completeError(FormatException('yanıt'), StackTrace.current);
    } else {
      completer.complete('İstanbul 😀');
    }
    print('tamamlama istendi: ${completer.isCompleted}');
    try {
      completer.complete('ikinci');
    } on StateError {
      print('ikinci tamamlama reddedildi');
    }
  });
  return completer.future;
}

Future<void> main() {
  return receive(false)
      .then<void>((value) => print('alındı: $value'))
      .then<String>((_) => receive(true))
      .catchError((Object error, StackTrace stack) {
        print('yanıt hatası: ${error.runtimeType}');
        return 'yedek yanıt';
      })
      .then<void>((value) => print('alındı: $value'));
}
