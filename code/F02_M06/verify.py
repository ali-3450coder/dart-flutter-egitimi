"""Check Set semantics and rejected operations."""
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
def run(source, expected=0, analyze=False):
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        target=Path(directory)
        (target/'main.dart').write_text(source,encoding='utf-8')
        args=['analyze','--fatal-infos','main.dart'] if analyze else ['main.dart']
        p=subprocess.run([DART,*args],cwd=target,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(p.stdout,end='');print(p.stderr,end='');print('exit='+str(p.returncode))
        if p.returncode!=expected:raise RuntimeError(repr(p))
        return p
if sys.argv[1]=='behavior':
    for relative,expected in [('exercises/F02_M06/main.dart','[Ada, Ece, Ada, Can, Ece]\n'),('cozumler/F02_M06/main.dart','Yeni: Ada\nYeni: Ece\nTekrar: Ada\nYeni: Can\nTekrar: Ece\n3\n')]:
        p=run((ROOT/relative).read_text(encoding='utf-8'))
        if p.stdout!=expected or p.stderr:raise RuntimeError('Output mismatch')
    source="void main() { final a=<int>{}; print(a.add(1)); print(a.add(1)); print(a.length); print(a.contains(2)); print(a.remove(2)); print(a.remove(1)); print(a.isEmpty); print(a.containsAll(<int>{})); print(a.union(<int>{2})); print(a.intersection(<int>{2})); print(a.difference(<int>{2})); final b=<int>{2,1}; b.remove(2); b.add(2); print(b); }"
    p=run(source)
    if p.stdout!='true\nfalse\n1\nfalse\nfalse\ntrue\ntrue\ntrue\n{2}\n{}\n{}\n{1, 2}\n' or p.stderr:raise RuntimeError('Membership boundary mismatch')
    print('PASS: starter, solution and empty/duplicate/remove/reinsert boundaries')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='Yeni: Ada\nYeni: Ece\nTekrar: Ada\nYeni: Can\nTekrar: Ece\n3\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen Yeni/Tekrar satirlari ve 3, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1]=='risk':
    for source,message in [
        ("void main() { final a=Set<int>.unmodifiable(<int>{1}); a.add(2); }",'Unsupported operation'),
        ("void main() { final a=Set<int>.unmodifiable(<int>{1}); a.remove(1); }",'Unsupported operation'),
        ("void main() { final a=<int>{1,2}; for(final v in a) { print(v); a.add(3); } }",'Concurrent modification')]:
        p=run(source,255)
        if message not in p.stderr:raise RuntimeError('Missing runtime diagnostic')
    p=run('void main() { final a=<int>{1}; print(a[0]); }',3,True)
    if 'undefined_operator' not in p.stdout:raise RuntimeError('Missing index diagnostic')
    p=run('void main() { final a=<int>{1}; print(a[0]); }',254)
    if "operator '[]'" not in p.stderr:raise RuntimeError('Missing compile rejection')
    print('PASS: three runtime rejections and Set index static/compile rejection')
else:raise ValueError(sys.argv[1])
