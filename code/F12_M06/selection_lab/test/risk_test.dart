import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:selection_lab/main.dart';
import 'package:selection_lab/selection_model.dart';

class TrackedSelectionModel extends SelectionModel {
  bool disposed = false;
  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

void main() {
  testWidgets('create ile üretilenin ömrünü provider bitirir', (tester) async {
    late TrackedSelectionModel created;
    await tester.pumpWidget(
      ChangeNotifierProvider<SelectionModel>(
        create: (_) => created = TrackedSelectionModel(),
        child: const MaterialApp(home: SelectionPage()),
      ),
    );
    expect(created.disposed, isFalse);
    await tester.pumpWidget(const SizedBox());
    expect(created.disposed, isTrue);
  });

  testWidgets('value ile aktarılanın sahibi dışarıdadır', (tester) async {
    final external = TrackedSelectionModel();
    await tester.pumpWidget(
      ChangeNotifierProvider<SelectionModel>.value(
        value: external,
        child: const MaterialApp(home: SelectionPage()),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    expect(external.disposed, isFalse);
    external.add();
    expect(external.count, 1);
    external.dispose();
    expect(external.disposed, isTrue);
  });

  testWidgets('read abone olmaz watch değişimi izler', (tester) async {
    final model = SelectionModel();
    await tester.pumpWidget(
      ChangeNotifierProvider<SelectionModel>.value(
        value: model,
        child: MaterialApp(
          home: Column(
            children: [
              Builder(
                builder: (context) =>
                    Text('Read: ${context.read<SelectionModel>().count}'),
              ),
              Builder(
                builder: (context) =>
                    Text('Watch: ${context.watch<SelectionModel>().count}'),
              ),
            ],
          ),
        ),
      ),
    );
    model.add();
    await tester.pump();
    expect(find.text('Read: 0'), findsOneWidget);
    expect(find.text('Watch: 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    model.dispose();
  });

  testWidgets('scope yoksa kontrollü hata gözlenir', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SelectionPage()));
    expect(tester.takeException(), isA<ProviderNotFoundException>());
  });
}
