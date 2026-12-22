enum Outcome { done, retry, failed }

class RetryQueue {
  RetryQueue(this.maxAttempts) {
    if (maxAttempts < 1) throw ArgumentError('Deneme sınırı pozitif olmalı.');
  }

  final int maxAttempts;
  final _attempts = <String, int>{};
  final _terminal = <String, Outcome>{};

  Outcome process(String id, bool Function() attempt) {
    final existing = _terminal[id];
    if (existing != null) return existing;

    final count = (_attempts[id] ?? 0) + 1;
    _attempts[id] = count;
    if (attempt()) {
      return _terminal[id] = Outcome.done;
    }
    if (count >= maxAttempts) {
      return _terminal[id] = Outcome.failed;
    }
    return Outcome.retry;
  }
}

void main() {
  final queue = RetryQueue(2);
  print(queue.process('job-1', () => false).name);
  print(queue.process('job-1', () => true).name);
  print(queue.process('job-1', () => false).name);
}
