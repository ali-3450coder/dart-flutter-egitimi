import 'throwing.dart';
import 'result.dart';

Result<T> capture<T extends Object>(T Function() action) {
  try {
    return Success<T>(action());
  } on ScoreException catch (e) {
    return Rejected<T>(e);
  }
}

void main(List<String> args) {
  final text = args.isEmpty ? 'x' : args.first;
  final result = capture<int>(() => scoreOrThrow(text));
  print(describe(result));
  if (args.length > 1 && args[1] == 'bug') {
    capture<int>(() => throw StateError('Programlama hatası'));
  }
}
