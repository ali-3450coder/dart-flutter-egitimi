"""F09_M07 dar Flutter komut yardımcısı; global ayar değiştirmez."""
import os
from pathlib import Path
import subprocess
import sys
import shutil
ROOT = Path(__file__).resolve().parents[2]
allowed = {'code/F09_M07/debug_lab', 'exercises/F09_M07', 'cozumler/F09_M07'}
mode, relative = sys.argv[1:]
if relative not in allowed:
    raise ValueError('Kapsam dışı proje')
args = {'pubget': ['pub', 'get', '--offline'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded']}[mode]
if mode != 'pubget' and not (ROOT / relative / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(ROOT / relative) + " && (flutter|dart) pub get")
env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
result = subprocess.run([(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *args], cwd=ROOT / relative,
                        env=env, text=True, encoding='utf-8', errors='replace', timeout=240,
                        capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
sys.exit(result.returncode)
