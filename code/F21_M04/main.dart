import 'policy.dart';

void main() {
  final policy = ServerPolicy({'d1': 'ada'});
  final decision = policy.decide('ada', 'd1', Action.read);
  print(decision == Decision.allowed ? 'Okuma izinli.' : 'İstek reddedildi.');
}
