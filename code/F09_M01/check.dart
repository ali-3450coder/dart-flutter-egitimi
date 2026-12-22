import 'model.dart';

void main() {
  const expected = {
    'business-rule': 'app',
    'layout-policy': 'framework',
    'rasterize-scene': 'engine',
    'connect-input': 'embedder',
    'grant-permission': 'os',
  };
  for (final entry in expected.entries) {
    if (ownerOf(entry.key) != entry.value) throw StateError(entry.key);
  }
  print('GREEN: 5 sorumluluk; saf Dart modeli');
}
