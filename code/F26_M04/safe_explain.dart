import 'main.dart';

Explanation? safeExplain(String eventId, Set<String> visible, Adapter adapter) {
  try {
    return explain(eventId, visible, adapter);
  } on Object {
    return null;
  }
}

void main() {
  Adapter crashing(String _) => throw StateError('Yerel adaptör çöktü.');

  try {
    explain('a', {'a'}, crashing);
  } on StateError catch (error) {
    print('explain() istisnayı dışarı verdi: ${error.message}');
  }

  final guarded = safeExplain('a', {'a'}, crashing);
  print('safeExplain() sonucu: $guarded');
}
