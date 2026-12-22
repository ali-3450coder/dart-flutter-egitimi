import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_lab/main.dart';

void main() {
  test('saf validator sınırları: null boş whitespace biçim ve düzeltme', () {
    expect(validateName(null), 'Adınızı yazın.');
    expect(validateName(''), 'Adınızı yazın.');
    expect(validateName(' \t\n'), 'Adınızı yazın.');
    expect(validateName(' Çağrı '), isNull);
    expect(validateAccessCode(null), 'Kayıt kodunu yazın.');
    expect(validateAccessCode('  '), 'Kayıt kodunu yazın.');
    for (final value in [
      'lab-204',
      'LAB-20',
      'LAB-2045',
      'X LAB-204',
      'LAB-20A',
    ]) {
      expect(validateAccessCode(value), isNotNull);
    }
    expect(validateAccessCode(' LAB-204 '), isNull);
    expect(validateAccessCode('LAB-000'), isNull);
    expect(validateAccessCode('LAB-999'), isNull);
    expect(validateAccessCode('LAB-204'), validateAccessCode('LAB-204'));
  });

  testWidgets(
    'whitespace hatası ve dar büyütülmüş yazıda erişilebilir düzeltme',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 700);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(body: RegistrationForm()),
        ),
      );
      final name = find.byKey(const ValueKey('name'));
      final code = find.byKey(const ValueKey('code'));
      final submit = find.byKey(const ValueKey('submit'));
      final formBefore = tester.state(find.byType(Form));
      await tester.enterText(name, '   ');
      await tester.enterText(code, '  ');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Adınızı yazın.'), findsOneWidget);
      expect(find.text('Kayıt kodunu yazın.'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: name, matching: find.byType(TextField)),
            )
            .focusNode!
            .hasFocus,
        isTrue,
      );
      await tester.enterText(name, ' Ece ');
      await tester.enterText(code, ' LAB-708 ');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Yerel kabul: Ece / LAB-708'), findsOneWidget);
      expect(tester.state(find.byType(Form)), same(formBefore));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'hata ve alan etiketi semantiğe taşınır; owned kaynaklar temizlenir',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(const FormApp());
        final fields = tester
            .widgetList<TextField>(find.byType(TextField))
            .toList();
        final nameController = fields.first.controller!;
        final codeController = fields.last.controller!;
        final nameFocus = fields.first.focusNode!;
        final codeFocus = fields.last.focusNode!;
        await tester.tap(find.byKey(const ValueKey('submit')));
        await tester.pumpAndSettle();
        final editable = find.byType(EditableText).first;
        final node = tester.getSemantics(editable);
        expect(node.flagsCollection.isTextField, isTrue);
        expect(node.label, contains('Adınız'));
        expect(find.bySemanticsLabel('Adınızı yazın.'), findsWidgets);
        expect(find.bySemanticsLabel('Kayıt kodunu yazın.'), findsWidgets);
        final status = tester.getSemantics(
          find.text('Alanları düzeltin; ilk hatalı alan odakta.'),
        );
        expect(status.flagsCollection.isLiveRegion, isTrue);
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull);
        expect(() => nameController.addListener(() {}), throwsFlutterError);
        expect(() => codeController.addListener(() {}), throwsFlutterError);
        expect(() => nameFocus.addListener(() {}), throwsFlutterError);
        expect(() => codeFocus.addListener(() {}), throwsFlutterError);
        debugPrint(
          'FORM RISK: blank; whitespace; format; repair; focus; semantics; disposal',
        );
      } finally {
        semantics.dispose();
      }
    },
  );
}
