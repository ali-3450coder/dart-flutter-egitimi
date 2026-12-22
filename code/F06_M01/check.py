from pathlib import Path
import subprocess
import sys
import os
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


root = Path(__file__).resolve().parents[2]
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
expected_order = ['senkron: başlangıç', 'senkron: bitiş', 'microtask: 1', 'microtask: 2', 'microtask: 3', 'olay: A', 'microtask: A içinden', 'olay: B']
expected_risk = ['hemen hazır: false', 'olayda hazır: true', 'olay geldiğinde microtask sayısı: 3']
checks = {
    'code/F06_M01/order.dart': expected_order,
    'code/F06_M01/risk.dart': expected_risk,
    'exercises/F06_M01/main.dart': ['başla', 'bitir', 'olay'],
    'cozumler/F06_M01/main.dart': ['başla', 'bitir', 'öncelikli microtask', 'olay', 'olay sonrası microtask', 'ikinci olay'],
}
for path, expected in checks.items():
    for attempt in range(10):
        result = subprocess.run([dart, str(root / path)], capture_output=True, encoding='utf-8', timeout=15)
        if result.returncode != 0 or result.stdout.splitlines() != expected or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (10 tekrar)')
if sys.argv[1:] == ['risk']:
    result = subprocess.run([dart, str(root / 'code/F06_M01/risk.dart')], capture_output=True, encoding='utf-8', timeout=15, check=True)
    if result.stdout.splitlines()[0] == 'hemen hazır: true':
        raise RuntimeError('Erken okuma hatası görünmedi')
    print('PASS: erken okuma varsayımı reddedildi; sınırlı zincir sonrası olay çalıştı')
