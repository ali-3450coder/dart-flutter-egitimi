"""Native numeric behavior and explicit error boundaries, not a web validation."""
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
        raise RuntimeError('Unexpected output: ' + repr((out, err)))

mode = sys.argv[1]
if mode == 'behavior':
    check('code/F01_M02/main.dart', '9\n5\n14\n3.5\n3\n1\n-7\n14\n20\n')
    check('code/F01_M02/types.dart', '2.5\n2.0\n3\n3.5\n3.5\n2.5\n-2\n1\n')
    check('code/F01_M02/counter.dart', '3\n4\n5\n5\n3\n5\n')
    check('exercises/F01_M02/main.dart', '3\n2\n')
    check('cozumler/F01_M02/main.dart', '5\n3\n5.75\n')
    print('PASS: arithmetic, numeric types, prefix/postfix and package distribution')
elif mode == 'risk':
    check('code/F01_M02/precision.dart', '0.30000000000000004\n9223372036854775807\n-9223372036854775808\n9007199254740993\nInfinity\nNaN\n')
    for name, expected, fragment in [
        ('zero', 255, 'IntegerDivisionByZeroException'),
        ('division_type', 254, "A value of type 'double' can't be assigned to a variable of type 'int'.")]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary path')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            if name == 'division_type':
                analysis, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
                if 'invalid_assignment' not in analysis:
                    raise RuntimeError('Missing static diagnostic')
            out, err = run(['main.dart'], target, expected)
            if fragment not in out + err:
                raise RuntimeError('Missing expected error')
    print('PASS: native precision/overflow, IEEE division and explicit division failures')
else:
    raise ValueError(mode)
