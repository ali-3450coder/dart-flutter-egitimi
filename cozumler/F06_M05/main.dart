import 'dart:async';

Future<void> summarize(bool cancelOnError) async {
  final controller = StreamController<int>(
    onCancel: () => print('kaynak bırakıldı'),
  );
  var total = 0;
  var errors = 0;
  var completedNormally = false;
  final subscription = controller.stream.listen(
    (value) => total += value,
    onError: (Object error, StackTrace stack) {
      errors++;
    },
    onDone: () => completedNormally = true,
    cancelOnError: cancelOnError,
  );
  controller.add(2);
  controller.addError(FormatException('bozuk ölçüm'), StackTrace.current);
  controller.add(3);
  await controller.close();
  await subscription.cancel();
  print(
    'iptal: $cancelOnError; toplam: $total; hata: $errors; done: $completedNormally',
  );
}

Future<void> main() async {
  await summarize(false);
  await summarize(true);
}
