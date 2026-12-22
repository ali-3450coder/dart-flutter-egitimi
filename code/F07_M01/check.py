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


root = Path(__file__).resolve().parents[2]
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
build = root / 'code/F07_M01/.dart_tool'
build.mkdir(exist_ok=True)
env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')


def run(args, expected=0, output=None, contains=None):
    result = subprocess.run(args, cwd=root, capture_output=True,
                            encoding='utf-8', errors='strict', timeout=180, env=env)
    print('$ ' + ' '.join(map(str, args)), flush=True)
    print(result.stdout, end='', flush=True)
    print(result.stderr, end='', file=sys.stderr, flush=True)
    print(f'exit={result.returncode}', flush=True)
    if result.returncode != expected:
        raise RuntimeError('beklenmeyen exit')
    if output is not None and result.stdout != output:
        raise RuntimeError('çıktı uyuşmadı')
    if contains and contains not in result.stdout + result.stderr:
        raise RuntimeError('beklenen hata yok')
    return result


mode = sys.argv[1]
if mode == 'targets':
    source = 'code/F07_M01/main.dart'
    expected = 'toplam: 10\n'
    run([dart, 'run', source], output=expected)
    exe = build / 'main.exe'
    run([dart, 'compile', 'exe', source, '-o', str(exe)])
    run([str(exe)], output=expected)
    js = build / 'main.js'
    wasm = build / 'main.wasm'
    run([dart, 'compile', 'js', source, '-o', str(js)])
    run([dart, 'compile', 'wasm', source, '-o', str(wasm)])
    for item in [js, wasm, wasm.with_suffix('.mjs')]:
        if not item.is_file() or item.stat().st_size == 0:
            raise RuntimeError(f'ürün eksik: {item}')
    print('JIT/AOT çıktı eşit; JS/Wasm yalnız derlendi.')
elif mode == 'risk':
    run([dart, 'compile', 'js', 'code/F07_M01/native.dart',
         '-o', str(build / 'invalid.js')])
    run([shutil.which('node') or 'node', str(build / 'invalid.js')],
        expected=1, contains='Unsupported operation: Platform._operatingSystem')
    print('JS derlendi; platform çağrısı runtime hatası verdi.')
elif mode == 'behavior':
    run([dart, 'exercises/F07_M01/main.dart'], output='toplam: 6\n')
    run([dart, 'cozumler/F07_M01/main.dart'], output='boş: 0; karışık: 3\n')
else:
    raise ValueError(mode)
