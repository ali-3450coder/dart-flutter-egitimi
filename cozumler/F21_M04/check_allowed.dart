import 'policy.dart';

void expectDecision(Decision actual, Decision expected, String scenario) {
  if (actual != expected) throw StateError(scenario);
}

void main() {
  final policy = ServerPolicy({'d1': 'ada', 'd2': 'deniz'});
  expectDecision(
    policy.decide('ada', 'd1', Action.read),
    Decision.allowed,
    'Ada kendi belgesini okuyabilmeli.',
  );
  expectDecision(
    policy.decide('deniz', 'd2', Action.read),
    Decision.allowed,
    'Deniz kendi belgesini okuyabilmeli.',
  );
  expectDecision(
    policy.decide('ada', 'd1', Action.edit),
    Decision.allowed,
    'Düzenleyici kümesindeki belge sahibi düzenleyebilmeli.',
  );
  print('OWNER_AND_EDITOR_RULES_ALLOWED');
}
