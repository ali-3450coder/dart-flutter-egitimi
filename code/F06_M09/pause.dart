import 'dart:async';

Future<void> main() async {
  final controller = StreamController<int>();
  final values = <int>[];
  final subscription = controller.stream.listen(values.add);
  subscription.pause();
  for (var value = 1; value <= 3; value++) {
    controller.add(value);
  }
  final closing = controller.close();
  print('üretildi: 3; teslim: ${values.length}');
  subscription.resume();
  await closing;
  await subscription.cancel();
  if ('$values' != '[1, 2, 3]') throw StateError('teslim eksik');
  print('son teslim: $values; kapandı');
}
