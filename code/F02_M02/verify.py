"""Verify switch coverage, guards and nullable decisions."""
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
    check('code/F02_M02/main.dart', 'Onay\nRet\n')
    check('code/F02_M02/statement.dart', 'Başlat\nDurdur\nBilinmiyor\n')
    check('code/F02_M02/guard.dart', 'Geçersiz\nGeçti\nBekliyor\nKaldı\nGeçersiz\n')
    check('code/F02_M02/nullable.dart', 'Onay\nRet\nKarar yok\n')
    check('exercises/F02_M02/main.dart', 'Düzenle\nDüzenle\nDüzenle\n')
    check('cozumler/F02_M02/main.dart', 'Bağlı\nKopuk\nBilinmiyor\n')
    with tempfile.TemporaryDirectory(prefix='boundaries-', dir=WORK) as directory:
        target = Path(directory)
        source = "import '" + (BASE / 'guard.dart').as_uri() + "' as lesson;\nvoid main() {\n"
        expected = ''
        for score, label in [(0, 'Kaldı'), (1, 'Kaldı'), (49, 'Kaldı'), (50, 'Geçti'), (51, 'Geçti'), (99, 'Geçti'), (100, 'Geçti')]:
            for published in [True, False]:
                source += '  print(lesson.classify(' + str(score) + ', ' + str(published).lower() + '));\n'
                expected += (label if published or score < 50 else 'Bekliyor') + '\n'
        (target / 'main.dart').write_text(source + '}\n', encoding='utf-8')
        out, err = run(['main.dart'], target)
        if out != expected or err:
            raise RuntimeError('Guard boundary failure')
    print('PASS: six outputs and fourteen guard boundaries')
elif mode == 'risk':
    for name in ['incomplete', 'missing_default']:
        with tempfile.TemporaryDirectory(prefix=name + '-', dir=WORK) as directory:
            target = Path(directory).resolve()
            if target.parent != WORK:
                raise RuntimeError('Unexpected temporary target')
            shutil.copy2(BASE / 'invalid' / (name + '.dart.fixture'), target / 'main.dart')
            out, _ = run(['analyze', '--fatal-infos', 'main.dart'], target, 3)
            if 'non_exhaustive_switch_expression' not in out:
                raise RuntimeError('Missing exhaustiveness diagnostic')
            out, err = run(['main.dart'], target, 254)
            if 'not exhaustively matched' not in err or out:
                raise RuntimeError('Unexpected rejected program result')
    print('PASS: two incomplete switches rejected')
else:
    raise ValueError(mode)
