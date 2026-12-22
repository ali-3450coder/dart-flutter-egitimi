"""Tek modüllük Flutter runner; yalnız alt sürecin ortamını ayarlar."""
import os
import hashlib
from pathlib import Path
import subprocess
import sys
import shutil
ROOT = Path(__file__).resolve().parents[2]
mode, relative = sys.argv[1:]
if relative not in {'code/F15_M04/golden_lab', 'exercises/F15_M04', 'cozumler/F15_M04'}:
    raise ValueError('Kapsam dışı proje')
commands = {
    'pubget': ['pub', 'get', '--offline'],
    'analyze': ['analyze', '--no-pub', '--fatal-infos'],
    'test': ['test', '--no-pub', '--reporter=expanded'],
    'baseline': ['test', '--no-pub', '--reporter=expanded', '--update-goldens', 'test/golden_test.dart'],
    'mutant': ['test', '--no-pub', '--reporter=expanded', '--dart-define=MUTATE=true', 'test/golden_test.dart'],
    'guard': ['test', '--no-pub', '--reporter=expanded', '--update-goldens', '--dart-define=MUTATE=true', 'test/golden_test.dart'],
}
if mode != 'pubget' and not (ROOT / relative / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(ROOT / relative) + " && (flutter|dart) pub get")
env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
# Packaged pwsh çalışmayan hostta mevcut unpackaged Windows PowerShell seçilir.
parts = [p for p in env.get('PATH', '').split(os.pathsep) if 'powershell' not in p.lower() and 'windowsapps' not in p.lower()]
env['PATH'] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
golden = ROOT / relative / 'test/goldens/windows/status.png'
before = hashlib.sha256(golden.read_bytes()).hexdigest() if golden.exists() else None
result = subprocess.run([(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *commands[mode]], cwd=ROOT / relative,
                        env=env, text=True, encoding='utf-8', errors='replace', timeout=840,
                        capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
if mode != 'baseline':
    after = hashlib.sha256(golden.read_bytes()).hexdigest()
    unchanged = before == after
    print(f'BASELINE_UNCHANGED: {str(unchanged).lower()}')
    if not unchanged:
        sys.exit(2)
sys.exit(result.returncode)
