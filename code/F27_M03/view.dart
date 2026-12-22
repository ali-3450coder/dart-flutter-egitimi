import 'main.dart';

String describe(Snapshot cached, String expected, Set<String> active, int now) {
  final status = classify(cached, expected, active, now);
  switch (status) {
    case 'fresh':
      return 'Blok ${cached.block} gösteriliyor (taze).';
    case 'stale':
      final age = now - cached.observedAt;
      return 'Blok ${cached.block} gösteriliyor (eski, yaş: $age).';
    default:
      return 'Blok ${cached.block} gösterilmiyor ($status).';
  }
}

void main() {
  const cached = (chain: 'a', block: 'b', observedAt: 10);
  print(describe(cached, 'a', {'a', 'b', 'c'}, 20));
  print(describe(cached, 'a', {'a', 'b', 'c'}, 23));
  print(describe(cached, 'a', {'a', 'x', 'y'}, 23));
  print(describe(cached, 'b', {'a', 'b', 'c'}, 23));
}
