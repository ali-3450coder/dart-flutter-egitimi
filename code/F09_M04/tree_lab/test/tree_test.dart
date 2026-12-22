import 'package:asset_lab/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('yeni widget aynı Element ve RenderObject ile güncellenir', (
    tester,
  ) async {
    await tester.pumpWidget(const TreeApp(width: 80));
    final cardFinder = find.byType(SizeCard);
    final boxFinder = find.descendant(
      of: cardFinder,
      matching: find.byType(SizedBox),
    );
    final oldWidget = tester.widget<SizeCard>(cardFinder);
    final oldElement = tester.element(cardFinder);
    final boxElement = tester.element(boxFinder);
    final oldRender = tester.renderObject<RenderConstrainedBox>(boxFinder);
    expect(oldElement, isA<StatelessElement>());
    expect(boxElement, isA<RenderObjectElement>());
    expect(identical(oldElement.renderObject, oldRender), isTrue);
    expect(tester.getSize(boxFinder).width, 80);

    await tester.pumpWidget(const TreeApp(width: 140));
    final newWidget = tester.widget<SizeCard>(cardFinder);
    expect(identical(oldWidget, newWidget), isFalse);
    expect(identical(oldElement, tester.element(cardFinder)), isTrue);
    expect(identical(oldRender, tester.renderObject(boxFinder)), isTrue);
    expect(oldWidget.width, 80);
    expect(newWidget.width, 140);
    expect(tester.getSize(boxFinder).width, 140);
    expect(tester.takeException(), isNull);
  });

  testWidgets('farklı kök tipi eski Element konumunu kaldırır', (tester) async {
    await tester.pumpWidget(const TreeApp(width: 80));
    final oldElement = tester.element(find.byType(SizeCard));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(find.byType(SizeCard), findsNothing);
    expect(oldElement.mounted, isFalse);
    expect(tester.takeException(), isNull);
  });
}
