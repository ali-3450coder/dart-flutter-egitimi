import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sliver_lab/main.dart';

void main() {
  const archive = MaterialApp(home: ArchivePage());

  testWidgets('items_are_built_as_needed', (tester) async {
    await tester.pumpWidget(archive);
    expect(find.text('Kayıt 1'), findsOneWidget);
    expect(find.text('Kayıt 80', skipOffstage: false), findsNothing);
  });

  testWidgets('header_stays_visible_during_list_scroll', (tester) async {
    await tester.pumpWidget(archive);
    final title = find.text('Kayıt arşivi');
    expect(title.hitTestable(), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('archive_scroll')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kayıt 1').hitTestable(), findsNothing);
    expect(title.hitTestable(), findsOneWidget);
  });

  testWidgets('reverse_scroll_reveals_first_item', (tester) async {
    await tester.pumpWidget(archive);
    final view = find.byKey(const ValueKey('archive_scroll'));
    await tester.drag(view, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt 1').hitTestable(), findsNothing);

    await tester.drag(view, const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(find.text('Kayıt 1').hitTestable(), findsOneWidget);
  });
}
