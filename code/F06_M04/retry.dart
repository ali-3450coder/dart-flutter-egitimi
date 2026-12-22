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

class Ledger {
  final Map<String, int> _amounts = {};
  final Map<String, int> _results = {};
  int total = 0;
  bool loseFirstReply = true;

  Future<int> add(String key, int amount) async {
    if (_amounts.containsKey(key)) {
      if (_amounts[key] != amount) {
        throw StateError('aynı kimlik farklı tutar');
      }
      return _results[key]!;
    }
    _amounts[key] = amount;
    total += amount;
    _results[key] = total;
    print('yan etki: $total');
    if (loseFirstReply) {
      loseFirstReply = false;
      throw TransientFailure();
    }
    return total;
  }
}

Future<void> realPause(Duration delay) {
  return Future<void>.delayed(delay);
}

Future<void> simulatedPause(Duration delay) async {
  print('geri çekilme: ${delay.inMilliseconds} ms');
  await Future<void>.delayed(Duration.zero);
}

Future<void> main() async {
  final ledger = Ledger();
  final result = await retry(
    () => ledger.add('iş-42', 50),
    maxAttempts: 3,
    pause: simulatedPause,
  );
  print('sonuç: $result; toplam: ${ledger.total}');
  try {
    await retry(
      () => ledger.add('iş-42', 60),
      maxAttempts: 3,
      pause: simulatedPause,
    );
  } on StateError {
    print('kimlik çakışması: tekrar yok');
  }
  await ledger.add('iş-43', 20);
  print(
    'eski yanıt: ${await ledger.add('iş-42', 50)}; toplam: ${ledger.total}',
  );
  var calls = 0;
  try {
    await retry(
      () async {
        calls++;
        throw TransientFailure();
      },
      maxAttempts: 2,
      pause: simulatedPause,
    );
  } on TransientFailure {
    print('bütçe bitti: $calls çağrı');
  }
  try {
    await retry(() async => 1, maxAttempts: 0, pause: simulatedPause);
  } on ArgumentError {
    print('geçersiz bütçe reddedildi');
  }
}
