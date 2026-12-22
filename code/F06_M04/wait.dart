import 'dart:async';

Future<void> showFailure(bool eager) async {
  final first = Completer<String>();
  final second = Completer<String>();
  final observed =
      Future.wait<String>(
        [first.future, second.future],
        eagerError: eager,
        cleanUp: (value) => print('temizle: $value'),
      ).then<void>(
        (values) => print(values),
        onError: (Object error) => print('grup hatası: ${error.runtimeType}'),
      );
  first.completeError(StateError('ilk hata'));
  await Future<void>.delayed(Duration.zero);
  print('ikinci henüz bitmedi: $eager');
  second.complete('geç kaynak');
  await observed;
}

Future<void> main() async {
  final first = Completer<String>();
  final second = Completer<String>();
  final results = Future.wait<String>([
    first.future,
    second.future,
  ], cleanUp: (value) => print('başarıda çağrılmamalı: $value'));
  second.complete('B');
  print('B tamamlandı');
  first.complete('A');
  print('A tamamlandı');
  print(await results);
  await showFailure(false);
  await showFailure(true);
}
