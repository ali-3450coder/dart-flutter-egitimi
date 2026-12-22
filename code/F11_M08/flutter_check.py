"""F11_M08 dar Flutter komut yardımcısı; global ayar değiştirmez."""
import os
from pathlib import Path
import subprocess
import sys
import shutil
ROOT = Path(__file__).resolve().parents[2]
allowed = {'code/F11_M08/locale_lab', 'exercises/F11_M08', 'cozumler/F11_M08'}
mode, relative = sys.argv[1:]
if relative not in allowed:
    raise ValueError('Kapsam dışı proje')
generated = ROOT / relative / 'lib/generated'
before = {}
if mode == 'generate':
    before = {p.name: p.read_bytes() for p in generated.glob('*.dart')}
    if not before:
        raise ValueError('Tekrar üretim için mevcut generated kanıtı gerekli')
    for p in generated.glob('*.dart'):
        p.unlink()
args = {'buildweb': ['build', 'web', '--no-pub'],
        'pubget': ['pub', 'get', '--offline'],
        'generate': ['gen-l10n'],
        'analyze': ['analyze', '--no-pub', '--fatal-infos'],
        'test': ['test', '--no-pub', '--reporter=expanded'],
        'basic': ['test', '--no-pub', '--reporter=expanded', 'test/locale_test.dart'],
        'risk': ['test', '--no-pub', '--reporter=expanded', 'test/risk_test.dart']}[mode]
if mode != 'pubget' and not (ROOT / relative / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(ROOT / relative) + " && (flutter|dart) pub get")
env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
result = subprocess.run([(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *args], cwd=ROOT / relative,
                        env=env, text=True, encoding='utf-8', errors='replace', timeout=840,
                        capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
if mode == 'generate' and result.returncode == 0:
    after = {p.name: p.read_bytes() for p in generated.glob('*.dart')}
    if before != after:
        raise ValueError('gen-l10n tekrar üretimi mevcut kaynakla eşleşmedi')
    print('GEN-L10N byte-identical regeneration: PASS')
print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
sys.exit(result.returncode)
