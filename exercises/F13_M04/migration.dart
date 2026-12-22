import 'package:sqlite3/sqlite3.dart';

int schemaVersion(Database db) =>
    db.select('PRAGMA user_version').first['user_version'] as int;

// Çağıran bağlantının sahibidir; açık transaction ile çağırmamalıdır.
void migrate(Database db, {bool injectFailure = false}) {
  db.execute('BEGIN IMMEDIATE');
  try {
    final version = schemaVersion(db);
    if (version > 2) throw StateError('Unsupported future version: $version');
    if (version != 1 && version != 2) {
      throw StateError('Unsupported source version: $version');
    }
    if (version == 1) {
      db.execute(
        'ALTER TABLE book ADD COLUMN archived INTEGER NOT NULL '
        'DEFAULT 1 CHECK(archived IN (0, 1))',
      );
      db.execute('PRAGMA user_version = 2');
      if (injectFailure) {
        // Şema ve sürüm değiştikten sonra gerçek SQL hatası oluştur.
        db.execute('UPDATE book SET title = ? WHERE id = ?', ['Geçici', 1]);
        db.execute('INSERT INTO book(id, title, pages) VALUES (?, ?, ?)', [
          2,
          'Hatalı',
          0,
        ]);
      }
    }
    db.execute('COMMIT');
  } catch (_) {
    // Bazı ciddi hatalar transaction'ı zaten geri almış olabilir.
    if (!db.autocommit) db.execute('ROLLBACK');
    rethrow;
  }
}
