import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'store.dart';

/// `main.py` ile aynı senaryo: v1 şemasını yükselt, bağlantıyı kapatıp
/// yeniden aç, joker-literal arama yap ve JSON dışa aktarımını doğrula.
void main() {
  final work = Directory.systemTemp.createTempSync('fieldlab-dart-');
  try {
    final dbPath = '${work.path}${Platform.pathSeparator}fieldlab.sqlite';
    final schemaFile = File.fromUri(Platform.script.resolve('v1.sql'));
    final schema = schemaFile.readAsStringSync(encoding: utf8);

    var db = sqlite3.open(dbPath);
    db.execute(schema);
    migrate(db);
    db.execute('BEGIN');
    db.execute('UPDATE entries SET kind = ? WHERE id = ?', ['experiment', 'e']);
    db.execute('UPDATE entries SET kind = ? WHERE id = ?', ['task', 't']);
    db.execute('INSERT INTO evidence VALUES (?, ?)', ['e', 'Ölçüm']);
    db.execute('COMMIT');
    db.close();

    db = sqlite3.open(dbPath);
    migrate(db);

    final version = db.select('PRAGMA user_version').first.values.first;
    if (version != 2) {
      throw StateError('PRAGMA user_version 2 olmalıydı: $version');
    }

    final underscoreWild = search(db, '%_');
    final singleUnderscore = search(db, '_');
    final bang = search(db, '!');
    const expectedRow = ('n', 'Not %_ Türkçe', 'note');
    if (underscoreWild.length != 1 || underscoreWild.single != expectedRow) {
      throw StateError('search(%_) beklenmeyen sonuç: $underscoreWild');
    }
    if (singleUnderscore.length != 1 ||
        singleUnderscore.single != expectedRow) {
      throw StateError('search(_) beklenmeyen sonuç: $singleUnderscore');
    }
    if (bang.isNotEmpty) {
      throw StateError('search(!) boş olmalıydı: $bang');
    }

    final data = exportJson(db);
    if (!data.contains('Türkçe')) {
      throw StateError('Dışa aktarımda Türkçe metin kayboldu.');
    }
    final exportedFile = File(
      '${work.path}${Platform.pathSeparator}backup.json',
    );
    exportedFile.writeAsStringSync(data, encoding: utf8);
    final reread = jsonDecode(exportedFile.readAsStringSync(encoding: utf8));
    final expected = {
      'version': 2,
      'entries': [
        {'id': 'e', 'title': 'Deney', 'kind': 'experiment'},
        {'id': 'n', 'title': 'Not %_ Türkçe', 'kind': 'note'},
        {'id': 't', 'title': 'Görev', 'kind': 'task'},
      ],
      'evidence': [
        {'entryId': 'e', 'label': 'Ölçüm'},
      ],
    };
    if (!_deepEquals(reread, expected)) {
      throw StateError('JSON geri okuma beklenenle uyuşmadı: $reread');
    }

    var rejected = false;
    try {
      db.execute('BEGIN');
      db.execute('INSERT INTO evidence VALUES (?, ?)', ['missing', 'saha']);
      db.execute('COMMIT');
    } on SqliteException {
      db.execute('ROLLBACK');
      rejected = true;
    }
    if (!rejected) {
      throw StateError('Sahipsiz kanıt kabul edildi.');
    }
    final evidenceCount = db
        .select('SELECT count(*) FROM evidence')
        .first
        .values
        .first;
    if (evidenceCount != 1) {
      throw StateError('Kanıt sayısı değişti: $evidenceCount');
    }

    db.close();
    print('SQLite v2, yeniden açma, arama ve JSON aktarımı doğrulandı.');
  } finally {
    work.deleteSync(recursive: true);
  }
}

bool _deepEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !_deepEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}
