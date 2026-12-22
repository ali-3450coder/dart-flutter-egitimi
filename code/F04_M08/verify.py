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


if sys.argv[1] == 'behavior':
    order = (BASE / 'order.dart').as_uri()
    capability = (BASE / 'capability.dart').as_uri()
    solution = (ROOT / 'cozumler/F04_M08/main.dart').as_uri()
    run(f"import '{order}';\nimport '{capability}';\nimport '{solution}' as exercise;\n" + """
void main() {
  if (StarOutside().render() != '*[Dart]*' || BracketOutside().render() != '[*Dart*]') throw StateError('order');
  if (LastWins().label() != 'son' || ExplicitLabel().label() != 'seçilen') throw StateError('conflict');
  final Counter first = Task();
  final second = Task();
  first.increment();
  if (first.count != 1 || second.count != 0 || SpecialCounter().count != 0) throw StateError('state isolation');
  for (final name in ['', ' ', 'Öykü']) {
    if (User(name).message() != 'Merhaba $name') throw StateError('abstract getter');
    if (exercise.FramedText(name).render() != '[$name]') throw StateError('solution');
  }
}
""")
    for directory, expected in [('exercises', 'Dart\n'), ('cozumler', '[Dart]\n')]:
        if run((ROOT / directory / 'F04_M08/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('starter/solution output')
    run("mixin class M { M(); } class Use with M {} void main() { M(); Use(); }")
    print('PASS: order, conflict, isolated state, abstract getter and solution')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '[Dart]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [Dart]\\n ciktisi, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        ("class Base { String render() => 'x'; } mixin Frame on Base { String render() => super.render(); } class Bad with Frame {} void main() { print(Bad()); }", 'mixin_application_not_implemented_interface'),
        ("mixin M { M(); } void main() {}", 'mixin_declares_constructor'),
        ("mixin M {} void main() { M(); }", 'mixin_instantiate'),
        ("mixin class M { M(int x); } void main() {}", 'mixin_class_declares_non_trivial_generative_constructor'),
        ("class Base {} mixin class M on Base {} void main() {}", 'expected_instead'),
        ("mixin M { String get name; } class Bad with M {} void main() { print(Bad()); }", 'non_abstract_class_inherits_abstract_member'),
        ("mixin M { String render() => super.render(); } void main() {}", 'undefined_super_member'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: seven analyzer and compiler rejections')
else:
    raise ValueError('Unknown check')



