import 'main.dart';

void main() {
  const local = (revision: 2, text: 'Yerel');
  const other = (revision: 2, text: 'Uzak');
  final conflict = synchronize(local, 1, () => other, 2);
  var calls = 0;
  final offline = synchronize(local, 1, () {
    calls++;
    return null;
  }, 2);
  final stoppedAt = calls;
  final ready = synchronize(local, 1, () {
    calls++;
    return calls == 3 ? null : (revision: 1, text: 'Taban');
  }, 2);
  if (conflict != (state: 'conflict', local: local, remote: other) ||
      offline != (state: 'offline', local: local, remote: null) ||
      stoppedAt != 2 ||
      calls != 4 ||
      ready !=
          (
            state: 'ready',
            local: local,
            remote: (revision: 1, text: 'Taban'),
          )) {
    throw StateError('Senkronizasyon kararı uyuşmadı.');
  }
  print('Çatışma, çevrimdışı koruma ve yeniden deneme doğrulandı.');
}
