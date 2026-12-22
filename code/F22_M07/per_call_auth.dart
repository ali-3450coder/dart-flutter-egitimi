import 'main.dart';

void main() {
  final proxy = ModelProxy('sentetik-sir', (prompt, _) => 'Taslak: $prompt');
  final first = proxy.reply(authenticated: true, prompt: 'Özet');
  final second = proxy.reply(authenticated: false, prompt: 'Özet');
  print(first);
  print(second);
}
