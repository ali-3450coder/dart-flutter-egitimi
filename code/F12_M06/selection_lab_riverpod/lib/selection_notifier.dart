import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider + ChangeNotifier örneğindeki SelectionModel ile AYNI davranış
/// (0'dan başla, add ile artır, reset sıfırdaysa no-op) — araç riverpod.
class SelectionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void add() {
    state++;
  }

  void reset() {
    if (state == 0) return;
    state = 0;
  }
}

final selectionProvider = NotifierProvider<SelectionNotifier, int>(
  SelectionNotifier.new,
);

/// Ömür karşılaştırması için: autoDispose edilen ikinci bir sayaç.
/// ref.onDispose çağrısı container/scope kalkınca gerçekten tetiklenir mi,
/// bunu risk_test.dart ölçer.
class TrackedSelectionNotifier extends Notifier<int> {
  bool disposed = false;

  @override
  int build() {
    ref.onDispose(() => disposed = true);
    return 0;
  }

  void add() => state++;

  void reset() {
    if (state == 0) return;
    state = 0;
  }
}

/// riverpod 3.x'te autoDispose ayrı bir Notifier alt sınıfı değil, provider
/// üzerindeki `.autoDispose` bayrağıdır (isAutoDispose: true).
final trackedSelectionProvider = NotifierProvider.autoDispose<
  TrackedSelectionNotifier,
  int
>(TrackedSelectionNotifier.new);
