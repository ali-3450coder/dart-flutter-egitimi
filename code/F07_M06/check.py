from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import sys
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


root = Path(__file__).resolve().parents[2]
package = root / 'code/F07_M06/portable_magnitude'
dart = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
node = shutil.which('node') or 'node'
env = dict(os.environ, CI='true', DART_SUPPRESS_ANALYTICS='true')


def run(args, cwd=package, expected=0):
    p = subprocess.run(args, cwd=cwd, env=env, capture_output=True,
                       encoding='utf-8', timeout=180)
    if p.returncode != expected:
        raise RuntimeError((args, expected, p.returncode, p.stdout, p.stderr))
    return p.stdout, p.stderr


def js(source, output):
    path = package / '.dart_tool' / output
    run([dart, 'compile', 'js', source, '-o', str(path)])
    script = 'globalThis.self=globalThis; require(' + json.dumps(str(path)) + ');'
    return run([node, '-e', script])[0]


mode = sys.argv[1]
if mode == 'execution':
    native = run([dart, 'example/main.dart'])[0]
    web = js('example/main.dart', 'example.js')
    if native != 'hedef: native; şema: 1\nmagnitude(-7): 7\n':
        raise RuntimeError(native)
    if web != 'hedef: js; şema: 1\nmagnitude(-7): 7\n':
        raise RuntimeError(web)
    print(native + web, end='')
elif mode == 'behavior':
    native = run([dart, 'test/contract.dart'])[0]
    web = js('test/contract.dart', 'contract.js')
    if native != 'sözleşme: native doğrulandı\n' or web != 'sözleşme: js doğrulandı\n':
        raise RuntimeError((native, web))
    print(native + web, end='')
    print(run([dart, str(root / 'code/F07_M06/check_solution.dart')])[0], end='')
elif mode == 'web_boundary':
    out, err = run([dart, 'compile', 'exe', str(root / 'code/F07_M06/web_only.dart'),
                    '-o', str(package / '.dart_tool/invalid.exe')], expected=254)
    if "Dart library 'dart:js_interop' is not available on this platform" not in out + err:
        raise RuntimeError((out, err))
    print("web-only native ret: exit254")
    print("Error: Dart library 'dart:js_interop' is not available on this platform.")
elif mode == 'api_break':
    with tempfile.TemporaryDirectory(prefix='f07_m06_api_') as folder:
        fixture = Path(folder)
        (fixture / 'api.dart').write_text(
            "String label(int value, {required String prefix}) => '$prefix=$value';\n",
            encoding='utf-8')
        (fixture / 'client.dart').write_text(
            "import 'api.dart';\nvoid main() { print(label(7)); }\n", encoding='utf-8')
        out, err = run([dart, 'analyze', '--fatal-infos', 'client.dart'], cwd=fixture, expected=3)
        if 'missing_required_argument' not in out + err:
            raise RuntimeError((out, err))
        print('kırıcı değişim: analyzer exit3')
        print(out, end='')
elif mode == 'generation':
    if run([dart, 'tool/generate.dart', '--check'])[0] != 'generated güncel\n':
        raise RuntimeError('kaynak üretimi eski')
    with tempfile.TemporaryDirectory(prefix='f07_m06_gen_') as folder:
        fixture = Path(folder)
        for relative in ['tool/generate.dart', 'tool/schema.json', 'lib/src/generated/schema.dart']:
            target = fixture / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(package / relative, target)
        run([dart, 'tool/generate.dart', '--check'], cwd=fixture)
        generated = fixture / 'lib/src/generated/schema.dart'
        before = generated.read_bytes()
        generated.write_text('const schemaVersion = 99;\n', encoding='utf-8')
        out, err = run([dart, 'tool/generate.dart', '--check'], cwd=fixture, expected=2)
        if 'generated drift' not in out + err:
            raise RuntimeError('drift reddi eksik')
        run([dart, 'tool/generate.dart'], cwd=fixture)
        if generated.read_bytes() != before:
            raise RuntimeError('üretim deterministik değil')
        run([dart, 'tool/generate.dart', '--check'], cwd=fixture)
    print('generation: temiz0, drift2, yeniden üretim0; byte eşitliği doğrulandı')
elif mode == 'docs':
    manifest = (package / 'pubspec.yaml').read_text(encoding='utf-8')
    for line in ['name: portable_magnitude', 'version: 1.0.0', 'publish_to: none',
                 "  sdk: '>=3.13.4 <4.0.0'"]:
        if line not in manifest:
            raise RuntimeError('manifest alanı: ' + line)
    for field in ['dependencies:', 'dev_dependencies:', 'dependency_overrides:']:
        if field in manifest:
            raise RuntimeError('bağımlılıksız fixture değişti')
    for name in ['README.md', 'CHANGELOG.md', 'LICENSE', '.pubignore', 'pubspec.lock']:
        if not (package / name).is_file():
            raise RuntimeError('eksik: ' + name)
    readme = (package / 'README.md').read_text(encoding='utf-8')
    excerpt = re.search(r'```dart\n(.*?)\n```', readme, re.S)
    if not excerpt or excerpt[1] != (package / 'example/main.dart').read_text(encoding='utf-8').rstrip():
        raise RuntimeError('README örneği kaynakla farklı')
    if '## 1.0.0' not in (package / 'CHANGELOG.md').read_text(encoding='utf-8'):
        raise RuntimeError('sürüm kaydı eksik')
    if 'MIT License' not in (package / 'LICENSE').read_text(encoding='utf-8'):
        raise RuntimeError('lisans eksik')
    print('yerel manifest/docs/README örnek eşleşmesi doğrulandı; registry/yayın kontrolü değil')
else:
    raise ValueError(mode)
