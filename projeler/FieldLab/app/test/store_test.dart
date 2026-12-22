import 'dart:convert';
import 'dart:io';

import 'package:fieldlab_p2/conflict.dart';
import 'package:fieldlab_p2/store.dart';
import 'package:flutter_test/flutter_test.dart';

class BackupSizeStore extends NotebookStore {
  BackupSizeStore(this.padding) : super(File('unused'), 'unused');

  final String padding;

  @override
  Future<Map<String, dynamic>> send(String action, [Object? data]) async {
    return action == 'export' ? {'x': padding} : (data as Map<String, dynamic>);
  }
}

void main() {
  test('Gerçek adaptör tam 24 MiB yedeği yeni satır eklemeden alır', () async {
    final root = await Directory.systemTemp.createTemp(
      'fieldlab-exact-adapter-',
    );
    addTearDown(() => root.delete(recursive: true));
    const limit = 24 * 1024 * 1024;
    final store = NotebookStore(
      File('${root.path}/db.sqlite'),
      File('storage.py').absolute.path,
    );
    final payload = <String, Object?>{
      'version': 3,
      'entries': [
        {'id': 'a', 'title': 'Sınır', 'kind': 'note'},
      ],
      'evidence': [
        {'entryId': 'a', 'label': ''},
      ],
      'files': [],
    };
    final labelLength = limit - utf8.encode(jsonEncode(payload)).length;
    (payload['evidence'] as List).single['label'] = 'x' * labelLength;
    final backup = File('${root.path}/exact.json');
    final bytes = utf8.encode(jsonEncode(payload));
    expect(bytes.length, limit);
    await backup.writeAsBytes(bytes);
    final restored = await store.restoreFrom(backup);
    expect((restored['evidence'] as List).single['label'].length, labelLength);
    final reopened = await store.send('read');
    expect((reopened['entries'] as List).single['title'], 'Sınır');
    expect((reopened['evidence'] as List).single['label'].length, labelLength);
  });

  test('Yedek sınırı UTF-8 baytına göre ve mevcut yedek korunur', () async {
    final root = await Directory.systemTemp.createTemp(
      'fieldlab-backup-limit-',
    );
    addTearDown(() => root.delete(recursive: true));
    const limit = 24 * 1024 * 1024;
    final exactlyLimit = 'é' * ((limit - 8) ~/ 2);
    final fits = BackupSizeStore(exactlyLimit);
    final oversized = BackupSizeStore('${exactlyLimit}x');
    final path = File('${root.path}/backup.json');
    await expectLater(oversized.exportTo(path), throwsFormatException);
    expect(await path.exists(), isFalse);
    await fits.exportTo(path);
    expect(await path.length(), limit);
    expect((await fits.restoreFrom(path))['x'], exactlyLimit);
    const old = [1, 2, 3];
    await path.writeAsBytes(old);
    await expectLater(oversized.exportTo(path), throwsFormatException);
    expect(await path.readAsBytes(), old);
  });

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
}
