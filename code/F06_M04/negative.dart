import 'dart:async';

Future<void> main() async {
  final first = Completer<String>();
  final second = Completer<String>();
  final observed =
      Future.wait<String>(
        [first.future, second.future],
        cleanUp: (value) => throw StateError('temizlik hatası'),
      ).catchError((Object error) {
        print('grup hatası yakalandı');
        return <String>[];
      });
  first.complete('kaynak');
  await Future<void>.delayed(Duration.zero);
  second.completeError(FormatException('iş hatası'));
  await observed;
}
