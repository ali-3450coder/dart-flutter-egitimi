"""Yalnız F15_M05 alt süreç ortamı; global ayar değiştirmez."""
import json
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
if relative not in {'code/F15_M05/device_lab', 'exercises/F15_M05', 'cozumler/F15_M05'}:
    raise ValueError('Kapsam dışı proje')
if mode != 'pubget' and not (ROOT / relative / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(ROOT / relative) + " && (flutter|dart) pub get")
env = dict(os.environ, CI='true', FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
parts = [p for p in env.get('PATH', '').split(os.pathsep) if 'powershell' not in p.lower() and 'windowsapps' not in p.lower()]
env['PATH'] = os.path.join(os.environ.get('SystemRoot', ''), 'System32', 'WindowsPowerShell', 'v1.0') + os.pathsep + os.pathsep.join(parts)
commands = {
    'create': ['create', '--platforms=android', '--project-name=device_lab', '--no-pub', '.'],
    'buildapk': ['build', 'apk', '--debug', '--no-pub', '-t', 'lib/main.dart'],
    'pubget': ['pub', 'get', '--offline'],
    'analyze': ['analyze', '--no-pub', '--fatal-infos'],
    'format': ['format', '--output=none', '--set-exit-if-changed', 'lib', 'integration_test', 'test_driver'],
}
if mode == 'android':
    devices = subprocess.run([(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), 'devices', '--machine'], env=env, capture_output=True, text=True, encoding='utf-8', timeout=90)
    print(devices.stdout)
    if devices.returncode:
        sys.exit(devices.returncode)
    targets = [d for d in json.loads(devices.stdout) if str(d.get('targetPlatform', '')).startswith('android')]
    if not targets:
        print('BLOCKED_ANDROID_DEVICE: gerçek Android hedefi yok; host/browser yerine geçmez')
        sys.exit(2)
    device = targets[0]
    print('ANDROID_TARGET: ' + json.dumps(device, ensure_ascii=False))
    command = [(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), 'test', '--no-pub', '--reporter=expanded', 'integration_test/save_flow_test.dart', '-d', device['id']]
elif mode == 'format':
    command = [(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *commands[mode]]
else:
    command = [(os.environ.get('FLUTTER_BIN') or shutil.which('flutter') or 'flutter'), *commands[mode]]
result = subprocess.run(command, cwd=ROOT / relative, env=env, text=True, encoding='utf-8', errors='replace', timeout=840, capture_output=True)
print(result.stdout, end='')
print(result.stderr, end='', file=sys.stderr)
print(f'FLUTTER {mode}: {relative}; exit={result.returncode}')
sys.exit(result.returncode)
