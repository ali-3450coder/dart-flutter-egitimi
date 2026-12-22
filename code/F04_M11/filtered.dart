import 'first.dart' show StringMark;
import 'second.dart' hide StringMark;

void main() {
  print('Dart'.mark());
  print(originB());
}
