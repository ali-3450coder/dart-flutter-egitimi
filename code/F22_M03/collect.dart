import 'dart:async';

Future<List<String>> collect(
  Stream<String> stream,
  Duration idleLimit,
  int maxChunks,
) async {
  if (maxChunks <= 0) {
    throw ArgumentError('Parça sınırı pozitif olmalı.');
  }
  final iterator = StreamIterator(stream);
  final chunks = <String>[];
  try {
    while (chunks.length < maxChunks &&
        await iterator.moveNext().timeout(idleLimit)) {
      chunks.add(iterator.current);
    }
    return chunks;
  } finally {
    await iterator.cancel();
  }
}
