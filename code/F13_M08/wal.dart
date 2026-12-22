import 'package:sqlite3/sqlite3.dart';

void walProbe(String path) {
  final left = sqlite3.open(path);
  final right = sqlite3.open(path);
  void check(bool condition, String message) {
    if (!condition) throw StateError(message);
  }

  try {
    check(
      left.select('PRAGMA journal_mode=WAL').first.values.first == 'wal',
      'WAL mode',
    );
    left.execute('CREATE TABLE counter(id INTEGER PRIMARY KEY)');
    left.execute('INSERT INTO counter VALUES(1)');
    left.execute('PRAGMA busy_timeout=0');
    right.execute('PRAGMA busy_timeout=0');
    left.execute('BEGIN');
    check(left.select('SELECT * FROM counter').length == 1, 'İlk snapshot');
    right.execute('INSERT INTO counter VALUES(2)');
    check(
      left.select('SELECT * FROM counter').length == 1,
      'Reader snapshot sabit',
    );
    try {
      left.execute('INSERT INTO counter VALUES(3)');
      throw StateError('Eski snapshot writer olamamalı');
    } on SqliteException catch (error) {
      check(error.extendedResultCode == 517, 'SQLITE_BUSY_SNAPSHOT');
    }
    left.execute('ROLLBACK');
    left.execute('BEGIN IMMEDIATE');
    try {
      right.execute('BEGIN IMMEDIATE');
      throw StateError('İkinci writer engellenmeli');
    } on SqliteException catch (error) {
      check(error.resultCode == 5, 'SQLITE_BUSY');
    }
    left.execute('ROLLBACK');
    right.execute('INSERT INTO counter VALUES(3)');
    check(left.select('SELECT * FROM counter').length == 3, 'Yeni snapshot');
    print(
      'PASS: WAL reader snapshot, stale upgrade 517, single writer busy 5, recovery',
    );
  } finally {
    right.close();
    left.close();
  }
}
