import 'token.dart';

void main() {
  const first = Token('Çay');
  const second = Token('Çay');
  final third = Token('Çay');
  final fourth = Token('Çay');
  print(identical(first, second));
  print(identical(first, third));
  print(identical(third, fourth));
  print(identical(const Token.empty(), const Token.blank()));
  const tokens = [Token('Su'), Token('Su')];
  print(identical(tokens[0], tokens[1]));
  final text = 'Su';
  print(Token(text).text);
}
