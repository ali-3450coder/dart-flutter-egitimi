import 'dart:async';

Future<void> main() async {
  final controller = StreamController<int>();
  controller.stream.listen((value) => print(value));
  controller.addError(StateError('sahipsiz stream hatası'), StackTrace.current);
  await controller.close();
}
