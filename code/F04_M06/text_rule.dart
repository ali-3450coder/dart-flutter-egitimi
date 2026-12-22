abstract interface class TextRule {
  String get name;

  String apply(String input);

  String describe(String input) => 'Varsayılan:${apply(input)}';
}
