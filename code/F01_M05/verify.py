"""Check inferred local types through outputs and real rejected assignments."""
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
    check('code/F01_M05/main.dart', '6\n8\n')
    check('code/F01_M05/expressions.dart', 'Dart\n2.5\ntrue\nTip çıkarımı\n')
    check('code/F01_M05/widen.dart', '3.5\n3\n')
    check('exercises/F01_M05/main.dart', 'Dart: 4, hazır: true\n')
    check('cozumler/F01_M05/main.dart', 'Dart: 4, hazır: true\n')
    print('PASS: five explicit/inferred local-variable outputs')
elif mode == 'risk':
    for name, kind in [('text', 'String'), ('fraction', 'double')]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
            if 'invalid_assignment' not in out:
                raise RuntimeError('Missing assignment diagnostic')
            out, err = run(['main.dart'], target, 254)
            if f"A value of type '{kind}' can't be assigned to a variable of type 'int'." not in out + err:
                raise RuntimeError('Missing compiler diagnostic')
    print('PASS: inferred int rejects String and double before execution')
else:
    raise ValueError(mode)
