import 'resource.dart';

void main() {
  print(selectResource('{"id":"guide"}') ?? 'Geçersiz kaynak isteği.');
}
