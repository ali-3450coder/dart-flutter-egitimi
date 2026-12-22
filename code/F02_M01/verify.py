"""Verify branching boundaries and lexical scope."""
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
    check('code/F02_M01/main.dart', 'Geçersiz\nKaldı\nGeçti\nGeçti\nİyi\nİyi\nGeçersiz\n')
    check('code/F02_M01/scope.dart', 'Onaylandı\nOnaylandı\nReddedildi\n')
    check('code/F02_M01/independent.dart', 'Geçti\nİyi\n')
    check('exercises/F02_M01/main.dart', '9\n10\n24\n25\n')
    check('cozumler/F02_M01/main.dart', 'Soğuk\nIlık\nIlık\nSıcak\n')
    with tempfile.TemporaryDirectory(prefix='boundaries-', dir=WORK) as directory:
        target = Path(directory)
        source = "import '" + (BASE / 'main.dart').as_uri() + "' as lesson;\nvoid main() {\n"
        for value in [0, 1, 48, 51, 83, 86, 99]:
            source += '  print(lesson.classify(' + str(value) + '));\n'
        (target / 'main.dart').write_text(source + '}\n', encoding='utf-8')
        out, err = run(['main.dart'], target)
        if out != 'Kaldı\nKaldı\nKaldı\nGeçti\nGeçti\nİyi\nİyi\n' or err:
            raise RuntimeError('Boundary classification failed')
    print('PASS: five branch and scope outputs')
elif mode == 'risk':
    for name, diagnostic, message in [
        ('condition', 'non_bool_condition', "type 'bool'"),
        ('scope', 'undefined_identifier', "Undefined name 'detail'"),
        ('unassigned', 'not_assigned_potentially_non_nullable_local_variable', "must be assigned before it can be used")]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
            if diagnostic not in out:
                raise RuntimeError('Missing diagnostic: ' + diagnostic)
            out, err = run(['main.dart'], target, 254)
            if message not in out + err or out:
                raise RuntimeError('Unexpected rejected program result')
    print('PASS: three rejected control-flow mistakes')
else:
    raise ValueError(mode)
