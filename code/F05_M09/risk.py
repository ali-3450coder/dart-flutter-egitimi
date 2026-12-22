from pathlib import Path
import os
import shutil
import subprocess
import tempfile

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
temporary_root = root / '.dart_tool/process_tmp'
temporary_root.mkdir(parents=True, exist_ok=True)
env = dict(os.environ, PUB_CACHE=str(root / '.dart_tool/pub_cache'), CI='true', DART_SUPPRESS_ANALYTICS='true', TEMP=str(temporary_root), TMP=str(temporary_root), TMPDIR=str(temporary_root))

def invoke(cwd, args):
    return subprocess.run([sdk, *args], cwd=cwd, env=env, text=True, encoding='utf-8', capture_output=True, timeout=180)

def require(ok, output):
    if not ok:
        raise RuntimeError(output)

with tempfile.TemporaryDirectory(prefix='red_green_', dir=root / '.dart_tool') as temporary:
    lab = Path(temporary)
    for name in ['pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml']:
        shutil.copyfile(root / name, lab / name)
    for name in ['lib', 'test']:
        shutil.copytree(root / name, lab / name)
    result = invoke(lab, ['pub', 'get', '--offline', '--enforce-lockfile'])
    require(result.returncode == 0, result.stdout + result.stderr)
    probe = lab / 'probe.dart'
    probe.write_text('void main(){print(1);}', encoding='utf-8')
    result = invoke(lab, ['format', '--output=none', '--set-exit-if-changed', 'probe.dart'])
    require(result.returncode == 1, result.stdout + result.stderr)
    result = invoke(lab, ['format', 'probe.dart'])
    require(result.returncode == 0, result.stdout + result.stderr)
    result = invoke(lab, ['format', '--output=none', '--set-exit-if-changed', 'probe.dart'])
    require(result.returncode == 0, result.stdout + result.stderr)
    print('PASS: format red exit1 -> düzeltme -> green exit0')
    probe.write_text('void main() { var count = 1; print(count); }\n', encoding='utf-8')
    result = invoke(lab, ['analyze', '--fatal-infos', 'probe.dart'])
    require(result.returncode == 1 and 'prefer_final_locals' in result.stdout, result.stdout + result.stderr)
    probe.write_text('void main() { final count = 1; print(count); }\n', encoding='utf-8')
    result = invoke(lab, ['analyze', '--fatal-infos', 'probe.dart'])
    require(result.returncode == 0, result.stdout + result.stderr)
    print('PASS: lint prefer_final_locals red exit1 -> final green exit0')
    probe.write_text("void main() { int count = 'x'; print(count); }\n", encoding='utf-8')
    result = invoke(lab, ['analyze', '--fatal-infos', 'probe.dart'])
    require(result.returncode == 3 and 'invalid_assignment' in result.stdout, result.stdout + result.stderr)
    probe.unlink()
    print('PASS: analyzer invalid_assignment exit3; syntax biçimi tip hatasını çözmez')
    model = lab / 'lib/levels.dart'
    original = model.read_text(encoding='utf-8')
    model.write_text(original.replace('value > 100', 'value >= 100'), encoding='utf-8')
    result = invoke(lab, ['test', '--reporter=expanded', '--concurrency=1'])
    require(result.returncode == 1 and 'Some tests failed' in result.stdout + result.stderr, result.stdout + result.stderr)
    require(not list((lab / '.dart_tool').glob('level_test_*')), 'Test kökü sızdı')
    model.write_text(original, encoding='utf-8')
    result = invoke(lab, ['test', '--reporter=expanded', '--concurrency=1'])
    require(result.returncode == 0 and 'All tests passed' in result.stdout, result.stdout + result.stderr)
    require(not list((lab / '.dart_tool').glob('level_test_*')), 'Test kökü sızdı')
    print('PASS: gerçek üst sınır mutasyonu test red exit1 -> onarım green exit0')
    print('PASS: teardown sonrası geçici dosya kökleri yok')
