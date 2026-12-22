import 'main.dart';

void main() {
  final queue = RetryQueue(2);
  var calls = 0;
  bool count(bool result) {
    calls++;
    return result;
  }

  if (queue.process('a', () => count(false)) != Outcome.retry ||
      queue.process('b', () => count(true)) != Outcome.done ||
      queue.process('a', () => count(false)) != Outcome.failed ||
      queue.process('a', () => count(true)) != Outcome.failed ||
      queue.process('b', () => count(false)) != Outcome.done ||
      calls != 3 ||
      RetryQueue(1).process('c', () => false) != Outcome.failed) {
    throw StateError('Yeniden deneme sözleşmesi uyuşmadı.');
  }
  print('Deneme ve yinelenen teslim kontrolleri geçti.');
}
