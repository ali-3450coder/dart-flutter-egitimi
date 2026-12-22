import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

/// `store.py` ile aynı sözleşme: eski v1 şemayı v2'ye yükselt,
/// joker-güvenli arama yap ve UTF-8 JSON dışa aktar.
void migrate(Database db) {
  db.execute("PRAGMA foreign_keys = ON");
  final version = db.select('PRAGMA user_version').first.values.first as int;
  if (version == 2) {
    return;
  }
  if (version != 1) {
    throw StateError('Veritabanı sürümü desteklenmiyor.');
  }
  db.execute('BEGIN');
  try {
    db.execute(
      "ALTER TABLE entries ADD COLUMN kind TEXT NOT NULL DEFAULT 'note'",
    );
    db.execute('''
      CREATE TABLE evidence (
        entry_id TEXT NOT NULL REFERENCES entries(id),
        label TEXT NOT NULL CHECK (length(trim(label)) > 0)
      )
    ''');
    db.execute('PRAGMA user_version = 2');
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}

List<(String, String, String)> search(Database db, String term) {
  final literal = term
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');
  final rows = db.select(
    '''
      SELECT id, title, kind FROM entries
      WHERE title LIKE ? ESCAPE '!' ORDER BY id
    ''',
    ['%$literal%'],
  );
  return [
    for (final row in rows)
      (row['id'] as String, row['title'] as String, row['kind'] as String),
  ];
}

String exportJson(Database db) {
  final entries = db.select('SELECT id, title, kind FROM entries ORDER BY id');
  final evidence = db.select(
    'SELECT entry_id, label FROM evidence ORDER BY rowid',
  );
  final payload = {
    'version': 2,
    'entries': [
      for (final row in entries)
        {'id': row['id'], 'title': row['title'], 'kind': row['kind']},
    ],
    'evidence': [
      for (final row in evidence)
        {'entryId': row['entry_id'], 'label': row['label']},
    ],
  };
  return jsonEncode(payload);
}
