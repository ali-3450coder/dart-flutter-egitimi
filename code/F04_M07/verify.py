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


inheritance_uri = (BASE / 'inheritance.dart').as_uri()
composition_uri = (BASE / 'composition.dart').as_uri()
missing_uri = (BASE / 'missing.dart').as_uri()
solution_uri = (ROOT / 'cozumler/F04_M07/main.dart').as_uri()
if sys.argv[1] == 'behavior':
    run(f"import '{inheritance_uri}';\nimport '{composition_uri}';\nimport '{solution_uri}';\n" + '''
class Parent {
  Parent(List<String> log) { log.add('parent'); }
}
class Child extends Parent {
  Child(List<String> log) : super(log) { log.add('child'); }
}
void main() {
  for (final title in ['', ' ', '\\t', 'Dart', ' Dart ']) {
    final valid = title.trim().isNotEmpty;
    for (var kind = 0; kind < 3; kind++) {
      Report? report;
      try {
        report = switch(kind) { 0 => Report(title), 1 => FramedReport(title, '*'), _ => PlainReport(title) };
      } on ArgumentError { }
      if ((report != null) != valid) throw StateError('inherited constructor validation');
      if (report != null) {
        if (report.title != title || report.render() != (kind == 1 ? '*$title*' : title)) {
          throw StateError('dispatch and super');
        }
      }
    }
  }
  final log = <String>[];
  Child(log);
  if (log.join(',') != 'parent,child') throw StateError('constructor body order');
  final body = Body('A');
  final Renderer first = BorderView(body, '*');
  final Renderer second = BorderView(body, '#');
  final Renderer separate = BorderView(Body('A'), '!');
  body.text = 'B';
  if (first.render() != '*B*' || second.render() != '#B#' || separate.render() != '!A!') {
    throw StateError('composition alias');
  }
  final Message message = MarkedMessage('Dart');
  if (message.render() != '[Dart]') throw StateError('solution override');
  print('5 başlık x 3 kurucu, dispatch/super, kurucu gövde sırası, ortak/ayrı bileşen ve çözüm doğru');
}
''')
    for directory, expected in [('exercises', 'Dart\n'), ('cozumler', '[Dart]\n')]:
        if run((ROOT / directory / 'F04_M07/main.dart').read_text(encoding='utf-8')).stdout != expected:
            raise RuntimeError('Starter/solution output mismatch')
    print('PASS: inheritance, super forwarding, dispatch and composition ownership')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                result = run(hedef.read_text(encoding='utf-8'))
                if result.stdout == '[Dart]\n':
                    print('HEDEF PASS: kendi calismandaki main.dart dogru cikti uretti')
                else:
                    print('HEDEF RED: beklenen [Dart] satiri, alinan cikti yukarida')
            except RuntimeError:
                print('HEDEF RED: main.dart analiz/derleme asamasinda reddedildi (yukarida)')
elif sys.argv[1] == 'risk':
    cases = [
        (f"import '{inheritance_uri}'; class Bad extends Report {{ Bad() {{ }} }} void main() {{ print(Bad()); }}", 'implicit_super_initializer_missing_arguments'),
        (f"import '{inheritance_uri}'; class Bad extends Report {{ Bad() : super('x'); @override int render() => 1; }} void main() {{ print(Bad()); }}", 'invalid_override'),
        (f"import '{inheritance_uri}'; void main() {{ Report('x').missing(); }}", 'undefined_method'),
        ("class Parent { Parent.named(); } class Child extends Parent { Child() : super.named(); } void main() { print(Child.named()); }", 'undefined_method'),
        (f"import '{inheritance_uri}'; class Bad extends Report {{ Bad(super.title); @override String render(int extra) => title; }} void main() {{ print(Bad('x')); }}", 'invalid_override'),
    ]
    for source, diagnostic in cases:
        result = run(source, 3, True)
        if diagnostic not in result.stdout:
            raise RuntimeError('Missing diagnostic ' + diagnostic)
        if not run(source, 254).stderr:
            raise RuntimeError('Missing compiler rejection')
    result = run('void main() { dynamic x = Object(); x.missing(7, tag: "x"); }', 255)
    if 'NoSuchMethodError' not in result.stderr:
        raise RuntimeError('Object default failure missing')
    result = run(f"import '{missing_uri}'; void main() {{ dynamic x = Observed(); x.missing(7, tag: 'x'); }}", 255)
    if result.stdout != 'true\ntrue\n1\n1\n' or 'NoSuchMethodError' not in result.stderr:
        raise RuntimeError('Invocation forwarding failure')
    run('''
void main() {
  final invocation = Invocation.method(#missing, [7], {#tag: 'x'});
  if (!invocation.isMethod || invocation.memberName != #missing ||
      invocation.positionalArguments.single != 7 || invocation.namedArguments[#tag] != 'x') {
    throw StateError('invocation metadata');
  }
}
''')
    print('PASS: five static rejections, default dynamic failure and Invocation metadata')
else:
    raise ValueError('Unknown check')
