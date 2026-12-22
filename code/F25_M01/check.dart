import 'entry.dart';
import 'memory_store.dart';

bool invalidRejected(EntryStore store, String id, String title) {
  try {
    createEntry(store, id, title);
    return false;
  } on ArgumentError {
    return true;
  }
}

void main() {
  final store = MemoryEntryStore();
  createEntry(store, 'a', ' İlk ');
  if (!invalidRejected(store, 'b', ' ') ||
      !invalidRejected(store, ' ', 'Geçerli') ||
      !invalidRejected(store, 'b', 'x' * 81)) {
    throw StateError('Girdi sınırı uyuşmadı.');
  }
  try {
    createEntry(store, 'a', 'Değişti');
    throw ArgumentError('Yinelenen kimlik kabul edildi.');
  } on StateError {
    if (store.readAll().single.title != 'İlk') {
      throw StateError('İlk kayıt korunmadı.');
    }
  }
  print('İlk dilim sözleşmesi doğrulandı.');
}
