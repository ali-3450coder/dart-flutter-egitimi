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
product = root/'code/F08_M06'
parent = product/'fixtures'/'.dart_tool'
parent.mkdir(exist_ok=True)
fixture = Path(__file__).with_name('acceptance.jsonl').read_bytes()
with tempfile.TemporaryDirectory(prefix='acceptance_', dir=parent) as work:
    temp = Path(work).resolve()
    assert temp.parent == parent.resolve(), 'cleanup boundary'
    file = temp/'acceptance.jsonl'
    file.write_bytes(fixture)
    for extra, expected in [([], b'{"accepted":4,"rejected":3,"matched":4,"levels":{"info":2,"warning":1,"error":1}}\n'),
            (['--level', 'warning'], b'{"accepted":4,"rejected":3,"matched":1,"levels":{"info":0,"warning":1,"error":0}}\n')]:
        result = subprocess.run([(os.environ.get('DART_BIN') or _which_dart() or 'dart'),
            str(product/'main.dart'), '--input', str(file), *extra],
            cwd=temp, capture_output=True, timeout=120,
            env={**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'})
        assert result.returncode == 1, (result.returncode, result.stdout, result.stderr)
        assert result.stdout == expected, result.stdout
        assert result.stderr == b'INVALID_RECORD line=3\nINVALID_RECORD line=6\nINVALID_RECORD line=7\n'
print('ACCEPTANCE: 7-line independent fixture; full/warning; exact channels; missing final LF')
