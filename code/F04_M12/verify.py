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
    with tempfile.TemporaryDirectory(dir=BASE) as folder:
        Path(folder, 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze','--fatal-infos','main.dart'] if analysis else ['main.dart']
        r = subprocess.run([DART,*args],cwd=folder,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(r.stdout,end=''); print(r.stderr,end=''); print('exit='+str(r.returncode))
        if r.returncode != expected: raise RuntimeError('Unexpected exit')
        return r
imports = '\n'.join("import '"+(BASE/name).as_uri()+"';" for name in ['generics.dart','variance.dart'])
if sys.argv[1] == 'behavior':
    run(imports+'''
void check(bool ok) { if (!ok) throw StateError('contract'); }
void main() {
  check(Box<String>('Öykü').map<int>((s) => s.length) == 4);
  check(twice<double>(1.5) == 3.0 && twice<int>(0) == 0.0);
  check(smaller<String>('b','a') == 'a' && smaller<String>('a','a') == 'a');
  Object value = <String>[]; check(value is List<String> && value is! List<int>);
  Animal Function(Cat) callback = adopt; check(callback(Cat()) is Cat);
  final source = <int>[1]; final view = source.cast<num>();
  final copy = List<num>.of(source, growable:false);
  source[0] = 2; check(view.first == 2 && copy.first == 1);
  check(List<int>.from(<Object>[1,2]).length == 2);
  check(<Object>[].cast<int>().isEmpty && List<int>.from(<Object>[]).isEmpty);
}
''')
    for directory, output in [('exercises','Dart\n'),('cozumler','4\n[1, 2]\n')]:
        if run((ROOT/directory/'F04_M12/main.dart').read_text(encoding='utf-8-sig')).stdout != output: raise RuntimeError('solution')
    print('PASS: 8 behavior assertions and starter/solution outputs')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8-sig'))
                if p.stdout == '4\n[1, 2]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 4/[1, 2] satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
      ("class B<T extends Object> {} void main() { print(B<String?>()); }",'type_argument_not_matching_bounds'),
      ("double f<T extends num>(T x) => x / 1; void main() { f<String>('x'); }",'type_argument_not_matching_bounds'),
      ("void main() { int Function(num) f = (int x) => x; print(f); }",'invalid_assignment'),
      ("class A { void f(Object x) {} } class B extends A { @override void f(String x) {} } void main() {}",'invalid_override'),
      ("void main() { print(List<int>.of(<Object>[1])); }",'argument_type_not_assignable'),
      ("import '"+(BASE/'generics.dart').as_uri()+"'; void main() { smaller<int>(1,2); }",'type_argument_not_matching_bounds'),
    ]
    for source, diagnostic in cases:
        if diagnostic not in run(source,3,True).stdout: raise RuntimeError(diagnostic)
        run(source,254)
    failures = [
      'List<num> x = <int>[1]; x.add(1.5);',
      "Object x = <Object>[1]; x as List<int>;",
      "final x = <Object>[1,'x'].cast<int>(); print(x[1]);",
      "List<int>.from(<Object>[1,'x']);",
      'final x = <int>[1].cast<num>(); x.add(1.5);',
      'Feeder x = CatFeeder(); x.feed(Animal());',
    ]
    for body in failures:
        result = run(imports+'\nvoid main() { '+body+' }',255)
        if 'is not a subtype of type' not in result.stderr: raise RuntimeError('Missing runtime type failure')
    run('void main() { final x = List<int>.of([1], growable:false); try { x.add(2); } on UnsupportedError { return; } throw StateError("expected"); }')
    print('PASS: six analyzer/compiler rejection pairs, six runtime rejections, fixed-length rejection')
else: raise ValueError('Unknown gate')
