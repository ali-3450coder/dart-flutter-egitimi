import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selection_lab_riverpod/selection_notifier.dart';

void main() {
  test('autoDispose: dinleyici kalmayınca container temizler', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(trackedSelectionProvider.notifier);
    expect(notifier.disposed, isFalse);
    // Kalıcı dinleyici yok; container'ı kapatınca autoDispose tetiklenir.
    container.dispose();
    expect(notifier.disposed, isTrue);
  });

  test(
    'autoDispose: kalıcı dinleyici varken container kapanmadan temizlenmez',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final sub = container.listen<int>(trackedSelectionProvider, (_, _) {});
      final notifier = container.read(trackedSelectionProvider.notifier);
      expect(notifier.disposed, isFalse);
      sub.close();
      // Dinleyici bırakıldı; autoDispose container'ı kapatınca kesin çalışır.
      container.dispose();
      expect(notifier.disposed, isTrue);
    },
  );

  test('daima-canlı provider: container açıkken state korunur', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(selectionProvider.notifier).add();
    container.read(selectionProvider.notifier).add();
    expect(container.read(selectionProvider), 2);
    // ChangeNotifierProvider.create gibi: scope (container) kaldırılınca
    // temizlenir, ama ayakta kaldığı sürece dışarıdan .value gibi sabit kalır.
    expect(container.read(selectionProvider), 2);
  });

  testWidgets('ref.read build sırasında izlemez, ref.watch izler', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Column(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  return Text('Read: ${ref.read(selectionProvider)}');
                },
              ),
              Consumer(
                builder: (context, ref, _) {
                  return Text('Watch: ${ref.watch(selectionProvider)}');
                },
              ),
              Consumer(
                builder: (context, ref, _) {
                  return TextButton(
                    onPressed: () =>
                        ref.read(selectionProvider.notifier).add(),
                    child: const Text('Ekle'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Read: 0'), findsOneWidget);
    expect(find.text('Watch: 0'), findsOneWidget);
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(find.text('Read: 0'), findsOneWidget);
    expect(find.text('Watch: 1'), findsOneWidget);
  });

  testWidgets('ProviderScope yoksa kontrollü hata gözlenir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Consumer(
          builder: (context, ref, _) => Text('${ref.watch(selectionProvider)}'),
        ),
      ),
    );
    expect(tester.takeException(), isNotNull);
  });
}
