from pathlib import Path
import json
import os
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


sys.stdout.reconfigure(encoding="utf-8", errors="replace")
sys.stderr.reconfigure(encoding="utf-8", errors="replace")

root = Path(__file__).resolve().parent
sdk = (os.environ.get('DART_BIN') or _which_dart() or 'dart')

def require(ok, detail):
    if not ok:
        raise RuntimeError(detail)

def invoke(cwd, args, env):
    return subprocess.run([sdk, *args], cwd=cwd, env=env, capture_output=True, text=True, encoding='utf-8', timeout=60)

with tempfile.TemporaryDirectory(prefix='solver_', dir=root) as temporary:
    lab = Path(temporary)
    app = lab / 'app'
    shutil.copytree(root, app, ignore=shutil.ignore_patterns('.dart_tool', 'solver_*', '__pycache__'))
    env = dict(os.environ, PUB_CACHE=str(lab / 'empty_cache'))
    manifest = app / 'pubspec.yaml'
    original = manifest.read_text(encoding='utf-8')
    result = invoke(app, ['pub', 'get', '--offline'], env)
    require(result.returncode == 0, result.stdout + result.stderr)
    lock = (app / 'pubspec.lock').read_bytes()
    config = json.loads((app / '.dart_tool/package_config.json').read_text(encoding='utf-8'))
    names = {item['name'] for item in config['packages']}
    require(names == {'dependency_lab', 'greeting', 'words', 'audit_helper'}, str(names))
    if sys.argv[1] == 'behavior':
        text = lock.decode('utf-8')
        for entry in ['dependency: "direct main"', 'dependency: "direct dev"', 'dependency: transitive']:
            require(entry in text, text)
        result = invoke(app, ['pub', 'get', '--offline', '--enforce-lockfile'], env)
        require(result.returncode == 0 and (app / 'pubspec.lock').read_bytes() == lock, result.stdout + result.stderr)
        print('PASS: direct main / direct dev / transitive; bağımlılığın dev paketi yok')
        print('PASS: ikinci get ve enforce-lockfile kilidi korudu')
        result = invoke(app, ['pub', 'upgrade', '--offline', '--dry-run'], env)
        require(result.returncode == 0 and (app / 'pubspec.lock').read_bytes() == lock, result.stdout + result.stderr)
        print('PASS: offline upgrade dry-run tek path adayını değiştirmedi')
        greeting = app / 'packages/greeting/pubspec.yaml'
        template = greeting.read_text(encoding='utf-8')
        for constraint, version, accepted in [('^1.2.0','1.2.0',True),('^1.2.0','1.9.0',True),('^1.2.0','2.0.0',False),('^0.2.3','0.2.3',True),('^0.2.3','0.2.9',True),('^0.2.3','0.3.0',False),('^0.0.3','0.0.4',True),('^0.0.3','0.1.0',False)]:
            manifest.write_text(original.replace('version: ^1.2.0', 'version: '+constraint), encoding='utf-8')
            greeting.write_text(template.replace('version: 1.2.0','version: '+version), encoding='utf-8')
            result = invoke(app, ['pub','get','--offline'], env)
            require((result.returncode == 0) == accepted, result.stdout + result.stderr)
            if not accepted:
                require('version solving failed' in result.stdout + result.stderr, result.stdout + result.stderr)
            print(f'PASS: {constraint} / {version} = {accepted}')
        if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
            hedef = Path(sys.argv[3])
            if not (hedef / 'pubspec.yaml').is_file():
                print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
            else:
                try:
                    r1 = invoke(hedef, ['pub', 'get', '--offline'], env)
                    require(r1.returncode == 0, r1.stdout + r1.stderr)
                    r2 = invoke(hedef, ['bin/main.dart'], env)
                    r3 = invoke(hedef, ['tool/audit.dart'], env)
                    if r2.stdout == 'Merhaba İ😀\n' and r3.stdout == 'Denetim: İ😀\n':
                        print('HEDEF PASS: kendi calismandaki pubspec/bin/tool dogru cikti uretti')
                    else:
                        print('HEDEF RED: beklenen Merhaba İ😀 / Denetim: İ😀 ciktilari, alinan: ' + r2.stdout + r3.stdout)
                except RuntimeError as e:
                    print('HEDEF RED: pub get/calistirma asamasinda reddedildi: ' + str(e))
    else:
        conflict = original.replace('dev_dependencies:', '  words:\n    path: packages/words\n    version: ^2.0.0\ndev_dependencies:')
        manifest.write_text(conflict, encoding='utf-8')
        result = invoke(app, ['pub', 'get', '--offline'], env)
        output = result.stdout + result.stderr
        require(result.returncode == 1 and 'version solving failed' in output, output)
        require((app / 'pubspec.lock').read_bytes() == lock, 'Başarısız get kilidi değiştirdi')
        print('PASS: uyumsuz words major gerçek solver reddi; lock korundu')
        manifest.write_text(original.replace('>=3.0.0 <4.0.0', '>=99.0.0 <100.0.0'), encoding='utf-8')
        result = invoke(app, ['pub','get','--offline'], env)
        require(result.returncode == 1 and 'SDK version' in result.stdout + result.stderr, result.stdout + result.stderr)
        print('PASS: kurulu SDK environment sınırına uymayınca ret')
        manifest.write_text(original.replace('dev_dependencies:', '  nonexistent_training_fixture_74291: 1.0.0\ndev_dependencies:'), encoding='utf-8')
        result = invoke(app, ['pub','get','--offline'], env)
        output = result.stdout + result.stderr
        require(result.returncode == 69 and 'cache' in output.lower(), output)
        print('PASS: boş cache hosted paketi offline sağlayamadı')
        manifest.write_text(original, encoding='utf-8')
        result = invoke(app, ['pub','get','--offline','--enforce-lockfile'], env)
        require(result.returncode == 0, result.stdout + result.stderr)
        (app / 'packages/words/lib/words.dart').write_text("const prefix = 'DEĞİŞTİ';\n", encoding='utf-8')
        result = invoke(app, ['bin/main.dart'], env)
        require(result.returncode == 0 and result.stdout == 'DEĞİŞTİ İ😀\n', result.stdout + result.stderr)
        require((app / 'pubspec.lock').read_bytes() == lock, 'Lock değişti')
        print('PASS: path kaynak değişti, lock aynı kaldı; kaynak bütünlüğü garantisi yok')
