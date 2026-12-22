import 'dart:async';

Stream<int> readings() async* {
  try {
    yield 4;
    yield 5;
  } finally {
    await Future<void>.value();
    print('üretici finally');
  }
}

Future<void> main() async {
  await for (final value in readings()) {
    print('ilk: $value');
    break;
  }
  print('tüketici devam');
}
