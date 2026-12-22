"""Verify break, continue, nested targets and skipped progress."""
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
    check('code/F02_M04/main.dart', '0\n4\n4\n')
    check('code/F02_M04/while.dart', '1\n3\nBitti\n')
    check('code/F02_M04/nested.dart', '1:1\nSatır 1 bitti\n2:1\nSatır 2 bitti\nTamam\n')
    check('code/F02_M04/labeled.dart', '1:1\n1:2\n1:3\n2:1\nBulundu 2:2\nBitti\n')
    check('exercises/F02_M04/main.dart', '0\n0\n0\n0\n')
    check('cozumler/F02_M04/main.dart', '0\n3\n12\n12\n')
    with tempfile.TemporaryDirectory(prefix='boundaries-', dir=WORK) as directory:
        target = Path(directory)
        source = "import '" + (BASE / 'main.dart').as_uri() + "' as lesson;\nvoid main() {\n"
        for value in range(9):
            source += '  print(lesson.sumSelected(' + str(value) + '));\n'
        (target / 'main.dart').write_text(source + '}\n', encoding='utf-8')
        out, err = run(['main.dart'], target)
        if out != '0\n1\n1\n4\n4\n4\n4\n4\n4\n' or err:
            raise RuntimeError('Break/continue boundary failure')
    print('PASS: six outputs and nine early-exit boundaries')
elif mode == 'risk':
    for name, diagnostic in [('outside', 'break_outside_of_loop'), ('continue_outside', 'continue_outside_of_loop')]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
            if diagnostic not in out:
                raise RuntimeError('Missing diagnostic: ' + diagnostic)
            out, err = run(['main.dart'], target, 254)
            if not err or out:
                raise RuntimeError('Unexpected rejected program result')
    with tempfile.TemporaryDirectory(prefix='skip-progress-', dir=WORK) as directory:
        target = Path(directory).resolve()
        shutil.copy2(BASE / 'invalid/skip_progress.dart.fixture', target / 'main.dart')
        run(['analyze', '--fatal-infos', 'main.dart'], target)
        try:
            subprocess.run([DART, 'main.dart'], cwd=target, env=ENV, text=True,
                           encoding='utf-8', capture_output=True, timeout=3, check=False)
        except subprocess.TimeoutExpired:
            print('EXPECTED TIMEOUT: continue skipped progress; process killed')
        else:
            raise RuntimeError('Skipped-progress loop unexpectedly terminated')
    print('PASS: two invalid targets and skipped-progress timeout')
else:
    raise ValueError(mode)
