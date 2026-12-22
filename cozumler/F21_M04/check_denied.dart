import 'policy.dart';

void expectDecision(Decision actual, Decision expected, String scenario) {
  if (actual != expected) throw StateError(scenario);
}

void main() {
  final policy = ServerPolicy({'d1': 'ada', 'd2': 'deniz'});
  expectDecision(
    policy.decide(null, 'd1', Action.read),
    Decision.denied,
    'Doğrulanmış kimlik gerekli.',
  );
  expectDecision(
    policy.decide('ada', 'd3', Action.read),
    Decision.denied,
    'Kayıtlı belge gerekli.',
  );
  expectDecision(
    policy.decide('deniz', 'd1', Action.read),
    Decision.denied,
    'Okuma hakkı belge sahibine ait.',
  );
  expectDecision(
    policy.decide('deniz', 'd2', Action.edit),
    Decision.denied,
    'Sahiplik düzenleme yetkisi için tek başına yeterli değil.',
  );
  expectDecision(
    policy.decide('ada', 'd2', Action.edit),
    Decision.denied,
    'Düzenleyici üyeliği belge sahipliğini sağlamaz.',
  );
  expectDecision(
    policy.decide(null, 'd1', Action.edit),
    Decision.denied,
    'Düzenleme için doğrulanmış kimlik gerekli.',
  );
  expectDecision(
    policy.decide('ada', 'd3', Action.edit),
    Decision.denied,
    'Düzenleme için kayıtlı belge gerekli.',
  );
  print('UNAUTHORIZED_ACTIONS_DENIED');
}
