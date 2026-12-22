// Not: demo.py PostgreSQL'e değil, bellek içi SQLite'a bağlanır
// (sqlite3.connect(":memory:")); gerçek bir PostgreSQL sunucusu gerektirmez.
// Bu dosya demo.py'nin
// birebir çevirisi değildir: aynı transactional-rollback ilkesini — tek
// bağlamda iki yazma, ikincisi başarısız olunca ikisinin de geri alınması —
// package:sqlite3 ile Dart'ta, aynı SQLite motorunda kanıtlar.
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

void transfer(Database db, int amount) {
  db.execute('BEGIN');
  try {
    db.execute('UPDATE accounts SET balance = balance - ? WHERE id = ?', [
      amount,
      1,
    ]);
    db.execute('UPDATE accounts SET balance = balance + ? WHERE id = ?', [
      amount,
      2,
    ]);
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}

List<int> balances(Database db) {
  final rows = db.select('SELECT balance FROM accounts ORDER BY id');
  return [for (final row in rows) row['balance'] as int];
}

bool sameList(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  final db = sqlite3.openInMemory();
  try {
    final migration = File('001_accounts.sql').readAsStringSync();
    db.execute(migration);
    transfer(db, 4);
    if (!sameList(balances(db), [6, 4])) {
      throw StateError('İlk transfer sözleşmesi uyuşmadı.');
    }
    try {
      transfer(db, 7);
      throw StateError('Geçersiz bakiye kabul edildi.');
    } on SqliteException {
      if (!sameList(balances(db), [6, 4])) {
        throw StateError('Rollback sözleşmesi uyuşmadı.');
      }
    }
    print('Dart/sqlite3: 6 ve 4 korundu.');
  } finally {
    db.close();
  }
}
