"""Check collection elements and null-shortening cascades."""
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
        target=Path(directory);(target/'main.dart').write_text(source,encoding='utf-8')
        args=['analyze','--fatal-infos','main.dart'] if analyze else ['main.dart']
        p=subprocess.run([DART,*args],cwd=target,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(p.stdout,end='');print(p.stderr,end='');print('exit='+str(p.returncode))
        if p.returncode!=expected:raise RuntimeError(repr(p))
        return p
if sys.argv[1]=='behavior':
    for path,expected in [('exercises/F02_M08/main.dart','[1, 2, 3, 4]\n'),('cozumler/F02_M08/main.dart','[0, 20, 40, 90, 100]\n')]:
        p=run((ROOT/path).read_text(encoding='utf-8'))
        if p.stdout!=expected or p.stderr:raise RuntimeError('Output mismatch')
    uri=(BASE/'null_elements.dart').as_uri()
    p=run("import '"+uri+"' as lesson; void main() { print(lesson.selected('A','B')); print(lesson.selected(null,null)); print(lesson.pair(null,null)); print(lesson.pair('',0)); print(lesson.pair('k',-1)); }")
    if p.stdout!='[A, B]\n[]\n{}\n{: 0}\n{k: -1}\n' or p.stderr:raise RuntimeError('Null boundaries')
    p=run("void main() { List<int?>? a=<int?>[null,0]; print(<int?>[...?a]); print(<int>[for(final n in <int>[]) n*2]); print(<String,int>{...<String,int>{'a':1},...<String,int>{'a':2}}); }")
    if p.stdout!='[null, 0]\n[]\n{a: 2}\n' or p.stderr:raise RuntimeError('Spread boundaries')
    print('PASS: starter, solution, null/empty/zero/spread/override boundaries')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='[0, 20, 40, 90, 100]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [0, 20, 40, 90, 100] cikisi, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1]=='risk':
    cases=[
        ("void main() { List<int>? a; print(<int>[...a]); }",'unchecked_use_of_nullable_value'),
        ("void main() { print(<int>[...1]); }",'not_iterable_spread'),
        ("void main() { final a=<int>[1].add(2).add(3); print(a); }",'use_of_void_result')]
    for source,message in cases:
        p=run(source,3,True)
        if message not in p.stdout:raise RuntimeError('Missing diagnostic: '+message)
        p=run(source,254)
        if not p.stderr:raise RuntimeError('Missing compiler rejection')
    print('PASS: three static and compile rejections')
else:raise ValueError(sys.argv[1])
