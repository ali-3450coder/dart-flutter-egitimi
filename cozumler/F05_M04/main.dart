import 'dart:io';

bool accepted(String name) => name == 'draft.txt' || name == 'final.txt';

void main(List<String> args) {
  final base = Directory.fromUri(Platform.script.resolve('.'));
  final root = base.createTempSync('f05m04_');
  try {
    final name = args.isEmpty ? 'draft.txt' : args.first;
    if (!accepted(name)) {
      print('Ret: izinli ad değil');
      return;
    }
    final canonicalRoot = root.resolveSymbolicLinksSync();
    final file = File('$canonicalRoot${Platform.pathSeparator}$name');
    file.createSync(exclusive: true);
    final resolved = File(file.resolveSymbolicLinksSync());
    if (resolved.parent.path != canonicalRoot ||
        FileSystemEntity.typeSync(file.path, followLinks: false) !=
            FileSystemEntityType.file) {
      throw StateError('Normal doğrudan dosya bekleniyor');
    }
    print('File: ${file.existsSync()}');
    print('Öğe: ${root.listSync(followLinks: false).length}');
  } finally {
    final resolved = Directory(root.resolveSymbolicLinksSync());
    if (resolved.parent.path != base.resolveSymbolicLinksSync() ||
        !resolved.uri.pathSegments
            .where((p) => p.isNotEmpty)
            .last
            .startsWith('f05m04_') ||
        FileSystemEntity.typeSync(root.path, followLinks: false) !=
            FileSystemEntityType.directory) {
      throw StateError('Geçici hedef uyuşmuyor');
    }
    root.deleteSync(recursive: true);
  }
}
