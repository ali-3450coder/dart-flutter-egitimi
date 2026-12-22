import 'dart:async';

Future<void> main() async {
  var total = 0;
  await for (final value in Stream<int>.fromIterable([2, 3])) {
    total += value;
  }
  print('toplam: $total');

  final controller = StreamController<int>(
    onCancel: () => print('döngü kaynağı bıraktı'),
  );
  controller.add(10);
  controller.addError(FormatException('bozuk veri'), StackTrace.current);
  controller.add(20);
  final closing = controller.close();
  try {
    await for (final value in controller.stream) {
      print('döngü: $value');
    }
    print('normal döngü bitişi');
  } on FormatException {
    print('döngü hatası yakalandı');
  } finally {
    await closing;
    print('üretici kapanışı beklendi');
  }
}
