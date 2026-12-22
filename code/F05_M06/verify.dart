import 'dart:convert';
import 'dart:io';

import 'lab.dart';
import 'save.dart';

void check(bool ok, String label) {
  if (!ok) throw StateError(label);
}

FileSystemException fsFailure(void Function() action) {
  try {
    action();
  } on FileSystemException catch (error) {
    return error;
  }
  throw StateError('FileSystemException bekleniyordu');
}

void main(List<String> args) {
  final root = newLab();
  final sep = Platform.pathSeparator;
  final target = File('${root.path}${sep}note.txt');
  final stage = File('${root.path}${sep}note.pending');
  try {
    if (args.single == 'behavior') {
      final events = <String>[];
      saveNote(root, 'İ😀', events);
      check(target.readAsStringSync(encoding: utf8) == 'İ😀', 'Yeni hedef');
      check(!stage.existsSync(), 'Başarı staging yok');
      check(
        events.join('|') == 'staging ayrıldı|açıldı|ilk byte yazıldı|flush tamam|kapandı|commit tamam',
        'Sıra',
      );
      events.clear();
      saveNote(root, 'Çağrı 😀', events);
      check(
        target.readAsStringSync(encoding: utf8) == 'Çağrı 😀',
        'Mevcut hedef replace',
      );
      saveNote(root, 'a', []);
      check(
        target.readAsStringSync(encoding: utf8) == 'a',
        'Tek byte boş ikinci aralık',
      );
      check(encodeNote('a' * 1000).length == 1000, 'Tam metin sınırı');
      final handle = target.openSync();
      handle.closeSync();
      fsFailure(() => handle.lengthSync());
      final partial = File('${root.path}${sep}partial.bin');
      final error = fsFailure(
        () => writeOpen(partial, utf8.encode('İ😀'), [], fault: Fault.write),
      );
      check(error.message == 'ENJEKSIYON: yazma', 'Kısmi hata');
      check(partial.readAsBytesSync().length == 1, 'Gerçek bir byte kaldı');
      try {
        utf8.decode(partial.readAsBytesSync(), allowMalformed: false);
        throw StateError('Eksik UTF-8 reddedilmedi');
      } on FormatException {
        // İlk byte tek başına geçerli UTF-8 değil.
      }
      print('PASS: gerçek replace, UTF-8 turu, kapalı handle ve kısmi byte');
    } else if (args.single == 'risk') {
      try {
        saveNote(root, ' ', []);
        throw StateError('Boş kabul');
      } on FormatException {
        check(
          !target.existsSync() && !stage.existsSync(),
          'Yeni hedefte bozuk girdi dosya oluşturmaz',
        );
      }
      target.writeAsStringSync('ESKİ', encoding: utf8);
      final originalBytes = target.readAsBytesSync();
      for (final text in ['', ' ', 'a' * 1001]) {
        final events = <String>[];
        try {
          saveNote(root, text, events);
          throw StateError('Bozuk girdi kabul edildi');
        } on FormatException {
          check(events.isEmpty, 'Bozuk girdi I/O öncesi');
          check(
            jsonEncode(target.readAsBytesSync()) == jsonEncode(originalBytes),
            'Eski korundu',
          );
          check(!stage.existsSync(), 'Bozuk girdide staging yok');
        }
      }
      for (final fault in [
        Fault.open,
        Fault.write,
        Fault.flush,
        Fault.commit,
      ]) {
        final events = <String>[];
        fsFailure(() => saveNote(root, 'İ😀', events, fault: fault));
        check(
          jsonEncode(target.readAsBytesSync()) == jsonEncode(originalBytes),
          'Commit öncesi eski',
        );
        check(!stage.existsSync(), 'Hata staging temizliği');
        check(!events.contains('commit tamam'), 'Hatada commit yok');
        if (fault == Fault.flush)
          check(!events.contains('flush tamam'), 'Tampon onayı uydurulmaz');
        check(
          events.where((e) => e == 'kapandı').length ==
              (fault == Fault.open ? 0 : 1),
          'Bir kez close',
        );
      }
      final events = <String>[];
      final missing = File('${root.path}${sep}missing${sep}file.txt');
      final openError = fsFailure(() => writeOpen(missing, [65], events));
      print(
        'OS_OPEN: ${openError.message}; kod=${openError.osError?.errorCode}',
      );
      check(events.isEmpty, 'Gerçek edinme hatasında close yok');
      final raw = File('${root.path}${sep}raw.bin');
      final primary = fsFailure(
        () => writeOpen(
          raw,
          [65, 66],
          events,
          fault: Fault.write,
          failClose: true,
        ),
      );
      check(primary.message == 'ENJEKSIYON: yazma', 'Çifte hata önceliği');
      check(
        events.any((e) => e.startsWith('ikincil kapatma hatası:')),
        'İkincil hata kaydı',
      );
      events.clear();
      final closeOnly = fsFailure(
        () => saveNote(root, 'İ😀', events, failClose: true),
      );
      check(
        closeOnly.message == 'ENJEKSIYON: kapatma sonrası',
        'Tek kapatma hatası',
      );
      check(
        !events.contains('commit tamam') && !stage.existsSync(),
        'Close hatasında commit yok',
      );
      check(
        jsonEncode(target.readAsBytesSync()) == jsonEncode(originalBytes),
        'Close hatasında eski',
      );
      events.clear();
      final cleanupPrimary = fsFailure(
        () => saveNote(
          root,
          'İ😀',
          events,
          fault: Fault.write,
          failCleanup: true,
        ),
      );
      check(
        cleanupPrimary.message == 'ENJEKSIYON: yazma',
        'Cleanup primary maskelemez',
      );
      check(stage.existsSync(), 'Başarısız cleanup kalıntısı görünür');
      check(
        events.any((e) => e.startsWith('ikincil cleanup hatası:')),
        'Cleanup raporu',
      );
      final leftover = stage.readAsBytesSync();
      fsFailure(() => saveNote(root, 'YENİ', []));
      check(
        jsonEncode(stage.readAsBytesSync()) == jsonEncode(leftover),
        'Sahipsiz eski staging silinmez',
      );
      stage.deleteSync();
      // Gerçek rename hatası: hedef bir dizin, üretici kod hedefi silmez.
      target.deleteSync();
      final blocked = Directory(target.path)..createSync();
      final sentinel = File('${blocked.path}${sep}keep.txt');
      sentinel.writeAsStringSync('KORU', encoding: utf8);
      events.clear();
      final renameError = fsFailure(() => saveNote(root, 'İ😀', events));
      print(
        'OS_RENAME: ${renameError.message}; kod=${renameError.osError?.errorCode}',
      );
      check(
        sentinel.readAsStringSync(encoding: utf8) == 'KORU',
        'Gerçek rename hatasında dizin korundu',
      );
      check(!stage.existsSync(), 'Gerçek rename hatasında staging temiz');
      print(
        'PASS: doğrulama, 4 hata noktası, edinme/rename OS hataları, çifte hata ve cleanup',
      );
    } else {
      throw ArgumentError('behavior veya risk gerekli');
    }
  } finally {
    removeLab(root);
  }
}
