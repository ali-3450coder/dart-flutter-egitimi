import 'dart:convert';
import 'dart:io';

class NotebookStore {
  const NotebookStore(this.database, this.adapter);

  static const _backupLimit = 24 * 1024 * 1024;

  final File database;
  final String adapter;

  Future<Map<String, dynamic>> send(String action, [Object? data]) async {
    final process = await Process.start('python', [
      '-X',
      'utf8',
      '-B',
      adapter,
      database.path,
      action,
    ], runInShell: false);
    final output = utf8.decoder.bind(process.stdout).join();
    final errors = utf8.decoder.bind(process.stderr).join();
    process.stdin.add(utf8.encode(jsonEncode(data)));
    await process.stdin.close();
    final status = await process.exitCode;
    final body = await output;
    await errors;
    if (status != 0)
      throw const FormatException('Yerel veri işlemi reddedildi.');
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> attachFile(String entryId, File file) async {
    const limit = 1024 * 1024;
    final input = await file.open();
    late List<int> bytes;
    try {
      bytes = await input.read(limit + 1);
    } finally {
      await input.close();
    }
    if (bytes.length > limit)
      throw const FormatException('Dosya boyutu sınırı.');
    return send('attach-file', {
      'entryId': entryId,
      'name': file.uri.pathSegments.last,
      'content': base64Encode(bytes),
    });
  }

  Future<void> saveFile(String entryId, int id, File target) async {
    final result = await send('download', {'entryId': entryId, 'id': id});
    final bytes = base64Decode(result['content'] as String);
    await target.create(exclusive: true);
    try {
      await target.writeAsBytes(bytes, flush: true);
    } on FileSystemException {
      await target.delete();
      rethrow;
    }
  }

  Future<void> exportTo(File backup) async {
    final data = await send('export');
    final bytes = utf8.encode(jsonEncode(data));
    if (bytes.length > _backupLimit) {
      throw const FormatException('Yedek boyutu sınırı.');
    }
    final directory = await backup.absolute.parent.createTemp(
      '.fieldlab-backup-',
    );
    try {
      final temporary = File('${directory.path}/snapshot.json');
      await temporary.writeAsBytes(bytes, flush: true);
      await temporary.rename(backup.absolute.path);
    } finally {
      await directory.delete(recursive: true);
    }
  }

  Future<Map<String, dynamic>> restoreFrom(File backup) async {
    final input = await backup.open();
    late List<int> bytes;
    try {
      bytes = await input.read(_backupLimit + 1);
    } finally {
      await input.close();
    }
    if (bytes.length > _backupLimit)
      throw const FormatException('Yedek boyutu sınırı.');
    return send('restore', jsonDecode(utf8.decode(bytes)));
  }
}
