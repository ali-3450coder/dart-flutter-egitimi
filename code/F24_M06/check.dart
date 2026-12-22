import 'buffer.dart';

void main() {
  final queue = EventBuffer(1);
  if (queue.take() != null ||
      !queue.offer('a') ||
      queue.offer('b') ||
      queue.take() != 'a' ||
      !queue.offer('c') ||
      queue.take() != 'c') {
    throw StateError('Tampon kapasitesi veya sıra yanlış.');
  }
  try {
    EventBuffer(0);
  } on ArgumentError {
    print('Kapasite, boşalma ve yeniden kabul doğrulandı.');
    return;
  }
  throw StateError('Sıfır kapasite kabul edildi.');
}
