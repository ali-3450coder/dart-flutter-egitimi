import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restoration_lab/main.dart';

void main() {
  testWidgets('route ve sayaç yeni nesnelerle geri yüklenir', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const RestorationApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('increment')));
    await tester.pumpAndSettle();
    final oldDelegate = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerDelegate;
    final oldState = tester.state<LessonCounterState>(
      find.byType(LessonCounter),
    );
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Ders 1'), findsOneWidget);
    expect(find.text('Tekrar: 1'), findsOneWidget);
    final newState = tester.state<LessonCounterState>(
      find.byType(LessonCounter),
    );
    expect(identical(oldState, newState), isFalse);
    expect(oldState.mounted, isFalse);
    final newDelegate = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerDelegate;
    expect(identical(oldDelegate, newDelegate), isFalse);
    expect(() => oldDelegate!.addListener(() {}), throwsFlutterError);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Restoration laboratuvarı'), findsOneWidget);
  });

  testWidgets('açık platform URL restore edilmiş route üzerine kazanır', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const RestorationApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('increment')));
    await tester.pumpAndSettle();
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/lesson/2';
    await tester.restartAndRestore();
    await tester.pumpAndSettle();
    expect(find.text('Ders 2'), findsOneWidget);
    expect(find.text('Tekrar: 0'), findsOneWidget);
    expect(find.text('Ders 1'), findsNothing);
  });
}
