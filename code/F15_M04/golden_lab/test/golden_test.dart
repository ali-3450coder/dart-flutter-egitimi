import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_lab/status_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const mutation = bool.fromEnvironment('MUTATE');
  setUpAll(() async {
    if (!Platform.isWindows) throw StateError('baseline_requires_windows');
    if (mutation && autoUpdateGoldenFiles) {
      throw StateError('refuse_update_mutation');
    }
    final loader = FontLoader('GoldenRoboto');
    loader.addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    await loader.load();
  });

  testWidgets('golden: Windows Roboto DPR1 status kartı', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.noScaling),
          child: Center(
            child: RepaintBoundary(
              key: ValueKey('card'),
              child: StatusCard(
                color: mutation ? Color(0xff9a3412) : Color(0xff164e63),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Çay hazır'), findsOneWidget);
    expect(tester.getSize(find.byType(StatusCard)), const Size(320, 128));
    await expectLater(
      find.byKey(const ValueKey('card')),
      matchesGoldenFile('goldens/windows/status.png'),
    );
  });
}
