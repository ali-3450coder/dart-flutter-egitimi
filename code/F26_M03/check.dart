import 'main.dart';

void main() {
  const center = (id: 'm', minute: 10, source: 'worker', tag: 'bakım');
  const rows = [
    (id: 'z', minute: 8, source: 'worker', tag: 'bakım'),
    (id: 'a', minute: 8, source: 'worker', tag: 'bakım'),
    (id: 'n', minute: 7, source: 'worker', tag: 'bakım'),
    (id: 'q', minute: 12, source: 'worker', tag: 'bakım'),
    (id: 't', minute: 11, source: 'worker', tag: 'kontrol'),
    (id: 's', minute: 10, source: 'service', tag: 'bakım'),
    center,
  ];
  final ordered = timeline(rows, 'worker');
  if (ordered.map((row) => row.id).join(',') != 'n,a,z,m,t,q' ||
      nearby(ordered, center).map((row) => row.id).join(',') != 'a,z,q' ||
      nearby(rows, center).any((row) => row.id == 's') ||
      timeline(rows, 'other').isNotEmpty) {
    throw StateError('Zaman ve ilişki sözleşmesi uyuşmadı.');
  }
  print('Sıralama, filtre ve ilişki sınırı doğrulandı.');
}
