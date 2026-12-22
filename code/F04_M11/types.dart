import 'ids.dart';

Port reinterpret(Object raw) => raw as Port;

void main() {
  final id = UserId(7);
  print(id.label);
  print(id.value + 1);
  final open = OpenId(7);
  int number = open;
  print(number + 1);
  print(open.isOdd);
  final port = Port(443);
  print(port.label);
  Object erased = port;
  print(erased is int);
  print(identical(erased, 443));
  print(reinterpret(-1).value);
}
