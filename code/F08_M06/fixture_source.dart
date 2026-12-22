import 'dart:io';

class FixtureSource {
  final Directory projectRoot;

  FixtureSource(this.projectRoot);

  Stream<List<int>> open(String input) {
    final base = projectRoot.absolute.uri;
    final root = base.resolve('fixtures/');
    // Windows'in drive-relative, root-relative ve ağ yolları kapsam dışıdır.
    final drivePath = RegExp(r'^[A-Za-z]:[\\/]').hasMatch(input);
    final remainder = drivePath ? input.substring(2) : input;
    if (Platform.isWindows &&
        (input.startsWith('/') ||
            input.startsWith(Platform.pathSeparator) ||
            remainder.contains(':'))) {
      throw const FileSystemException('fixture policy');
    }
    if (Platform.isWindows) {
      final device = RegExp(
        r'^(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³])(?:\.|$)',
        caseSensitive: false,
      );
      for (final part in input.split(RegExp(r'[\\/]'))) {
        if (part == '.' || part == '..') continue;
        if (part.endsWith('.') || part.endsWith(' ') || device.hasMatch(part)) {
          throw const FileSystemException('fixture policy');
        }
      }
    }
    final target = base.resolveUri(
      Uri.file(input, windows: Platform.isWindows),
    );
    final rootParts = root.pathSegments
        .where((part) => part.isNotEmpty)
        .toList();
    final targetParts = target.pathSegments
        .where((part) => part.isNotEmpty)
        .toList();
    if (target.scheme != 'file' ||
        target.host != root.host ||
        targetParts.length <= rootParts.length) {
      throw const FileSystemException('fixture policy');
    }
    for (var i = 0; i < rootParts.length; i++) {
      if (rootParts[i] != targetParts[i]) {
        throw const FileSystemException('fixture policy');
      }
    }
    final file = File.fromUri(target);
    _checkChain(projectRoot.absolute.path, file: false);
    _checkSuppliedComponents(input);
    _checkChain(file.path);
    return file.openRead();
  }

  void _checkSuppliedComponents(String input) {
    final parts = input.split(Platform.isWindows ? RegExp(r'[\\/]') : '/');
    var cursor = projectRoot.absolute;
    if (Platform.isWindows && RegExp(r'^[A-Za-z]:$').hasMatch(parts.first)) {
      cursor = Directory('${parts.removeAt(0)}/');
    } else if (!Platform.isWindows && input.startsWith('/')) {
      cursor = Directory('/');
    }
    for (final part in parts) {
      if (part.isEmpty || part == '.') continue;
      if (part == '..') {
        cursor = cursor.parent;
        continue;
      }
      cursor = Directory('${cursor.path}${Platform.pathSeparator}$part');
      if (FileSystemEntity.typeSync(cursor.path, followLinks: false) ==
          FileSystemEntityType.link) {
        throw const FileSystemException('fixture policy');
      }
    }
  }

  void _checkChain(String path, {bool file = true}) {
    final chain = <String>[path];
    var directory = Directory(path).parent;
    while (true) {
      chain.add(directory.path);
      final parent = directory.parent;
      if (parent.path == directory.path) break;
      directory = parent;
    }
    // Volume kökünden dosyaya: bir alt parçaya girmeden önce üstü doğrula.
    for (var i = chain.length - 1; i >= 0; i--) {
      final expected = i == 0 && file
          ? FileSystemEntityType.file
          : FileSystemEntityType.directory;
      if (FileSystemEntity.typeSync(chain[i], followLinks: false) != expected) {
        throw const FileSystemException('fixture policy');
      }
    }
  }
}
