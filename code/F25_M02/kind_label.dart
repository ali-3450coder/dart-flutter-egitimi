import 'notebook.dart';

String describeKind(EntryKind kind) => switch (kind) {
  EntryKind.note => 'Not',
  EntryKind.task => 'Görev',
  EntryKind.experiment => 'Deney',
};

void main() {
  for (final kind in EntryKind.values) {
    print(describeKind(kind));
  }
}
