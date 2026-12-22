import 'policy.dart';

void expectDecision(Decision actual, Decision expected, String scenario) {
  if (actual != expected) throw StateError(scenario);
}

void main() {
  final policy = ServerPolicy({'d1': 'ada'});
  expectDecision(
    policy.decide(null, 'd1', Action.read),
    Decision.denied,
    'Doğrulanmış kimlik gerekli.',
  );
  expectDecision(
    policy.decide('ada', 'd2', Action.read),
    Decision.denied,
    'Kayıtlı belge gerekli.',
  );
  expectDecision(
    policy.decide('deniz', 'd1', Action.read),
    Decision.denied,
    'Okuma hakkı belge sahibine ait.',
  );
  expectDecision(
    policy.decide('ada', 'd1', Action.edit),
    Decision.denied,
    'Düzenleme için açık izin kuralı gerekli.',
  );
  print('UNAUTHORIZED_ACTIONS_DENIED');
}
