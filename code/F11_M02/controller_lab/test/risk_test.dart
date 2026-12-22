import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:controller_lab/main.dart';

class TrackedController extends TextEditingController {
  TrackedController({super.text});
  int disposals = 0;
  bool get hasActiveListeners => hasListeners;

  @override
  void dispose() {
    disposals++;
    super.dispose();
  }
}

void main() {
  testWidgets('borrowed kaynak değiştirme ve çıkışta abonelik temizliği', (
    tester,
  ) async {
    final first = TrackedController(text: 'A');
    final second = TrackedController(text: 'B');
    Widget host(TextEditingController controller) => MaterialApp(
      home: Scaffold(body: BorrowedEditor(controller: controller)),
    );
    await tester.pumpWidget(host(first));
    final stateBefore = tester.state(find.byType(BorrowedEditor));
    expect(first.hasActiveListeners, isTrue);
    await tester.pumpWidget(host(second));
    expect(tester.state(find.byType(BorrowedEditor)), same(stateBefore));
    expect(first.hasActiveListeners, isFalse);
    expect(second.hasActiveListeners, isTrue);
    first.text = 'Eski kaynak';
    await tester.pump();
    expect(find.text('Dinlenen metin: B'), findsOneWidget);
    second.value = const TextEditingValue(
      text: 'Yeni kaynak',
      selection: TextSelection.collapsed(offset: 3),
    );
    await tester.pump();
    expect(find.text('Dinlenen metin: Yeni kaynak'), findsOneWidget);
    expect(find.text('İmleç UTF-16 konumu: 3'), findsOneWidget);
    second.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    expect(find.text('İmleç UTF-16 konumu: 1'), findsOneWidget);
    expect(find.text('Kullanıcı değişimi: 0'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(first.hasActiveListeners, isFalse);
    expect(second.hasActiveListeners, isFalse);
    expect(first.disposals, 0);
    expect(second.disposals, 0);
    second.text = 'Çıkıştan sonra kullanılabilir';
    await tester.pump();
    expect(tester.takeException(), isNull);
    first.dispose();
    second.dispose();
    expect(first.disposals, 1);
    expect(second.disposals, 1);
  });

  testWidgets('sahip her iki controller kaynağını bırakır', (tester) async {
    await tester.pumpWidget(const ControllerApp());
    final first = tester.widget<TextField>(find.byType(TextField)).controller!;
    await tester.tap(find.byKey(const ValueKey('switch')));
    await tester.pumpAndSettle();
    final second = tester.widget<TextField>(find.byType(TextField)).controller!;
    expect(identical(first, second), isFalse);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    expect(() => first.addListener(() {}), throwsFlutterError);
    expect(() => second.addListener(() {}), throwsFlutterError);
  });

  testWidgets('taslak text ve selection için tek tutarlı value yayınlar', (
    tester,
  ) async {
    final controller = TextEditingController.fromValue(
      const TextEditingValue(
        text: 'Deneme',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 3),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BorrowedEditor(controller: controller)),
      ),
    );
    final values = <TextEditingValue>[];
    void collect() => values.add(controller.value);
    controller.addListener(collect);
    await tester.tap(find.byKey(const ValueKey('load')));
    await tester.pumpAndSettle();
    expect(values, hasLength(1));
    expect(values.single.text, 'Yeni taslak');
    expect(values.single.selection, const TextSelection.collapsed(offset: 11));
    expect(values.single.composing, TextRange.empty);
    expect(find.text('Kullanıcı değişimi: 0'), findsOneWidget);
    controller.removeListener(collect);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    debugPrint(
      'CONTROLLER RISK: ownership; swap; remove listener; atomic value; unmount',
    );
  });

  testWidgets(
    'tester semantic value programatik yükleme ve kaynak geçişini izler',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(const ControllerApp());
        final field = find.byType(EditableText);
        expect(tester.getSemantics(field).flagsCollection.isTextField, isTrue);
        expect(tester.getSemantics(field).value, 'Ankara');
        await tester.enterText(field, 'İstanbul');
        await tester.pumpAndSettle();
        expect(tester.getSemantics(field).value, 'İstanbul');
        await tester.tap(find.byKey(const ValueKey('load')));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(field).value, 'Yeni taslak');
        await tester.tap(find.byKey(const ValueKey('switch')));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(field).value, 'İzmir');
        await tester.tap(find.byKey(const ValueKey('switch')));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(field).value, 'Yeni taslak');
        await tester.pumpWidget(const SizedBox());
      } finally {
        semantics.dispose();
      }
    },
  );
}
