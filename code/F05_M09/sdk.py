from pathlib import Path
import os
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


root = Path(__file__).resolve().parent
project = root.parents[1]
area = sys.argv[1]
if area not in {'code', 'exercises', 'cozumler'}:
    raise ValueError('İzinli M09 kökü seçilmeli')
temporary_root = root / '.dart_tool/process_tmp'
temporary_root.mkdir(parents=True, exist_ok=True)
env = dict(os.environ, PUB_CACHE=str(root / '.dart_tool/pub_cache'), CI='true', DART_SUPPRESS_ANALYTICS='true', TEMP=str(temporary_root), TMP=str(temporary_root), TMPDIR=str(temporary_root))
result = subprocess.run([(os.environ.get('DART_BIN') or _which_dart() or 'dart'), *sys.argv[2:]], cwd=project / area / 'F05_M09', env=env)
sys.exit(result.returncode)
