"""Map lookup and null-boundary verification."""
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

BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[1]
WORK=BASE/'.test-work'
WORK.mkdir(exist_ok=True)
DART=(os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV={**os.environ,'CI':'true','DART_SUPPRESS_ANALYTICS':'true'}
def run(source,expected=0,analyze=False):
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        target=Path(directory)
        (target/'main.dart').write_text(source,encoding='utf-8')
        args=['analyze','--fatal-infos','main.dart'] if analyze else ['main.dart']
        p=subprocess.run([DART,*args],cwd=target,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(p.stdout,end='');print(p.stderr,end='');print('exit='+str(p.returncode))
        if p.returncode!=expected:raise RuntimeError(repr(p))
        return p
if sys.argv[1]=='behavior':
    for path,expected in [('exercises/F02_M07/main.dart','[Kalem, Defter, Kalem, Silgi]\n'),('cozumler/F02_M07/main.dart','Kalem: 2\nDefter: 1\nSilgi: 1\n0\n')]:
        p=run((ROOT/path).read_text(encoding='utf-8'))
        if p.stdout!=expected or p.stderr:raise RuntimeError('Output mismatch')
    uri=(BASE/'count.dart').as_uri()
    p=run("import '"+uri+"' as lesson; void main() { print(lesson.countVisits(<String>[])); print(lesson.countVisits(<String>['A'])); print(lesson.countVisits(<String>['A','A','A'])); print(lesson.countVisits(<String>['A','a',''])); }")
    if p.stdout!='{}\n{A: 1}\n{A: 3}\n{A: 1, a: 1, : 1}\n' or p.stderr:raise RuntimeError('Counter boundaries')
    p=run("void main() { final a=<String,int?>{'null':null,'zero':0}; print(a.containsKey('null')); print(a.containsKey('missing')); print(a['null']); print(a['missing']); print(a.remove('null')); print(a.containsKey('null')); a['zero']=2; print(a.length); a['new']=3; print(a.length); }")
    if p.stdout!='true\nfalse\nnull\nnull\nnull\nfalse\n1\n2\n' or p.stderr:raise RuntimeError('Lookup boundaries')
    print('PASS: starter, solution, four counter cases and null/update/remove boundaries')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='Kalem: 2\nDefter: 1\nSilgi: 1\n0\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen Kalem: 2/Defter: 1/Silgi: 1/0 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1]=='risk':
    invalid="void main() { final a=<String,int>{}; int value=a['A']; print(value); }"
    p=run(invalid,3,True)
    if 'invalid_assignment' not in p.stdout:raise RuntimeError('Nullable lookup static rejection')
    p=run(invalid,254)
    if "int?" not in p.stderr:raise RuntimeError('Nullable lookup compile rejection')
    for source,message in [
        ("void main() { final a=<String,int>{}; print(a['A']!); }",'Null check operator used on a null value'),
        ("void main() { final a=Map<String,int>.unmodifiable(<String,int>{'A':1}); a['A']=2; }",'Unsupported operation'),
        ("void main() { final a=<String,int>{'A':1,'B':2}; for(final k in a.keys) { print(k); a['C']=3; } }",'Concurrent modification')]:
        p=run(source,255)
        if message not in p.stderr:raise RuntimeError('Missing runtime diagnostic')
    print('PASS: nullable static/compile rejection and three runtime rejections')
else:raise ValueError(sys.argv[1])
