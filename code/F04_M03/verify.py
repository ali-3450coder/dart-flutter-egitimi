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


token_uri = (BASE / 'token.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M03/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{token_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  for (final input in ['', ' ', '  ', '\\t', '\\n', 'Çay', ' Çay ', 'Su']) {
    final trimmed = input.trim();
    Token? token;
    Label? label;
    try { token = Token.fromText(input); } on ArgumentError { }
    try { label = Label.fromText(input); } on ArgumentError { }
    if (trimmed.isEmpty) {
      if (token != null || label != null) throw StateError('empty accepted');
    } else if (token == null || label == null || token.text != trimmed || label.text != trimmed) {
      throw StateError('normalization');
    }
  }
  const first = Token('Çay');
  const second = Token('Çay');
  final third = Token('Çay');
  final fourth = Token('Çay');
  if (!identical(first, second) || identical(first, third) || identical(third, fourth) ||
      !identical(const Token.empty(), const Token.blank())) throw StateError('const identity');
  const tokens = [Token('Su'), Token('Su')];
  if (!identical(tokens[0], tokens[1])) throw StateError('constant context');
  final cache = <String, Token>{};
  final a = Token.cached('Çay', cache);
  final b = Token.cached('Çay', cache);
  final c = Token.cached('Su', cache);
  if (!identical(a, b) || identical(a, c) || cache.length != 2) throw StateError('cache keys');
  final separate = Token.cached('Çay', <String, Token>{});
  if (identical(a, separate)) throw StateError('cache ownership');
  cache.clear();
  if (identical(a, Token.cached('Çay', cache)) || a.text != 'Çay') throw StateError('cache clear');
  final injected = Token('başka');
  cache['Çay'] = injected;
  if (!identical(Token.cached('Çay', cache), injected)) throw StateError('public cache limit');
  print('8 girdi x 2 factory, const kimliği, yönlendirme, context, cache anahtarı/izolasyonu/temizleme ve dış yazım sınırı doğru');
}
''')
    for directory, expected in [('exercises', '7\ntrue\n'), ('cozumler', '3\ntrue\n')]:
        if run((ROOT / directory / 'F04_M03/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: factories, canonicalization and cache limits')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == '3\ntrue\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 3/true satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{token_uri}'; void main() {{ final input = 'x'; print(const Token(input)); }}", 'const_with_non_constant_argument'),
        ('class Box { int value; const Box(this.value); } void main() { print(Box(1)); }', 'const_constructor_with_non_final_field'),
        ('class Box { Box(); factory Box.bad() { return this; } } void main() { print(Box.bad()); }', 'invalid_reference_to_this'),
        ('class Box { factory Box.bad() { return null; } } void main() { print(Box.bad()); }', 'return_of_invalid_type'),
        ('class Box { Box(); Box.bad() : this() { print(1); } } void main() { print(Box.bad()); }', 'redirecting_constructor_with_body'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: five static and compilation rejections')
else:
    raise ValueError('Unknown check')
