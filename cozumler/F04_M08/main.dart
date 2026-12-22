class TextSource {
  final String text;
  TextSource(this.text);
  String render() => text;
}

mixin Frame on TextSource {
  @override
  String render() => '[${super.render()}]';
}

class FramedText extends TextSource with Frame {
  FramedText(super.text);
}

void main() {
  print(FramedText('Dart').render());
}
