import 'token.dart';

void main() {
  final cache = <String, Token>{};
  final first = Token.cached('Çay', cache);
  final second = Token.cached('Çay', cache);
  final third = Token.cached('Su', cache);
  print(identical(first, second));
  print(identical(first, third));
  print(cache.length);
  cache.clear();
  final fourth = Token.cached('Çay', cache);
  print(identical(first, fourth));
  print(first.text);
}
