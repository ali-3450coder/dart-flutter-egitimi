enum EntryKind { note, task, experiment }

typedef LabEntry = ({String id, String title, EntryKind kind});
typedef Evidence = ({String entryId, String label});

class FieldNotebook {
  final _entries = <String, LabEntry>{};
  final _evidence = <Evidence>[];

  void add(LabEntry entry) {
    if (entry.id.trim().isEmpty ||
        entry.title.trim().isEmpty ||
        entry.title.trim().length > 80) {
      throw ArgumentError('Kayıt bilgisi geçersiz.');
    }
    if (_entries.containsKey(entry.id)) {
      throw StateError('Kayıt kimliği zaten var.');
    }
    _entries[entry.id] = (
      id: entry.id,
      title: entry.title.trim(),
      kind: entry.kind,
    );
  }

  void attach(Evidence evidence) {
    if (!_entries.containsKey(evidence.entryId) ||
        evidence.label.trim().isEmpty) {
      throw ArgumentError('Kanıt ilişkisi geçersiz.');
    }
    _evidence.add(evidence);
  }

  List<LabEntry> entries() => List.unmodifiable(_entries.values);

  List<Evidence> evidenceFor(String id) =>
      List.unmodifiable(_evidence.where((evidence) => evidence.entryId == id));
}
