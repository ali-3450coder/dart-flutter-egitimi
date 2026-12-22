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

def run(path, args=(), expected=0, out=None, contains=()):
    result = subprocess.run([DART, str(path), *args], cwd=ROOT, env=ENV,
                            capture_output=True, text=True, encoding='utf-8', timeout=45)
    if result.returncode != expected:
        raise RuntimeError(f'{path} {args}: exit {result.returncode}: {result.stderr}')
    if out is not None and result.stdout != out:
        raise RuntimeError(f'stdout: {result.stdout!r}')
    for value in contains:
        if value not in result.stdout + result.stderr:
            raise RuntimeError(f'Missing {value!r}: {result.stdout} {result.stderr}')
    return result

if sys.argv[1] == 'behavior':
    for text, number, issue in [('', None, 'notInteger'), ('x', None, 'notInteger'),
                                ('1.5', None, 'notInteger'), ('Türkçe', None, 'notInteger'),
                                ('-1', -1, 'outOfRange'), ('0', 0, None),
                                ('50', 50, None), ('100', 100, None), ('101', 101, 'outOfRange')]:
        expected = f'Puan: {number}\n' if issue is None else f'Ret: {issue}\n'
        run(BASE / 'result.dart', [text], out=expected)
        run(BASE / 'adapter.dart', [text], out=expected)
        if issue is None:
            run(BASE / 'throwing.dart', [text], out=expected)
        else:
            message = 'Puan tam sayı olmalı' if issue == 'notInteger' else 'Puan 0 ile 100 arasında olmalı'
            value = 'null' if issue == 'notInteger' else str(number)
            run(BASE / 'throwing.dart', [text], out=f'ScoreException: {message}\nKod: {issue}, değer: {value}\n')
    for text, out in [('0', 'Değer: 0\n'), ('x', 'Ret: format\n')]:
        run(ROOT / 'cozumler/F05_M03/practice.dart', [text], out=out)
    for text, out in [('0', 'Adet: 0\n'), ('2', 'Adet: 2\n'), ('101', 'Adet: 101\n'),
                      ('-1', 'Ret: negative\n'), ('x', 'Ret: format\n'), ('1.5', 'Ret: format\n')]:
        run(ROOT / 'cozumler/F05_M03/main.dart', [text], out=out)
    with tempfile.TemporaryDirectory(dir=BASE) as folder:
        source = Path(folder) / 'main.dart'
        source.write_text(f"import '{(BASE / 'throwing.dart').as_uri()}';\nimport '{(BASE / 'result.dart').as_uri()}';\nimport '{(BASE / 'adapter.dart').as_uri()}';\n" + """
void check(bool ok) { if (!ok) throw StateError('payload or identity'); }
void main() {
  const failure = ScoreException(ScoreIssue.outOfRange, value: -7);
  final Result<int> result = capture<int>(() => throw failure);
  switch (result) {
    case Success<int>(): throw StateError('unexpected success');
    case Rejected<int>(failure: final e):
      check(identical(e, failure));
      check(e.reason == ScoreIssue.outOfRange && e.value == -7);
  }
  final Result<String> text = capture<String>(() => 'Dart');
  switch (text) {
    case Success<String>(value: final value): check(value == 'Dart');
    case Rejected<String>(): throw StateError('unexpected rejection');
  }
  print('payload and generic success verified');
}
""", encoding='utf-8')
        run(source, out='payload and generic success verified\n')
    print('PASS: 35 CLI senaryosu ve payload/kimlik/generic denetimi')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                for text, out in [('0', 'Adet: 0\n'), ('2', 'Adet: 2\n'), ('101', 'Adet: 101\n'),
                                  ('-1', 'Ret: negative\n'), ('x', 'Ret: format\n'), ('1.5', 'Ret: format\n')]:
                    run(hedef, [text], out=out)
                print('HEDEF PASS: kendi calismandaki main.dart altı sınır degeriyle dogru cikti uretti')
            except RuntimeError as exc:
                print('HEDEF RED: ' + str(exc))
else:
    run(BASE / 'adapter.dart', ['x', 'bug'], expected=255, out='Ret: notInteger\n',
        contains=['Bad state: Programlama hatası'])
    run(ROOT / 'exercises/F05_M03/main.dart', ['x'], out='Değer: 0\n')
    uri = (BASE / 'result.dart').as_uri()
    cases = [
        (f"import '{uri}'; String label(Result<int> r) => switch(r) {{ Success<int>() => 'ok' }}; void main() {{}}", 'non_exhaustive_switch_expression'),
        (f"import '{uri}'; void main() {{ Success<int>('x'); }}", 'argument_type_not_assignable'),
        (f"import '{uri}'; void main() {{ Success<int?>(null); }}", 'type_argument_not_matching_bounds'),
        (f"import '{uri}'; final class Foreign extends Result<int> {{}} void main() {{}}", 'invalid_use_of_type_outside_library'),
        (f"import '{uri}'; void main() {{ Result<int> r = Success<int>(1); print(r.value); }}", 'undefined_getter'),
    ]
    with tempfile.TemporaryDirectory(dir=BASE) as folder:
        source = Path(folder) / 'main.dart'
        for code, diagnostic in cases:
            source.write_text(code, encoding='utf-8')
            result = subprocess.run([DART, 'analyze', '--fatal-infos', str(source)], env=ENV,
                                    capture_output=True, text=True, encoding='utf-8', timeout=45)
            if result.returncode != 3 or diagnostic not in result.stdout:
                raise RuntimeError(result.stdout + result.stderr)
            print(result.stdout)
    print('PASS: beklenmeyen Error yayılımı, başlangıç kusuru ve 5 statik ret')
