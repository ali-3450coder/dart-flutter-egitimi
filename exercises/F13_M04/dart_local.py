import os
from pathlib import Path
import subprocess
import sys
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


# Yalnız bu süreç ve çocuklarında proje-yerel cache seçilir.
root = Path(__file__).resolve().parent
os.environ['PUB_CACHE'] = str(root / '.pub-cache')
os.environ['CI'] = 'true'
os.environ['DART_SUPPRESS_ANALYTICS'] = 'true'
result = subprocess.call([(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *sys.argv[1:]], cwd=root)
if result != 0:
    print(f'DART_RAW_EXIT: {result}', file=sys.stderr)
# Windows negatif native çıkışını taşınabilir başarısızlık koduna eşle.
sys.exit(0 if result == 0 else 1)
