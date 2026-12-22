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

def run(path, value, expected, out=None, error=None, absent=None):
    result = subprocess.run([DART, str(path), value], cwd=ROOT, env=ENV,
                            capture_output=True, text=True, encoding='utf-8', timeout=45)
    if result.returncode != expected:
        raise RuntimeError(f'{path} {value!r}: exit {result.returncode}: {result.stderr}')
    if out is not None and result.stdout != out:
        raise RuntimeError(f'stdout: {result.stdout!r}')
    if error and error not in result.stderr:
        raise RuntimeError(result.stderr)
    if absent and absent in result.stdout:
        raise RuntimeError('False success output')
    return result

if sys.argv[1] == 'behavior':
    for value, number in [('0', 0), ('3', 3), ('-2', -2), (' 7 ', 7)]:
        run(BASE / 'count.dart', value, 0,
            f'Gönderim başladı\nAdet: {number}\nGönderim bitti\n')
    for value in [0, 1, 20]:
        run(BASE / 'contract.dart', str(value), 0, f'Toplam: {value * 10}\n')
    solution = ROOT / 'cozumler/F05_M01/main.dart'
    for value in [0, 1, 100]:
        run(solution, str(value), 0, f'Tutar: {value * 15}\nSipariş tamamlandı\n')
    print('PASS: 10 normal ve sınır senaryosu')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                for value in [0, 1, 100]:
                    run(hedef, str(value), 0, f'Tutar: {value * 15}\nSipariş tamamlandı\n')
                print('HEDEF PASS: kendi calismandaki main.dart uc sinir degeriyle dogru cikti uretti')
            except RuntimeError as exc:
                print('HEDEF RED: ' + str(exc))
else:
    for value in ['', 'x', '1.5', 'Türkçe']:
        result = run(BASE / 'count.dart', value, 255, 'Gönderim başladı\n',
                     'FormatException: Adet tam sayı olmalı', 'Gönderim bitti')
        frames = [result.stderr.index(name) for name in ['#0      readCount', '#1      submit', '#2      main']]
        if frames != sorted(frames):
            raise RuntimeError('Stack frame order')
    for value in ['-1', '-100']:
        run(BASE / 'contract.dart', value, 255, '', 'Invalid argument (count)', 'Toplam:')
    for value, error in [('x', 'FormatException'), ('-1', 'Invalid argument (count)')]:
        run(ROOT / 'cozumler/F05_M01/main.dart', value, 255, '', error, 'Sipariş tamamlandı')
    with tempfile.TemporaryDirectory(dir=BASE) as folder:
        invalid = Path(folder) / 'main.dart'
        invalid.write_text('void main() { throw null; }', encoding='utf-8')
        result = subprocess.run([DART, 'analyze', '--fatal-infos', str(invalid)],
                                env=ENV, capture_output=True, text=True, encoding='utf-8', timeout=45)
        if result.returncode != 3 or 'throw_of_invalid_type' not in result.stdout:
            raise RuntimeError(result.stdout + result.stderr)
        print(result.stdout)
    print('PASS: 8 hata senaryosu, stack sırası ve null statik reddi')
