import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navigation_lab/main.dart';

void main() {
  testWidgets(
    'maybePop handled true kilitliyken popped demek değildir; kök bubble',
    (tester) async {
      await tester.pumpWidget(const NavigationApp());
      final rootContext = tester.element(find.byType(SelectionHome));
      expect(await Navigator.of(rootContext).maybePop<String>(), isFalse);
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile));
      await tester.pump();
      final context = tester.element(find.byType(ChoicePage));
      expect(await Navigator.of(context).maybePop<String>(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Önce kilidi aç'), findsOneWidget);
      expect(find.text('Renk seçimi'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('choose')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Renk seçimi'), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Seçim iptal edildi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'doğrudan programatik pop kullanıcı geri veto politikasını sorgulamaz',
    (tester) async {
      await tester.pumpWidget(const NavigationApp());
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile));
      await tester.pump();
      final context = tester.element(find.byType(ChoicePage));
      Navigator.of(context).pop<String>('Programatik sonuç');
      await tester.pumpAndSettle();
      expect(find.byType(ChoicePage), findsNothing);
      expect(find.text('Seçilen: Programatik sonuç'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending push tamamlanırken launcher unmounted; mounted guard korur',
    (tester) async {
      final showLauncher = ValueNotifier(true);
      addTearDown(showLauncher.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<bool>(
            valueListenable: showLauncher,
            builder: (context, show, child) => show
                ? const SelectionHome()
                : const Scaffold(body: Text('Başlatıcı kaldırıldı')),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pumpAndSettle();
      showLauncher.value = false;
      await tester.pump();
      expect(find.byType(SelectionHome, skipOffstage: false), findsNothing);
      await tester.tap(find.byKey(const ValueKey('choose')));
      await tester.pumpAndSettle();
      expect(find.text('Başlatıcı kaldırıldı'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Navigator üstündeki context kapsam dışıdır; dar ve geniş layout',
    (tester) async {
      late BuildContext aboveNavigator;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            aboveNavigator = context;
            return const NavigationApp();
          },
        ),
      );
      expect(() => Navigator.of(aboveNavigator), throwsFlutterError);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final width in [400.0, 1000.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('open')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('cancel')));
        await tester.pumpAndSettle();
        expect(find.text('Seçim iptal edildi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      debugPrint(
        'NAVIGATION RISK: veto; handled versus popped; root bubble; unmounted result; context scope; widths',
      );
    },
  );
}
