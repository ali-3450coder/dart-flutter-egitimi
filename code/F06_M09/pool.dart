import 'dart:async';

class BoundedOwner {
  final int limit;
  final active = <Future<void>>[];
  final committed = <int>[];
  final errors = <String>[];
  bool accepting = true;
  bool cancelled = false;
  bool released = false;
  int peak = 0;
  Future<void>? closing;

  BoundedOwner(this.limit) {
    if (limit < 1) throw RangeError.value(limit, 'limit');
  }

  bool offer(int id, Future<void> Function() work) {
    if (!accepting || active.length >= limit) return false;
    final task = run(id, work);
    active.add(task);
    unawaited(
      task.then((_) {
        active.remove(task);
      }),
    );
    if (active.length > peak) peak = active.length;
    return true;
  }

  Future<void> run(int id, Future<void> Function() work) async {
    await Future<void>.value();
    try {
      await work();
      if (!cancelled) committed.add(id);
    } catch (error) {
      errors.add('$id: $error');
    }
  }

  Future<void> close({required bool cancel}) {
    if (closing != null) return closing!;
    accepting = false;
    cancelled = cancel;
    closing = finish();
    return closing!;
  }

  Future<void> finish() async {
    await Future.wait(active);
    active.clear();
    released = true;
  }
}

Future<void> scenario(bool cancel) async {
  final owner = BoundedOwner(2);
  final first = Completer<void>();
  final second = Completer<void>();
  owner.offer(1, () => first.future);
  owner.offer(2, () => second.future);
  var thirdStarted = false;
  final accepted = owner.offer(3, () async {
    thirdStarted = true;
  });
  final closing = owner.close(cancel: cancel);
  if (accepted || thirdStarted || owner.released) {
    throw StateError('sınır veya erken temizlik ihlali');
  }
  first.complete();
  second.completeError(FormatException('bozuk iş'));
  await closing;
  await owner.close(cancel: !cancel);
  final late = owner.offer(4, () async {});
  final expected = cancel ? '[]' : '[1]';
  if ('${owner.committed}' != expected ||
      owner.errors.length != 1 ||
      !owner.released ||
      late ||
      owner.peak != 2 ||
      owner.active.isNotEmpty) {
    throw StateError('kapanış sözleşmesi ihlali');
  }
  print(
    '${cancel ? 'cancel' : 'drain'}: sonuç=${owner.committed}; '
    'hata=${owner.errors.length}; tepe=${owner.peak}; '
    'kuyruk=${owner.active.length}; bırakıldı=${owner.released}',
  );
}

Future<void> main() async {
  await scenario(false);
  await scenario(true);
  final reusable = BoundedOwner(1);
  final gate = Completer<void>();
  reusable.offer(7, () => gate.future);
  final settled = Future.wait(reusable.active.toList());
  gate.complete();
  await settled;
  if (!reusable.offer(8, () async {})) {
    throw StateError('tamamlanan iş kapasiteyi bırakmadı');
  }
  await reusable.close(cancel: false);
  if ('${reusable.committed}' != '[7, 8]' || reusable.peak != 1) {
    throw StateError('kapasite yeniden kullanım hatası');
  }
  print('kapasite yeniden kullanıldı: [7, 8]');
  final reentrant = BoundedOwner(1);
  var nestedAccepted = false;
  var nestedStarted = false;
  reentrant.offer(9, () async {
    nestedAccepted = reentrant.offer(10, () async {
      nestedStarted = true;
    });
  });
  await Future.wait(reentrant.active.toList());
  await reentrant.close(cancel: false);
  if (nestedAccepted || nestedStarted || reentrant.peak != 1) {
    throw StateError('yeniden giriş kapasiteyi aştı');
  }
  print('yeniden giriş reddedildi: tepe=1');
  try {
    BoundedOwner(0);
    throw StateError('geçersiz sınır kabul edildi');
  } on RangeError {
    print('sıfır sınır reddedildi');
  }
}
