"""Check lazy evaluation, callback counts and type safety."""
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
    for path,expected in [('exercises/F02_M09/main.dart','[-2, 1, 0, 4]\n'),('cozumler/F02_M09/main.dart','[3, 12]\n15\n[-2, 1, 0, 4]\n')]:
        p=run((ROOT/path).read_text(encoding='utf-8'))
        if p.stdout!=expected or p.stderr:raise RuntimeError('Output mismatch')
    uri=(BASE/'pipeline.dart').as_uri()
    p=run("import '"+uri+"' as lesson; void main() { print(lesson.sumSelected(<int>[])); print(lesson.sumSelected(<int>[-2,-1])); print(lesson.sumSelected(<int>[0])); print(lesson.sumSelected(<int>[2])); print(lesson.sumSelected(<int>[-1,2,3])); }")
    if p.stdout!='0\n0\n0\n4\n10\n' or p.stderr:raise RuntimeError('Pipeline boundary mismatch')
    source="int calls=0; int twice(int n) { calls++; return n*2; } bool positive(int n) { calls++; return n>0; } void main() { final source=<int>[1,2,3]; final lazy=source.map(twice); print(calls); final saved=lazy.toList(); print(calls); print(lazy.toList()); print(calls); print(saved); print(calls); calls=0; print(<int>[1,2,3].any(positive)); print(calls); calls=0; print(<int>[-1,2,3].every(positive)); print(calls); }"
    p=run(source)
    if p.stdout!='0\n3\n[2, 4, 6]\n6\n[2, 4, 6]\n6\ntrue\n1\nfalse\n1\n' or p.stderr:raise RuntimeError('Callback count mismatch')
    print('PASS: starter, solution, five pipeline boundaries and lazy/short-circuit counts')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='[3, 12]\n15\n[-2, 1, 0, 4]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [3, 12]/15/[-2, 1, 0, 4] satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1]=='risk':
    cases=[
        ("int wrong(int n) { return n; } void main() { print(<int>[1].where(wrong).toList()); }",'argument_type_not_assignable'),
        ("int twice(int n) { return n*2; } void main() { List<int> a=<int>[1].map(twice); print(a); }",'invalid_assignment')]
    for source,message in cases:
        p=run(source,3,True)
        if message not in p.stdout:raise RuntimeError('Missing static diagnostic')
        p=run(source,254)
        if not p.stderr:raise RuntimeError('Missing compile rejection')
    p=run("final source=<int>[1,2]; int change(int n) { source.add(3); return n; } void main() { print(source.map(change).toList()); }",255)
    if 'Concurrent modification' not in p.stderr:raise RuntimeError('Missing mutation rejection')
    print('PASS: two static/compile rejections and callback mutation runtime rejection')
else:raise ValueError(sys.argv[1])
