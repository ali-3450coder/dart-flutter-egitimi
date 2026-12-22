import 'dart:async';

Future<void> main() async {
  final cleanup = Completer<void>();
  final received = Completer<void>();
  var released = false;
  final controller = StreamController<int>(
    onCancel: () async {
      await cleanup.future;
      released = true;
    },
  );
  final subscription = controller.stream.listen((value) {
    print('veri: $value');
    received.complete();
  });
  controller.add(1);
  await received.future;
  try {
    final cancellation = subscription.cancel();
    controller.add(2);
    print('temizlik öncesi: $released');
    cleanup.complete();
    await cancellation;
    print('temizlik sonrası: $released');
  } finally {
    await subscription.cancel();
    await controller.close();
  }
}
