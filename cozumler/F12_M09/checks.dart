import 'dart:async';

import 'subscription.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

class ManualRepository implements SubscriptionRepository {
  final requests = <Completer<void>>[];
  final values = <bool>[];
  @override
  Future<void> save(bool subscribed) {
    values.add(subscribed);
    final request = Completer<void>();
    requests.add(request);
    return request.future;
  }
}

Future<void> main() async {
  final repo = ManualRepository();
  final model = SubscriptionModel(repo);
  final initial = model.state;
  final first = model.toggle();
  check(model.state.subscribed && model.state.pending, 'Anında aday');
  check(!initial.subscribed && !initial.pending, 'Eski snapshot korunur');
  await model.toggle();
  check(repo.requests.length == 1, 'Beklerken ikinci istek yok');
  repo.requests[0].complete();
  await first;
  check(model.state.subscribed && !model.state.pending, 'Onay');
  final failed = model.toggle();
  check(!model.state.subscribed && model.state.pending, 'İkinci aday');
  repo.requests[1].completeError(Exception('private server detail'));
  await failed;
  check(model.state.subscribed && !model.state.pending, 'Rollback');
  check(model.state.message.contains('geri yüklendi'), 'Güvenli hata');
  check(!model.state.message.contains('private'), 'Ham hata sızmaz');
  final retry = model.toggle();
  check(model.state.message.isEmpty, 'Yeni niyet eski hatayı temizler');
  repo.requests[2].complete();
  await retry;
  check(!model.state.subscribed && !model.state.pending, 'Retry başarılı');
  final late = model.toggle();
  final beforeDispose = model.state;
  model.dispose();
  repo.requests[3].complete();
  await late;
  check(identical(model.state, beforeDispose), 'Dispose sonrası değişmez');
  await model.toggle();
  check(repo.requests.length == 4, 'Dispose sonrası istek yok');
  final errorRepo = ManualRepository();
  final errorModel = SubscriptionModel(errorRepo);
  final lateError = errorModel.toggle();
  final beforeError = errorModel.state;
  errorModel.dispose();
  errorRepo.requests.single.completeError(Exception('late'));
  await lateError;
  check(identical(errorModel.state, beforeError), 'Geç hata state yazmaz');
  final record = SubscriptionRecord.fromJson({'subscribed': true});
  check(record.toJson()['subscribed'] == true, 'JSON round trip');
  for (final invalid in [
    <String, Object?>{},
    {'subscribed': 'true'},
    {'subscribed': null},
  ]) {
    var rejected = false;
    try {
      SubscriptionRecord.fromJson(invalid);
    } on FormatException {
      rejected = true;
    }
    check(rejected, 'Bozuk JSON reddedilir');
  }
  check(repo.values.join(',') == 'true,false,false,true', 'Hedef sırası');
  print('PASS: optimistic, rollback, retry, single-flight, lifecycle, JSON');
}
