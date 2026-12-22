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

def run(path, args=(), expected=0, out=None, contains=(), absent=()):
    result = subprocess.run([DART, str(path), *args], cwd=ROOT, env=ENV,
                            capture_output=True, text=True, encoding='utf-8', timeout=45)
    if result.returncode != expected:
        raise RuntimeError(f'{path} {args}: exit {result.returncode}: {result.stderr}')
    if out is not None and result.stdout != out:
        raise RuntimeError(f'stdout: {result.stdout!r}')
    for value in contains:
        if value not in result.stdout + result.stderr:
            raise RuntimeError(f'Missing {value!r}: {result.stdout} {result.stderr}')
    for value in absent:
        if value in result.stdout + result.stderr:
            raise RuntimeError(f'Unexpected {value!r}')
    return result

if sys.argv[1] == 'behavior':
    for mode, expected in {
        'ok': 'İş tamam\nSınırdan çıkılıyor\nAkış sürdü\n',
        'format': 'Biçim: Tam sayı bekleniyor\nKaynak izi: true\nSınırdan çıkılıyor\nAkış sürdü\n',
        'other': 'Diğer Exception ele alındı\nSınırdan çıkılıyor\nAkış sürdü\n',
    }.items():
        run(BASE / 'routing.dart', [mode], out=expected)
    for mode, middle in [('ok', 'Sonuç: 7'), ('error', 'Ana hata: Ana işlem hatası'),
                         ('cleanup', 'Temizlikte: Temizlik hatası'), ('both', 'Temizlikte: Temizlik hatası')]:
        run(BASE / 'finally_paths.dart', [mode],
            out=f'İş başladı\nTemizlik denendi\n{middle}\nDış akış sürdü\n')
    practice = ROOT / 'cozumler/F05_M02/practice.dart'
    for value, middle in [('0', 'Değer: 0'), ('12', 'Değer: 12'), ('x', 'Tam sayı gir')]:
        run(practice, [value], out=f'{middle}\nDeneme bitti\n')
    solution = ROOT / 'cozumler/F05_M02/main.dart'
    for value in [0, 2, 100]:
        run(solution, [str(value)], out=f'Servis denemesi bitti\nTutar: {value * 15}\nArayüz denemesi bitti\n')
    for value in ['x', '1.5']:
        run(solution, [value], out='Servis biçim hatasını gözledi\nServis denemesi bitti\nTam sayı gir\nKaynak total: true\nBiçim türü: FormatException\nArayüz denemesi bitti\n')
    run(ROOT / 'exercises/F05_M02/main.dart', ['0'], out='Değer: 0\nDeneme bitti\n')
    print('PASS: 16 davranış senaryosu')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                for value in [0, 2, 100]:
                    run(hedef, [str(value)], out=f'Servis denemesi bitti\nTutar: {value * 15}\nArayüz denemesi bitti\n')
                for value in ['x', '1.5']:
                    run(hedef, [value], out='Servis biçim hatasını gözledi\nServis denemesi bitti\nTam sayı gir\nKaynak total: true\nBiçim türü: FormatException\nArayüz denemesi bitti\n')
                print('HEDEF PASS: kendi calismandaki main.dart normal ve hata senaryolarinda dogru cikti uretti')
            except RuntimeError as exc:
                print('HEDEF RED: ' + str(exc))
else:
    for mode, booleans, message in [('bug', 'true\nString mi: false', 'Bad state: İç sözleşme bozuk'),
                                     ('legacy', 'false\nString mi: true', 'Eski API hatası')]:
        run(BASE / 'routing.dart', [mode], expected=255,
            out=f'Error mı: {booleans}\nSınırdan çıkılıyor\n', contains=[message], absent=['Akış sürdü'])
    original = run(BASE / 'trace.dart', contains=['Kaynak korunuyor: true', 'İlk çerçeve: #0      origin'])
    reset = run(BASE / 'trace.dart', ['reset'], contains=['Kaynak korunuyor: false', 'İlk çerçeve: #0      relay'])
    for result in [original, reset]:
        if result.stdout.index('İç temizlik') > result.stdout.index('Dış katman'):
            raise RuntimeError('Cleanup order')
    run(BASE / 'preserve.dart', out='İkincil hata kaydedildi: true\nKorunan: Asıl hata\nKaynak work: true\n')
    run(BASE / 'finally_paths.dart', ['both'], contains=['Temizlikte: Temizlik hatası'], absent=['Ana hata:'])
    run(ROOT / 'cozumler/F05_M02/main.dart', ['-1'], expected=255,
        out='Servis denemesi bitti\nArayüz denemesi bitti\n', contains=['Invalid argument (count)'], absent=['Tutar:'])
    run(ROOT / 'exercises/F05_M02/main.dart', ['x'], expected=255,
        out='', contains=['FormatException'], absent=['Deneme bitti'])
    with tempfile.TemporaryDirectory(dir=BASE) as folder:
        source = Path(folder) / 'main.dart'
        source.write_text('void main() { rethrow; }', encoding='utf-8')
        result = subprocess.run([DART, 'analyze', '--fatal-infos', str(source)], env=ENV,
                                capture_output=True, text=True, encoding='utf-8', timeout=45)
        if result.returncode != 3 or 'rethrow_outside_catch' not in result.stdout:
            raise RuntimeError(result.stdout + result.stderr)
        print(result.stdout)
        source.write_text("void main() { try { throw FormatException('x'); } on Exception { print('genel'); } on FormatException { print('ozel'); } }", encoding='utf-8')
        run(source, out='genel\n', absent=['ozel'])
    print('PASS: 9 hata/iz senaryosu ve rethrow statik reddi')
