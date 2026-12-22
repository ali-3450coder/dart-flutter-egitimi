from pathlib import Path
import os
import subprocess
import sys
import tempfile
import shutil

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

BASE = Path(__file__).resolve().parent
ROOT = BASE.parents[1]
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}


def run(source, expected=0, analysis=False):
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        Path(directory, 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', 'main.dart'] if analysis else ['main.dart']
        result = subprocess.run([DART, *args], cwd=directory, env=ENV,
                                text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Unexpected exit')
        return result


contract_uri = (BASE / 'text_rule.dart').as_uri()
rules_uri = (BASE / 'rules.dart').as_uri()
callable_uri = (BASE / 'callable.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M06/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{contract_uri}';\nimport '{rules_uri}';\nimport '{callable_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  final List<TextRule> rules = [TrimRule(), UpperRule()];
  final inputs = ['', ' ', '  Dart  ', 'dart', '\\tA\\n', 'İ', '😀', 'a b'];
  for (final input in inputs) {
    if (rules[0].apply(input) != input.trim() || rules[1].apply(input) != input.toUpperCase()) {
      throw StateError('implementation result');
    }
    if (rules[0].describe(input) != 'trim:${input.trim()}' ||
        rules[1].describe(input) != 'upper:${input.toUpperCase()}') throw StateError('body not inherited');
    final Measurer measurer = TrimLength();
    if (measurer.measure(input) != input.trim().length) throw StateError('solution result');
  }
  for (final prefix in ['', '>', 'Ç:']) {
    final prefixer = Prefixer(prefix);
    final String Function(String) implicit = prefixer;
    final explicit = prefixer.call;
    final Object erased = prefixer;
    if (erased is Function) throw StateError('object is not Function');
    final Object callbackObject = implicit;
    if (callbackObject is! Function) throw StateError('tearoff is Function');
    for (final input in inputs) {
      final expected = '$prefix$input';
      if (prefixer(input) != expected || implicit(input) != expected || explicit(input) != expected) {
        throw StateError('call conversion');
      }
    }
    if (convert([], prefixer).isNotEmpty ||
        convert(['A', 'B'], prefixer).join(',') != '${prefix}A,${prefix}B') {
      throw StateError('typed callback and list order');
    }
  }
  print('8 metin x 2 arayüz uygulaması, çözüm ve 24 doğrudan/örtük/açık call eşleşmesi doğru');
}
''')
    for directory, expected in [('exercises', '8\n'), ('cozumler', '4\n')]:
        if run((ROOT / directory / 'F04_M06/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: contracts, concrete member obligations and callable conversions')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == '4\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 4 satiri, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{contract_uri}'; void main() {{ print(TextRule()); }}", 'instantiate_abstract_class'),
        (f"import '{contract_uri}'; class Bad implements TextRule {{ @override String get name => 'x'; @override String apply(String x) => x; }} void main() {{ print(Bad()); }}", 'non_abstract_class_inherits_abstract_member'),
        (f"import '{contract_uri}'; class Bad implements TextRule {{ @override String get name => 'x'; @override int apply(String x) => 1; @override String describe(String x) => x; }} void main() {{ print(Bad()); }}", 'invalid_override'),
        (f"import '{contract_uri}'; abstract class Bad extends TextRule {{ }} void main() {{ }}", 'invalid_use_of_type_outside_library'),
        (f"import '{contract_uri}'; class Duck {{ String get name => 'x'; String apply(String x) => x; String describe(String x) => x; }} void main() {{ TextRule rule = Duck(); print(rule.name); }}", 'invalid_assignment'),
        (f"import '{callable_uri}'; void main() {{ print(Prefixer('x')(1)); }}", 'argument_type_not_assignable'),
        (f"import '{callable_uri}'; void main() {{ final int Function(int) f = Prefixer('x'); print(f(1)); }}", 'invalid_assignment'),
        (f"import '{callable_uri}'; void main() {{ final Object x = Prefixer('x'); print(x('a')); }}", 'invocation_of_non_function_expression'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: eight abstract, interface, signature and call rejections')
else:
    raise ValueError('Unknown check')
