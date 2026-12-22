import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'migration.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void createV1(String path) {
  final db = sqlite3.open(path);
  try {
    final fixture = File.fromUri(Platform.script.resolve('v1_fixture.sql'));
    db.execute(fixture.readAsStringSync());
  } finally {
    db.close();
  }
}

void checkV1(Database db) {
  check(schemaVersion(db) == 1, 'Rollback sürümü V1 olmalı');
  final columns = db.select('PRAGMA table_info(book)');
  check(
    columns.map((row) => row['name']).join(',') == 'id,title,pages',
    'Rollback şemayı V1 yapmalı',
  );
  final rows = db.select('SELECT id, title, pages FROM book ORDER BY id');
  check(
    rows.length == 1 &&
        rows.first['id'] == 1 &&
        rows.first['title'] == 'İnce Kitap' &&
        rows.first['pages'] == 125,
    'Rollback veriyi korumalı',
  );
}

void checkV2(Database db) {
  check(schemaVersion(db) == 2, 'Sürüm V2 olmalı');
  final rows = db.select('SELECT id, title, pages, archived FROM book');
  check(
    rows.length == 1 &&
        rows.first['id'] == 1 &&
        rows.first['title'] == 'İnce Kitap' &&
        rows.first['pages'] == 125 &&
        rows.first['archived'] == 0,
    'Migration eski kaydı ve varsayılanı korumalı',
  );
}

void main() {
  final directory = Directory.systemTemp.createTempSync('f13_m04_');
  try {
    final empty = sqlite3.open('${directory.path}/empty.db');
    try {
      try {
        migrate(empty);
        throw StateError('Boş V0 reddedilmeliydi');
      } on StateError catch (error) {
        check(
          error.message == 'Unsupported source version: 0',
          'Boş V0 hatası',
        );
      }
      check(
        schemaVersion(empty) == 0 &&
            empty
                .select("SELECT name FROM sqlite_schema WHERE type = 'table'")
                .isEmpty,
        'Boş V0 sessiz kurulamaz',
      );
    } finally {
      empty.close();
    }
    final unversionedPath = '${directory.path}/unversioned.db';
    createV1(unversionedPath);
    final unversioned = sqlite3.open(unversionedPath);
    try {
      unversioned.execute('PRAGMA user_version = 0');
      try {
        migrate(unversioned);
        throw StateError('Mevcut V0 reddedilmeliydi');
      } on StateError catch (error) {
        check(
          error.message == 'Unsupported source version: 0',
          'Mevcut V0 hatası',
        );
      }
      check(
        schemaVersion(unversioned) == 0 && unversioned.autocommit,
        'Mevcut V0 sürümü korunmalı',
      );
      check(
        unversioned.select('SELECT title FROM book').first['title'] ==
                'İnce Kitap' &&
            unversioned.select('PRAGMA table_info(book)').length == 3,
        'Sürümsüz kullanıcı verisi korunmalı',
      );
      print('PASS: empty and existing unversioned databases rejected');
    } finally {
      unversioned.close();
    }
    final path = '${directory.path}/success.db';
    createV1(path);
    final db = sqlite3.open(path);
    try {
      migrate(db);
      checkV2(db);
      db.execute('UPDATE book SET archived = ? WHERE id = ?', [1, 1]);
    } finally {
      db.close();
    }
    final reopened = sqlite3.open(path);
    try {
      migrate(reopened);
      check(schemaVersion(reopened) == 2, 'Tekrar açma sürümü');
      check(
        reopened.select('SELECT archived FROM book').first['archived'] == 1,
        'Tekrar migration kullanıcı verisini sıfırlamamalı',
      );
      print('PASS: V1 -> V2, preserved data/default, reopen idempotency');
      reopened.execute('PRAGMA user_version = 99');
      try {
        migrate(reopened);
        throw StateError('İleri sürüm reddedilmeliydi');
      } on StateError catch (error) {
        check(
          error.message == 'Unsupported future version: 99',
          'İleri sürüm hatası',
        );
        print('EXPECTED: ${error.message}');
      }
      check(
        schemaVersion(reopened) == 99 && reopened.autocommit,
        'İleri sürüm değişmemeli ve transaction kapanmalı',
      );
      check(
        reopened.select('SELECT title, archived FROM book').first['title'] ==
                'İnce Kitap' &&
            reopened.select('SELECT archived FROM book').first['archived'] == 1,
        'İleri sürüm verisi değişmemeli',
      );
    } finally {
      reopened.close();
    }
    final failedPath = '${directory.path}/failure.db';
    createV1(failedPath);
    final failed = sqlite3.open(failedPath);
    try {
      try {
        migrate(failed, injectFailure: true);
        throw StateError('SQL hatası bekleniyordu');
      } on SqliteException catch (error) {
        check(
          error.message.contains('CHECK constraint failed: pages > 0'),
          'Beklenen SQL hatası',
        );
        print('EXPECTED: ${error.message}');
      }
      checkV1(failed);
      check(failed.autocommit, 'Rollback transaction kapatmalı');
    } finally {
      failed.close();
    }
    final retry = sqlite3.open(failedPath);
    try {
      checkV1(retry);
      migrate(retry);
      checkV2(retry);
      print('PASS: rollback schema/data/version, reopen and retry');
      print(
        'SQLite: ${retry.select('SELECT sqlite_version() AS v').first['v']}',
      );
    } finally {
      retry.close();
    }
  } finally {
    directory.deleteSync(recursive: true);
  }
  print('PASS: future version rejected, close, temporary cleanup');
}
