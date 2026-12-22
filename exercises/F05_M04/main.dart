import 'dart:io';

void main() {
  final base = Directory.fromUri(Platform.script.resolve('.'));
  final root = base.createTempSync('f05m04_');
  try {
    final path = '${root.path}${Platform.pathSeparator}notes.txt';
    // Öğrenci kopyasında burayı gerçek dosya oluşturacak şekilde düzelt.
    Directory(path).createSync();
    print('File var: ${File(path).existsSync()}');
    print('Directory var: ${Directory(path).existsSync()}');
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
