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

def run(path, args=(), out=None):
    result = subprocess.run([DART, str(path), *args], cwd=ROOT, env=ENV,
                            capture_output=True, text=True, encoding='utf-8', timeout=45)
    if result.returncode != 0:
        raise RuntimeError(result.stdout + result.stderr)
    if out is not None and result.stdout != out:
        raise RuntimeError(repr(result.stdout))
    return result

def fixture(code):
    with tempfile.TemporaryDirectory(dir=BASE, prefix='runner_') as directory:
        source = Path(directory) / 'main.dart'
        source.write_text("import 'dart:io';\n" +
                          f"import '{(BASE / 'lab.dart').as_uri()}';\n" +
                          f"import '{(BASE / 'boundary.dart').as_uri()}';\n" +
                          'void check(bool ok) { if (!ok) throw StateError("check failed"); }\n' + code,
                          encoding='utf-8')
        result = run(source)
        print(result.stdout, end='')

if sys.argv[1] == 'behavior':
    for name in ['report.txt', 'missing.txt', '../outside.txt', 'CON.txt', 'a.txt\n']:
        out = 'Kabul: true\n' if name == 'report.txt' else ('Ret: mevcut normal dosya değil\n' if name == 'missing.txt' else 'Ret: ad politikası\n')
        run(BASE / 'boundary.dart', [name], out)
    run(ROOT / 'exercises/F05_M04/main.dart', out='File var: false\nDirectory var: true\n')
    run(ROOT / 'cozumler/F05_M04/practice.dart', out='File var: true\nDirectory var: false\n')
    for name in ['draft.txt', 'final.txt', '../outside.txt', 'other.txt']:
        run(ROOT / 'cozumler/F05_M04/main.dart', [name],
            out='File: true\nÖğe: 1\n' if name in ['draft.txt', 'final.txt'] else 'Ret: izinli ad değil\n')
    fixture(r"""
void main() {
  final root = newLab();
  try {
    final file = File('${root.path}${Platform.pathSeparator}ok.txt');
    check(!file.existsSync());
    file.createSync(exclusive: true);
    check(existingDirectFile(root, 'ok.txt').existsSync());
    var duplicateRejected = false;
    try { file.createSync(exclusive: true); } on FileSystemException { duplicateRejected = true; }
    check(duplicateRejected);
    final nested = File('${root.path}${Platform.pathSeparator}nested${Platform.pathSeparator}new.txt');
    var parentRejected = false;
    try { nested.createSync(); } on FileSystemException { parentRejected = true; }
    check(parentRejected);
    nested.createSync(recursive: true, exclusive: true);
    check(nested.parent.existsSync());
    check(root.listSync(recursive: true, followLinks: false).length == 3);
    file.deleteSync();
    check(!file.existsSync());
  } finally { removeLab(root); }
  check(!root.existsSync());
  print('PASS: oluşturma/exclusive/üst dizin/listeleme/silme');
}
""")
    print('PASS: 11 CLI senaryosu ve filesystem davranış sürücüsü')
    if len(sys.argv) > 3 and sys.argv[2] == '--hedef':
        hedef = Path(sys.argv[3]) / 'main.dart'
        if not hedef.is_file():
            print('HEDEF: ' + str(hedef) + ' bulunamadi; once CALISMA_DUZENI ile kendi kopyani olustur')
        else:
            try:
                for name in ['draft.txt', 'final.txt', '../outside.txt', 'other.txt']:
                    run(hedef, [name],
                        out='File: true\nÖğe: 1\n' if name in ['draft.txt', 'final.txt'] else 'Ret: izinli ad değil\n')
                print('HEDEF PASS: kendi calismandaki main.dart izinli/izinsiz ad senaryolarinda dogru cikti uretti')
            except RuntimeError as exc:
                print('HEDEF RED: ' + str(exc))
else:
    fixture(r"""
void main() {
  final root = newLab();
  try {
    final sep = Platform.pathSeparator;
    final inside = Directory('${root.path}${sep}scope')..createSync();
    final outside = Directory('${root.path}${sep}scope-other')..createSync();
    final sentinel = File('${outside.path}${sep}secret.txt')..createSync();
    check(sentinel.path.startsWith(inside.path));
    check(!sentinel.path.startsWith('${inside.path}$sep'));
    final names = ['', '.', '..', '../secret.txt', r'..\secret.txt', '/absolute.txt',
      r'C:\secret.txt', r'C:secret.txt', r'\\server\share\secret.txt',
      'a/b.txt', r'a\b.txt', 'x.txt:stream', 'x.txt.', 'x.txt ', 'a.txt\n',
      'CON.txt', 'con.txt', 'PRN.txt', 'AUX.txt', 'NUL.txt', 'COM1.txt', 'LPT9.txt',
      'Türkçe.txt', '%2e%2e.txt', '..txt'];
    for (final name in names) {
      check(!acceptedName(name));
      var rejected = false;
      try { existingDirectFile(inside, name); } on ArgumentError { rejected = true; }
      check(rejected);
    }
    check(sentinel.existsSync());
    final directory = Directory('${inside.path}${sep}folder.txt')..createSync();
    var typeRejected = false;
    try { existingDirectFile(inside, 'folder.txt'); } on FileSystemException { typeRejected = true; }
    check(typeRejected && directory.existsSync());
    var cleanupRejected = false;
    try { removeLab(inside); } on StateError { cleanupRejected = true; }
    check(cleanupRejected && inside.existsSync());
    final link = Link('${inside.path}${sep}escape.txt');
    var linkCreated = false;
    try {
      link.createSync(sentinel.path);
      linkCreated = true;
    } on FileSystemException catch (e) {
      if (!Platform.isWindows || ![5, 1314].contains(e.osError?.errorCode)) rethrow;
      print('SYMLINK_UNAVAILABLE: Windows izin kodu ${e.osError?.errorCode}; canlı link savunması kanıtlanmadı');
    }
    if (linkCreated) {
      check(link.path.startsWith('${inside.path}$sep'));
      final canonical = link.resolveSymbolicLinksSync();
      check(File(canonical).parent.path == outside.resolveSymbolicLinksSync());
      var linkRejected = false;
      try { existingDirectFile(inside, 'escape.txt'); } on FileSystemException { linkRejected = true; }
      check(linkRejected && sentinel.existsSync());
      print('SYMLINK_VERIFIED: lexical içeride, canonical dışarıda; link reddedildi');
    }
    print('PASS: 25 ad saldırısı, prefix çakışması, yanlış tür ve cleanup hedefi');
  } finally { removeLab(root); }
}
""")
