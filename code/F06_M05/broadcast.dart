import 'dart:async';

Future<void> main() async {
  final controller = StreamController<int>.broadcast(
    onListen: () => print('ilk dinleyici geldi'),
    onCancel: () => print('dinleyici kalmadı'),
  );
  final firstEvents = <String>[];
  final secondEvents = <String>[];
  controller.add(0);
  final first = controller.stream.listen(
    (value) => firstEvents.add('$value'),
    onDone: () => firstEvents.add('done'),
  );
  controller.add(1);
  controller.stream.listen(
    (value) => secondEvents.add('$value'),
    onDone: () => secondEvents.add('done'),
  );
  controller.add(2);
  await Future<void>.delayed(Duration.zero);
  await first.cancel();
  controller.add(3);
  await controller.close();
  print('A: $firstEvents');
  print('B: $secondEvents');
}
