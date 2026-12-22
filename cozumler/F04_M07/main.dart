class Message {
  final String text;

  Message(this.text);

  String render() => text;
}

class MarkedMessage extends Message {
  MarkedMessage(super.text);

  @override
  String render() => '[${super.render()}]';
}

void main() {
  final Message message = MarkedMessage('Dart');
  print(message.render());
}
