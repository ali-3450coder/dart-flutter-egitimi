import 'dart:async';

Future<void> observe(bool cancelOnError) async {
  final controller = StreamController<int>(
    onCancel: () => print('kaynak bırakıldı'),
  );
  controller.add(1);
  final subscription = controller.stream.listen(
    (value) => print('veri: $value'),
    onError: (Object error, StackTrace stack) {
      print('hata: ${error.runtimeType}');
      print('stack sağlandı: ${stack.toString().isNotEmpty}');
    },
    onDone: () => print('done'),
    cancelOnError: cancelOnError,
  );
  controller.addError(FormatException('bozuk ölçüm'), StackTrace.current);
  controller.add(2);
  await controller.close();
  await subscription.cancel();
  try {
    controller.stream.listen((value) => print(value));
  } on StateError {
    print('ikinci dinleme reddedildi');
  }
  try {
    controller.add(3);
  } on StateError {
    print('close sonrası add reddedildi');
  }
}

Future<void> main() async {
  print('devam eden abonelik');
  await observe(false);
  print('hatada iptal');
  await observe(true);
}
