import 'entry.dart';
import 'memory_store.dart';

void main() {
  final store = MemoryEntryStore();
  createEntry(store, 'a', 'İlk');
  final snapshot = store.readAll();
  createEntry(store, 'b', 'İkinci');
  print(snapshot.length);
  print(store.readAll().length);
  try {
    snapshot.add((id: 'c', title: 'Kaçak'));
    print('beklenmeyen yazma');
  } on UnsupportedError catch (error) {
    print(error.message);
  }
}
