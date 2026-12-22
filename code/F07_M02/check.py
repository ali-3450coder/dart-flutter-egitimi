from pathlib import Path
import os
import subprocess
import sys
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
expected = {'code/F07_M02/references.dart': 'asıl: [1, 2, 3]; alias: [1, 2, 3]; kopya: [1, 2]\ngeçici: null; asıl hâlâ: [1, 2, 3]\n', 'code/F07_M02/resources.dart': 'başarı: close tamam; kapalı erişim reddedildi\ngeçici dizin silindi\nhata sahiplenildi: iş başarısız\nhata: close tamam; kapalı erişim reddedildi\ngeçici dizin silindi\n', 'exercises/F07_M02/main.dart': 'iş hatası sahiplenildi\nbırakma sayısı: 0\n', 'cozumler/F07_M02/main.dart': 'bırakma sayısı: 1\niş hatası sahiplenildi\nbırakma sayısı: 1\n'}


def run(path):
    return subprocess.run([dart, str(path)], cwd=root, capture_output=True,
                          encoding='utf-8', timeout=60,
                          env=dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true'))


if sys.argv[1] == 'behavior':
    for attempt in range(3):
        for name, output in expected.items():
            result = run(root / name)
            if result.returncode != 0 or result.stdout != output or result.stderr:
                raise RuntimeError((name, result.returncode, result.stdout, result.stderr))
    print('4 program x 3 tekrar: tam çıktı ve exit0 doğrulandı.')
elif sys.argv[1] == 'risk':
    source = (root / 'cozumler/F07_M02/main.dart').read_text(encoding='utf-8')
    needle = '    await release();'
    if source.count(needle) != 1:
        raise RuntimeError('mutasyon hedefi tek değil')
    parent = root / 'code/F07_M02/.dart_tool'
    parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=parent) as directory:
        mutant = Path(directory) / 'main.dart'
        mutated = source.replace(needle, '', 1).replace(
            'Future<void> main() async {', 'Future<void> checkMain() async {', 1)
        mutated += """
Future<void> main() async {
  try {
    await checkMain();
    throw StateError('mutasyon yakalanmadı');
  } on StateError catch (error) {
    if (error.message != 'bırakma bir kez olmalı') rethrow;
    print('RED: bırakma bir kez olmalı');
  }
}
"""
        mutant.write_text(mutated, encoding='utf-8')
        result = run(mutant)
        if result.returncode != 0 or result.stdout != 'RED: bırakma bir kez olmalı\n' or result.stderr:
            raise RuntimeError((result.returncode, result.stdout, result.stderr))
        print('RED: bırakma kaldırılınca özgül StateError yakalandı; exit0.')
    result = run(root / 'cozumler/F07_M02/main.dart')
    if result.returncode != 0 or result.stdout != expected['cozumler/F07_M02/main.dart']:
        raise RuntimeError('GREEN başarısız')
    print('GREEN: asıl çözüm iki yolda birer kez bıraktı.')
else:
    raise ValueError(sys.argv[1])
