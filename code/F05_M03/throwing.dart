enum ScoreIssue { notInteger, outOfRange }

final class ScoreException implements Exception {
  final ScoreIssue reason;
  final int? value;

  const ScoreException(this.reason, {this.value});

  String get message => switch (reason) {
    ScoreIssue.notInteger => 'Puan tam sayı olmalı',
    ScoreIssue.outOfRange => 'Puan 0 ile 100 arasında olmalı',
  };

  @override
  String toString() => 'ScoreException: $message';
}

int scoreOrThrow(String text) {
  final score = int.tryParse(text);
  if (score == null) {
    throw const ScoreException(ScoreIssue.notInteger);
  }
  if (score < 0 || score > 100) {
    throw ScoreException(ScoreIssue.outOfRange, value: score);
  }
  return score;
}

void main(List<String> args) {
  final text = args.isEmpty ? 'x' : args.first;
  try {
    print('Puan: ${scoreOrThrow(text)}');
  } on ScoreException catch (e) {
    print(e);
    print('Kod: ${e.reason.name}, değer: ${e.value}');
  }
}
