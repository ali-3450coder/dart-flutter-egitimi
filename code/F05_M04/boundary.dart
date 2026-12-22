import 'dart:io';

import 'lab.dart';

bool acceptedName(String name) {
  final match = RegExp(r'[A-Za-z0-9_-]+\.txt').matchAsPrefix(name);
  if (match == null || match.end != name.length) {
    return false;
  }
  final stem = name.substring(0, name.length - 4).toUpperCase();
  return !RegExp(r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$').hasMatch(stem);
}

File existingDirectFile(Directory root, String name) {
  if (!acceptedName(name)) {
    throw ArgumentError.value(name, 'name', 'Tek güvenli .txt adı gerekli');
  }
  final canonicalRoot = root.resolveSymbolicLinksSync();
  final candidate = File('$canonicalRoot${Platform.pathSeparator}$name');
  final type = FileSystemEntity.typeSync(candidate.path, followLinks: false);
  if (type != FileSystemEntityType.file) {
    throw FileSystemException('Normal mevcut dosya gerekli', candidate.path);
  }
  final resolved = File(candidate.resolveSymbolicLinksSync());
  if (resolved.parent.path != canonicalRoot) {
    throw FileSystemException('Kök dışı çözülmüş yol', candidate.path);
  }
  return resolved;
}

void main(List<String> args) {
  final root = newLab();
  try {
    File('${root.path}${Platform.pathSeparator}report.txt').createSync();
    final name = args.isEmpty ? 'report.txt' : args.first;
    try {
      final file = existingDirectFile(root, name);
      print('Kabul: ${file.existsSync()}');
    } on ArgumentError {
      print('Ret: ad politikası');
    } on FileSystemException {
      print('Ret: mevcut normal dosya değil');
    }
  } finally {
    removeLab(root);
  }
}
