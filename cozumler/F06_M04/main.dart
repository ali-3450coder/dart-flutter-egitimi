import 'dart:async';

class TransientFailure implements Exception {}

Future<int> retry(
  Future<int> Function() operation, {
  required int maxAttempts,
  required Future<void> Function(Duration) pause,
}) async {
  if (maxAttempts < 1) {
    throw ArgumentError.value(maxAttempts, 'maxAttempts', 'en az 1');
  }
  for (var attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      return await operation();
    } on TransientFailure {
      if (attempt == maxAttempts) {
        rethrow;
      }
      await pause(Duration(milliseconds: 10 * attempt));
    }
  }
  throw StateError('ulaşılamayan akış');
}

Future<String> readLabel(String label) async {
  await Future<void>.delayed(Duration.zero);
  return label;
}

Future<String> limitedLabel(Future<String> source) {
  return source.timeout(Duration.zero, onTimeout: () => 'yedek');
}

Future<void> main() async {
  final labels = await Future.wait<String>([readLabel('A'), readLabel('B')]);
  print(labels);
  final pending = Completer<String>();
  print(await limitedLabel(pending.future));
  pending.complete('geç sonuç');
  print(await pending.future);
  var calls = 0;
  final pauses = <int>[];
  final number = await retry(
    () async {
      calls++;
      if (calls < 3) {
        throw TransientFailure();
      }
      return 7;
    },
    maxAttempts: 3,
    pause: (delay) async {
      pauses.add(delay.inMilliseconds);
      await Future<void>.delayed(Duration.zero);
    },
  );
  print('Sayı: $number; çağrı: $calls; aralar: $pauses');
}
