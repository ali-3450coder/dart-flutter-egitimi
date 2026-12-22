from pathlib import Path
import subprocess
import sys
import os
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


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

root = Path(__file__).resolve().parent
sdk = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
if not (root / '.dart_tool' / 'package_config.json').exists():
    sys.exit('Once bagimliliklari coz: cd ' + str(root) + ' && dart pub get')
probe = root / 'bin' / '_probe.dart'

def run(args):
    return subprocess.run([sdk, *args], cwd=root, capture_output=True, text=True, encoding='utf-8')

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

cases = [
    ("import 'package:label_kit/src/label.dart';\nimport 'package:label_kit/src/other.dart';\nvoid main() { print(label('x')); }\n", 'ambiguous_import'),
    ("import 'package:label_kit/label_kit.dart' show localMark;\nvoid main() { print(label('x')); }\n", 'undefined_function'),
    ("import 'package:label_kit/src/other.dart' hide label;\nvoid main() { print(label('x')); }\n", 'undefined_function'),
    ("import 'package:label_kit/import_only.dart';\nvoid main() { print(label('x')); }\n", 'undefined_function'),
    ("import 'package:label_kit/label_kit.dart';\nvoid main() { print(internalLabel()); }\n", 'undefined_function'),
    ("import 'package:label_kit/src/label.dart';\nvoid main() { print(_mark); }\n", 'undefined_identifier'),
    ("import 'package:label_kit/bin/main.dart';\nvoid main() {}\n", 'uri_does_not_exist'),
]
try:
    mode = sys.argv[1]
    selected = cases[:4] if mode == 'behavior' else cases[4:]
    for source, diagnostic in selected:
        probe.write_text(source, encoding='utf-8')
        result = run(['analyze', '--fatal-infos', str(probe)])
        output = result.stdout + result.stderr
        require(result.returncode != 0 and diagnostic in output, output)
        result = run([str(probe)])
        require(result.returncode != 0 and 'Error:' in result.stderr, result.stdout + result.stderr)
        print('PASS: analiz ve derleme reddi ' + diagnostic)
    result = run(['bin/internal_probe.dart'])
    require(result.returncode == 0 and result.stdout == 'İç İ😀\n', result.stdout + result.stderr)
    print('PASS: src yolu mekanik gizlilik sağlamaz')
    result = run(['bin/main.dart'])
    require(result.returncode == 0 and result.stdout == 'Merhaba İ😀\nİ😀\nDiğer Öğrenci\nEk\nÖn İ😀\n', result.stdout + result.stderr)
    print('PASS: prefix show hide export ve aynı-library part')
finally:
    probe.unlink(missing_ok=True)
