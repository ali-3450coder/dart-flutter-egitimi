from pathlib import Path
import subprocess, tempfile, os, sys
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

BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[1]
WORK=BASE/'.test-work'
WORK.mkdir(exist_ok=True)
DART=(os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV={**os.environ,'CI':'true','DART_SUPPRESS_ANALYTICS':'true'}
def run(source,expected=0,analysis=False):
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        path=Path(directory)/'main.dart'
        path.write_text(source,encoding='utf-8')
        args=['analyze','--fatal-infos','main.dart'] if analysis else ['main.dart']
        p=subprocess.run([DART,*args],cwd=directory,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(p.stdout,end='');print(p.stderr,end='');print('exit='+str(p.returncode))
        if p.returncode!=expected:raise RuntimeError('Unexpected exit')
        return p
if sys.argv[1]=='behavior':
    uri=(BASE/'early.dart').as_uri()
    p=run("import '"+uri+"' as lesson; void main() { for (final items in <List<int>>[[], [0], [-2,-1], [4], [-1,2,3]]) { print(lesson.firstPositive(items)); print(items); } }")
    if p.stdout!='0\n[]\n0\n[0]\n0\n[-2, -1]\n4\n[4]\n2\n[-1, 2, 3]\n':raise RuntimeError('Boundary or mutation failure')
    for path,expected in [('exercises/F03_M01/main.dart','10\n'),('cozumler/F03_M01/main.dart','-3\n0\n0\n-1\n')]:
        p=run((ROOT/path).read_text(encoding='utf-8'))
        if p.stdout!=expected:raise RuntimeError('Starter/solution failure')
    print('PASS: five boundaries, unchanged inputs, starter and solution')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='-3\n0\n0\n-1\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen -3/0/0/-1 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
else:
    cases=[("void show() {} void main() { print(show()); }",'use_of_void_result'),("int value() { } void main() { print(value()); }",'body_might_complete_normally'),("int value() { return '42'; } void main() { print(value()); }",'return_of_invalid_type')]
    for source,diagnostic in cases:
        p=run(source,3,True)
        if diagnostic not in p.stdout:raise RuntimeError('Missing diagnostic')
        p=run(source,254)
        if not p.stderr:raise RuntimeError('Missing compilation rejection')
    print('PASS: three static and compilation rejections')
