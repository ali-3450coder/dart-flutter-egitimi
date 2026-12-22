import 'main.dart';

bool allRequiredPassed(Map<String, bool> cases, Set<String> required) {
  for (final id in required) {
    if (cases[id] != true) return false;
  }
  return true;
}

void main() {
  final cases = {'topic': true, 'fields': true, 'rate_limit': false};
  final result = score(cases);
  final gate = allRequiredPassed(cases, {'topic', 'fields', 'rate_limit'});
  print('Geçen kontrol: ${result.passed}/${result.total}');
  print('Zorunlu kapı: $gate');
}
