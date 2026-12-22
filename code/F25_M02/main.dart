import 'notebook.dart';

void main() {
  final notebook = FieldNotebook();
  notebook.add((id: 'n', title: 'Not', kind: EntryKind.note));
  notebook.add((id: 't', title: 'Görev', kind: EntryKind.task));
  notebook.add((id: 'e', title: 'Deney', kind: EntryKind.experiment));
  notebook.attach((entryId: 'e', label: 'Ölçüm kaydı'));
  print(notebook.entries().map((entry) => entry.title).join(', '));
  print(notebook.evidenceFor('e').single.label);
}
