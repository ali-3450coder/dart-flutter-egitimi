from pathlib import Path
import os
import subprocess
import sys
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


BASE = Path(__file__).resolve().parent
ROOT = BASE.parents[1]
DART = (os.environ.get('DART_BIN') or _which_dart() or 'dart')
ENV = {**os.environ, 'CI': 'true', 'DART_SUPPRESS_ANALYTICS': 'true'}


def run(source, expected=0, analysis=False):
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        Path(directory, 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', 'main.dart'] if analysis else ['main.dart']
        result = subprocess.run([DART, *args], cwd=directory, env=ENV,
                                text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Unexpected exit')
        return result


selection = (BASE / 'selection.dart').as_uri()
first = (BASE / 'first.dart').as_uri()
second = (BASE / 'second.dart').as_uri()
ids = (BASE / 'ids.dart').as_uri()
solution = (ROOT / 'cozumler/F04_M11/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{selection}';\nimport '{first}';\nimport '{second}' as alt;\nimport '{ids}';\nimport '{solution}';\n" + """
void check(bool condition, String label) { if (!condition) throw StateError(label); }
Port reinterpret(Object raw) => raw as Port;
void main() {
  check(fromObject('Dart') == 'nesne' && fromString('Dart') == 'metin:Dart', 'static selection');
  check(Member().badge() == 'instance' && MemberBadge(Member()).badge() == 'extension', 'instance priority');
  for (final text in ['', ' ', 'Öykü', ' Dart ']) {
    check(StringMark(text).mark() == 'A:$text' && alt.StringMark(text).mark() == 'B:$text', 'explicit');
    check(text.label() == '[${text.trim()}]', 'solution');
  }
  for (final value in [1, 443, 65535]) {
    final port = Port(value);
    Object erased = port;
    check(erased is int && identical(erased, value), 'erasure');
    check(port.value == value, 'valid port');
    check(reinterpret(value).value == value, 'cast');
  }
  check(reinterpret(-1).value == -1, 'validation bypass');
  int open = OpenId(7);
  check(open == 7 && OpenId(7).isOdd && UserId(7).label == 'kullanıcı:7', 'implements');
  check(ItemId(7).label == 'ürün:7', 'solution type');
}
""")
    for directory, expected in [('exercises', ' Dart \n7\n'), ('cozumler', '[Dart]\nürün:7\n')]:
        if run((ROOT / directory / 'F04_M11/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('starter/solution')
    print('PASS: static resolution, explicit choice, erasure, representation and solution')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == '[Dart]\nürün:7\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [Dart]/ürün:7 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{first}'; import '{second}' as alt; void main() {{ print('x'.mark()); }}", 'ambiguous_extension_member_access'),
        (f"import '{ids}'; void main() {{ print(UserId(7).isOdd); }}", 'undefined_getter'),
        (f"import '{ids}'; void main() {{ int n = UserId(7); print(n); }}", 'invalid_assignment'),
        (f"import '{ids}'; void main() {{ UserId n = 7; print(n.value); }}", 'invalid_assignment'),
        (f"import '{ids}'; void main() {{ print(Port._(1)); }}", 'new_with_undefined_constructor'),
        ("extension type Bad(int value) implements String {} void main() {}", 'extension_type_implements_not_supertype'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('compiler rejection absent')
    failure = run(f"import '{first}'; void main() {{ dynamic value = 'x'; value.mark(); }}", 255)
    if 'NoSuchMethodError' not in failure.stderr:
        raise RuntimeError('dynamic extension was dispatched')
    failure = run(f"import '{ids}'; void main() {{ dynamic value = Port(443); print(value.label); }}", 255)
    if 'NoSuchMethodError' not in failure.stderr:
        raise RuntimeError('extension type runtime interface leaked')
    for value in [0, -1, 65536]:
        failure = run(f"import '{ids}'; void main() {{ Port({value}); }}", 255)
        if 'RangeError' not in failure.stderr:
            raise RuntimeError('invalid port accepted')
    run(f"import '{ids}'; void main() {{ try {{ Port(0); }} on RangeError {{ return; }} throw StateError('Expected RangeError'); }}")
    run(f"import '{ids}'; Port reinterpret(Object raw) => raw as Port; void main() {{ if (reinterpret(-1).value != -1) throw StateError('cast bypass absent'); }}")
    print('PASS: six compiler rejections, dynamic failure, validation and cast bypass')
else:
    raise ValueError('Unknown check')
