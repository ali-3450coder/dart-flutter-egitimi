"""Yalnız bu modülün SDK alt sürecini çalıştırır; paket veya global ayar yok."""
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
USAGE = 'Kullanım: python log_lab_run.py <demo|check|analyze|format> <code/F15_M07/log_lab|exercises/F15_M07|cozumler/F15_M07>'
commands = {
    'demo': ['bin/demo.dart'],
    'check': ['test/check.dart'],
    'analyze': ['analyze', '--fatal-infos', 'lib', 'bin', 'test'],
    'format': ['format', '--output=none', '--set-exit-if-changed', 'lib', 'bin', 'test'],
}
if len(sys.argv) != 3:
    sys.exit(USAGE)
mode, relative = sys.argv[1:]
if mode not in commands:
    sys.exit(USAGE + '\nGeçersiz mod: ' + mode)
if relative not in {'code/F15_M07/log_lab', 'exercises/F15_M07', 'cozumler/F15_M07'}:
    sys.exit(USAGE + '\nKapsam dışı proje: ' + relative)
env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')
result = subprocess.run([(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *commands[mode]], cwd=ROOT / relative, env=env, text=True, encoding='utf-8', errors='replace', timeout=120, capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
print(f'DART {mode}: {relative}; exit={result.returncode}')
sys.exit(result.returncode)
