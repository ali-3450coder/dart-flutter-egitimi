import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'repository.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  final directory = Directory.systemTemp.createTempSync('f13_m03_');
  final path = '${directory.path}/books.db';
  try {
    final db = sqlite3.open(path);
    try {
      createSchema(db);
      final repository = BookRepository(db);
      const hostile = "İnce Kitap'); DROP TABLE book; --";
      repository.create(1, hostile, 125);
      final book = repository.find(1);
      check(book?.title == hostile && book?.pages == 125, 'Bind/tip eşleme');
      check(repository.find(999) == null, 'Eksik kayıt null');
      check(repository.updatePages(1, 150), 'Güncelleme');
      check(!repository.updatePages(999, 150), 'Eksik güncelleme false');
      check(repository.find(1)?.pages == 150, 'Yeni değer');
      try {
        repository.create(2, 'Hatalı', 0);
        throw StateError('CHECK reddetmeliydi');
      } on SqliteException catch (error) {
        check(error.message.contains('CHECK constraint failed'), 'CHECK türü');
        print('EXPECTED: ${error.message}');
      }
      // Başarısız statement sonrasında aynı bağlantı kullanılabilir.
      repository.create(2, 'Yaşar', 200);
      check(repository.delete(2), 'Silme');
      check(!repository.delete(2), 'Eksik silme false');
      final insert = db.prepare('INSERT INTO book VALUES (?, ?, ?)');
      try {
        for (var id = 3; id <= 1002; id++) {
          insert.execute([id, 'Kitap $id', id]);
        }
      } finally {
        insert.close();
      }
      final before = repository.atLeast(999).map((book) => book.id).join(',');
      const query =
          'SELECT id, title, pages FROM book WHERE pages >= ? ORDER BY pages, id';
      final planBefore = db.select('EXPLAIN QUERY PLAN $query', [999]);
      print('BEFORE: ${planBefore.map((row) => row['detail']).join(' | ')}');
      check(
        planBefore.any(
          (row) => (row['detail'] as String).contains('SCAN book'),
        ),
        'Tarama planı',
      );
      db.execute('CREATE INDEX book_pages_id ON book(pages, id)');
      final planAfter = db.select('EXPLAIN QUERY PLAN $query', [999]);
      print('AFTER: ${planAfter.map((row) => row['detail']).join(' | ')}');
      check(
        planAfter.any(
          (row) =>
              (row['detail'] as String).contains('USING INDEX book_pages_id'),
        ),
        'Index planı',
      );
      check(before == '999,1000,1001,1002', 'Sıralı filtre');
      check(
        repository.atLeast(999).map((book) => book.id).join(',') == before,
        'Aynı sonuç',
      );
      check(repository.atLeast(2000).isEmpty, 'Boş filtre');
      print(
        'SQLite: ${db.select('SELECT sqlite_version() AS version').first['version']}',
      );
      print('PASS: CRUD, Türkçe, bind, mapping, constraints, plans');
    } finally {
      db.close();
    }
    final reopened = sqlite3.open(path);
    try {
      check(BookRepository(reopened).find(1)?.pages == 150, 'Tekrar açma');
    } finally {
      reopened.close();
    }
  } finally {
    directory.deleteSync(recursive: true);
  }
  print('PASS: reopen, dispose, temporary cleanup');
}
