import 'dart:async';

import 'collect.dart';

Future<void> main() async {
  var cancelled = false;
  final source = StreamController<String>(
    onCancel: () {
      cancelled = true;
    },
  );
  source.add('ilk');
  source.add('fazlalık');
  final result = await collect(source.stream, const Duration(seconds: 1), 1);
  await source.close();
  if (result.join() != 'ilk' || !cancelled) {
    throw StateError('Parça sınırı veya iptal çalışmadı.');
  }
  final complete = await collect(
    Stream.fromIterable(['tam']),
    const Duration(seconds: 1),
    2,
  );
  if (complete.join() != 'tam') {
    throw StateError('Akış sonu doğru işlenmedi.');
  }
  print('Tamamlanma ve iptal doğrulandı.');
}
