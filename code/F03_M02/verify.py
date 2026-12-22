"""Üretici denetimi: öğrenci için Python önkoşulu değildir."""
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
        path = Path(directory) / 'main.dart'
        path.write_text(source, encoding='utf-8')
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
    recursion = (BASE / 'recursion.dart').as_uri()
    main = (BASE / 'main.dart').as_uri()
    solution = (ROOT / 'cozumler/F03_M02/main.dart').as_uri()
    source = f"""import '{recursion}' as r;
import '{main}' as m;
import '{solution}' as s;
void main() {{
  for (var n = -3; n <= 30; n++) {{
    final expected = n < 0 ? -1 : n * (n + 1) ~/ 2;
    if (r.sumDown(n) != expected || r.sumLoop(n) != expected) {{
      throw StateError('sum boundary $n');
    }}
  }}
  if (m.subtract(9, 4) != 5 || m.subtract(4, 9) != -5) {{
    throw StateError('order');
  }}
  var start = 10;
  if (m.advance(start, 3) != 13 || start != 10) {{
    throw StateError('rebinding');
  }}
  final labels = <String>['İlk'];
  m.appendLabel(labels, 'Çağrı');
  if (labels.join('|') != 'İlk|Çağrı') {{
    throw StateError('shared list');
  }}
  for (var value = 0; value <= 6; value++) {{
    for (var count = -1; count <= 8; count++) {{
      final expected = count < 0 ? -1 : value * count;
      if (s.multiplyByAddition(value, count) != expected ||
          s.multiplyLoop(value, count) != expected) {{
        throw StateError('multiply $value/$count');
      }}
    }}
  }}
  print('Sınırlar ve paylaşım doğru');
}}"""
    if run(source).stdout != 'Sınırlar ve paylaşım doğru\n':
        raise RuntimeError('Behavior output')
    for path, expected in [('exercises/F03_M02/main.dart', '7\n'),
                           ('cozumler/F03_M02/main.dart', '0\n7\n28\n0\n-1\n')]:
        if run((ROOT / path).read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output')
    print('PASS: 34 sum inputs, 70 multiplication pairs, order, rebinding, shared list')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '0\n7\n28\n0\n-1\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 0/7/28/0/-1 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        ('int sub(int a, int b) => a-b; void main() { print(sub(9)); }',
         'not_enough_positional_arguments'),
        ('int sub(int a, int b) => a-b; void main() { print(sub(9,4,2)); }',
         'extra_positional_arguments'),
        ("int sub(int a, int b) => a-b; void main() { print(sub('9',4)); }",
         'argument_type_not_assignable'),
        ('int sub(int a, int b) => a-b; void main() { print(sub(null,4)); }',
         'argument_type_not_assignable'),
    ]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout:
            raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compilation rejection')
    # Derlenmiş uygulama: başlangıç maliyeti timeout ölçümünden ayrılır.
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        source = Path(directory) / 'bad.dart'
        executable = Path(directory) / 'bad.exe'
        source.write_text('''import 'dart:io';
int stuck(int n) {
  if (n == 0) { return 0; }
  sleep(Duration(milliseconds: 10));
  return stuck(n);
}
void main() { print(stuck(1)); }
''', encoding='utf-8')
        p = subprocess.run([DART, 'compile', 'exe', str(source), '-o', str(executable)],
                           env=ENV, capture_output=True, text=True, encoding='utf-8', timeout=90)
        print(p.stdout, end='')
        print(p.stderr, end='')
        if p.returncode != 0:
            raise RuntimeError('Timeout fixture compilation failed')
        try:
            subprocess.run([str(executable)], capture_output=True, timeout=2)
        except subprocess.TimeoutExpired:
            print('PASS: compiled non-progress fixture killed after 2 seconds')
        else:
            raise RuntimeError('Non-progress fixture unexpectedly terminated')
    print('PASS: four static and compilation rejections; controlled non-progress timeout')
else:
    raise ValueError('Unknown check')
