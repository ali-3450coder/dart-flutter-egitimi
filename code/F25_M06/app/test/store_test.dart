import 'dart:convert';
import 'dart:io';

import 'package:fieldlab_p2/conflict.dart';
import 'package:fieldlab_p2/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sürüm çatışması iki kopyayı korur', () {
    expect(conflictCopies(1, 1, 'yerel', 'uzak'), isNull);
    expect(conflictCopies(1, 2, 'yerel', 'uzak'), (
      local: 'yerel',
      remote: 'uzak',
    ));
  });

  test('Taze SQLite migration, yeniden açma ve atomik geri yükleme', () async {
    final root = await Directory.systemTemp.createTemp('p2-integration-');
    addTearDown(() => root.delete(recursive: true));
    final database = File('${root.path}/notebook.sqlite');
    final adapter = File('storage.py').absolute.path;
    final old = await Process.run('python', [
      '-X',
      'utf8',
      '-B',
      '-c',
      "import sqlite3,sys; c=sqlite3.connect(sys.argv[1]); c.executescript(\"CREATE TABLE entries (id TEXT PRIMARY KEY NOT NULL, title TEXT NOT NULL); INSERT INTO entries VALUES ('old', 'Eski ölçüm'); PRAGMA user_version=1;\"); c.close()",
      database.path,
    ]);
    expect(old.exitCode, 0, reason: old.stderr.toString());
    final store = NotebookStore(database, adapter);
    final migrated = await store.send('read');
    expect(migrated['entries'], [
      {'id': 'old', 'title': 'Eski ölçüm', 'kind': 'note'},
    ]);
    await store.send('add', {
      'id': 'new',
      'title': 'Ölçüm %_',
      'kind': 'experiment',
    });
    final expected = await store.send('attach', {
      'entryId': 'new',
      'label': 'Çıktı',
    });
    final reopened = NotebookStore(database, adapter);
    expect(await reopened.send('read'), expected);
    final backup = File('${root.path}/backup.json');
    await reopened.exportTo(backup);
    expect(jsonDecode(await backup.readAsString()), expected);
    await reopened.send('add', {
      'id': 'extra',
      'title': 'Görev',
      'kind': 'task',
    });
    expect(await reopened.restoreFrom(backup), expected);
    final invalid = File('${root.path}/bad.json');
    await invalid.writeAsString('{');
    await expectLater(reopened.restoreFrom(invalid), throwsFormatException);
    await invalid.writeAsString(
      jsonEncode({
        ...expected,
        'evidence': [
          {'entryId': 'missing', 'label': 'sahipsiz'},
        ],
      }),
    );
    await expectLater(reopened.restoreFrom(invalid), throwsFormatException);
    expect(await reopened.send('read'), expected);
  });

  test('Başlık sınırı ve geçersiz tür gerçek adaptörde reddedilir', () async {
    final root = await Directory.systemTemp.createTemp('p2-limits-');
    addTearDown(() => root.delete(recursive: true));
    final database = File('${root.path}/limits.sqlite');
    final adapter = File('storage.py').absolute.path;
    final store = NotebookStore(database, adapter);

    final accepted = await store.send('add', {
      'id': 'ok',
      'title': 'x' * 80,
      'kind': 'note',
    });
    expect((accepted['entries'] as List).single['title'], 'x' * 80);

    await expectLater(
      store.send('add', {'id': 'too-long', 'title': 'x' * 81, 'kind': 'note'}),
      throwsFormatException,
    );
    await expectLater(
      store.send('add', {'id': 'bad-kind', 'title': 'Ölçüm', 'kind': 'rock'}),
      throwsFormatException,
    );

    final after = await store.send('read');
    expect((after['entries'] as List).length, 1);
  });
}
