"""İsteğe bağlı konumsal sözleşmenin üretici denetimi."""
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
    solution = (ROOT / 'cozumler/F03_M04/main.dart').as_uri()
    source = f"""import '{main}' as m;
import '{defaults}' as d;
import '{solution}' as s;
void main() {{
  if (m.describe('İpek') != 'İpek | Şehir yok | 1' ||
      m.describe('İpek', null, 3) != 'İpek | Şehir yok | 3' ||
      m.describe('İpek', '', 1) != 'İpek |  | 1' ||
      m.describe('İpek', 'İzmir') != 'İpek | İzmir | 1') {{
    throw StateError('optional positions');
  }}
  if (d.selectMode() != 'auto' || d.selectMode(null) != 'Kapalı' ||
      d.selectMode('') != '' || d.totalPrice(20, 5) != 100 ||
      d.totalPrice(20, 1, 5) != 15) {{
    throw StateError('default/null/position');
  }}
  if (s.totalPrice(20) != 20 || s.totalPrice(20, 2) != 40) {{
    throw StateError('solution omission');
  }}
  for (final price in <int>[-1, 0, 20]) {{
    for (final quantity in <int>[-1, 0, 1, 2]) {{
      for (final discount in <int>[-1, 0, 5, 20, 25, 45]) {{
        var expected = -1;
        if (price >= 0 && quantity > 0 && discount >= 0) {{
          expected = price * quantity - discount;
          if (expected < 0) {{ expected = 0; }}
        }}
        if (s.totalPrice(price, quantity, discount) != expected) {{
          throw StateError('solution $price/$quantity/$discount');
        }}
      }}
    }}
  }}
  print('Konumlar, null ve fiyat sınırları doğru');
}}"""
    if run(source).stdout != 'Konumlar, null ve fiyat sınırları doğru\n':
        raise RuntimeError('Behavior output')
    for path, expected in [
        ('exercises/F03_M04/main.dart', 'İpek | Şehir yok | 1\n'),
        ('cozumler/F03_M04/main.dart', '20\n40\n15\n0\n-1\n-1\n-1\n0\n'),
    ]:
        if run((ROOT / path).read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output')
    print('PASS: omission/null/empty/placeholder, positional meaning, 72 price boundary triples')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '20\n40\n15\n0\n-1\n-1\n-1\n0\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 20/40/15/0/-1/-1/-1/0 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    prefix = 'int price(int unit, [int count = 1]) => unit * count; '
    cases = [
        (prefix + 'void main() { print(price()); }', 'not_enough_positional_arguments'),
        (prefix + 'void main() { print(price(20, count: 2)); }', 'undefined_named_parameter'),
        (prefix + 'void main() { print(price(20, null)); }', 'argument_type_not_assignable'),
        (prefix + 'void main() { print(price(20, 1, 5)); }', 'extra_positional_arguments'),
        ('int seed = 1; int pick([int n = seed]) => n; void main() { print(pick()); }',
         'non_constant_default_value'),
    ]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout:
            raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compilation rejection')
    print('PASS: five static and compilation rejections')
else:
    raise ValueError('Unknown check')
