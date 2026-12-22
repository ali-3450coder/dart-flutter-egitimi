import 'dart:io';

import 'test_workspace.dart';

void main() {
  final temp = createWorkspace('link_probe_');
  try {
    final file = File('${temp.path}/target.txt')
      ..writeAsStringSync('synthetic');
    final link = Link('${temp.path}/alias.txt');
    link.createSync(file.path);
    if (FileSystemEntity.typeSync(link.path, followLinks: false) !=
        FileSystemEntityType.link) {
      throw StateError('not a real symlink');
    }
    print('LINK: gerçek dosya symlink oluşturuldu');
  } finally {
    deleteWorkspace(temp);
  }
}
