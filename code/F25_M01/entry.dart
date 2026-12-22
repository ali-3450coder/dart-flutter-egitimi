typedef LabEntry = ({String id, String title});

abstract interface class EntryStore {
  void add(LabEntry entry);
  List<LabEntry> readAll();
}

void createEntry(EntryStore store, String id, String title) {
  final clean = title.trim();
  if (id.trim().isEmpty || clean.isEmpty || clean.length > 80) {
    throw ArgumentError('Kayıt bilgisi geçersiz.');
  }
  store.add((id: id, title: clean));
}
