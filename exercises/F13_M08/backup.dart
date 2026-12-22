import 'dart:convert';
import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

const maxBytes = 8192;
const maxRows = 10;

class Book {
  final int id;
  final String title;
  const Book(this.id, this.title);
}

String checksum(List<int> bytes) {
  var a = 1;
  var b = 0;
  for (final byte in bytes) {
    a = (a + byte) % 65521;
    b = (b + a) % 65521;
  }
  return ((b << 16) | a).toRadixString(16).padLeft(8, '0');
}

void fields(Map<String, dynamic> value, Set<String> expected) {
  if (value.length != expected.length || !value.keys.every(expected.contains)) {
    throw const FormatException('Alan kümesi geçersiz');
  }
}

List<Book> parseBackup(List<int> bytes) {
  if (bytes.length > maxBytes) throw const FormatException('Dosya boyutu');
  final envelope = jsonDecode(utf8.decode(bytes, allowMalformed: false));
  if (envelope is! Map<String, dynamic>)
    throw const FormatException('Zarf tipi');
  fields(envelope, {'format', 'version', 'schema', 'payload', 'checksum'});
  if (envelope['format'] != 'book-backup' ||
      envelope['version'] is! int ||
      envelope['version'] != 1 ||
      envelope['schema'] is! int ||
      envelope['schema'] != 1) {
    throw const FormatException('Desteklenmeyen sürüm');
  }
  final payload = envelope['payload'];
  final digest = envelope['checksum'];
  if (payload is! String ||
      digest is! String ||
      !RegExp(r'^[0-9a-f]{8}$').hasMatch(digest)) {
    throw const FormatException('Payload veya checksum tipi');
  }
  if (checksum(utf8.encode(payload)) != digest) {
    throw const FormatException('Checksum uyuşmazlığı');
  }
  final rows = jsonDecode(payload);
  if (rows is! List || rows.length > maxRows) {
    throw const FormatException('Kayıt sayısı veya tipi');
  }
  final ids = <int>{};
  final books = <Book>[];
  for (final row in rows) {
    if (row is! Map<String, dynamic>) throw const FormatException('Kayıt tipi');
    fields(row, {'id', 'title'});
    final id = row['id'];
    final title = row['title'];
    if (id is! int || id < 1 || id > 100000 || !ids.add(id)) {
      throw const FormatException('Kimlik sınırı veya tekrarı');
    }
    if (title is! String ||
        title.trim().isEmpty ||
        utf8.encode(title).length > 160 ||
        utf8.decode(utf8.encode(title)) != title) {
      throw const FormatException('Başlık sınırı veya tipi');
    }
    books.add(Book(id, title));
  }
  return List<Book>.unmodifiable(books);
}

List<int> pack(List<Map<String, Object?>> rows) {
  final payload = jsonEncode(rows);
  final bytes = utf8.encode(
    jsonEncode({
      'format': 'book-backup',
      'version': 1,
      'schema': 1,
      'payload': payload,
      'checksum': checksum(utf8.encode(payload)),
    }),
  );
  parseBackup(bytes); // Export da aynı semantik sınırları sağlamalı.
  return bytes;
}

List<int> readBounded(File file) {
  final input = file.openSync();
  final bytes = <int>[];
  try {
    while (bytes.length <= maxBytes) {
      final chunk = input.readSync(maxBytes + 1 - bytes.length);
      if (chunk.isEmpty) return bytes;
      bytes.addAll(chunk);
    }
    throw const FormatException('Dosya boyutu');
  } finally {
    input.closeSync();
  }
}

void createSchema(Database db) {
  db.execute(
    '''CREATE TABLE book(id INTEGER PRIMARY KEY, title TEXT NOT NULL) STRICT;
CREATE TABLE outbox(operation TEXT PRIMARY KEY) STRICT;''',
  );
}

class BackupStore {
  final Database db;
  BackupStore(this.db);

  void requireEmptyOutbox() {
    if (db.select('SELECT operation FROM outbox LIMIT 1').isNotEmpty) {
      throw StateError('Bekleyen işlem varken yedek/restore yasak');
    }
  }

  List<int> export() {
    db.execute('BEGIN');
    try {
      requireEmptyOutbox();
      final rows = db.select('SELECT id,title FROM book ORDER BY id');
      final bytes = pack([
        for (final row in rows)
          {'id': row['id'] as int, 'title': row['title'] as String},
      ]);
      db.execute('COMMIT');
      return bytes;
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  void restore(List<int> bytes) {
    final books = parseBackup(bytes); // Mutasyondan önce tüm zarf doğrulanır.
    db.execute('BEGIN IMMEDIATE');
    try {
      requireEmptyOutbox();
      db.execute('DELETE FROM book');
      for (final book in books) {
        db.execute('INSERT INTO book(id,title) VALUES(?,?)', [
          book.id,
          book.title,
        ]);
      }
      db.execute('COMMIT');
    } catch (_) {
      // Alıştırma: başarısız replace işlemini birlikte geri al.
      db.execute('COMMIT');
      rethrow;
    }
  }
}
