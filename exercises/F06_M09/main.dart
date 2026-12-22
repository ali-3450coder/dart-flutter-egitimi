import 'dart:async';

Future<void> main() async {
  final first = Completer<String>();
  final second = Completer<String>();
  var visible = '';
  Future<void> load(Future<String> response) async {
    visible = await response;
  }

  final a = load(first.future);
  final b = load(second.future);
  second.complete('B');
  await b;
  first.complete('A');
  await a;
  print('görünür: $visible');
}
