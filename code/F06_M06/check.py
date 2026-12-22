from pathlib import Path
import os
import subprocess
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
expected = {'code/F06_M06/cancel.dart': 'veri: 1\ntemizlik öncesi: false\ntemizlik sonrası: true\n', 'code/F06_M06/early.dart': 'ilk: 4\nüretici finally\ntüketici devam\n', 'code/F06_M06/pause.dart': 'iki pause: []; kapandı: false\nbir resume: []; kapandı: false\nsinyal sonrası: [7]; kapandı: true\n', 'code/F06_M06/transform.dart': '[başla: 2, ölçüm: 20, atlandı: FormatException, başla: 3, ölçüm: 30]\n', 'exercises/F06_M06/main.dart': '1\n-2\n3\n', 'cozumler/F06_M06/main.dart': '[puan: 10, bozuk kayıt, puan: 16]\n', 'cozumler/F06_M06/lifecycle.dart': 'veri: 9\ntemizlik öncesi: false\ntemizlik sonrası: true\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True,
                                encoding='utf-8', timeout=20,
                                env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
