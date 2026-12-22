"""F09_M08 dar Flutter komut yardımcısı; global ayar değiştirmez."""
import os
from pathlib import Path
import subprocess
import sys
import shutil
ROOT = Path(__file__).resolve().parents[2]
allowed = {'code/F09_M08/test_lab', 'exercises/F09_M08', 'cozumler/F09_M08'}
mode, relative = sys.argv[1:]
if relative not in allowed:
    raise ValueError('Kapsam dışı proje')
args = {'pubget': ['pub', 'get', '--offline'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded'],
        'basic': ['test', '--no-pub', '--reporter=expanded', 'test/counter_test.dart'],
        'risk': ['test', '--no-pub', '--reporter=expanded', 'test/identity_test.dart', '--plain-name', 'aynı GlobalKey iki konumda reddedilir ve onarılır']}[mode]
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
