import 'notebook.dart';

bool rejects(void Function() action) {
  try {
    action();
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final notebook = FieldNotebook();
  notebook.add((id: 'n', title: ' Not ', kind: EntryKind.note));
  notebook.add((id: 'e', title: 'Deney', kind: EntryKind.experiment));
  notebook.attach((entryId: 'e', label: 'Sonuç'));
  if (!rejects(() => notebook.attach((entryId: 'missing', label: 'x'))) ||
      !rejects(() => notebook.attach((entryId: 'e', label: ' '))) ||
      notebook.entries().first.title != 'Not' ||
      notebook.evidenceFor('n').isNotEmpty ||
      notebook.evidenceFor('e').single.label != 'Sonuç') {
    throw StateError('Çevrimdışı ilişki sözleşmesi uyuşmadı.');
  }
  print('Çevrimdışı ilişki sözleşmesi doğrulandı.');
}
