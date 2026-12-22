import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_lab/identity_lab.dart';

void main() {
  for (final keyed in [false, true]) {
    testWidgets('kardeş sıralaması keyed=$keyed', (tester) async {
      await tester.pumpWidget(
        SiblingBoard(labels: const ['A', 'B'], keyed: keyed),
      );
      await tester.tap(find.text('A: 0'));
      await tester.pump();
      expect(find.text('A: 1'), findsOneWidget);
      await tester.pumpWidget(
        SiblingBoard(labels: const ['B', 'A'], keyed: keyed),
      );
      expect(find.text(keyed ? 'A: 1' : 'B: 1'), findsOneWidget);
      expect(find.text(keyed ? 'B: 0' : 'A: 0'), findsOneWidget);
    });
  }

  testWidgets('global kimlik taşınır ve kaldırılınca boşalır', (tester) async {
    final key = GlobalKey<IdentityTileState>();
    expect(key.currentState, isNull);
    expect(key.currentContext, isNull);
    await tester.pumpWidget(GlobalBoard(tileKey: key, right: false));
    final state = key.currentState!;
    final oldContext = key.currentContext!;
    await tester.tap(find.text('G: 0'));
    await tester.pump();
    await tester.pumpWidget(GlobalBoard(tileKey: key, right: true));
    expect(key.currentState, same(state));
    expect(key.currentContext, same(oldContext));
    expect(state.count, 1);
    expect(state.mounted, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(key.currentState, isNull);
    expect(key.currentContext, isNull);
    expect(state.mounted, isFalse);
    expect(oldContext.mounted, isFalse);
  });

  testWidgets('aynı GlobalKey iki konumda reddedilir ve onarılır', (
    tester,
  ) async {
    final key = GlobalKey<IdentityTileState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            IdentityTile(key: key, label: 'X'),
            IdentityTile(key: key, label: 'Y'),
          ],
        ),
      ),
    );
    final error = tester.takeException();
    expect(error, isFlutterError);
    expect(error.toString(), contains('GlobalKey'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(GlobalBoard(tileKey: key, right: false));
    expect(tester.takeException(), isNull);
    expect(find.text('G: 0'), findsOneWidget);
  });
}
