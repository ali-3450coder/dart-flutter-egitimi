import 'dart:convert';
import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'backup.dart';
import 'wal.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  final directory = Directory.systemTemp.createTempSync('f13_m08_');
  final path = '${directory.path}/books.db';
  final file = File('${directory.path}/backup.json');
  var db = sqlite3.open(path);
  try {
    createSchema(db);
    var store = BackupStore(db);
    db.execute('INSERT INTO book VALUES(?,?)', [1, "İlk ' kitap"]);
    db.execute('INSERT INTO book VALUES(?,?)', [2, 'İı Şş 📚']);
    final bytes = store.export();
    file.writeAsBytesSync(bytes, flush: true);
    check(readBounded(file).length == bytes.length, 'Dosya roundtrip');
    check(parseBackup(bytes)[1].title == 'İı Şş 📚', 'Türkçe ve emoji');
    check(checksum(utf8.encode('Wikipedia')) == '11e60398', 'Adler32 vektörü');
    final before = utf8.decode(store.export());
    void rejected(List<int> candidate) {
      try {
        store.restore(candidate);
        throw StateError('Geçersiz yedek reddedilmeli');
      } on FormatException {
        check(
          utf8.decode(store.export()) == before,
          'Validation veriyi değiştirmemeli',
        );
      }
    }

    final envelope = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    List<int> changed(String field, Object? value) =>
        utf8.encode(jsonEncode({...envelope, field: value}));
    rejected([255]);
    rejected(utf8.encode('{'));
    rejected(utf8.encode('[]'));
    rejected(List<int>.filled(maxBytes + 1, 32));
    rejected(changed('version', 2));
    rejected(changed('version', 1.0));
    rejected(changed('schema', 9));
    rejected(changed('checksum', '00000000'));
    rejected(changed('payload', '[]'));
    rejected(changed('extra', true));
    // Checksum doğru olsa bile semantik veri doğrulaması zorunlu.
    List<int> unsafePayload(Object? rows) {
      final payload = jsonEncode(rows);
      return utf8.encode(
        jsonEncode({
          ...envelope,
          'payload': payload,
          'checksum': checksum(utf8.encode(payload)),
        }),
      );
    }

    rejected(unsafePayload({'id': 1}));
    rejected(unsafePayload([1]));
    rejected(
      unsafePayload([
        {'id': 1, 'title': 'A'},
        {'id': 1, 'title': 'B'},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': '1', 'title': 'A'},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 0, 'title': 'A'},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 100001, 'title': 'A'},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 1, 'title': null},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 1, 'title': '   '},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 1, 'title': 'a' * 161},
      ]),
    );
    rejected(
      unsafePayload([
        {'id': 1, 'title': 'A', 'secret': 'fixture'},
      ]),
    );
    rejected(
      unsafePayload(List.generate(11, (i) => {'id': i + 1, 'title': 'A'})),
    );
    check(
      parseBackup(
            pack(List.generate(10, (i) => {'id': i + 1, 'title': 'a' * 160})),
          ).length ==
          10,
      'Tam kayıt ve başlık sınırı',
    );
    print(
      'PASS: strict UTF8, envelope, checksum, types, duplicates, limits, no mutation',
    );
    db.execute(
      "CREATE TRIGGER deny_import BEFORE INSERT ON book BEGIN SELECT RAISE(ABORT,'import blocked'); END",
    );
    try {
      store.restore(
        pack([
          {'id': 3, 'title': 'Yeni'},
        ]),
      );
      throw StateError('İkinci SQL hatası bekleniyordu');
    } on SqliteException catch (error) {
      check(error.message.contains('import blocked'), 'Native trigger hatası');
      print('EXPECTED: import blocked');
    }
    check(utf8.decode(store.export()) == before, 'Import atomik rollback');
    db.execute('DROP TRIGGER deny_import');
    db.execute("INSERT INTO outbox VALUES('deviceA:1')");
    try {
      store.export();
      throw StateError('Pending export reddedilmeli');
    } on StateError catch (error) {
      check(
        error.message == 'Bekleyen işlem varken yedek/restore yasak',
        'Export pending',
      );
    }
    try {
      store.restore(pack([]));
      throw StateError('Pending import reddedilmeli');
    } on StateError catch (error) {
      check(
        error.message == 'Bekleyen işlem varken yedek/restore yasak',
        'Import pending',
      );
    }
    check(
      db.select('SELECT * FROM book').length == 2 &&
          db.select('SELECT * FROM outbox').length == 1,
      'Pending veri korunmalı',
    );
    db.execute('DELETE FROM outbox');
    store.restore(pack([]));
    check(
      db.select('SELECT * FROM book').isEmpty,
      'Boş yedek açık replace yapar',
    );
    store.restore(readBounded(file));
    // SQL görünümlü içerik yalnız title değeridir; statement olarak çalışmaz.
    store.restore(
      pack([
        {'id': 100000, 'title': "'); DROP TABLE book; --"},
      ]),
    );
    check(
      db.select('SELECT * FROM book').first['id'] == 100000,
      'Parametre bind',
    );
    store.restore(readBounded(file));
    db.close();
    db = sqlite3.open(path);
    store = BackupStore(db);
    check(utf8.decode(store.export()) == before, 'Reopen restore');
    file.writeAsBytesSync(List<int>.filled(maxBytes + 1, 32));
    try {
      readBounded(file);
      throw StateError('Büyük dosya reddedilmeli');
    } on FormatException catch (error) {
      check(error.message == 'Dosya boyutu', 'Bounded read');
    }
    walProbe('${directory.path}/wal.db');
    print(
      'PASS: second SQL rollback, pending guard, empty replace, bind, file restore, reopen',
    );
  } finally {
    db.close();
    directory.deleteSync(recursive: true);
  }
}
