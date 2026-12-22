import 'main.dart';

/// `RetryQueue`'yu sarar ve aynı iş kimliğinin ikinci bir teslimde farklı
/// içerikle gelmesini reddeder. Bölüm 5'teki not burada gerçek koda dönüşür:
/// "Aynı kimliğin farklı içerikle kullanılması ayrıca reddedilmeli."
class ContentGuardedQueue {
  ContentGuardedQueue(this._queue);

  final RetryQueue _queue;
  final _seenContent = <String, Object?>{};

  Outcome process(String id, Object? content, bool Function() attempt) {
    final previous = _seenContent[id];
    if (previous != null && previous != content) {
      throw ArgumentError(
        'İş $id farklı içerikle yeniden teslim edildi: $previous -> $content',
      );
    }
    _seenContent[id] = content;
    return _queue.process(id, attempt);
  }
}

void main() {
  final guarded = ContentGuardedQueue(RetryQueue(2));
  print(guarded.process('job-9', 'amount:10', () => true).name);
  print(guarded.process('job-9', 'amount:10', () => true).name);
  try {
    guarded.process('job-9', 'amount:99', () => true);
    print('HATA: farklı içerik kabul edildi');
  } on ArgumentError catch (error) {
    print('reddedildi: ${error.message}');
  }
}
