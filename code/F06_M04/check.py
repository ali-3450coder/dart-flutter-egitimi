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
expected = {'code/F06_M04/wait.dart': 'B tamamlandı\nA tamamlandı\n[A, B]\nikinci henüz bitmedi: false\ntemizle: geç kaynak\ngrup hatası: StateError\ngrup hatası: StateError\nikinci henüz bitmedi: true\ntemizle: geç kaynak\n', 'code/F06_M04/timeout.dart': 'bekleme sınırı doldu\nkaynak tamam mı: false\nasıl sonuç\nyedek başladı\nasıl iş sonradan tamamlandı\nyedek sonuç\ngeç asıl sonuç\n', 'code/F06_M04/retry.dart': 'yan etki: 50\ngeri çekilme: 10 ms\nsonuç: 50; toplam: 50\nkimlik çakışması: tekrar yok\nyan etki: 70\neski yanıt: 50; toplam: 70\ngeri çekilme: 10 ms\nbütçe bitti: 2 çağrı\ngeçersiz bütçe reddedildi\n', 'exercises/F06_M04/main.dart': 'A\n', 'cozumler/F06_M04/main.dart': '[A, B]\nyedek\ngeç sonuç\nSayı: 7; çağrı: 3; aralar: [10, 20]\n'}
for path, output in expected.items():
    for attempt in range(3):
        result = subprocess.run([dart, str(root / path)], capture_output=True, encoding='utf-8', timeout=20, env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, attempt, result.returncode, result.stdout, result.stderr))
    print(f'PASS: {path} (3 tekrar)')
