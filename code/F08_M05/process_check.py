from pathlib import Path
import ctypes
import json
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


root = Path(__file__).resolve().parent
sdk = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
parent = root/'fixtures'/'.dart_tool'
parent.mkdir(exist_ok=True)
count = 0

def report(accepted, rejected=0, info=None, error=0):
    if info is None:
        info = accepted
    return (json.dumps({'accepted': accepted, 'rejected': rejected,
        'matched': info+error, 'levels': {'info': info, 'warning': 0, 'error': error}},
        separators=(',', ':'))+'\n').encode()

def run(args, code, output, error, cwd):
    global count
    result = subprocess.run([sdk, str(root/'main.dart'), *args], cwd=cwd, capture_output=True)
    assert (result.returncode, result.stdout, result.stderr) == (code, output, error), (
        result.returncode, result.stdout, result.stderr)
    count += 1
    return result.stdout

with tempfile.TemporaryDirectory(prefix='process_', dir=parent) as tmp:
    temp = Path(tmp).resolve()
    assert temp.parent == parent.resolve(), 'cleanup boundary'
    file = temp/'synthetic.jsonl'
    relative = str(file.relative_to(root))
    args = ['--input', relative]
    clean = b'{"level":"info","message":"ogrenci@example.test DEMO_TOKEN"}\n'
    file.write_bytes(clean)
    run(args, 0, report(1), b'', root)
    run(args, 0, report(1), b'', temp)  # cwd farklı; ürün kökü aynı.
    run(['--input', str(file)], 0, report(1), b'', temp)
    normalized = relative.replace('synthetic.jsonl', '../'+temp.name+'/synthetic.jsonl')
    run(['--input', normalized], 0, report(1), b'', temp)
    partial = clean+b'{}\n'+b'{"level":"error","message":"DEMO_ONLY"}\n'
    file.write_bytes(partial)
    first = run(args, 1, report(2, 1, info=1, error=1), b'INVALID_RECORD line=2\n', temp)
    assert first == run(args, 1, report(2, 1, info=1, error=1), b'INVALID_RECORD line=2\n', root)
    for path in ['fixtures', str(temp), 'fixtures/missing', '../outside.jsonl',
            'fixtures/../../outside.jsonl', 'fixtures_evil/a.jsonl']:
        run(['--input', path], 3, b'', b'IO\n', temp)
    run(['--input', '../SECRET', '--input', 'other'], 2, b'', b'USAGE\n', temp)
    file.write_bytes(b'{}\n'+bytes([255]))
    run(args, 3, b'', b'INVALID_RECORD line=1\nENCODING\n', temp)
    row = b'{"level":"info","message":"x"}'
    for length, code in [(4095, 0), (4096, 0), (4097, 3)]:
        file.write_bytes(row+b' '*(length-len(row)))
        run(args, code, report(1) if code == 0 else b'', b'' if code == 0 else b'LIMIT\n', temp)
    line = row+b' '*(255-len(row))+b'\n'
    whole = line*40960  # Tam 10 MiB, 40960 fiziksel satır.
    for delta in [-1, 0, 1]:
        file.write_bytes(whole[:-1] if delta == -1 else whole+(b' ' if delta == 1 else b''))
        run(args, 3 if delta == 1 else 0, b'' if delta == 1 else report(40960),
            b'LIMIT\n' if delta == 1 else b'', temp)
    for number in [99999, 100000, 100001]:
        file.write_bytes((row+b'\n')*number)
        run(args, 3 if number == 100001 else 0, b'' if number == 100001 else report(number),
            b'LIMIT\n' if number == 100001 else b'', temp)
    file.write_bytes(clean)
    if os.name != 'nt':
        raise RuntimeError('Bu gerçek sharing-denied deneyi Windows gerektirir')
    kernel = ctypes.WinDLL('kernel32', use_last_error=True)
    create = kernel.CreateFileW
    create.argtypes = [ctypes.c_wchar_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_void_p,
        ctypes.c_ulong, ctypes.c_ulong, ctypes.c_void_p]
    create.restype = ctypes.c_void_p
    close = kernel.CloseHandle
    close.argtypes = [ctypes.c_void_p]
    close.restype = ctypes.c_int
    handle = create(str(file), 0x80000000, 0, None, 3, 0x80, None)
    if handle == ctypes.c_void_p(-1).value:
        raise ctypes.WinError(ctypes.get_last_error())
    try:
        run(args, 3, b'', b'IO\n', temp)
    finally:
        if not close(handle):
            raise ctypes.WinError(ctypes.get_last_error())
    run(args, 0, report(1), b'', temp)  # Handle kapandıktan sonra aynı dosya erişilebilir.
assert count == 25, count
print('PROCESS: 25 süreç; cwd/path/privacy; byte/file/line eşikleri; sharing-denied IO; exit0/1/2/3')
