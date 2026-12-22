import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nested_lab/main.dart';

void main() {
  testWidgets(
    'nearest iç geri yalnız leaf kapatır, child ve root kökleri ayrı kalır',
    (tester) async {
      final root = GlobalKey<NavigatorState>();
      await tester.pumpWidget(NestedApp(rootKey: root));
      expect(await root.currentState!.maybePop<void>(), isFalse);
      await tester.tap(find.byKey(const ValueKey('open-flow')));
      await tester.pumpAndSettle();
      final topicContext = tester.element(find.byType(TopicPage));
      final child = Navigator.of(topicContext);
      expect(child, isNot(same(root.currentState)));
      expect(
        Navigator.of(topicContext, rootNavigator: true),
        same(root.currentState),
      );
      expect(await child.maybePop<void>(), isFalse);
      expect(find.text('Çalışma akışı / dış kabuk'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-leaf')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('child-back')));
      await tester.pumpAndSettle();
      expect(find.text('İç kök: Konular'), findsOneWidget);
      expect(find.text('İç ayrıntı: Tek konu'), findsNothing);
      expect(find.byType(StudyFlow), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('flow-back')));
      await tester.pumpAndSettle();
      expect(find.text('Ana alan'), findsOneWidget);
      expect(await root.currentState!.maybePop<void>(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
