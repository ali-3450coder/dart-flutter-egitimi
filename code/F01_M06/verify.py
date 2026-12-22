"""Check final/const outputs, assignment restrictions and list mutation."""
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


BASE = Path(__file__).resolve().parent
ROOT = BASE.parents[1]
WORK = (BASE / '.test-work').resolve()
if not WORK.is_relative_to(ROOT):
    raise RuntimeError('Scratch outside workspace')
WORK.mkdir(exist_ok=True)
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}

def run(args, cwd, expected=0):
    result = subprocess.run([DART, *args], cwd=cwd, env=ENV, text=True,
                            encoding='utf-8', capture_output=True, timeout=45)
    print('$ dart ' + ' '.join(args))
    print(result.stdout, end='')
    print(result.stderr, end='')
    print('exit=' + str(result.returncode))
    if result.returncode != expected:
        raise RuntimeError(repr(result))
    return result.stdout, result.stderr

def check(relative, expected):
    path = ROOT / relative
    out, err = run([path.name], path.parent)
    if out != expected or err:
        raise RuntimeError('Unexpected output: ' + relative)

mode = sys.argv[1]
if mode == 'behavior':
    check('code/F01_M06/main.dart', 'Sipariş: 36\nÖdenecek: 34, yeni indirim: 5\n')
    check('code/F01_M06/runtime.dart', '3\n8\n')
    check('code/F01_M06/identity.dart', 'true\n[1, 2]\n[9, 2]\n')
    check('exercises/F01_M06/main.dart', 'Toplam: 40\n')
    check('cozumler/F01_M06/main.dart', 'Toplam: 40\nYeni adet: 6\n')
    print('PASS: five outputs')
elif mode == 'risk':
    for name, diagnostic, exit_code, message in [
        ('reassign', 'assignment_to_final_local', 254, "Can't assign to the final variable"),
        ('nonconstant', 'const_initialized_with_non_constant_value', 254, 'Not a constant expression'),
        ('final_source', 'const_initialized_with_non_constant_value', 254, 'Not a constant expression'),
        ('mutation', None, 255, 'Unsupported operation')]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            if diagnostic:
                out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
                if diagnostic not in out:
                    raise RuntimeError('Missing diagnostic: ' + diagnostic)
            out, err = run(['main.dart'], target, exit_code)
            if message not in out + err or out:
                raise RuntimeError('Unexpected rejected program result')
    print('PASS: four rejected operations')
else:
    raise ValueError(mode)
