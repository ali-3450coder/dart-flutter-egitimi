import 'dart:async';

Future<String?> collectUntilMarker(
  Stream<String> stream,
  String marker,
  Duration idleLimit,
) async {
  final iterator = StreamIterator(stream);
  final buffer = StringBuffer();
  try {
    while (await iterator.moveNext().timeout(idleLimit)) {
      if (iterator.current == marker) {
        return buffer.toString();
      }
      buffer.write(iterator.current);
    }
    return null;
  } finally {
    await iterator.cancel();
  }
}

void main() async {
  final stream = Stream.fromIterable([
    'Taslak',
    ' hazır',
    '[DUR]',
    ' fazlalık',
  ]);
  final result = await collectUntilMarker(
    stream,
    '[DUR]',
    const Duration(seconds: 1),
  );
  print(result);
}
