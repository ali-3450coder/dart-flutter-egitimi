from pathlib import Path
import os
import subprocess
import shutil
import sys

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

root = Path(__file__).resolve().parents[2]
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
expected = {'code/F06_M03/order.dart': 'okuma başladı\nçağıran devam etti\nisim hazır\nMerhaba Öğrenci 😀\n', 'code/F06_M03/ownership.dart': 'bozuk sarmalayıcı bitti\nkayıt tamam\nkayıt tamam\ndoğru sarmalayıcı bitti\n', 'code/F06_M03/errors.dart': 'iç hata: FormatException\nstack readValue içeriyor: true\ntemizlik\ndış hata: FormatException\niç hata: FormatException\nstack readValue içeriyor: true\ntemizlik\ndış hata: StateError\nana akış devam\narka plan sahiplendi: FormatException\n', 'exercises/F06_M03/main.dart': '42\n', 'cozumler/F06_M03/main.dart': 'Puan: 42\nDeneme bitti\nGeçersiz sayı\nDeneme bitti\nReddedildi: RangeError\nDeneme bitti\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True, encoding='utf-8', timeout=20, env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
