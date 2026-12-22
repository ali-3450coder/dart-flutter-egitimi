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


def run(source, expected=0, analysis=False, flags=()):
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        Path(directory, 'main.dart').write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', 'main.dart'] if analysis else [*flags, 'main.dart']
        result = subprocess.run([DART, *args], cwd=directory, env=ENV,
                                text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Unexpected exit')
        return result


point_uri = (BASE / 'point.dart').as_uri()
rectangle_uri = (BASE / 'rectangle.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M02/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    source = f"import '{point_uri}';\nimport '{rectangle_uri}';\nimport '{solution_uri}';\n" + '''
void main() {
  final origin = Point.origin();
  final named = Point.named(x: 4);
  if (origin.x != 0 || origin.y != 0 || named.x != 4 || named.y != 0) {
    throw StateError('point constructors');
  }
  var validRectangles = 0;
  var rejectedRectangles = 0;
  for (final width in [-1, 0, 1, 3]) {
    for (final height in [-1, 0, 1, 4]) {
      Rectangle? rectangle;
      try { rectangle = Rectangle(width, height); }
      on ArgumentError { rejectedRectangles++; }
      if (width > 0 && height > 0) {
        if (rectangle == null || rectangle.width != width ||
            rectangle.height != height || rectangle.area != width * height) {
          throw StateError('rectangle data');
        }
        validRectangles++;
      } else if (rectangle != null) { throw StateError('rectangle accepted invalid'); }
    }
  }
  if (validRectangles != 4 || rejectedRectangles != 12) throw StateError('rectangle counts');
  var rejectedItems = 0;
  for (final price in [-1, 0, 5]) {
    for (final quantity in [-1, 0, 1, 3]) {
      LineItem? item;
      try { item = LineItem(price, quantity); }
      on ArgumentError { rejectedItems++; }
      if (price >= 0 && quantity > 0) {
        if (item == null || item.unitPrice != price || item.quantity != quantity ||
            item.total != price * quantity) throw StateError('item data');
      } else if (item != null) { throw StateError('item accepted invalid'); }
    }
  }
  if (rejectedItems != 8) throw StateError('item counts');
  for (final quantity in [-1, 0, 1, 3]) {
    LineItem? item;
    try { item = LineItem.free(quantity); } on ArgumentError { }
    if (quantity > 0) {
      if (item == null || item.unitPrice != 0 || item.total != 0 ||
          item.quantity != quantity) throw StateError('free data');
    } else if (item != null) { throw StateError('free accepted invalid'); }
  }
  print('16 dikdörtgen, 12 normal ve 4 ücretsiz satır sınırı doğru');
}
'''
    run(source)
    run(source, flags=['--enable-asserts'])
    for directory, expected in [('exercises', '5 / 3 / 0\n0 / 2 / 0\n'),
                                ('cozumler', '5 / 3 / 15\n0 / 2 / 0\n')]:
        if run((ROOT / directory / 'F04_M02/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: constructor data and validation with asserts off/on')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == '5 / 3 / 15\n0 / 2 / 0\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen 5 / 3 / 15 ve 0 / 2 / 0 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        ('class Box { final int value; Box(int input) { value = input; } } void main() { print(Box(1)); }', 'assignment_to_final'),
        ('class Box { final int x; final int y; Box(this.x) : y = this.x; } void main() { print(Box(1)); }', 'invalid_reference_to_this'),
        (f"import '{point_uri}'; void main() {{ print(Point.named()); }}", 'missing_required_argument'),
        (f"import '{point_uri}'; void main() {{ print(Point()); }}", 'not_enough_positional_arguments'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    for flags, expected in [([], 0), (['--enable-asserts'], 255)]:
        result = subprocess.run([DART, *flags, str(BASE / 'assertion.dart'), '-1'],
                                cwd=ROOT, env=ENV, text=True, encoding='utf-8',
                                capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'assert flags={flags}, exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Assertion mode mismatch')
        if flags and 'AssertionError' not in result.stderr:
            raise RuntimeError('Missing AssertionError')
        if not flags and result.stdout != '-1\n':
            raise RuntimeError('Disabled assertion did not admit negative input')
    print('PASS: four static/compiler rejections and real assert on/off difference')
else:
    raise ValueError('Unknown check')
