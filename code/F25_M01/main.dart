import 'entry.dart';
import 'memory_store.dart';

void main() {
  final store = MemoryEntryStore();
  createEntry(store, 'lab-1', ' İlk deney ');
  print(store.readAll().single.title);
}
