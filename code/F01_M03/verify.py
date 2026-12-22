"""String outputs compared as Unicode text, including tabs and escape boundaries."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

BASE = Path(__file__).resolve().parent
ROOT = BASE.parents[1]
WORK = (BASE / '.test-work').resolve()
if not WORK.is_relative_to(ROOT):
    raise RuntimeError('Scratch outside workspace')
WORK.mkdir(exist_ok=True)
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}

def run(args, cwd, expected=0):
    result = subprocess.run([DART, *args], cwd=cwd, env=ENV, capture_output=True,
                            text=True, encoding='utf-8', timeout=45)
    print('$ dart ' + ' '.join(args))
    print(result.stdout, end='')
    print(result.stderr, end='')
    print('stdout-repr=' + repr(result.stdout))
    print('exit=' + str(result.returncode))
    if result.returncode != expected:
        raise RuntimeError(repr(result))
    return result.stdout, result.stderr

def check(relative, expected):
    path = ROOT / relative
    out, err = run([path.name], path.parent)
    if out != expected or err:
        raise RuntimeError('Output differs: ' + relative)

mode = sys.argv[1]
if mode == 'behavior':
    check('code/F01_M03/main.dart', 'Merhaba İpek\nSonraki sayı: 4\nİpek: 3\nÇağrı: 3\nDart dili\n')
    check('code/F01_M03/escapes.dart', "Birinci\nİkinci\nAd:\tİpek\nC:\\temp\\notlar.txt\nC:\\temp\\notlar.txt\nEtiket: $name\nEtiket: $name\nİpek'in notu\nİpek'in notu\nİlk satır\nSon satır\n")
    check('exercises/F01_M03/main.dart', 'İpek: 2\n')
    check('cozumler/F01_M03/main.dart', 'Kişi: Çağrı\nTamamlanan: 4\nSonraki hedef: 5\nKayıt: C:\\egitim\\notlar.txt\n')
    print('PASS: interpolation snapshot, raw escapes, tabs and guided report')
elif mode == 'risk':
    check('code/F01_M03/unicode.dart', 'İ\n😀\n2\n1\n2\n2\n5\n3\nDart\nDart dili\n')
    with tempfile.TemporaryDirectory(prefix='mixed-', dir=WORK) as directory:
        target = Path(directory).resolve()
        if target.parent != WORK:
            raise RuntimeError('Unexpected temporary target')
        shutil.copy2(BASE / 'invalid/mixed_plus.dart.fixture', target / 'main.dart')
        analysis, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
        if 'argument_type_not_assignable' not in analysis:
            raise RuntimeError('Missing analyzer diagnostic')
        out, err = run(['main.dart'], target, 254)
        if "A value of type 'int' can't be assigned to a variable of type 'String'." not in out + err:
            raise RuntimeError('Missing compiler diagnostic')
    print('PASS: UTF-16 versus code points, unchanged original and mixed-plus rejection')
else:
    raise ValueError(mode)
