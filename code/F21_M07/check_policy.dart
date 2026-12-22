import 'dart:convert';
import 'dart:io';

/// check_policy.py ile aynı düzeltilmiş kural: kimlik ve kayıt varsa, işlem
/// okuma ve aktör sahiple eşleşiyorsa izin verilir; diğer her durum ret.
String decide(Map<String, dynamic> testCase) {
  if (testCase['actor'] == null || testCase['owner'] == null) {
    return 'denied';
  }
  if (testCase['action'] == 'read' && testCase['actor'] == testCase['owner']) {
    return 'allowed';
  }
  return 'denied';
}

void main(List<String> arguments) {
  final cases = jsonDecode(File(arguments[0]).readAsStringSync()) as List<dynamic>;
  var failed = false;
  for (final raw in cases) {
    final testCase = raw as Map<String, dynamic>;
    final actual = decide(testCase);
    final expected = testCase['expected'];
    print('${testCase['id']}: beklenen=$expected, gözlenen=$actual');
    if (actual != expected) failed = true;
  }
  print(failed ? 'Karar matrisi uyuşmadı.' : 'Karar matrisi doğrulandı.');
  exit(failed ? 1 : 0);
}
