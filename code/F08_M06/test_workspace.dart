import 'dart:io';

Directory createWorkspace(String prefix) {
  final parent = Directory.fromUri(Platform.script.resolve('.dart_tool/'));
  parent.createSync(recursive: true);
  return parent.createTempSync(prefix);
}

void deleteWorkspace(Directory temp) {
  final parent = Directory.fromUri(Platform.script.resolve('.dart_tool/'));
  final allowed = parent.resolveSymbolicLinksSync();
  final target = temp.resolveSymbolicLinksSync();
  if (!target.startsWith('$allowed${Platform.pathSeparator}') ||
      Directory(target).parent.path != allowed) {
    throw StateError('temp cleanup boundary');
  }
  // Yalnız doğrulanmış benzersiz test dizini; recursive delete linkleri izlemez.
  temp.deleteSync(recursive: true);
}
