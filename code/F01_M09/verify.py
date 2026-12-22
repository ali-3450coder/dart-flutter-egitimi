"""Check object/dynamic boundaries, casts, void and Never."""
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
    check('code/F01_M09/main.dart', 'Dart\n42\nnull\n4\n42\nnull\n2\n')
    check('code/F01_M09/checks.dart', '4\ntrue\ntrue\n3\n')
    check('code/F01_M09/never.dart', 'Dart\n')
    check('code/F01_M09/void.dart', 'Dart\n')
    check('exercises/F01_M09/main.dart', 'Dart\n7\nnull\n')
    check('cozumler/F01_M09/main.dart', '4\nMetin değil\nMetin değil\n')
    print('PASS: six type-boundary outputs')
elif mode == 'risk':
    for name, diagnostic, exit_code, message in [
        ('dynamic_access', None, 255, 'NoSuchMethodError'),
        ('bad_cast', None, 255, 'in type cast'),
        ('object_access', 'undefined_getter', 254, "getter 'length'"),
        ('void_result', 'use_of_void_result', 254, "type 'void'"),
        ('invalid_never', 'return_of_invalid_type', 254, "return type 'Never'"),
        ('missing_text', None, 255, 'Bad state: Metin gerekli'),
        ('dynamic_assignment', None, 255, "not a subtype of type 'String'")]:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3 if diagnostic else 0)
            if diagnostic and diagnostic not in out:
                raise RuntimeError('Missing diagnostic: ' + diagnostic)
            out, err = run(['main.dart'], target, exit_code)
            if message not in out + err or out:
                raise RuntimeError('Unexpected rejected program result')
    print('PASS: seven static and runtime type boundaries')
else:
    raise ValueError(mode)
