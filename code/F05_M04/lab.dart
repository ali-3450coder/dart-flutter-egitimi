import 'dart:io';

Directory newLab() {
  final base = Directory.fromUri(Platform.script.resolve('.'));
  return base.createTempSync('f05m04_');
}

void removeLab(Directory root) {
  final base = Directory.fromUri(Platform.script.resolve('.'));
  final canonicalBase = base.resolveSymbolicLinksSync();
  final canonicalRoot = root.resolveSymbolicLinksSync();
  final resolved = Directory(canonicalRoot);
  final name = resolved.uri.pathSegments.where((part) => part.isNotEmpty).last;
  final type = FileSystemEntity.typeSync(root.path, followLinks: false);
  if (type != FileSystemEntityType.directory ||
      resolved.parent.path != canonicalBase ||
      !name.startsWith('f05m04_')) {
    throw StateError('Temizlik hedefi onaylı geçici kök değil');
  }
  root.deleteSync(recursive: true);
}

void main() {
  final root = newLab();
  print('Geçici kök var: ${root.existsSync()}');
  removeLab(root);
  print('Kök silindi: ${!root.existsSync()}');
}
