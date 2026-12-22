import 'dart:async';

void main(List<String> arguments) {
  if (arguments.single == 'late') {
    final result = Future<int>.error(StateError('geç handler'));
    Timer.run(() {
      result.catchError((Object error) => 0);
    });
  } else {
    Future<int>.error(FormatException('sayı')).catchError((Object error) {
      return 'int yerine String';
    });
  }
}
