import 'package:sqlite3/sqlite3.dart';

typedef Clock = int Function();
typedef Remote = Future<Map<String, Object?>> Function();

class RemoteUnavailable implements Exception {}

class CachedBook {
  final String title;
  final int savedAt;
  final bool valid;
  const CachedBook(this.title, this.savedAt, this.valid);
}

class ReadResult {
  final String title;
  final String source;
  final bool stale;
  const ReadResult(this.title, this.source, this.stale);
}

class BookCache {
  final Database db;
  final Remote remote;
  final Clock clock;
  final int ttlMs;
  BookCache(this.db, this.remote, this.clock, {this.ttlMs = 1000}) {
    if (ttlMs <= 0) throw ArgumentError('TTL pozitif olmalı');
  }

  CachedBook? peek() {
    final rows = db.select(
      'SELECT title, saved_at, valid FROM cache WHERE id = 1',
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return CachedBook(
      row['title'] as String,
      row['saved_at'] as int,
      row['valid'] == 1,
    );
  }

  void invalidate() => db.execute('UPDATE cache SET valid = 0 WHERE id = 1');

  Future<ReadResult> read() async {
    final local = peek();
    final age = local == null ? null : clock() - local.savedAt;
    if (local != null && local.valid && age! >= 0 && age <= ttlMs) {
      return ReadResult(local.title, 'fresh-cache', false);
    }
    Map<String, Object?> payload;
    try {
      payload = await remote();
    } on RemoteUnavailable {
      if (local == null) rethrow;
      return ReadResult(local.title, 'stale-cache', true);
    }
    final title = payload['title'];
    if (title is! String || title.trim().isEmpty) {
      throw FormatException('Remote title geçerli metin olmalı');
    }
    // Doğrulamadan sonra tek atomik statement ile veri + metadata yazılır.
    db.execute(
      '''
INSERT INTO cache(id, title, saved_at, valid) VALUES (1, ?, ?, 1)
ON CONFLICT(id) DO UPDATE SET
  title = excluded.title, saved_at = excluded.saved_at, valid = excluded.valid
''',
      [title, clock()],
    );
    return ReadResult(title, 'refetched', false);
  }
}

void createSchema(Database db) {
  db.execute('''
CREATE TABLE IF NOT EXISTS cache (
  id INTEGER PRIMARY KEY CHECK(id = 1),
  title TEXT NOT NULL CHECK(length(trim(title)) > 0),
  saved_at INTEGER NOT NULL,
  valid INTEGER NOT NULL CHECK(valid IN (0, 1))
) STRICT;
''');
}
