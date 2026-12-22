void main() {
  String letter = '\u0130';
  String emoji = '\u{1F600}';
  String combined = 'e\u0301';
  String developer = '👩‍💻';
  print(letter);
  print(emoji);
  print(emoji.length);
  print(emoji.runes.length);
  print(combined.length);
  print(combined.runes.length);
  print(developer.length);
  print(developer.runes.length);
  String original = 'Dart';
  String updated = original + ' dili';
  print(original);
  print(updated);
}
