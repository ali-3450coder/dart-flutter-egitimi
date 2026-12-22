import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nested_lab/main.dart';

void main() {
  testWidgets(
    'root geri isteği handler ile child-first; sonra dış akış; root sınırı',
    (tester) async {
      final root = GlobalKey<NavigatorState>();
      await tester.pumpWidget(NestedApp(rootKey: root));
      await tester.tap(find.byKey(const ValueKey('open-flow')));
      await tester.pumpAndSettle();
      final flowState = tester.state(find.byType(StudyFlow));
      final child = Navigator.of(tester.element(find.byType(TopicPage)));
      await tester.tap(find.byKey(const ValueKey('open-leaf')));
      await tester.pumpAndSettle();
      expect(await root.currentState!.maybePop<void>(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('İç kök: Konular'), findsOneWidget);
      expect(tester.state(find.byType(StudyFlow)), same(flowState));
      expect(Navigator.of(tester.element(find.byType(TopicPage))), same(child));
      expect(await root.currentState!.maybePop<void>(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Ana alan'), findsOneWidget);
      expect(child.mounted, isFalse);
      expect(await root.currentState!.maybePop<void>(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'rootNavigator açıkça tüm akışı kapatır; stale callback ve remount',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final width in [400.0, 1000.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpWidget(const NestedApp());
        await tester.tap(find.byKey(const ValueKey('open-flow')));
        await tester.pumpAndSettle();
        final firstChild = Navigator.of(tester.element(find.byType(TopicPage)));
        await tester.tap(find.byKey(const ValueKey('open-leaf')));
        await tester.pumpAndSettle();
        final staleHandler = tester
            .widget<NavigatorPopHandler<void>>(
              find.byType(NavigatorPopHandler<void>),
            )
            .onPopWithResult!;
        final staleBack = tester
            .widget<FilledButton>(find.byKey(const ValueKey('child-back')))
            .onPressed!;
        final staleExit = tester
            .widget<TextButton>(find.byKey(const ValueKey('close-root')))
            .onPressed!;
        await tester.tap(find.byKey(const ValueKey('close-root')));
        await tester.pumpAndSettle();
        expect(find.text('Ana alan'), findsOneWidget);
        expect(firstChild.mounted, isFalse);
        staleHandler(null);
        staleBack();
        staleExit();
        await tester.pumpAndSettle();
        expect(find.text('Ana alan'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('open-flow')));
        await tester.pumpAndSettle();
        final secondChild = Navigator.of(
          tester.element(find.byType(TopicPage)),
        );
        expect(secondChild, isNot(same(firstChild)));
        expect(secondChild.canPop(), isFalse);
        expect(find.text('İç ayrıntı: Tek konu'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('flow-back')));
        await tester.pumpAndSettle();
        expect(find.text('Ana alan'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
      debugPrint(
        'NESTED RISK: child-first; root boundary; scope; explicit root exit; stale callback; remount; widths',
      );
    },
  );
}
