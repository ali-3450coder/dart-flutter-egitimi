class Token {
  final String text;

  const Token(this.text);

  const Token.empty() : this('');

  const factory Token.blank() = Token.empty;

  factory Token.fromText(String input) {
    final text = input.trim();
    if (text.isEmpty) throw ArgumentError('Metin boş olamaz');
    return Token(text);
  }

  factory Token.cached(String text, Map<String, Token> cache) {
    final existing = cache[text];
    if (existing != null) return existing;
    final token = Token(text);
    cache[text] = token;
    return token;
  }
}

void main() {
  print(Token.fromText('  Çay  ').text);
  print(Token.empty().text.length);
  print(Token.blank().text.length);
}
