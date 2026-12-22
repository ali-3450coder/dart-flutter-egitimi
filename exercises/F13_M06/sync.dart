import 'package:sqlite3/sqlite3.dart';

class Unavailable implements Exception {}

class Reply {
  final bool accepted;
  final String title;
  final int revision;
  const Reply(this.accepted, this.title, this.revision);
}

typedef Send = Reply Function(String operation, String title, int base);

// Bu yardımcı yalnız sahip olduğu kısa, iç içe geçmeyen transaction içindir.
T atomic<T>(Database db, T Function() body) {
  db.execute('BEGIN IMMEDIATE');
  try {
    final result = body();
    db.execute('COMMIT');
    return result;
  } catch (_) {
    // TODO: Başarısız transaction'ın iki değişikliğini geri al.
    db.execute('COMMIT');
    rethrow;
  }
}

void localSchema(Database db) {
  db.execute('''CREATE TABLE book(id INTEGER PRIMARY KEY CHECK(id=1),
 title TEXT NOT NULL, revision INTEGER NOT NULL CHECK(revision>=0)) STRICT;
INSERT INTO book VALUES(1, 'İlk', 0);
CREATE TABLE outbox(operation TEXT PRIMARY KEY, title TEXT NOT NULL,
 base INTEGER NOT NULL, attempts INTEGER NOT NULL DEFAULT 0,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','conflict')),
 remote_title TEXT, remote_revision INTEGER) STRICT;''');
}

class LocalStore {
  final Database db;
  LocalStore(this.db);
  String get title =>
      db.select('SELECT title FROM book').first['title'] as String;
  int get revision =>
      db.select('SELECT revision FROM book').first['revision'] as int;
  int get queued => db.select('SELECT * FROM outbox').length;

  void edit(String operation, String title) {
    if (operation.trim().isEmpty || title.trim().isEmpty) {
      throw ArgumentError('Kimlik ve başlık boş olamaz');
    }
    atomic<void>(db, () {
      if (queued != 0) throw StateError('Önce bekleyen işlemi çöz');
      db.execute('UPDATE book SET title=? WHERE id=1', [title]);
      db.execute('INSERT INTO outbox(operation,title,base) VALUES(?,?,?)', [
        operation,
        title,
        revision,
      ]);
    });
  }

  String sync(Send send) {
    final rows = db.select('SELECT * FROM outbox');
    if (rows.isEmpty) return 'idle';
    final row = rows.first;
    if (row['status'] == 'conflict') return 'conflict';
    final operation = row['operation'] as String;
    db.execute('UPDATE outbox SET attempts=attempts+1 WHERE operation=?', [
      operation,
    ]);
    Reply reply;
    try {
      reply = send(operation, row['title'] as String, row['base'] as int);
    } on Unavailable {
      return 'retry';
    }
    atomic<void>(db, () {
      if (reply.accepted) {
        db.execute('UPDATE book SET revision=? WHERE id=1', [reply.revision]);
        // Yalnız gönderilen işlem onaylanır; genel DELETE kullanılmaz.
        db.execute('DELETE FROM outbox WHERE operation=?', [operation]);
      } else {
        db.execute(
          '''UPDATE outbox SET status='conflict',remote_title=?,
remote_revision=? WHERE operation=?''',
          [reply.title, reply.revision, operation],
        );
      }
    });
    return reply.accepted ? 'acked' : 'conflict';
  }

  // Ürün politikası: kullanıcı taslağı gördükten sonra uzak sürümü açıkça seçer.
  void chooseRemote() {
    atomic<void>(db, () {
      final rows = db.select("SELECT * FROM outbox WHERE status='conflict'");
      if (rows.isEmpty) throw StateError('Çatışma yok');
      final row = rows.first;
      db.execute('UPDATE book SET title=?,revision=? WHERE id=1', [
        row['remote_title'],
        row['remote_revision'],
      ]);
      db.execute('DELETE FROM outbox WHERE operation=?', [row['operation']]);
    });
  }
}

// Gerçek HTTP sunucusu değil: ayrı SQLite dosyası kullanan kontrollü alıcı.
class Receiver {
  final Database db;
  Receiver(this.db);
  void create() {
    db.execute('''CREATE TABLE book(id INTEGER PRIMARY KEY, title TEXT NOT NULL,
 revision INTEGER NOT NULL) STRICT;
INSERT INTO book VALUES(1,'İlk',0);
CREATE TABLE receipt(operation TEXT PRIMARY KEY, title TEXT NOT NULL,
 base INTEGER NOT NULL, accepted INTEGER NOT NULL,
 result_title TEXT NOT NULL, result_revision INTEGER NOT NULL) STRICT;''');
  }

  Reply receive(String operation, String title, int base) {
    return atomic<Reply>(db, () {
      final old = db.select('SELECT * FROM receipt WHERE operation=?', [
        operation,
      ]);
      if (old.isNotEmpty) {
        final row = old.first;
        if (row['title'] != title || row['base'] != base) {
          throw StateError('operationId farklı payload ile kullanılamaz');
        }
        return Reply(
          row['accepted'] == 1,
          row['result_title'] as String,
          row['result_revision'] as int,
        );
      }
      db.execute(
        'UPDATE book SET title=?,revision=revision+1 WHERE id=1 AND revision=?',
        [title, base],
      );
      final accepted = db.updatedRows == 1;
      final current = db.select('SELECT * FROM book').first;
      final reply = Reply(
        accepted,
        current['title'] as String,
        current['revision'] as int,
      );
      db.execute('INSERT INTO receipt VALUES(?,?,?,?,?,?)', [
        operation,
        title,
        base,
        accepted ? 1 : 0,
        reply.title,
        reply.revision,
      ]);
      return reply;
    });
  }
}
