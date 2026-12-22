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
expected = {'code/F06_M05/listen.dart': 'devam eden abonelik\nveri: 1\nhata: FormatException\nstack sağlandı: true\nveri: 2\nkaynak bırakıldı\ndone\nikinci dinleme reddedildi\nclose sonrası add reddedildi\nhatada iptal\nveri: 1\nkaynak bırakıldı\nhata: FormatException\nstack sağlandı: true\nikinci dinleme reddedildi\nclose sonrası add reddedildi\n', 'code/F06_M05/async_for.dart': 'toplam: 5\ndöngü: 10\ndöngü kaynağı bıraktı\ndöngü hatası yakalandı\nüretici kapanışı beklendi\n', 'code/F06_M05/broadcast.dart': 'ilk dinleyici geldi\ndinleyici kalmadı\nA: [1, 2]\nB: [2, 3, done]\n', 'exercises/F06_M05/main.dart': 'toplam: 5\n', 'cozumler/F06_M05/main.dart': 'kaynak bırakıldı\niptal: false; toplam: 5; hata: 1; done: true\nkaynak bırakıldı\niptal: true; toplam: 2; hata: 1; done: false\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True, encoding='utf-8', timeout=20, env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
