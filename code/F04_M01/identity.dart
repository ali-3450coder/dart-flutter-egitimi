import 'counter.dart';

void main() {
  final first = Counter('Çay');
  final alias = first;
  final second = Counter('Çay');
  alias.add(3);
  print(first.value);
  print(second.value);
  print(identical(first, alias));
  print(identical(first, second));
  print(first == second);
  print(first.runtimeType);
  Object object = first;
  print(identical(object, first));
}
