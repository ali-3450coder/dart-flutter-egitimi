"""Adlı parametre sözleşmesi için üretici testleri."""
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
    defaults = (BASE / 'defaults.dart').as_uri()
    solution = (ROOT / 'cozumler/F03_M03/main.dart').as_uri()
    source = f"""import '{main}' as m;
import '{defaults}' as d;
import '{solution}' as s;
void main() {{
  if (m.makeLabel(name: 'İpek') != 'İpek | 1 | Not yok' ||
      m.makeLabel(name: 'İpek', note: null) != m.makeLabel(name: 'İpek') ||
      m.makeLabel(name: 'İpek', note: '') != 'İpek | 1 | ' ||
      m.makeLabel(name: 'İpek', copies: 0) != 'İpek | 0 | Not yok' ||
      m.mark(value: null) != 'Boş' || m.mark(value: '') != '') {{
    throw StateError('presence/null/empty/type is not validation');
  }}
  if (d.selectMode() != 'auto' || d.selectMode(mode: null) != 'Kapalı' ||
      d.selectMode(mode: '') != '' || d.selectMode(mode: 'manual') != 'manual' ||
      d.tag('x') != 'Bilgi: x' || d.tag('x', prefix: 'y') != 'y: x') {{
    throw StateError('default or positional/named mix');
  }}
  for (final note in <String?>[null, '', 'Kapı']) {{
    for (final copies in <int>[-1, 0, 1, 2]) {{
      final result = s.deliveryLabel(recipient: 'İpek', note: note, copies: copies);
      final reordered = s.deliveryLabel(copies: copies, note: note, recipient: 'İpek');
      final expected = copies <= 0 ? 'Geçersiz adet' : 'İpek | $copies | ${{note ?? "Not yok"}}';
      if (result != expected || reordered != expected) {{
        throw StateError('solution $note/$copies');
      }}
    }}
  }}
  if (s.deliveryLabel(recipient: 'İpek', note: null) != 'İpek | 1 | Not yok') {{
    throw StateError('solution default');
  }}
  print('Ad, varsayılan, null ve sınırlar doğru');
}}"""
    if run(source).stdout != 'Ad, varsayılan, null ve sınırlar doğru\n':
        raise RuntimeError('Behavior output')
    for path, expected in [
        ('exercises/F03_M03/main.dart', 'Merhaba İpek\n'),
        ('cozumler/F03_M03/main.dart', 'İpek | 1 | Not yok\nİpek | 2 | Kapı\nGeçersiz adet\nİpek | 1 | \n'),
    ]:
        if run((ROOT / path).read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output')
    print('PASS: omission/null/empty, ordering, defaults, 12 solution boundary pairs')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == 'İpek | 1 | Not yok\nİpek | 2 | Kapı\nGeçersiz adet\nİpek | 1 | \n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen dort satirlik etiket cikisi, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    prefix = 'String label({required String name}) => name; '
    cases = [
        (prefix + 'void main() { print(label()); }', 'missing_required_argument'),
        (prefix + 'void main() { print(label(name: null)); }', 'argument_type_not_assignable'),
        (prefix + "void main() { print(label(name: 'x', typo: 1)); }", 'undefined_named_parameter'),
        ("int seed = 2; int choose({int value = seed}) => value; void main() { print(choose()); }",
         'non_constant_default_value'),
        (prefix + "void main() { print(label(name: 'x', name: 'y')); }", 'duplicate_named_argument'),
        ('String mark({required String? value}) => value ?? "none"; void main() { print(mark()); }',
         'missing_required_argument'),
    ]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout:
            raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compilation rejection')
    print('PASS: six static and compilation rejections')
else:
    raise ValueError('Unknown check')
