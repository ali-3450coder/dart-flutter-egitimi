import 'buffer.dart';

void main() {
  final b = EventBuffer(2);
  final big = 'x' * (1024 * 1024);
  print(b.offer(big));
  print(b.offer(big));
  print(b.offer('y'));
  var total = 0;
  for (String? e = b.take(); e != null; e = b.take()) {
    total += e.length;
  }
  print('tüketilen kod birimi: $total');
}
