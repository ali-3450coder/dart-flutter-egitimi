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


vector = (BASE / 'vector.dart').as_uri()
tags = (BASE / 'tags.dart').as_uri()
solution = (ROOT / 'cozumler/F04_M10/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{vector}';\nimport '{tags}';\nimport '{solution}';\n" + """
void check(bool condition, String message) { if (!condition) throw StateError(message); }
void main() {
  final points = <Vector2>[];
  for (var x = -2; x <= 2; x++) {
    for (var y = -2; y <= 2; y++) { points.add(Vector2(x, y)); }
  }
  for (final a in points) {
    check(a == a, 'reflexivity');
    check(a != 'text' && a != null, 'other type');
    check(a + Vector2(0, 0) == a, 'zero');
    for (final b in points) {
      check((a == b) == (b == a), 'symmetry');
      check((a + b) - b == a, 'arithmetic');
      if (a == b) check(a.hashCode == b.hashCode, 'hash');
      for (final c in points) {
        if (a == b && b == c) check(a == c, 'transitivity');
      }
    }
    final copy = Vector2(a.x, a.y);
    final third = Vector2(a.x, a.y);
    check(a == copy && copy == third && a == third, 'three equal instances');
    final hash = a.hashCode;
    check(a == copy && a.hashCode == hash, 'stability');
    check({a, copy}.length == 1, 'set');
    check(<Vector2, int>{a: 7}[copy] == 7, 'map');
  }
  for (final values in <List<String>>[[], [''], [' '], ['Öykü', 'Dart'], ['a', 'a']]) {
    final input = List<String>.of(values);
    final a = Tags(input);
    final b = Tags(List<String>.of(values));
    final c = Tags(List<String>.of(values));
    check(a == a && a == b && b == a && b == c && a == c, 'list relation');
    check(a.hashCode == b.hashCode && {a, b}.length == 1, 'list hash/set');
    input.add('extra');
    check(a == b, 'defensive copy');
    check(<Tags, int>{a: 3}[b] == 3, 'list map');
  }
  check(Tags(['a', 'b']) != Tags(['b', 'a']), 'order');
  check(Object.hash(2, 3) == Object.hashAll([2, 3]), 'hash/hashAll');
  check(GridCell(-1, 0) == GridCell(-1, 0), 'solution');
}
""")
    for directory, expected in [('exercises', 'false\n2\n'), ('cozumler', 'true\n1\n')]:
        if run((ROOT / directory / 'F04_M10/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('starter/solution')
    print('PASS: equality laws, arithmetic, copy, ordered lists, Set/Map and solution')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                p = run(hedef.read_text(encoding='utf-8'))
                if p.stdout == 'true\n1\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen true/1 satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{vector}'; void main() {{ final v = Vector2(1,2); v.x = 3; }}", 'assignment_to_final'),
        ("class Bad { bool operator ==(String other) => true; } void main() {}", 'invalid_override'),
        ("class Bad { Bad operator +(Bad a, Bad b) => this; } void main() {}", 'wrong_number_of_parameters_for_operator'),
        ("class Bad { String get hashCode => 'x'; } void main() {}", 'invalid_override'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('compiler rejection absent')
    failure = run(f"import '{tags}'; void main() {{ Tags(['x']).values.add('y'); }}", 255)
    if 'Unsupported operation: Cannot add to an unmodifiable list' not in failure.stderr:
        raise RuntimeError('unmodifiable mutation not rejected')
    run(f"import '{tags}'; void main() {{ try {{ Tags(['x']).values.add('y'); }} on UnsupportedError {{ return; }} throw StateError('Expected UnsupportedError'); }}")
    run("""
class Collision {
  final int id;
  Collision(this.id);
  @override bool operator ==(Object other) => other is Collision && id == other.id;
  @override int get hashCode => 0;
}
class MutableKey {
  int id;
  MutableKey(this.id);
  @override bool operator ==(Object other) => other is MutableKey && id == other.id;
  @override int get hashCode => id;
}
class Box { int value; Box(this.value); }
void main() {
  final a = Collision(1), b = Collision(2);
  if (a == b || a.hashCode != b.hashCode || {a, b}.length != 2) throw StateError('collision');
  final key = MutableKey(1);
  final oldHash = key.hashCode;
  final set = {key};
  key.id = 2;
  if (key.hashCode == oldHash) throw StateError('key mutation not observed');
  // Bozulan kümede contains/remove sonucu hakkında varsayım kurma.
  final safe = MutableKey(3);
  final valid = {safe};
  if (!valid.remove(safe)) throw StateError('remove before mutation');
  safe.id = 4;
  valid.add(safe);
  if (!valid.contains(MutableKey(4))) throw StateError('reinsert');
  // set değişmiş anahtarı tutar; artık eşitlik/karma sözleşmesi ihlal edilmiştir.
  final box = Box(1);
  final outer = List<Box>.unmodifiable([box]);
  box.value = 2;
  if (outer.single.value != 2) throw StateError('shallow immutability');
}
""")
    print('PASS: four compiler rejections, unmodifiable failure, collisions and mutation boundary')
else:
    raise ValueError('Unknown check')
