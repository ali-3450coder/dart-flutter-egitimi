import 'first.dart';
import 'second.dart' as alt;

void main() {
  print(StringMark('Dart').mark());
  print(alt.StringMark('Dart').mark());
}
