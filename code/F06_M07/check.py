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
expected = {'code/F06_M07/run.dart': 'sonuç: 55\nana counter: 0\n', 'code/F06_M07/run_error.dart': 'yakalandı: limit; değer: -1\nana isolate sürüyor\n', 'code/F06_M07/ports.dart': 'yanıt: 15\nana liste: [2, 3]; çıkış: true\nworker hatası: Bad state: negatif kayıt\niz sağlandı: true\nana liste: [-1]; çıkış: true\nyanıtsız kapanış\n', 'exercises/F06_M07/main.dart': '10\n', 'cozumler/F06_M07/main.dart': 'kare toplamı: 91\n', 'cozumler/F06_M07/ports.dart': 'yanıt: 30\nana liste: [1, 2, 3]; çıkış: true\nworker hatası: Bad state: negatif kayıt\niz sağlandı: true\nana liste: [-1]; çıkış: true\nyanıtsız kapanış\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True,
                                encoding='utf-8', timeout=20,
                                env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
