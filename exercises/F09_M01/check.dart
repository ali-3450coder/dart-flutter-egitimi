import 'dart:io';

import 'main.dart';

void main() {
  const expected = {
    'layout-policy': 'framework',
    'rasterize-scene': 'engine',
    'connect-input': 'embedder',
    'camera': 'unknown',
    '': 'unknown',
  };
  final failed = <String>[];
  for (final entry in expected.entries) {
    if (ownerOf(entry.key) != entry.value) failed.add(entry.key);
  }
  if (failed.isEmpty) {
    print('GREEN: 3 katman; 2 belirsiz girdi');
  } else {
    print('RED: 3 katman; 2 belirsiz girdi');
    exitCode = 1;
  }
}
