"""Yalnız bu modülün mevcut Windows x64 araçlarıyla yerel kanıt sürücüsü."""
from pathlib import Path
import subprocess
import sys
import os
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


ROOT = Path(__file__).resolve().parents[2]
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
GCC = os.environ.get('GCC_BIN') or shutil.which('gcc') or 'gcc'

def run(argv, expected=0):
    result = subprocess.run(argv, cwd=ROOT, capture_output=True, text=True,
                            encoding='utf-8', errors='replace', timeout=120,
                            env={**os.environ, 'CI':'true', 'DART_SUPPRESS_ANALYTICS':'true'})
    if result.returncode != expected:
        raise RuntimeError(f'{argv}: exit{result.returncode}\n{result.stdout}\n{result.stderr}')
    return result.stdout + result.stderr

mode = sys.argv[1]
TEMP_ROOT = ROOT / 'code/F07_M07/.dart_tool'
TEMP_ROOT.mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(prefix='f07_m07_', dir=TEMP_ROOT) as folder:
    dll = str(Path(folder) / 'buffer.dll')
    if mode in ('execution', 'behavior', 'lab', 'homework'):
        run([GCC, '-shared', '-O2', '-Wall', '-Wextra', '-Werror',
             str(ROOT / 'code/F07_M07/native/buffer.c'), '-o', dll])
    if mode == 'execution':
        print(run([DART, 'code/F07_M07/main.dart', dll]), end='')
    elif mode == 'behavior':
        print(run([DART, 'code/F07_M07/contract.dart', dll]), end='')
        print(run([DART, 'cozumler/F07_M07/contract.dart']), end='')
    elif mode == 'homework':
        print(run([DART, 'cozumler/F07_M07/homework.dart', dll]), end='')
        print(run([DART, 'cozumler/F07_M07/homework_contract.dart', dll]), end='')
        with tempfile.TemporaryDirectory(prefix='ffi_homework_', dir=TEMP_ROOT) as practice:
            target = Path(practice)
            for name in ('homework.dart', 'homework_contract.dart'):
                shutil.copy(ROOT / 'cozumler/F07_M07' / name, target / name)
            shutil.copy(ROOT / 'exercises/F07_M07/run_native.py', target / 'run_native.py')
            output = run([sys.executable, '-X', 'utf8', str(target / 'run_native.py'), 'test'])
            assert output == 'FFI ödevi: ters kopya, 1/4/16, guard, null ve iki yolda canlı0\n', output
            print('öğrenci test sürücüsü: referans uygulamayla doğrulandı')
    elif mode == 'lab':
        probe = Path(folder) / 'missing.dart'
        probe.write_text("import 'dart:ffi';\nimport 'dart:io';\nvoid main(List<String> a) { try { DynamicLibrary.open(a.single).lookup<NativeFunction<Int32 Function()>>('buffer_missing'); } on ArgumentError catch (error) { print(error); } }\n", encoding='utf-8')
        text = run([DART, str(probe), dll])
        assert 'Failed to lookup symbol' in text and 'buffer_missing' in text, text
        print('lookup: yakalanan ArgumentError; exit0; Failed to lookup symbol buffer_missing')
    elif mode == 'practice':
        with tempfile.TemporaryDirectory(prefix='ffi_practice_', dir=TEMP_ROOT) as practice:
            target = Path(practice)
            shutil.copy(ROOT / 'exercises/F07_M07/run_native.py', target / 'run_native.py')
            demo = target / 'native_demo'
            demo.mkdir()
            shutil.copy(ROOT / 'code/F07_M07/buffer.dart', demo / 'buffer.dart')
            main = (ROOT / 'code/F07_M07/main.dart').read_text(encoding='utf-8')
            (demo / 'main.dart').write_text(main.replace('read(4)', 'read(6)'), encoding='utf-8')
            text = run([sys.executable, '-X', 'utf8', str(target / 'run_native.py')])
            assert text == 'byte kopyası: [1, 2, 3, 4, 5, 6]\ncanlı native blok: 0\n', text
            print(text, end='')
    elif mode == 'web':

        text = run([DART, 'compile', 'js', 'code/F07_M07/main.dart', '-o', str(Path(folder) / 'main.js')], 1)
        assert "Dart library 'dart:ffi' is not available on this platform" in text, text
        print("web: exit1; Dart library 'dart:ffi' is not available on this platform")
    else:
        raise ValueError(mode)
