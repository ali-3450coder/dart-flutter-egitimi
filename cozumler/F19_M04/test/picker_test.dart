import 'dart:async';

import 'package:desktop_lab/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ctrl+O bir kez seçiciyi açar', (tester) async {
    final selection = Completer<String?>();
    var calls = 0;
    await tester.pumpWidget(
      DesktopLab(
        pick: () {
          calls++;
          return selection.future;
        },
      ),
    );
    await tester.pump();
    Future<void> shortcut() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }

    await shortcut();
    await shortcut();
    expect(calls, 1);
    selection.complete('örnek.txt');
    await tester.pump();
    expect(find.text('Seçilen dosya: örnek.txt'), findsOneWidget);
  });

  testWidgets('Düğmeyle iptal ve platform hatası gösterilir', (tester) async {
    var cancel = true;
    await tester.pumpWidget(
      DesktopLab(
        pick: () async {
          if (cancel) return null;
          throw PlatformException(code: 'picker_failure');
        },
      ),
    );
    final button = find.text('Dosya seç (Ctrl+O)');
    await tester.tap(button);
    await tester.pump();
    expect(find.text('Seçim iptal edildi'), findsOneWidget);
    cancel = false;
    await tester.tap(button);
    await tester.pump();
    expect(find.text('Dosya seçici açılamadı'), findsOneWidget);
  });
}
