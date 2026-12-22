import 'dart:convert';
import 'dart:io';

import 'package:fieldlab_p2/main.dart';
import 'package:fieldlab_p2/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> awaitWidget(WidgetTester tester, Finder finder) async {
  final watch = Stopwatch()..start();
  while (finder.evaluate().isEmpty &&
      watch.elapsed < const Duration(seconds: 8)) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
    await tester.pump();
  }
  expect(finder, findsOneWidget);
}

void main() {
  testWidgets('Gerçek SQLite: dosya yaşam döngüsü ve çatışma seçimi', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync('fieldlab-product-');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    try {
      final db = File('${root.path}/fieldlab.sqlite');
      final backup = File('${root.path}/backup.json');
      final adapter = File('storage.py').absolute.path;
      final input = File('${root.path}/ölçüm.bin')
        ..writeAsBytesSync([0, 42, 255]);
      final output = File('${root.path}/yeniden.bin');
      final store = NotebookStore(db, adapter);
      Widget view() => MaterialApp(
        home: NotebookScreen(store: NotebookStore(db, adapter), backup: backup),
      );
      Finder field(String name) => find.byWidgetPredicate(
        (widget) => widget is TextField && widget.decoration?.labelText == name,
      );
      Future<void> press(String label, String status) async {
        final button = find.widgetWithText(ElevatedButton, label);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await awaitWidget(tester, find.text(status));
      }

      await tester.runAsync(() async {
        await tester.pumpWidget(view());
        await awaitWidget(tester, find.text('Defter açıldı.'));
        await tester.enterText(field('Kayıt başlığı'), 'Yerel ölçüm');
        await press('Kaydet', 'Kayıt eklendi.');
        await tester.tap(find.widgetWithText(ListTile, 'Yerel ölçüm'));
        await tester.pump();
        final path = field('Dosya yolu (kaynak veya yeni hedef)');
        await tester.enterText(path, input.path);
        await press('Kanıt dosyası ekle', 'Dosya eklendi.');
        expect(find.widgetWithText(ListTile, 'ölçüm.bin'), findsOneWidget);
        input.deleteSync();

        final metadata = await store.send('read');
        final link = (metadata['files'] as List).single as Map;
        expect(link['bytes'], 3);
        expect(link.containsKey('content'), isFalse);
        await press('Dışa aktar', 'Yedek yazıldı.');
        final exported = jsonDecode(await backup.readAsString()) as Map;
        expect(exported['version'], 3);
        expect(
          (exported['files'] as List).single['content'],
          base64Encode([0, 42, 255]),
        );
        await tester.tap(find.byTooltip('Kanıt dosyasını kaldır'));
        await awaitWidget(tester, find.text('Dosya kaldırıldı.'));
        expect(find.widgetWithText(ListTile, 'ölçüm.bin'), findsNothing);
        await press('Yedeği geri yükle', 'Yedek geri yüklendi.');
        expect(find.widgetWithText(ListTile, 'ölçüm.bin'), findsOneWidget);
        final before = await store.send('read');
        await expectLater(
          store.send('restore', {
            ...exported,
            'files': [
              {
                ...(exported['files'] as List).single as Map,
                'entryId': 'missing',
              },
            ],
          }),
          throwsFormatException,
        );
        expect(await store.send('read'), before);
        await expectLater(
          store.send('resolve', {
            'id': link['entryId'],
            'shown': 'Eski başlık',
            'chosen': 'Yanlış',
          }),
          throwsFormatException,
        );
        expect(await store.send('read'), before);
        await tester.enterText(path, output.path);
        await tester.tap(find.byTooltip('Dosyanın kopyasını kaydet'));
        await awaitWidget(tester, find.text('Dosya kaydedildi.'));
        expect(output.readAsBytesSync(), [0, 42, 255]);
        await tester.tap(find.byTooltip('Dosyanın kopyasını kaydet'));
        await awaitWidget(tester, find.text('İşlem reddedildi.'));
        expect(output.readAsBytesSync(), [0, 42, 255]);

        final conflict = find.widgetWithText(
          ElevatedButton,
          'Yerel çatışma deneyi',
        );
        await tester.ensureVisible(conflict);
        await tester.tap(conflict);
        await tester.pump();
        expect(find.text('Yerel: Yerel ölçüm'), findsOneWidget);
        expect(find.text('Uzak: Örnek uzak düzenleme'), findsOneWidget);
        await press('Örnek uzak sürümü uygula', 'Çatışma kararı kaydedildi.');
        expect(find.text('Yerel: Yerel ölçüm'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(view());
        await awaitWidget(tester, find.text('Defter açıldı.'));
        expect(
          find.widgetWithText(ListTile, 'Örnek uzak düzenleme'),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      });
      expect(tester.takeException(), isNull);
    } finally {
      root.deleteSync(recursive: true);
    }
  });
}
