import 'entry.dart';

class MemoryEntryStore implements EntryStore {
  final _entries = <String, LabEntry>{};

  @override
  void add(LabEntry entry) {
    if (_entries.containsKey(entry.id)) {
      throw StateError('Kayıt kimliği zaten var.');
    }
    _entries[entry.id] = entry;
  }

  @override
  List<LabEntry> readAll() => List.unmodifiable(_entries.values);
}
