import 'dart:convert';
import 'dart:io';

class NotebookStore {
  const NotebookStore(this.database, this.adapter);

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
    process.stdin.writeln(jsonEncode(data));
    await process.stdin.close();
    final status = await process.exitCode;
    final body = await output;
    await errors;
    if (status != 0)
      throw const FormatException('Yerel veri işlemi reddedildi.');
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<void> exportTo(File backup) async {
    final data = await send('read');
    await backup.writeAsString(jsonEncode(data), encoding: utf8);
  }

  Future<Map<String, dynamic>> restoreFrom(File backup) async {
    return send(
      'restore',
      jsonDecode(await backup.readAsString(encoding: utf8)),
    );
  }
}
