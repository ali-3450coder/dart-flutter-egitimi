class Label {
  final String text;

  const Label(this.text);

  const Label.empty() : this('');

  factory Label.fromText(String input) => Label(input);
}

void main() {
  print(Label.fromText('  Ece  ').text.length);
  print(identical(const Label.empty(), const Label('')));
}
