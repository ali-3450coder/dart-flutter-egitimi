import 'dart:async';

Future<String> task(bool fail) {
  if (fail) {
    return Future<String>.error(StateError('iş'));
  }
  return Future<String>.value('iş değeri');
}

Future<void> observe(bool taskFails, bool cleanupFails) {
  return task(taskFails)
      .whenComplete(() {
        print('temizlik başladı');
        if (cleanupFails) {
          return Future<void>.error(FormatException('temizlik'));
        }
        return Future<void>.value();
      })
      .then<void>(
        (value) => print('değer: $value'),
        onError: (Object error, StackTrace stack) {
          print('hata: ${error.runtimeType}');
        },
      );
}

Future<void> main() {
  return observe(false, false)
      .then<void>((_) => observe(true, false))
      .then<void>((_) => observe(false, true))
      .then<void>((_) => observe(true, true))
      .then<String>((_) => Future<String>.error(StateError('iş')))
      .whenComplete(() {
        throw FormatException('senkron temizlik');
      })
      .then<void>(
        (value) => print(value),
        onError: (Object error) {
          print('senkron temizlik hatası: ${error.runtimeType}');
        },
      );
}
