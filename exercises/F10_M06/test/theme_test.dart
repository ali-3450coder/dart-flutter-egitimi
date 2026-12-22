import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:theme_lab/main.dart';

void main() {
  testWidgets('düğme aydınlık karanlık aydınlık geçer', (tester) async {
    await tester.pumpWidget(const ThemeApp());
    expect(find.text('Aydınlık'), findsOneWidget);
    await tester.tap(find.text('Temayı değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Karanlık'), findsOneWidget);
    final context = tester.element(find.byType(ThemePage));
    expect(Theme.of(context).brightness, Brightness.dark);
    await tester.tap(find.text('Temayı değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Aydınlık'), findsOneWidget);
  });

  testWidgets('bileşen en yakın temanın renk çiftini kullanır', (tester) async {
    await tester.pumpWidget(const ThemeApp());
    for (final label in ['Ortak tema', 'Yerel tema']) {
      final finder = find.byKey(ValueKey(label));
      final scheme = Theme.of(tester.element(finder)).colorScheme;
      expect(tester.widget<ColoredBox>(finder).color, scheme.primaryContainer);
      expect(
        tester.widget<Text>(find.text(label)).style!.color,
        scheme.onPrimaryContainer,
      );
    }
    final global = tester.widget<ColoredBox>(
      find.byKey(const ValueKey('Ortak tema')),
    );
    final local = tester.widget<ColoredBox>(
      find.byKey(const ValueKey('Yerel tema')),
    );
    expect(local.color, isNot(global.color));
  });
}
