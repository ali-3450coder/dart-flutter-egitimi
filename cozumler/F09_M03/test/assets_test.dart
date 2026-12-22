import 'dart:convert';
import 'dart:io';

import 'package:asset_lab/catalog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('metin disk ve paket içinde aynı UTF-8 içeriktir', () async {
    final message = await readMessage();
    expect(message, 'Merhaba Öğrenci, kaynak pakette! 🧭\n');
    expect(message, await File(messageAsset).readAsString());
  });

  test('font ailesi ve byte kaynağı pakettedir', () async {
    final manifest = jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List<dynamic>;
    final family = manifest.cast<Map<String, dynamic>>().singleWhere(
      (entry) => entry['family'] == 'LessonRoboto',
    );
    final fonts = family['fonts'] as List<dynamic>;
    expect(fonts.single['asset'], 'assets/fonts/Roboto-Regular.ttf');
    expect(fonts.single['weight'], 400);
    final bundled = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
    final disk = await File('assets/fonts/Roboto-Regular.ttf').readAsBytes();
    expect(bundled.buffer.asUint8List(), orderedEquals(disk));
  });

  test('pakette bulunmayan kullanım yolu reddedilir', () async {
    await expectLater(
      rootBundle.loadString('assets/data/absent.txt'),
      throwsA(isA<FlutterError>()),
    );
  });
}
