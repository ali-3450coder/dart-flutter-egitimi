"""Boolean boundaries and real short-circuit behavior in isolated sources."""
from pathlib import Path
import itertools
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
    result = subprocess.run([DART, *args], cwd=cwd, env=ENV, capture_output=True,
                            text=True, encoding='utf-8', timeout=45)
    print('$ dart ' + ' '.join(args))
    print(result.stdout, end='')
    print(result.stderr, end='')
    print('exit=' + str(result.returncode))
    if result.returncode != expected:
        raise RuntimeError(repr(result))
    return result.stdout, result.stderr

def check(path, expected):
    out, err = run([path.name], path.parent)
    if out != expected or err:
        raise RuntimeError('Output differs: ' + str(path))

mode = sys.argv[1]
if mode == 'behavior':
    check(BASE / 'main.dart', 'true\nfalse\nfalse\ntrue\nfalse\ntrue\nfalse\n')
    check(BASE / 'logic.dart', 'true\ntrue\nfalse\n')
    check(ROOT / 'exercises/F01_M04/main.dart', 'false\n')
    check(ROOT / 'cozumler/F01_M04/main.dart', 'Uygun: true\nÖdeme veya engel: true\n')
    starter = (ROOT / 'exercises/F01_M04/main.dart').read_text(encoding='utf-8')
    with tempfile.TemporaryDirectory(prefix='rules-', dir=WORK) as directory:
        target = Path(directory).resolve()
        if target.parent != WORK:
            raise RuntimeError('Unexpected temporary target')
        for age, paid, blocked in itertools.product([17, 18, 19], [False, True], [False, True]):
            source = starter.replace('age = 17', f'age = {age}').replace('paid = true', f'paid = {str(paid).lower()}').replace('blocked = false', f'blocked = {str(blocked).lower()}')
            (target / 'main.dart').write_text(source, encoding='utf-8')
            expected = str(age >= 18 and paid and not blocked).lower() + '\n'
            print(f'case: age={age}, paid={paid}, blocked={blocked}')
            check(target / 'main.dart', expected)
    print('PASS: comparison outputs and 12 eligibility boundary combinations')
elif mode == 'risk':
    check(BASE / 'short_circuit.dart', 'false\ntrue\nSağ değerlendirildi\ntrue\nSağ değerlendirildi\ntrue\nfalse\n')
    check(BASE / 'identity.dart', 'true\nfalse\ntrue\n')
    for name, expected, fragment in [('not_bool', 254, "A value of type 'int' can't be assigned to a variable of type 'bool'."), ('unguarded', 255, 'IntegerDivisionByZeroException')]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            if name == 'not_bool':
                out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
                if 'invalid_assignment' not in out:
                    raise RuntimeError('Missing analyzer diagnostic')
            out, err = run(['main.dart'], target, expected)
            if fragment not in out + err:
                raise RuntimeError('Missing failure diagnostic')
    print('PASS: short-circuit call counts, native identity and bool/order failures')
else:
    raise ValueError(mode)
