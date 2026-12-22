import 'inheritance.dart';

class Body {
  String text;

  Body(this.text);
}

class BorderView implements Renderer {
  final Body body;
  final String border;

  BorderView(this.body, this.border);

  @override
  String render() => '$border${body.text}$border';
}

void main() {
  final shared = Body('Dart');
  final first = BorderView(shared, '*');
  final second = BorderView(shared, '#');
  final separate = BorderView(Body('Dart'), '!');
  show(first);
  show(second);
  shared.text = 'Flutter';
  show(first);
  show(second);
  show(separate);
}
