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


def run(files, expected=0, analysis=False, diagnostic=None):
    with tempfile.TemporaryDirectory(dir=BASE) as directory:
        for name, source in files.items():
            Path(directory, name).write_text(source, encoding='utf-8')
        args = ['analyze', '--fatal-infos', '.'] if analysis else ['main.dart']
        result = subprocess.run([DART, *args], cwd=directory, env=ENV,
                                text=True, encoding='utf-8', capture_output=True, timeout=45)
        print(result.stdout, end='')
        print(result.stderr, end='')
        print(f'exit={result.returncode}')
        if result.returncode != expected:
            raise RuntimeError('Unexpected exit')
        if diagnostic and diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        return result


model = (BASE / 'model.dart').as_uri()
if sys.argv[1] == 'behavior':
    source = f"import '{model}';\n" + """
base class Child extends Engine {}
final class Grandchild extends Child {}
class CustomLabel implements Label { String text() => 'custom'; }
void main() {
  if (Grandchild().run() != 'motor' || LocalEngine().run() != 'yerel motor') throw StateError('base');
  if (LocalLabel().text() != 'etiket' || LocalFixed().text() != 'sabit') throw StateError('part');
  if (CustomLabel().text() != 'custom') throw StateError('interface');
  if (describe(Success()) != 'başarılı' || describe(Failure()) != 'başarısız') throw StateError('sealed');
}
"""
    run({'main.dart': source}, analysis=True)
    run({'main.dart': source})
    combinations = """
abstract base class A {}
abstract final class B {}
abstract interface class C {}
abstract mixin class D {}
base mixin M {}
base mixin class N {}
abstract base mixin class P {}
final class Use extends A with M, N, P {}
void main() { Use(); }
"""
    run({'main.dart': combinations}, analysis=True)
    run({'main.dart': combinations})
    local_permissions = """
part 'members.dart';
final class A {}
sealed class S {}
base class B {}
sealed class Branch extends B {}
final class Leaf extends Branch {}
String f(S value) => switch(value) { LocalS() => 'local' };
void main() {
  LocalA(); LocalB(); Leaf();
  if (f(LocalS()) != 'local') throw StateError('part sealed');
}
"""
    members = "part of 'main.dart'; final class LocalA implements A {} final class LocalB implements B {} final class LocalS implements S {}"
    run({'main.dart': local_permissions, 'members.dart': members}, analysis=True)
    run({'main.dart': local_permissions, 'members.dart': members})
    indirect = {'model.dart': 'sealed class S {} class Open extends S {}',
                'main.dart': "import 'model.dart'; class Child extends Open {} String f(S value) => switch(value) { Open() => 'open' }; void main() { if (f(Child()) != 'open') throw StateError('indirect sealed'); }"}
    run(indirect, analysis=True)
    run(indirect)
    for directory, expected in [('exercises', 'bekliyor\nbekliyor\n'), ('cozumler', 'dolu\nboş\n')]:
        result = run({'main.dart': (ROOT / directory / 'F04_M09/main.dart').read_text(encoding='utf-8')})
        if result.stdout != expected:
            raise RuntimeError('starter/solution')
    print('PASS: library permissions, indirect base, combinations and sealed branches')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run({'main.dart': hedef.read_text(encoding='utf-8')})
                if result.stdout == 'dolu\nboş\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen dolu/boş satirlari, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    external = [
        ('final class Bad implements Engine { String run() => "x"; }', 'invalid_use_of_type_outside_library'),
        ('class Bad extends Label {}', 'invalid_use_of_type_outside_library'),
        ('final class Bad extends FixedLabel {}', 'invalid_use_of_type_outside_library'),
        ('final class Bad implements FixedLabel { String text() => "x"; }', 'invalid_use_of_type_outside_library'),
        ('class Bad extends Outcome {}', 'invalid_use_of_type_outside_library'),
        ('class Bad implements Outcome {}', 'invalid_use_of_type_outside_library'),
        ('class Bad extends Engine {}', 'subtype_of_base_or_final_is_not_base_final_or_sealed'),
        ('base class Child extends Engine {} class Bad extends Child {}', 'subtype_of_base_or_final_is_not_base_final_or_sealed'),
        ('void create() { Outcome(); }', 'instantiate_abstract_class'),
        ('void create() { Printer(); }', 'instantiate_abstract_class'),
    ]
    cases = [({'main.dart': f"import '{model}'; {body} void main() {{}}"}, diagnostic) for body, diagnostic in external]
    local = [
        ('base class A {} class B extends A {}', 'subtype_of_base_or_final_is_not_base_final_or_sealed'),
        ('sealed class A {} class B extends A {} class C extends A {} String f(A a) => switch(a) { B() => "b" };', 'non_exhaustive_switch_expression'),
        ('abstract sealed class A {}', 'abstract_sealed_class'),
        ('base final class A {}', 'expected_token'),
        ('interface mixin class A {}', 'interface_mixin_class'),
    ]
    cases += [({'main.dart': body + ' void main() {}'}, diagnostic) for body, diagnostic in local]
    cases.append(({'model.dart': 'base class A {} base class B extends A {}',
                   'main.dart': "import 'model.dart'; final class C implements B {} void main() {}"}, 'invalid_use_of_type_outside_library'))
    for files, diagnostic in cases:
        run(files, 3, True, diagnostic)
        result = run(files, 254)
        if not result.stderr:
            raise RuntimeError('compiler rejection absent')
    print('PASS: sixteen analyzer and compiler rejections')
else:
    raise ValueError('Unknown check')
