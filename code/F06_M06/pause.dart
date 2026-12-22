import 'dart:async';

Future<void> main() async {
  final events = <int>[];
  final signal = Completer<void>();
  final controller = StreamController<int>();
  final subscription = controller.stream.listen(events.add);
  subscription.pause();
  subscription.pause(signal.future);
  controller.add(7);
  var closed = false;
  final closing = controller.close().then((_) {
    closed = true;
  });
  await Future<void>.delayed(Duration.zero);
  print('iki pause: $events; kapandı: $closed');
  subscription.resume();
  await Future<void>.delayed(Duration.zero);
  print('bir resume: $events; kapandı: $closed');
  signal.complete();
  await closing;
  print('sinyal sonrası: $events; kapandı: $closed');
}
