"""Öğrenci kopyasındaki native_demo'yu kendi geçici DLL'iyle çalıştırır."""
from pathlib import Path
import os
import sys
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


HERE = Path(__file__).resolve().parent
ROOT = next((p for p in HERE.parents if (p / 'code/F07_M07/native/buffer.c').is_file()), None)
if ROOT is None:
    raise SystemExit('Bu dizini eğitim deposunun içinde (ör. ogrenci/calisma/F07_M07) çalıştır.')
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
GCC = os.environ.get('GCC_BIN') or shutil.which('gcc') or 'gcc'
env = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}
mode = sys.argv[1] if len(sys.argv) == 2 else 'practice'
targets = {'practice': 'native_demo/main.dart', 'homework': 'homework.dart',
           'test': 'homework_contract.dart'}
if mode not in targets:
    raise SystemExit('Kullanım: python run_native.py practice|homework|test')
entry = HERE / targets[mode]
if not entry.is_file():
    raise SystemExit('Önce ders bölüm7: buffer.dart ve main.dart dosyalarını native_demo altına kopyala.')

temp_root = HERE / '.dart_tool'
temp_root.mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(prefix='student_ffi_', dir=temp_root) as folder:
    dll = str(Path(folder) / 'buffer.dll')
    subprocess.run([GCC, '-shared', '-O2', '-Wall', '-Wextra', '-Werror',
                    str(ROOT / 'code/F07_M07/native/buffer.c'), '-o', dll],
                   cwd=HERE, env=env, check=True, timeout=120)
    subprocess.run([DART, str(entry), dll],
                   cwd=HERE, env=env, check=True, timeout=120)
