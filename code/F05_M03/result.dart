import 'throwing.dart';

sealed class Result<T extends Object> {
  const Result();
}

final class Success<T extends Object> extends Result<T> {
  final T value;

  const Success(this.value);
}

final class Rejected<T extends Object> extends Result<T> {
  final ScoreException failure;

  const Rejected(this.failure);
}

Result<int> scoreResult(String text) {
  final score = int.tryParse(text);
  if (score == null) {
    return const Rejected<int>(ScoreException(ScoreIssue.notInteger));
  }
  if (score < 0 || score > 100) {
    return Rejected<int>(ScoreException(ScoreIssue.outOfRange, value: score));
  }
  return Success<int>(score);
}

String describe(Result<int> result) => switch (result) {
  Success<int>(value: final score) => 'Puan: $score',
  Rejected<int>(failure: final error) => 'Ret: ${error.reason.name}',
};

void main(List<String> args) {
  final result = scoreResult(args.isEmpty ? 'x' : args.first);
  print(describe(result));
}
