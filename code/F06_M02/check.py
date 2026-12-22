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
expected = {'code/F06_M02/chain.dart': 'kayıt başladı\nkayıt bitti\nzincir tamamlandı\nSeviye: 42\nzincir tamamlandı\nGeçersiz sayı\n', 'code/F06_M02/branches.dart': 'kaynak hatası: FormatException\nkurtarıldı: yedek\naşağıda yakalandı: StateError\nsonuç: onarılmış\n', 'code/F06_M02/cleanup.dart': 'temizlik başladı\ndeğer: iş değeri\ntemizlik başladı\nhata: StateError\ntemizlik başladı\nhata: FormatException\ntemizlik başladı\nhata: FormatException\nsenkron temizlik hatası: FormatException\n', 'code/F06_M02/completer.dart': 'tamamlama istendi: true\nikinci tamamlama reddedildi\nalındı: İstanbul 😀\ntamamlama istendi: true\nikinci tamamlama reddedildi\nyanıt hatası: FormatException\nalındı: yedek yanıt\n', 'exercises/F06_M02/main.dart': 'Puan: 42\n', 'cozumler/F06_M02/main.dart': 'Puan: 42\nDeneme bitti\nPuan: 0\nDeneme bitti\nReddedildi: RangeError\nDeneme bitti\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True, encoding='utf-8', timeout=20, env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
