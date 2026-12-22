import 'dart:async';

import 'collect.dart';

Future<void> main() async {
  var cancelled = false;
  final source = StreamController<String>(
    onCancel: () {
      cancelled = true;
    },
  );
  try {
    await collect(source.stream, Duration.zero, 2);
    throw StateError('Zaman aşımı bekleniyordu.');
  } on TimeoutException {
    if (!cancelled) throw StateError('Süre sonunda iptal bekleniyordu.');
    print('Zaman aşımı ve iptal doğrulandı.');
  } finally {
    await source.close();
  }
}
