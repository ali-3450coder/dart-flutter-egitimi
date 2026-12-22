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
        "import '" + (ROOT / "code/F03_M08/bridge.dart").as_uri() + "' as m0;\n"
        "import '" + (ROOT / "code/F03_M08/select.dart").as_uri() + "' as m1;\n"
        "import '" + (ROOT / "code/F03_M08/collections.dart").as_uri() + "' as m2;\n"
        "import '" + (ROOT / "cozumler/F03_M08/main.dart").as_uri() + "' as s;\n"
    )
    run(_imports + "void main() {\n  final cases = <Object?, String>{0:'sıfır', 1:'pozitif: 1', -1:'diğer', null:'diğer', 'x':'diğer', ('Su', 0):'Su: 0', ('Su', -1):'diğer', (1, 2):'diğer', ('Su', 1, 2):'diğer'};\n  for (final entry in cases.entries) {\n    if (m1.classify(entry.key) != entry.value) throw StateError('switch boundary');\n  }\n  if (m1.classify(m0.Product('Çay', 10)) != 'uygun: Çay' || m1.classify(m0.Product('Çay', 11)) != 'diğer') throw StateError('getter boundary');\n  for (final input in <Object?>[null, 1, <int>[], <String>['1']]) {\n    if (m2.readList(input) != 'liste reddedildi') throw StateError('list rejection');\n  }\n  if (m2.readList([1]) != '1 / []' || m2.readList([1,2]) != '1 / [2]') throw StateError('rest');\n  if (m2.readMap({'name':'Ece','age':0,'extra':1}) != 'Ece / 0') throw StateError('extra keys');\n  for (final input in <Object?>[{}, {'name':'Ece'}, {'name':'Ece','age':null}, {'name':'Ece','age':'0'}, {'name':'Ece','age':-1}, null]) {\n    if (m2.readMap(input) != 'map reddedildi') throw StateError('map rejection');\n  }\n  var threw = false;\n  try { final {'missing': int? value} = <String,int?>{}; print(value); } on StateError { threw = true; }\n  if (!threw) throw StateError('declaration must throw');\n  for (final name in ['', 'Çay']) {\n    for (final count in [-1,0,1]) {\n      final r = s.readOrder({'name':name,'count':count,'extra':true});\n      if (name.isNotEmpty && count >= 0) {\n        if (r != (name:name,count:count)) throw StateError('accepted order');\n      } else if (r != null) { throw StateError('rejected order'); }\n    }\n  }\n  for (final input in <Object?>[null, [], {}, {'name':'Çay','count':null}, {'name':'Çay','count':'2'}]) {\n    if (s.readOrder(input) != null) throw StateError('order structure');\n  }\n  print('Tür, guard, şekil, rest, getter, eksik Map ve ödev sınırları doğru');\n}")
    run((ROOT / "exercises/F03_M08/main.dart").read_text(encoding="utf-8"))
    run((ROOT / "cozumler/F03_M08/main.dart").read_text(encoding="utf-8"))
    print("PASS: behavior and starter/solution")
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == 'Çay: 2\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print("HEDEF RED: beklenen 'Çay: 2' satiri, alinan cikti yukarida")
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == "risk":
    cases = [("String f(Object? x) => switch(x) { int n when n > 0 => 'x' }; void main() { print(f(null)); }", 'non_exhaustive_switch_expression'), ('void main() { final x = <int>[1,2]; if (x case [...var a, ...var b]) { print(a); print(b); } }', 'duplicate_rest_element_in_pattern'), ('class A {} void main() { final Object x = A(); if (x case A(missing: var v)) { print(v); } }', 'undefined_getter'), ('void main() { final Object x = 1; if (x case int n) { print(n); } print(n); }', 'undefined_identifier')]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout: raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr: raise RuntimeError('Missing compile error')
    print('PASS: static and compilation rejections')
else:
    raise ValueError('Unknown check')
