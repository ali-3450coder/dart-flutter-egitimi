import 'dart:io';

import 'fixture_source.dart';
import 'test_workspace.dart';

void require(bool value, String label) {
  if (!value) throw StateError(label);
}

Future<void> denied(FixtureSource source, String path) async {
  try {
    await source.open(path).drain<void>();
    throw StateError('path accepted');
  } on FileSystemException {
    // Yalnız beklenen ürün IO reddi başarılıdır; genel catch yok.
  }
}

Future<void> main(List<String> args) async {
  final temp = createWorkspace('paths_');
  final previous = Directory.current;
  try {
    final product = Directory('${temp.path}/product')..createSync();
    final fixtures = Directory('${product.path}/fixtures')..createSync();
    Directory('${fixtures.path}/sub').createSync();
    final good = File('${fixtures.path}/good.jsonl')
      ..writeAsStringSync('synthetic');
    final outside = File('${temp.path}/outside.jsonl')
      ..writeAsStringSync('outside');
    final sibling = Directory('${product.path}/fixtures_evil')..createSync();
    File('${sibling.path}/good.jsonl').writeAsStringSync('outside');
    final source = FixtureSource(product);
    Directory.current = temp;
    for (final path in [
      'fixtures/good.jsonl',
      'fixtures/sub/../good.jsonl',
      good.path,
    ]) {
      final bytes = await source.open(path).expand((chunk) => chunk).toList();
      require(String.fromCharCodes(bytes) == 'synthetic', 'allowed path/cwd');
    }
    for (final path in [
      'fixtures',
      'fixtures/sub',
      'fixtures/missing',
      '../outside.jsonl',
      'fixtures/../../outside.jsonl',
      'fixtures_evil/good.jsonl',
      outside.path,
    ]) {
      await denied(source, path);
    }
    if (Platform.isWindows) {
      for (final path in [
        r'C:relative',
        r'\rootrelative',
        r'\\server\share',
        '${good.path}:stream',
        'fixtures/good.jsonl.',
        'fixtures/good.jsonl ',
        'fixtures/NUL',
        'fixtures/CON.txt',
        r'\\.\NUL',
      ]) {
        await denied(source, path);
      }
    }
    if (args.single == 'links') {
      // Gerçek link oluşturma başarısızsa test fail olur; skip veya N/A yok.
      final leaf = Link('${fixtures.path}/leaf.jsonl')..createSync(good.path);
      final nested = Link('${fixtures.path}/nested')
        ..createSync('${fixtures.path}/sub');
      final broken = Link('${fixtures.path}/broken')
        ..createSync('${temp.path}/missing');
      final escape = Link('${fixtures.path}/escape')..createSync(temp.path);
      for (final path in [
        leaf.path,
        '${nested.path}/../good.jsonl',
        broken.path,
        '${escape.path}/outside.jsonl',
      ]) {
        require(
          FileSystemEntity.typeSync(
                path == leaf.path
                    ? leaf.path
                    : path == broken.path
                    ? broken.path
                    : path.startsWith(nested.path)
                    ? nested.path
                    : escape.path,
                followLinks: false,
              ) ==
              FileSystemEntityType.link,
          'real link',
        );
        await denied(source, path);
      }
      final rootProduct = Directory('${temp.path}/root_link_product')
        ..createSync();
      Link('${rootProduct.path}/fixtures').createSync(fixtures.path);
      await denied(FixtureSource(rootProduct), 'fixtures/good.jsonl');
      final alias = Link('${temp.path}/product_alias')
        ..createSync(product.path);
      await denied(FixtureSource(Directory(alias.path)), 'fixtures/good.jsonl');
      print(
        'PATH-LINK: gerçek leaf/nested/broken/escape/root/ancestor link reddi',
      );
    } else {
      print(
        'PATH: relative/absolute/normalize/cwd; escape/sibling/directory/missing/Windows forms',
      );
    }
  } finally {
    Directory.current = previous;
    deleteWorkspace(temp);
  }
}
