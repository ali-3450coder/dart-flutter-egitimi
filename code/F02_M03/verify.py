"""Verify loop counts, accumulation and nontermination risk."""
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
    check('code/F02_M03/main.dart', '0\n1\n10\n')
    check('code/F02_M03/while.dart', '0\n1\n3\n')
    check('code/F02_M03/do_while.dart', '1\n1\n3\n')
    check('exercises/F02_M03/main.dart', '0\n0\n0\n0\n')
    check('cozumler/F02_M03/main.dart', '0\n0\n2\n12\n')
    with tempfile.TemporaryDirectory(prefix='boundaries-', dir=WORK) as directory:
        target = Path(directory)
        source = "import '" + (BASE / 'main.dart').as_uri() + "' as sums;\n"
        source += "import '" + (BASE / 'while.dart').as_uri() + "' as pre;\n"
        source += "import '" + (BASE / 'do_while.dart').as_uri() + "' as post;\nvoid main() {\n"
        expected = ''
        for value in [0, 1, 2, 3, 4, 5, 10]:
            for alias, function, answer in [('sums', 'sumTo', value * (value + 1) // 2), ('pre', 'consume', value), ('post', 'attempt', max(1, value))]:
                source += '  print(' + alias + '.' + function + '(' + str(value) + '));\n'
                expected += str(answer) + '\n'
        (target / 'main.dart').write_text(source + '}\n', encoding='utf-8')
        out, err = run(['main.dart'], target)
        if out != expected or err:
            raise RuntimeError('Loop boundary failure')
    print('PASS: five outputs and twenty-one loop boundaries')
elif mode == 'risk':
    for name, diagnostic, message in [('non_bool', 'non_bool_condition', "type 'bool'"), ('scope', 'undefined_identifier', "Undefined name 'i'")]:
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
    with tempfile.TemporaryDirectory(prefix='no-progress-', dir=WORK) as directory:
        target = Path(directory).resolve()
        shutil.copy2(BASE / 'invalid/no_progress.dart.fixture', target / 'main.dart')
        run(['analyze', '--fatal-infos', 'main.dart'], target)
        try:
            subprocess.run([DART, 'main.dart'], cwd=target, env=ENV, text=True,
                           encoding='utf-8', capture_output=True, timeout=3, check=False)
        except subprocess.TimeoutExpired:
            print('EXPECTED TIMEOUT: no-progress loop killed after 3 seconds')
        else:
            raise RuntimeError('No-progress loop unexpectedly terminated')
    print('PASS: two compile rejections and bounded nontermination experiment')
else:
    raise ValueError(mode)
