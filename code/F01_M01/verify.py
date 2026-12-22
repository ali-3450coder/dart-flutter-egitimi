"""Real outputs and isolated analyzer/compiler diagnostics for assignment."""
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

def run(args, cwd, expected):
    result = subprocess.run([DART, *args], cwd=cwd, env=ENV,
                            text=True, encoding='utf-8', capture_output=True, timeout=45)
    print('$ dart ' + ' '.join(args))
    print(result.stdout, end='')
    print(result.stderr, end='')
    print('exit=' + str(result.returncode))
    if result.returncode != expected:
        raise RuntimeError(repr(result))
    return result.stdout + result.stderr

mode = sys.argv[1]
if mode == 'behavior':
    cases = [('code/F01_M01/main.dart', '10\n25\n'),
             ('code/F01_M01/copy.dart', '25\n10\n'),
             ('code/F01_M01/initialize.dart', '3\n'),
             ('exercises/F01_M01/main.dart', '10\n25\n'),
             ('cozumler/F01_M01/main.dart', '12\n30\n')]
    for relative, expected in cases:
        path = ROOT / relative
        if run([path.name], path.parent, 0) != expected:
            raise RuntimeError('Output mismatch: ' + relative)
    print('PASS: five initial, reassigned, copied and guided outputs')
elif mode == 'risk':
    for name, diagnostic, compiler_text in [
        ('uninitialized', 'not_assigned_potentially_non_nullable_local_variable', "Non-nullable variable 'count' must be assigned before it can be used."),
        ('wrong_type', 'invalid_assignment', "A value of type 'String' can't be assigned to a variable of type 'int'.")]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary directory')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            analysis = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
            if diagnostic not in analysis:
                raise RuntimeError('Expected analyzer diagnostic missing')
            execution = run(['main.dart'], target, 254)
            if compiler_text not in execution:
                raise RuntimeError('Expected compiler diagnostic missing')
    print('PASS: uninitialized read and incompatible assignment rejected before execution')
else:
    raise ValueError(mode)
