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
        "import '" + (ROOT / "code/F03_M09/main.dart").as_uri() + "' as m0;\n"
        "import '" + (ROOT / "code/F03_M09/effects.dart").as_uri() + "' as m1;\n"
        "import '" + (ROOT / "code/F03_M09/pipeline.dart").as_uri() + "' as m2;\n"
        "import '" + (ROOT / "cozumler/F03_M09/main.dart").as_uri() + "' as s;\n"
    )
    run(_imports + "void main() {\n  for (final price in [-1,0,1,50,100]) {\n    for (final percent in [-1,0,1,20,100,101]) {\n      final expected = price < 0 || percent < 0 || percent > 100 ? null : price * (100-percent) ~/ 100;\n      if (m0.discounted(price, percent:percent) != expected || m0.discounted(price, percent:percent) != expected) throw StateError('discount boundary');\n    }\n  }\n  final source = <int>[1,2];\n  m1.calls = 0;\n  if (m1.totalAndCount(source) != 3 || m1.totalAndCount(source) != 3 || m1.calls != 2) throw StateError('same output side effect');\n  final copy = m1.appendCopy(source, 3); copy.add(4);\n  if (source.length != 2 || copy.length != 4) throw StateError('copy isolation');\n  m1.appendInPlace(source, 3);\n  if (source.length != 3) throw StateError('mutation');\n  final inputs = <Object?>[{'name':'Çay','count':0},{'name':'Çay','count':10},{'name':'Çay','count':11},{'name':'Su','count':1},null,{'name':'','count':2}];\n  final expected = (total:10,rejected:4);\n  for (var repeat=0; repeat<2; repeat++) {\n    if (m2.summarize(inputs, acceptName:(name)=>name=='Çay') != expected) throw StateError('pipeline repeat');\n  }\n  if (inputs.length != 6 || (inputs.first as Map)['count'] != 0) throw StateError('input mutation');\n  if (m2.summarize([], acceptName:(_)=>true) != (total:0,rejected:0)) throw StateError('empty');\n  if (m2.summarize(inputs, acceptName:(_)=>true,maxCount:-1) != (total:0,rejected:6)) throw StateError('negative maximum');\n  var calls = 0;\n  final result = m2.summarize(inputs, acceptName:(name){calls++; return name=='Çay';});\n  if (calls != 3 || result != expected) throw StateError('callback short circuit');\n  for (final list in <List<int>>[[],[-2,-1],[0,-1,3],[1,2]]) {\n    final snapshot = [...list];\n    final result = s.nonNegativeCopy(list);\n    final expected = list.where((x)=>x>=0).toList();\n    if (result.length != expected.length) throw StateError('filter length');\n    for (var i=0;i<expected.length;i++) { if(result[i]!=expected[i]) throw StateError('filter order'); }\n    result.add(99);\n    if (list.length != snapshot.length) throw StateError('solution alias');\n    for (var i=0;i<list.length;i++) { if(list[i]!=snapshot[i]) throw StateError('solution mutation'); }\n  }\n  print('30 indirim sınırı, tekrar, girdi korunması, yan etki ve callback sayısı doğru');\n}")
    run((ROOT / "exercises/F03_M09/main.dart").read_text(encoding="utf-8"))
    run((ROOT / "cozumler/F03_M09/main.dart").read_text(encoding="utf-8"))
    print("PASS: behavior and starter/solution")
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '[0, 3]\n[0, -1, 3]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [0, 3]/[0, -1, 3] satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == "risk":
    cases = [('int? f() => null; void main() { int x = f(); print(x); }', 'invalid_assignment'), ('void f({required bool Function(String) acceptName}) {} void main() { f(); }', 'missing_required_argument'), ("void main() { bool Function(String) f = (x) => 1; print(f('a')); }", 'return_of_invalid_type_from_closure'), ('void main() { bool Function(String) f = (x) => true; print(f(1)); }', 'argument_type_not_assignable')]
    for source, diagnostic in cases:
        p = run(source, 3, True)
        if diagnostic not in p.stdout: raise RuntimeError('Missing diagnostic')
        if not run(source, 254).stderr: raise RuntimeError('Missing compile error')
    print('PASS: static and compilation rejections')
else:
    raise ValueError('Unknown check')
