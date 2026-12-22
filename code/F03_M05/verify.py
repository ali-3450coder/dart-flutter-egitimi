"""Fonksiyon değeri ve callback sözleşmesi için üretici testleri."""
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
    transform = (BASE / 'transform.dart').as_uri()
    solution = (ROOT / 'cozumler/F03_M05/main.dart').as_uri()
    source = f"""import '{main}' as m;
import '{transform}' as t;
import '{solution}' as s;
int calls = 0;
int countTransform(int value) {{ calls++; return value * 2; }}
bool countPredicate(int value) {{ calls++; return value > 0; }}
void main() {{
  for (final value in <int>[-2, 0, 1, 4]) {{
    if (m.applyTwice(m.increment, value) != value + 2 ||
        m.applyTwice((v) => v * 2, value) != value * 4) {{
      throw StateError('applyTwice $value');
    }}
  }}
  final inputs = <List<int>>[[], [0], [-2, -1], [1, 1, 2], [-2, 0, 3, 4]];
  final expectedPositive = <String>['', '', '', '1,1,2', '3,4'];
  final expectedEven = <String>['', '0', '-2', '2', '-2,0,4'];
  final expectedDouble = <String>['', '0', '-4,-2', '2,2,4', '-4,0,6,8'];
  for (var index = 0; index < inputs.length; index++) {{
    final values = inputs[index];
    final before = values.join(',');
    calls = 0;
    final result = t.transformAll(values, countTransform);
    if (result.join(',') != expectedDouble[index] || calls != values.length) {{
      throw StateError('transform/count $index');
    }}
    result.add(99);
    if (values.join(',') != before) {{ throw StateError('input mutation'); }}
    calls = 0;
    final selected = s.selectValues(values, countPredicate);
    if (selected.join(',') != expectedPositive[index] || calls != values.length ||
        s.selectValues(values, (v) => v % 2 == 0).join(',') != expectedEven[index]) {{
      throw StateError('predicate/count $index');
    }}
    selected.add(99);
    if (values.join(',') != before) {{ throw StateError('selection mutation'); }}
  }}
  print('Fonksiyon aktarımı, sıra, çağrı sayısı ve yeni liste doğru');
}}"""
    if run(source).stdout != 'Fonksiyon aktarımı, sıra, çağrı sayısı ve yeni liste doğru\n':
        raise RuntimeError('Behavior output')
    for path, expected in [
        ('exercises/F03_M05/main.dart', '5\n'),
        ('cozumler/F03_M05/main.dart', '[3, 4]\n[-2, 0, 4]\n[]\n[-2, 0, 3, 4]\n'),
    ]:
        if run((ROOT / path).read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output')
    print('PASS: four scalar inputs, five list boundaries, callback counts, independent output lists')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '[3, 4]\n[-2, 0, 4]\n[]\n[-2, 0, 3, 4]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen dort satirlik liste cikisi, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    prefix = 'int apply(int Function(int) transform) => transform(2); '
    cases = [
        (prefix + 'int inc(int x) => x+1; void main() { print(apply(inc(2))); }',
         'argument_type_not_assignable'),
        (prefix + "String text(int x) => 'x'; void main() { print(apply(text)); }",
         'argument_type_not_assignable'),
        (prefix + 'int length(String x) => x.length; void main() { print(apply(length)); }',
         'argument_type_not_assignable'),
        (prefix + 'int zero() => 0; void main() { print(apply(zero)); }',
         'argument_type_not_assignable'),
        (prefix + 'void show(int x) { print(x); } void main() { print(apply(show)); }',
         'argument_type_not_assignable'),
    ]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout:
            raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compilation rejection')
    print('PASS: five function contract static and compilation rejections')
else:
    raise ValueError('Unknown check')
