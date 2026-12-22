"""Gerçek CLI ve dar guard mutation: yalnız modül .dart_tool alanına yazar."""
from pathlib import Path
import os
import shutil
import subprocess
import sys

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / 'code/F08_M03'
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')


def run(target, args, code, out, err):
    result = subprocess.run([DART, str(target), *args], cwd=ROOT,
                            env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'),
                            input=b'', capture_output=True, timeout=60)
    if (result.returncode, result.stdout, result.stderr) != (code, out, err):
        raise AssertionError((args, result.returncode, result.stdout, result.stderr))


def process():
    target = BASE / 'main.dart'
    def fixture(name):
        return ['--input', str(BASE / 'fixtures' / name)]
    all_report = b'{"accepted":3,"rejected":0,"matched":3,"levels":{"info":2,"warning":0,"error":1}}\n'
    run(target, fixture('clean.jsonl'), 0, all_report, b'')
    run(target, fixture('clean.jsonl') + ['--level', 'error'], 0,
        b'{"accepted":3,"rejected":0,"matched":1,"levels":{"info":0,"warning":0,"error":1}}\n', b'')
    run(target, ['--level', 'warning'] + fixture('clean.jsonl'), 0,
        b'{"accepted":3,"rejected":0,"matched":0,"levels":{"info":0,"warning":0,"error":0}}\n', b'')
    run(target, fixture('empty.jsonl'), 0,
        b'{"accepted":0,"rejected":0,"matched":0,"levels":{"info":0,"warning":0,"error":0}}\n', b'')
    for name, error in [('bad.jsonl', b'INVALID_RECORD line=2\n'),
                        ('bad_utf8.jsonl', b'ENCODING\n'), ('bom.jsonl', b'ENCODING\n'),
                        ('bare_cr.jsonl', b'INVALID_RECORD line=1\n'), ('absent.jsonl', b'IO\n')]:
        run(target, fixture(name), 3, b'', error)
    temp = BASE / '.dart_tool'
    temp.mkdir(exist_ok=True)
    over = temp / 'overline.jsonl'
    over.write_bytes(b' ' * 4097)
    run(target, ['--input', str(over)], 3, b'', b'LIMIT\n')
    run(target, ['--input', 'absent', '--input', 'second'], 2, b'', b'USAGE\n')
    run(target, ['--help'], 0,
        b'Usage: logscope --input <path> [--level info|warning|error]\n       logscope --help\n', b'')
    run(target, fixture('clean.jsonl'), 0, all_report, b'')
    print('PROCESS: 13 süreç; temiz/filtre/boş/ilk kusur/UTF8/limit/usage/help; byte ve exit')


def mutation():
    mutant = BASE / '.dart_tool/mutation'
    mutant.mkdir(parents=True, exist_ok=True)
    for name in ['failure.dart', 'risk.dart']:
        shutil.copyfile(BASE / name, mutant / name)
    original = (BASE / 'lines.dart').read_text(encoding='utf-8')
    old = 'buffer.length >= lineLimit'
    if original.count(old) != 1:
        raise AssertionError('mutation hedefi tek değil')
    (mutant / 'lines.dart').write_text(original.replace(old, 'buffer.length > lineLimit'), encoding='utf-8')
    run(mutant / 'risk.dart', [], 1, b'RED: line limit accepted4097\n', b'')
    print('MUTATION: >= yerine > guard kusuru4097byte ile reddedildi')


if __name__ == '__main__':
    if sys.argv[1:] == ['process']:
        process()
    elif sys.argv[1:] == ['mutation']:
        mutation()
    else:
        raise SystemExit('process veya mutation seç')
