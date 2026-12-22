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
        result = subprocess.run(
            [DART, *args], cwd=directory, env=ENV, text=True,
            encoding='utf-8', capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Unexpected exit')
        return result


counter_uri = (BASE / 'counter.dart').as_uri()
view_uri = (BASE / 'composition.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M01/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{counter_uri}';\nimport '{view_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  for (final amount in [-10, -1, 0, 1, 2, 10, 100]) {
    final counter = Counter('Çay');
    counter.add(2);
    final accepted = counter.add(amount);
    if (accepted != (amount > 0) || counter.value != (amount > 0 ? 2 + amount : 2)) {
      throw StateError('counter boundary $amount');
    }
  }
  final first = Counter('Çay');
  final second = Counter('Çay');
  final alias = first;
  final view = CounterView(first);
  if (view.render() != 'Görünüm | Çay: 0') throw StateError('initial view');
  alias.add(4);
  if (first.value != 4 || second.value != 0 || first == second ||
      !identical(first, alias) || !identical(view.counter, first) ||
      view.render() != 'Görünüm | Çay: 4') throw StateError('identity/composition');
  bool Function(int) addToFirst = first.add;
  addToFirst(3);
  if (first.value != 7 || second.value != 0) throw StateError('bound receiver');
  for (final amount in [-1, 0, 1, 10, 11]) {
    final score = Score('Ece');
    score.award(3);
    final accepted = score.award(amount);
    final valid = amount >= 1 && amount <= 10;
    if (accepted != valid || score.points != (valid ? 3 + amount : 3)) {
      throw StateError('score boundary $amount');
    }
  }
  // Public state demonstrates the actual limit of method validation.
  first.value = -99;
  if (first.value != -99) throw StateError('public field limit');
  print('7 sayaç sınırı, alias, ayrı nesne, composition, bağlı alıcı, 5 puan sınırı ve public alan sınırı doğru');
}
''')
    for directory, expected in [('exercises', 'false\nEce: 0\n'), ('cozumler', 'true\nEce: 3\n')]:
        source = (ROOT / directory / 'F04_M01/main.dart').read_text(encoding='utf-8')
        if run(source).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: behavior and starter/solution')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == 'true\nEce: 3\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen true/Ece: 3 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{counter_uri}'; void main() {{ print(Counter('x').missing); }}", 'undefined_getter'),
        (f"import '{counter_uri}'; void main() {{ Counter('x').label = 'y'; }}", 'assignment_to_final'),
        (f"import '{counter_uri}'; void main() {{ Counter('x').add('2'); }}", 'argument_type_not_assignable'),
        ('class Box { int value; } void main() { print(Box()); }', 'not_initialized_non_nullable_instance_field'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: four static and compilation rejections')
else:
    raise ValueError('Unknown check')
