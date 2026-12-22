"""Yakalanan durum ve tear-off davranışının üretici denetimi."""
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
        (Path(directory) / 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', 'main.dart'] if analysis else ['main.dart']
        p = subprocess.run([DART, *args], cwd=directory, env=ENV,
                           text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(p.stdout, end='')
        print(p.stderr, end='')
        print(f'exit={p.returncode}')
        if p.returncode != expected:
            raise RuntimeError('Unexpected exit')
        return p


if sys.argv[1] == 'behavior':
    main = (BASE / 'main.dart').as_uri()
    solution = (ROOT / 'cozumler/F03_M06/main.dart').as_uri()
    source = f"""import '{main}' as m;
import '{solution}' as s;
void main() {{
  final first = m.makeCounter(0);
  final second = m.makeCounter(0);
  final alias = first;
  if (first() != 1 || alias() != 2 || second() != 1 || first() != 3) {{
    throw StateError('counter independence/alias');
  }}
  final negative = m.makeCounter(-2);
  if (negative() != -1 || negative() != 0) {{ throw StateError('negative start'); }}
  var step = 1;
  final closure = (int value) => value + step;
  if (closure(10) != 11) {{ throw StateError('capture before'); }}
  step = 5;
  if (closure(10) != 15) {{ throw StateError('capture binding'); }}
  var word = 'dart';
  final bound = word.toUpperCase;
  final deferred = () => word.toUpperCase();
  word = 'flutter';
  if (bound() != 'DART' || deferred() != 'FLUTTER') {{
    throw StateError('bound receiver versus variable');
  }}
  for (final initial in <int>[-10, 0, 10]) {{
    final first = s.makeAccumulator(initial);
    final second = s.makeAccumulator(initial);
    final alias = first;
    var expected = initial;
    for (final delta in <int>[0, 3, -2, 0, -5]) {{
      expected += delta;
      if (alias(delta) != expected) {{ throw StateError('accumulator sequence'); }}
    }}
    if (first(0) != expected || second(0) != initial) {{
      throw StateError('accumulator independent/alias');
    }}
  }}
  print('Yakalanan bağ, ayrı/paylaşılan durum ve tear-off doğru');
}}"""
    if run(source).stdout != 'Yakalanan bağ, ayrı/paylaşılan durum ve tear-off doğru\n':
        raise RuntimeError('Behavior output')
    for path, expected in [
        ('exercises/F03_M06/main.dart', '1\n'),
        ('cozumler/F03_M06/main.dart', '13\n11\n5\n11\n'),
    ]:
        if run((ROOT / path).read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output')
    print('PASS: independent and aliased closures, capture updates, bound receiver, 15 accumulator steps')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '13\n11\n5\n11\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 13/11/5/11 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        ('void main() { void inner() { final hidden = 1; print(hidden); } inner(); print(hidden); }',
         'undefined_identifier'),
        ("void main() { var step = 1; final f = () { step = 'x'; }; f(); print(step); }",
         'invalid_assignment'),
        ('void main() { final step = 1; final f = () { step = 2; }; f(); print(step); }',
         'assignment_to_final_local'),
        ('int Function() makeCounter() => () => 1; void main() { final value = makeCounter()(); print(value()); }',
         'invocation_of_non_function_expression'),
    ]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout:
            raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compilation rejection')
    print('PASS: four scope/capture/call static and compilation rejections')
else:
    raise ValueError('Unknown check')
