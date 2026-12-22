from pathlib import Path
import os, subprocess, sys, tempfile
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
ENV = {**os.environ, 'CI':'true', 'DART_SUPPRESS_ANALYTICS':'true'}
def run(source, expected=0, analysis=False):
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        Path(directory, 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', 'main.dart'] if analysis else ['main.dart']
        p = subprocess.run([DART, *args], cwd=directory, env=ENV, text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(p.stdout, end=''); print(p.stderr, end=''); print(f'exit={p.returncode}')
        if p.returncode != expected: raise RuntimeError('Unexpected exit')
        return p

if sys.argv[1] == "behavior":
    _imports = (
        "import '" + (ROOT / "code/F03_M07/main.dart").as_uri() + "' as m0;\n"
        "import '" + (ROOT / "code/F03_M07/named.dart").as_uri() + "' as m1;\n"
        "import '" + (ROOT / "code/F03_M07/shallow.dart").as_uri() + "' as m2;\n"
        "import '" + (ROOT / "cozumler/F03_M07/main.dart").as_uri() + "' as s;\n"
    )
    run(_imports + "void main() {\n  if (m0.describe('Çay', 2) != ('Çay', 2)) throw StateError('positional');\n  if (m1.summarize('İçecek', 4, 3) != (label: 'İçecek', total: 12)) throw StateError('named');\n  for (final price in [-1, 0, 1, 4]) {\n    for (final count in [-1, 0, 1, 3]) {\n      final r = s.priceSummary(price, count);\n      final valid = price >= 0 && count >= 0;\n      if (r.valid != valid || r.total != (valid ? price * count : 0)) throw StateError('boundary');\n    }\n  }\n  var a = 1; var b = 2; (a, b) = (b, a);\n  if (a != 2 || b != 1) throw StateError('swap');\n  final r = (items: <int>[1],); r.items.add(2);\n  if (r.items.length != 2) throw StateError('shallow');\n  print('16 sınır, Türkçe alanlar, swap ve sığ değişmezlik doğru');\n}")
    run((ROOT / "exercises/F03_M07/main.dart").read_text(encoding="utf-8"))
    run((ROOT / "cozumler/F03_M07/main.dart").read_text(encoding="utf-8"))
    print("PASS: behavior and starter/solution")
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '12 true\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print("HEDEF RED: beklenen '12 true' satiri, alinan cikti yukarida")
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == "risk":
    cases = [('void main() { var r = (1, 2); r.$1 = 3; print(r); }', 'undefined_setter'), ('void main() { print((1, 2).$3); }', 'undefined_getter'), ("void main() { (String, int) r = ('a', 1); r = (1, 'a'); print(r); }", 'invalid_assignment'), ('void main() { ({int x}) r = (x: 1); r = (y: 1); print(r); }', 'invalid_assignment')]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout: raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr: raise RuntimeError('Missing compile error')
    print('PASS: static and compilation rejections')
else:
    raise ValueError('Unknown check')
