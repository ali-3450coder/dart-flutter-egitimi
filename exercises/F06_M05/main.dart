import 'dart:async';

Future<void> main() async {
  var total = 0;
  await for (final value in Stream<int>.fromIterable([2, 3])) {
    total += value;
  }
  print('toplam: $total');
}
