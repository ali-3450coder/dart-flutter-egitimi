import 'dart:convert';
import 'dart:io';

import 'lab.dart';

enum Fault { none, open, write, flush, commit }

List<int> encodeNote(String text) {
  if (text.trim().isEmpty || text.length > 1000) {
    throw FormatException('Not boş olamaz; en fazla 1000 kod birimi');
  }
  return utf8.encode(text);
}

void writeOpen(
  File file,
  List<int> bytes,
  List<String> events, {
  Fault fault = Fault.none,
  bool failClose = false,
}) {
  if (bytes.isEmpty) throw ArgumentError('Byte listesi boş olamaz');
  if (fault == Fault.open) throw FileSystemException('ENJEKSIYON: açma');
  Object? primary = null;
  final handle = file.openSync(mode: FileMode.write);
  try {
    events.add('açıldı');
    handle.writeFromSync(bytes, 0, 1);
    events.add('ilk byte yazıldı');
    if (fault == Fault.write) throw FileSystemException('ENJEKSIYON: yazma');
    handle.writeFromSync(bytes, 1, bytes.length);
    if (fault == Fault.flush)
      throw FileSystemException('ENJEKSIYON: flush öncesi');
    handle.flushSync();
    events.add('flush tamam');
  } catch (error) {
    primary = error;
    rethrow;
  } finally {
    try {
      handle.closeSync();
      events.add('kapandı');
      if (failClose) throw FileSystemException('ENJEKSIYON: kapatma sonrası');
    } catch (closeError) {
      if (primary == null) rethrow;
      events.add('ikincil kapatma hatası: $closeError');
    }
  }
}

void saveNote(
  Directory root,
  String text,
  List<String> events, {
  Fault fault = Fault.none,
  bool failClose = false,
  bool failCleanup = false,
}) {
  final bytes = encodeNote(text);
  final sep = Platform.pathSeparator;
  final target = File('${root.path}${sep}note.txt');
  final stage = File('${root.path}${sep}note.pending');
  var ownsStage = false;
  Object? primary = null;
  try {
    stage.createSync(exclusive: true);
    ownsStage = true;
    events.add('staging ayrıldı');
    writeOpen(stage, bytes, events, fault: fault, failClose: failClose);
    if (fault == Fault.commit)
      throw FileSystemException('ENJEKSIYON: commit öncesi');
    stage.renameSync(target.path);
    ownsStage = false;
    events.add('commit tamam');
  } catch (error) {
    primary = error;
    rethrow;
  } finally {
    if (ownsStage) {
      try {
        if (failCleanup) throw FileSystemException('ENJEKSIYON: cleanup');
        stage.deleteSync();
        events.add('staging silindi');
      } catch (cleanupError) {
        if (primary == null) rethrow;
        events.add('ikincil cleanup hatası: $cleanupError');
      }
    }
  }
}

void main() {
  final root = newLab();
  try {
    final events = <String>[];
    saveNote(root, 'İ😀', events);
    final target = File('${root.path}${Platform.pathSeparator}note.txt');
    print('Not: ${target.readAsStringSync(encoding: utf8)}');
    print('Commit görüldü: ${events.contains('commit tamam')}');
  } finally {
    removeLab(root);
  }
}
