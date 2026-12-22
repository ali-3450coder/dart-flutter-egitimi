class TextSource {
  String render() => 'Dart';
}

mixin Brackets on TextSource {
  @override
  String render() => '[${super.render()}]';
}

mixin Stars on TextSource {
  @override
  String render() => '*${super.render()}*';
}

class StarOutside extends TextSource with Brackets, Stars {}

class BracketOutside extends TextSource with Stars, Brackets {}

mixin FirstLabel {
  String label() => 'ilk';
}

mixin LastLabel {
  String label() => 'son';
}

class LastWins with FirstLabel, LastLabel {}

class ExplicitLabel with FirstLabel, LastLabel {
  @override
  String label() => 'seçilen';
}

void main() {
  print(StarOutside().render());
  print(BracketOutside().render());
  print(LastWins().label());
  print(ExplicitLabel().label());
}
