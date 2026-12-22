import 'dart:io';

import 'note_file.dart';

Future<void> main(List<String> args) async {
  final store = NoteFile(File(args[1]));
  if (args[0] == 'write') {
    await store.write('Çevrimdışı öğreniyorum — İstanbul');
    print('WRITE:$pid');
  } else if (args[0] == 'read') {
    print('READ:$pid:${await store.read()}');
  } else {
    throw ArgumentError('Geçersiz işlem.');
  }
}
