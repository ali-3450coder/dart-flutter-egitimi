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


ticket_uri = (BASE / 'ticket.dart').as_uri()
state_uri = (BASE / 'state.dart').as_uri()
size_uri = (BASE / 'size.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M05/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{ticket_uri}';\nimport '{state_uri}';\nimport '{size_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  if (Ticket.created != 0) throw StateError('initial counter');
  var expected = 0;
  for (final number in [-1, 0, 1, 2, 8, 9, 10]) {
    final valid = number >= 1 && number <= 9;
    if (Ticket.accepts(number) != valid) throw StateError('static predicate');
    Ticket? ticket;
    try { ticket = Ticket(number); } on ArgumentError { }
    if ((ticket != null) != valid) throw StateError('constructor validity');
    if (valid) {
      expected++;
      if (ticket!.number != number) throw StateError('instance field');
    }
    if (Ticket.created != expected) throw StateError('counter on rejection');
  }
  final labels = ['Bekliyor', 'Çalışıyor', 'Bitti'];
  final names = ['queued', 'running', 'done'];
  if (TaskState.values.length != 3) throw StateError('state count');
  for (var i = 0; i < 3; i++) {
    final state = TaskState.values[i];
    if (state.index != i || state.name != names[i] || stateLabel(state) != labels[i]) {
      throw StateError('enum metadata and exhaustive mapping');
    }
  }
  for (final size in Size.values) {
    for (final price in [-1, 0, 1, 4]) {
      var rejected = false;
      var result = -1;
      try { result = size.cost(price); } on ArgumentError { rejected = true; }
      if (rejected != (price < 0) || (price >= 0 && result != size.units * price)) {
        throw StateError('enum method');
      }
    }
  }
  if (Size.small.units != 1 || Size.large.units != 3 ||
      Size.small.label != 'Küçük' || Size.large.label != 'Büyük' ||
      !identical(Size.small, Size.values[0])) throw StateError('enum constants');
  if (rank(Priority.normal) != 1 || rank(Priority.urgent) != 5) throw StateError('solution');
  print('7 numara, tüm enum metadata/değerleri, 8 fiyat sınırı ve ayrı çözüm doğru');
}
''')
    for directory, expected in [('exercises', 'normal:0\nurgent:0\n'),
                                ('cozumler', 'normal:1\nurgent:5\n')]:
        if run((ROOT / directory / 'F04_M05/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    # A fresh process starts with a fresh static counter.
    if run(f"import '{ticket_uri}'; void main() {{ print(Ticket.created); }}").stdout != '0\n':
        raise RuntimeError('Counter persistence claim')
    print('PASS: static ownership, enum metadata, enhanced enum and boundaries')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == 'normal:1\nurgent:5\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen normal:1/urgent:5 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{ticket_uri}'; void main() {{ print(Ticket(1).created); }}", 'instance_access_to_static_member'),
        ('class Box { int value = 1; static int read() => value; } void main() { print(Box.read()); }', 'instance_member_access_from_static'),
        (f"import '{state_uri}'; String f(TaskState x) => switch(x) {{ TaskState.queued => 'a', TaskState.running => 'b' }}; void main() {{ print(f(TaskState.done)); }}", 'non_exhaustive_switch_expression'),
        ("enum Bad { one; int value = 1; } void main() { print(Bad.one.value); }", 'non_final_field_in_enum'),
        (f"import '{size_uri}'; void main() {{ print(Size(2, 'Orta')); }}", 'invalid_reference_to_generative_enum_constructor'),
        (f"import '{size_uri}'; void main() {{ Size.small.units = 2; }}", 'assignment_to_final'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    print('PASS: six static, exhaustive-switch and enum rejections')
else:
    raise ValueError('Unknown check')
