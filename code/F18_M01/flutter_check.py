"""Yalnız F18_M01 alt süreç ortamı; global ayar değiştirmez."""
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
mode, relative = sys.argv[1:]
if relative not in {'code/F18_M01/renderer_lab', 'exercises/F18_M01', 'cozumler/F18_M01'}:
    raise ValueError('Kapsam dışı proje')
if mode != 'pubget' and not (ROOT / relative / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(ROOT / relative) + " && (flutter|dart) pub get")
env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
parts = [p for p in env.get('PATH', '').split(os.pathsep) if 'powershell' not in p.lower() and 'windowsapps' not in p.lower()]
env['PATH'] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
commands = {
    'test': ['test', '--no-pub', '--reporter=expanded'],
    'buildjs': ['build', 'web', '--no-pub', '--no-web-resources-cdn', '--output=build/js'],
    'buildwasm': ['build', 'web', '--wasm', '--no-pub', '--no-web-resources-cdn', '--output=build/wasm'],
    'pubget': ['pub', 'get', '--offline'],
    'analyze': ['analyze', '--no-pub', '--fatal-infos'],
    'format': ['format', '--output=none', '--set-exit-if-changed', 'lib', 'test'],
}
if mode == 'format':
    command = [(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *commands[mode]]
else:
    command = [(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *commands[mode]]
result = subprocess.run(command, cwd=ROOT / relative, env=env, text=True, encoding='utf-8', errors='replace', timeout=840, capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
sys.exit(result.returncode)

