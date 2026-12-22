import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'cache.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  final directory = Directory.systemTemp.createTempSync('f13_m05_');
  final path = '${directory.path}/cache.db';
  var now = 10000;
  var calls = 0;
  var unavailable = false;
  Map<String, Object?> payload = {'title': 'İnce Kitap'};
  Future<Map<String, Object?>> remote() async {
    calls++;
    if (unavailable) throw RemoteUnavailable();
    return payload;
  }

  try {
    final db = sqlite3.open(path);
    try {
      createSchema(db);
      final cache = BookCache(db, remote, () => now);
      final first = await cache.read();
      check(
        first.source == 'refetched' && first.title == 'İnce Kitap',
        'İlk fetch',
      );
      now = 10999;
      final fresh = await cache.read();
      check(
        fresh.source == 'fresh-cache' && !fresh.stale && calls == 1,
        'TTL öncesi fresh cache',
      );
      now = 11000;
      payload = {'title': 'Yeni Kitap'};
      final boundary = await cache.read();
      check(
        boundary.source == 'refetched' &&
            calls == 2 &&
            boundary.title == 'Yeni Kitap',
        'TTL sınırında refetch gerekli',
      );
      now = 12000;
      unavailable = true;
      final expiredFallback = await cache.read();
      check(
        expiredFallback.stale && cache.peek()!.savedAt == 11000,
        'Süresi dolmuş remote hatası cache yaşını yenilememeli',
      );
      now = 11000;
      cache.invalidate();
      unavailable = true;
      final fallback = await cache.read();
      check(
        fallback.stale &&
            fallback.source == 'stale-cache' &&
            fallback.title == 'Yeni Kitap' &&
            !cache.peek()!.valid,
        'Invalidation ve fallback cache korunmalı',
      );
      check(cache.peek()!.savedAt == 11000, 'Hata yaşı yenilememeli');
      unavailable = false;
      payload = {};
      try {
        await cache.read();
        throw StateError('Eksik remote reddedilmeliydi');
      } on FormatException catch (error) {
        check(
          error.message == 'Remote title geçerli metin olmalı',
          'Eksik veri',
        );
      }
      payload = {'title': 42};
      try {
        await cache.read();
        throw StateError('Yanlış tip reddedilmeliydi');
      } on FormatException catch (error) {
        check(
          error.message == 'Remote title geçerli metin olmalı',
          'Yanlış tip',
        );
      }
      payload = {'title': '   '};
      try {
        await cache.read();
        throw StateError('Boş title reddedilmeliydi');
      } on FormatException catch (error) {
        check(error.message == 'Remote title geçerli metin olmalı', 'Boş veri');
      }
      check(
        cache.peek()!.title == 'Yeni Kitap' &&
            cache.peek()!.savedAt == 11000 &&
            !cache.peek()!.valid,
        'Bozuk remote iyi cache ezmemeli',
      );
      print(
        'PASS: fresh, exact TTL expiry, invalidate, stale fallback, validation',
      );
      payload = {'title': 'Yazılamayan'};
      db.execute('PRAGMA query_only = ON');
      try {
        await cache.read();
        throw StateError('Yerel yazma hatası gizlenmemeli');
      } on SqliteException catch (error) {
        check(error.message.contains('readonly'), 'Readonly hata sınıfı');
        print('EXPECTED: ${error.message}');
      } finally {
        db.execute('PRAGMA query_only = OFF');
      }
      check(cache.peek()!.title == 'Yeni Kitap', 'Yazma hatası cache korumalı');
      payload = {'title': 'Kalıcı Kitap'};
      await cache.read();
      now = 10000;
      unavailable = true;
      check((await cache.read()).stale, 'Geri saat cache fresh sayılmamalı');
      check(
        cache.peek()!.savedAt == 11000,
        'Geri saat metadata değiştirmemeli',
      );
    } finally {
      db.close();
    }
    final reopened = sqlite3.open(path);
    try {
      createSchema(reopened);
      final cache = BookCache(reopened, remote, () => now);
      final result = await cache.read();
      check(
        result.title == 'Kalıcı Kitap' && result.stale,
        'Reopen başarısız remote ile kalıcı cache',
      );
      cache.invalidate();
      check(!cache.peek()!.valid, 'Persist invalidation');
    } finally {
      reopened.close();
    }
    final again = sqlite3.open(path);
    try {
      check(
        !BookCache(again, remote, () => now).peek()!.valid,
        'Invalidation tekrar açmada korunmalı',
      );
    } finally {
      again.close();
    }
    final empty = sqlite3.open('${directory.path}/empty.db');
    try {
      createSchema(empty);
      final cache = BookCache(empty, remote, () => now);
      try {
        await cache.read();
        throw StateError('Cache yokken remote hatası taşınmalı');
      } on RemoteUnavailable {
        check(cache.peek() == null, 'Boş cache boş kalmalı');
      }
      try {
        BookCache(empty, remote, () => now, ttlMs: 0);
        throw StateError('Sıfır TTL reddedilmeli');
      } on ArgumentError catch (error) {
        check(error.message == 'TTL pozitif olmalı', 'TTL doğrulama');
      }
    } finally {
      empty.close();
    }
  } finally {
    directory.deleteSync(recursive: true);
  }
  print(
    'PASS: write failure visible, backward clock, reopen, empty failure, cleanup',
  );
}
