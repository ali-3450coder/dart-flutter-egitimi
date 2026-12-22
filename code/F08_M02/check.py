"""Gerçek süreç kanallarını shell kullanmadan ve byte düzeyinde denetler."""
import os
from pathlib import Path
import subprocess
import sys
import shutil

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
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
MAIN = ROOT / 'code/F08_M02/main.dart'
USAGE = b'Usage: logscope --input <path> [--level info|warning|error]\n       logscope --help\n'


def run(args, code, out, err, cwd, target=MAIN):
    env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')
    result = subprocess.run([DART, str(target), *args], cwd=cwd, env=env,
                            input=b'', capture_output=True, timeout=30)
    if (result.returncode, result.stdout, result.stderr) != (code, out, err):
        raise AssertionError((args, result.returncode, result.stdout, result.stderr))


def main():
    if sys.argv[1:] != ['process']:
        raise SystemExit('yalnız process desteklenir')
    temp = ROOT / 'code/F08_M02/.dart_tool/process'
    temp.mkdir(parents=True, exist_ok=True)
    invalid = [[], ['--input'], ['--input', ''], ['--input', '-'],
               ['--input=x'], ['-i', 'x'], ['--unknown', 'secret'],
               ['x'], ['--help', '--input', 'x'], ['--help', '--help'],
               ['--input', '--level', 'error'], ['--input', 'x', '--level'],
               ['--input', 'x', '--level', 'INFO'],
               ['--input', 'x', '--input', 'y'],
               ['--input', 'x', '--level', 'info', '--level', 'error'],
               ['--input', 'mail@example.invalid\nFAKE', '--input', 'y']]
    for args in invalid:
        run(args, 2, b'', b'USAGE\n', temp)
    run(['--help'], 0, USAGE, b'', temp)
    for args in [['--input', 'çalışma verisi.jsonl'],
                 ['--level', 'error', '--input', 'a'],
                 ['--input', '-draft.jsonl'], ['--input', 'a=b']]:
        run(args, 3, b'', b'ANALYSIS_NOT_IMPLEMENTED\n', temp)
    # Çalışma dizini farkı help/kullanım davranışını değiştiremez.
    run(['--help'], 0, USAGE, b'', ROOT)
    run(['--input', 'x', 'extra'], 2, b'', b'USAGE\n', ROOT)
    print('PROCESS: 23 gerçek süreç; stdout/stderr byte ve exit eşleşti')
    echo = ROOT / 'cozumler/F08_M02/main.dart'
    run(['--word', 'çalışma', '--repeat', '2'], 0,
        'çalışma\nçalışma\n'.encode('utf-8'), b'', temp, echo)
    run(['--repeat', '3', '--word', '-'], 0, b'-\n-\n-\n', b'', temp, echo)
    run(['--word', 'x', '--repeat', '01'], 2, b'', b'USAGE\n', temp, echo)
    run(['--help'], 0, b'Usage: echo-plan --word <text> [--repeat 1|2|3]\n',
        b'', temp, echo)
    print('ECHO: 4 gerçek referans süreci; Türkçe çıktı ve gramer reddi')


if __name__ == '__main__':
    main()
