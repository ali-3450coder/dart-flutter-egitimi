import 'dart:async';

Future<void> main() async {
  final first = Completer<String>();
  final second = Completer<String>();
  var visible = '';
  var revision = 0;
  Future<void> load(Future<String> response) async {
    final mine = ++revision;
    final value = await response;
    if (mine == revision) visible = value;
  }

  final a = load(first.future);
  final b = load(second.future);
  second.complete('B');
  await b;
  first.complete('A');
  await a;
  if (visible != 'B') throw StateError('son istek korunmadı');
  print('görünür: $visible');
}
