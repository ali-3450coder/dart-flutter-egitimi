class Label {
  final String text;

  const Label(this.text);

  const Label.empty() : this('');

  factory Label.fromText(String input) {
    final text = input.trim();
    if (text.isEmpty) throw ArgumentError('Etiket boş olamaz');
    return Label(text);
  }
}

void main() {
  print(Label.fromText('  Ece  ').text.length);
  print(identical(const Label.empty(), const Label('')));
}
