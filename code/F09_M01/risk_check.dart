import 'model.dart';

void main() {
  final before = ownerOf('layout-policy');
  // Belirsiz/bozuk etiket bir platform teşhisine dönüştürülmemeli.
  for (final task in ['', 'camera', 'LAYOUT-POLICY', ' layout-policy', '😀']) {
    if (ownerOf(task) != 'unknown') throw StateError('Uydurulan sahip: $task');
  }
  if (ownerOf('layout-policy') != before) {
    throw StateError('Kararsız sınıflama');
  }
  print('RISK: 5 belirsiz etiket unknown; tekrar kararlı');
}
