import 'main.dart';

void main() {
  const a = (revision: 2, text: 'Aynı');
  const b = (revision: 2, text: 'Aynı');
  print(identical(a, b));
  print(a == b);
  final seen = <Draft>{};
  seen.add(a);
  print(seen.add(b));
  print(seen.length);
}
