import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renderer_lab/browser_info_stub.dart'
    if (dart.library.js_interop) 'package:renderer_lab/browser_info_web.dart';
import 'package:renderer_lab/main.dart';

void main() {
  test('flutter test VM ortaminda tarayici bayraklari kapali kalir', () {
    expect(kIsWeb, isFalse);
    expect(kIsWasm, isFalse);
    expect(readBrowserLanguage(), 'Tarayıcı yok');
  });

  testWidgets('kIsWeb ve kIsWasm false oldugunda yerel etiket gorunur', (
    tester,
  ) async {
    final target = kIsWasm
        ? 'Dart: Wasm'
        : kIsWeb
        ? 'Dart: JavaScript'
        : 'Dart: yerel';
    await tester.pumpWidget(
      RendererLab(target: target, language: readBrowserLanguage()),
    );
    expect(find.text('Dart: yerel'), findsOneWidget);
    expect(find.text('Tarayıcı dili: Tarayıcı yok'), findsOneWidget);
  });
}
