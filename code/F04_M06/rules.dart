import 'text_rule.dart';

class TrimRule implements TextRule {
  @override
  String get name => 'trim';

  @override
  String apply(String input) => input.trim();

  @override
  String describe(String input) => '$name:${apply(input)}';
}

class UpperRule implements TextRule {
  @override
  String get name => 'upper';

  @override
  String apply(String input) => input.toUpperCase();

  @override
  String describe(String input) => '$name:${apply(input)}';
}

void show(TextRule rule, String input) {
  print(rule.describe(input));
}

void main() {
  show(TrimRule(), '  Dart  ');
  show(UpperRule(), 'dart');
}
