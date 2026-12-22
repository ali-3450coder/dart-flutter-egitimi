import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import 'sync.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  final directory = Directory.systemTemp.createTempSync('f13_m06_');
  final localPath = '${directory.path}/local.db';
  final remotePath = '${directory.path}/remote.db';
  var localDb = sqlite3.open(localPath);
  var remoteDb = sqlite3.open(remotePath);
  try {
    localSchema(localDb);
    var local = LocalStore(localDb);
    var receiver = Receiver(remoteDb)..create();
    // INSERT ikinci SQL'dir; trigger yerel UPDATE sonrasında gerçek hata üretir.
    localDb.execute(
      "CREATE TRIGGER fail_insert BEFORE INSERT ON outbox BEGIN SELECT RAISE(ABORT,'outbox blocked'); END",
    );
    try {
      local.edit('rollback', 'Kaybolmamalı');
      throw StateError('İkinci SQL hata vermeliydi');
    } on SqliteException catch (error) {
      check(error.message.contains('outbox blocked'), 'Trigger hatası');
      print('EXPECTED: outbox blocked');
    }
    check(local.title == 'İlk' && local.queued == 0, 'Atomik rollback');
    localDb.execute('DROP TRIGGER fail_insert');
    local.edit('deviceA:1', 'Çevrimdışı');
    check(local.title == 'Çevrimdışı' && local.queued == 1, 'Atomik edit');
    try {
      local.edit('deviceA:2', 'Engelli');
      throw StateError('Pending edit engellenmeli');
    } on StateError catch (error) {
      check(error.message == 'Önce bekleyen işlemi çöz', 'Pending sınırı');
    }
    check(local.sync((a, b, c) => throw Unavailable()) == 'retry', 'Retry');
    check(
      localDb.select('SELECT attempts FROM outbox').first['attempts'] == 1,
      'Deneme sayacı',
    );
    check(
      local.sync((a, b, c) {
            receiver.receive(a, b, c);
            throw Unavailable(); // Alıcı commit etti; yalnız ACK kayboldu.
          }) ==
          'retry',
      'Kayıp ACK',
    );
    check(local.queued == 1 && local.revision == 0, 'ACK yokken silme yok');
    localDb.close();
    remoteDb.close();
    localDb = sqlite3.open(localPath);
    remoteDb = sqlite3.open(remotePath);
    local = LocalStore(localDb);
    receiver = Receiver(remoteDb);
    check(local.sync(receiver.receive) == 'acked', 'Reopen ve duplicate ACK');
    check(local.revision == 1 && local.queued == 0, 'Yerel ACK');
    check(
      remoteDb.select('SELECT revision FROM book').first['revision'] == 1,
      'Duplicate ikinci etki üretmemeli',
    );
    check(remoteDb.select('SELECT * FROM receipt').length == 1, 'Tek receipt');
    check(local.sync(receiver.receive) == 'idle', 'Boş kuyruk');
    try {
      receiver.receive('deviceA:1', 'Başka payload', 0);
      throw StateError('Kimlik çakışması reddedilmeli');
    } on StateError catch (error) {
      check(
        error.message == 'operationId farklı payload ile kullanılamaz',
        'Payload kontrolü',
      );
    }
    print('PASS: atomic rollback, retry, lost ack, reopen, dedup, identity');
    receiver.receive('deviceB:1', 'Uzak düzenleme', 1);
    local.edit('deviceA:2', 'Yerel taslak');
    check(local.sync(receiver.receive) == 'conflict', 'Revision çatışması');
    check(
      local.title == 'Yerel taslak' && local.revision == 1 && local.queued == 1,
      'Conflict taslağı korumalı',
    );
    final attempts = localDb
        .select('SELECT attempts FROM outbox')
        .first['attempts'];
    check(
      local.sync((a, b, c) => throw StateError('Çağrılmamalı')) == 'conflict',
      'Conflict otomatik retry edilmemeli',
    );
    check(
      localDb.select('SELECT attempts FROM outbox').first['attempts'] ==
          attempts,
      'Conflict sayacı',
    );
    local.chooseRemote();
    check(
      local.title == 'Uzak düzenleme' &&
          local.revision == 2 &&
          local.queued == 0,
      'Açık uzak seçim',
    );
    local.edit('deviceA:3', 'Yeni karar');
    check(
      local.sync(receiver.receive) == 'acked' && local.revision == 3,
      'Çatışma sonrası yeni revision',
    );
    print(
      'PASS: revision conflict, draft retained, explicit resolution, next edit',
    );
  } finally {
    localDb.close();
    remoteDb.close();
    directory.deleteSync(recursive: true);
  }
}
