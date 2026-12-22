"""Production checks; not a student Python prerequisite."""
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
WORK = BASE / '.test-work'
WORK.mkdir(exist_ok=True)
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}
def run(source, expected=0):
    with tempfile.TemporaryDirectory(dir=WORK) as directory:
        target=Path(directory)
        (target/'main.dart').write_text(source, encoding='utf-8')
        p=subprocess.run([DART,'main.dart'],cwd=target,env=ENV,text=True,encoding='utf-8',capture_output=True,timeout=45)
        print(p.stdout,end='')
        print(p.stderr,end='')
        print('exit='+str(p.returncode))
        if p.returncode != expected:
            raise RuntimeError(repr(p))
        return p
if sys.argv[1]=='behavior':
    for relative, expected in [
        ('exercises/F02_M05/main.dart','[Oku, Yaz, Oku]\n'),
        ('cozumler/F02_M05/main.dart','0: Plan\n1: Çalış\n2: Oku\n3: Test\n')]:
        p=run((ROOT/relative).read_text(encoding='utf-8'))
        if p.stdout != expected or p.stderr:
            raise RuntimeError('Output mismatch: '+relative)
    uri=(BASE/'guard.dart').as_uri()
    p=run("import '"+uri+"' as lesson;\nvoid main() { for (var index = -1; index <= 2; index++) { final values = <int>[10,20]; lesson.replaceIfValid(values,index,7); print(values); } lesson.replaceIfValid(<int>[],0,7); }")
    if p.stdout!='Geçersiz indeks: -1\n[10, 20]\n[7, 20]\n[10, 7]\nGeçersiz indeks: 2\n[10, 20]\nGeçersiz indeks: 0\n' or p.stderr:
        raise RuntimeError('Boundary mismatch')
    p=run("void main() { final values=<int>[1]; values.insert(1,2); print(values); print(values.remove(9)); print(values); }")
    if p.stdout!='[1, 2]\nfalse\n[1, 2]\n' or p.stderr:
        raise RuntimeError('Insertion/removal boundary mismatch')
    print('PASS: starter, solution, five guarded boundaries and insert/remove boundaries')
    if len(sys.argv)>3 and sys.argv[2]=='--hedef':
        hedef=Path(sys.argv[3])/'main.dart'
        if not hedef.is_file():
            print('HEDEF: '+str(hedef)+' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p=run(hedef.read_text(encoding='utf-8'))
                if p.stdout=='0: Plan\n1: Çalış\n2: Oku\n3: Test\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 0: Plan/1: Çalış/2: Oku/3: Test satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1]=='risk':
    cases=[
        ('void main() { final a=<int>[]; print(a[0]); }','RangeError'),
        ('void main() { final a=<int>[1]; print(a[-1]); }','RangeError'),
        ('void main() { final a=List<int>.filled(2,0,growable:true); a[2]=9; }','RangeError'),
        ('void main() { final a=<int>[1]; a.insert(2,9); }','RangeError'),
        ('void main() { final a=List<int>.filled(2,0); a.add(9); }','Unsupported operation'),
        ('void main() { final a=List<int>.unmodifiable(<int>[1]); a[0]=9; }','Unsupported operation'),
        ('void main() { final a=List<int>.unmodifiable(<int>[1]); a.add(9); }','Unsupported operation'),
        ('void main() { final a=<int>[1,2]; for(final value in a) { print(value); a.add(3); } }','Concurrent modification'),
    ]
    for source,message in cases:
        p=run(source,255)
        if message not in p.stderr:
            raise RuntimeError('Missing error: '+message)
    print('PASS: eight runtime rejections')
else:
    raise ValueError(sys.argv[1])
