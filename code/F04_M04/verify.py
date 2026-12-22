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


meter_uri = (BASE / 'meter.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M04/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{meter_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  for (final value in [-100, -1, 0, 1, 40, 99, 100, 101, 500]) {
    final valid = value >= 0 && value <= 100;
    Meter? created;
    try { created = Meter(value); } on ArgumentError { }
    if ((created != null) != valid) throw StateError('constructor boundary');
    final meter = Meter(40);
    var rejected = false;
    try { meter.level = value; } on ArgumentError { rejected = true; }
    if (rejected == valid || meter.level != (valid ? value : 40) ||
        meter.remaining != 100 - meter.level) throw StateError('setter boundary');
  }
  final meter = Meter(99);
  meter.level++;
  if (meter.level != 100) throw StateError('increment');
  var rejected = false;
  try { meter.level++; } on ArgumentError { rejected = true; }
  if (!rejected || meter.level != 100) throw StateError('failed increment preservation');
  for (final value in [-1, 0, 1, 9, 10, 11]) {
    final valid = value >= 0 && value <= 10;
    Volume? created;
    try { created = Volume(value); } on ArgumentError { }
    if ((created != null) != valid) throw StateError('volume constructor');
    final volume = Volume(3);
    rejected = false;
    try { volume.value = value; } on ArgumentError { rejected = true; }
    if (rejected == valid || volume.value != (valid ? value : 3) ||
        volume.isSilent != (volume.value == 0)) throw StateError('volume setter');
  }
  print('9 meter ve 6 volume girdisi: kurma/yazma/ret sonrası koruma ve hesaplanan getter doğru');
}
''')
    for directory in ['exercises', 'cozumler']:
        result = run((ROOT / directory / 'F04_M04/main.dart').read_text(encoding='utf-8'))
        if result.stdout != '10\ntrue\n':
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: constructor, setter, increment and state preservation')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == '10\ntrue\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 10/true satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{meter_uri}'; void main() {{ print(Meter(1)._level); }}", 'undefined_getter'),
        (f"import '{meter_uri}'; void main() {{ Meter(1)._level = 4; }}", 'undefined_setter'),
        (f"import '{meter_uri}'; void main() {{ Meter(1).remaining = 4; }}", 'assignment_to_final_no_setter'),
        (f"import '{meter_uri}'; void main() {{ print(Meter(1).level()); }}", 'invocation_of_non_function_expression'),
        (f"import '{meter_uri}'; void main() {{ Meter(1).level = 'a'; }}", 'invalid_assignment'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: five cross-library and accessor rejections')
else:
    raise ValueError('Unknown check')
