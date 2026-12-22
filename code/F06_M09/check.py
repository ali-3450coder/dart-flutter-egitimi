from pathlib import Path
import os
import subprocess
import tempfile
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
expected = {'code/F06_M09/race.dart': 'RED: Bad state: eski yanıt görünümü ezdi\nGREEN: yeni (20 deterministik tekrar)\n', 'code/F06_M09/pool.dart': 'drain: sonuç=[1]; hata=1; tepe=2; kuyruk=0; bırakıldı=true\ncancel: sonuç=[]; hata=1; tepe=2; kuyruk=0; bırakıldı=true\nkapasite yeniden kullanıldı: [7, 8]\nyeniden giriş reddedildi: tepe=1\nsıfır sınır reddedildi\n', 'code/F06_M09/pause.dart': 'üretildi: 3; teslim: 0\nson teslim: [1, 2, 3]; kapandı\n', 'exercises/F06_M09/main.dart': 'görünür: A\n', 'cozumler/F06_M09/main.dart': 'görünür: B\n'}
for attempt in range(3):
    for path, output in expected.items():
        result = subprocess.run([dart, str(root / path)], capture_output=True,
                                encoding='utf-8', timeout=30,
                                env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
        if result.returncode != 0 or result.stdout != output or result.stderr:
            raise RuntimeError((path, result.returncode, result.stdout, result.stderr))
# İlk askıyı kaldıran eski sürüm, aynı yeniden giriş invariant'ını bozmalı.
source = (root / 'code/F06_M09/pool.dart').read_text(encoding='utf-8')
needle = '    await Future<void>.value();\n'
if source.count(needle) != 1:
    raise RuntimeError('mutasyon hedefi tek değil')
mutant = source.replace(needle, '', 1).replace(
    'Future<void> main() async {', 'Future<void> checkMain() async {', 1)
mutant += """
Future<void> main() async {
  try {
    await checkMain();
    throw StateError('mutasyon yakalanmadı');
  } on StateError catch (error) {
    if (error.message != 'yeniden giriş kapasiteyi aştı') rethrow;
    print('RED_REENTRANCY: $error');
  }
}
"""
temporary_parent = root / 'code/F06_M09/.dart_tool'
temporary_parent.mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(prefix='f06_m09_', dir=temporary_parent) as folder:
    path = Path(folder) / 'mutant.dart'
    path.write_text(mutant, encoding='utf-8')
    result = subprocess.run([dart, str(path)], capture_output=True,
                            encoding='utf-8', timeout=30,
                            env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))
    if (result.returncode != 0 or result.stderr or
            'RED_REENTRANCY: Bad state: yeniden giriş kapasiteyi aştı\n' not in result.stdout):
        raise RuntimeError(('mutasyon', result.returncode, result.stdout, result.stderr))
print('PASS: race RED/GREEN, kapasite yeniden kullanım, hata, drain/cancel, pause (3 tekrar)')
