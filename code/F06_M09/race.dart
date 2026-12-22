import 'dart:async';

class SearchView {
  String text = '';
  int version = 0;

  Future<void> load(Future<String> response, {required bool guarded}) async {
    final ticket = ++version;
    final value = await response;
    if (!guarded || ticket == version) {
      text = value;
    }
  }
}

Future<String> scenario(bool guarded) async {
  final view = SearchView();
  final oldResponse = Completer<String>();
  final newResponse = Completer<String>();
  final oldTask = view.load(oldResponse.future, guarded: guarded);
  final newTask = view.load(newResponse.future, guarded: guarded);
  newResponse.complete('yeni');
  await newTask;
  oldResponse.complete('eski');
  await oldTask;
  return view.text;
}

void requireLatest(String value) {
  if (value != 'yeni') throw StateError('eski yanıt görünümü ezdi');
}

Future<void> main() async {
  final broken = await scenario(false);
  try {
    requireLatest(broken);
    throw StateError('RED hatayı yakalayamadı');
  } on StateError catch (error) {
    if (broken == 'yeni') rethrow;
    print('RED: $error');
  }
  for (var attempt = 0; attempt < 20; attempt++) {
    requireLatest(await scenario(true));
  }
  print('GREEN: yeni (20 deterministik tekrar)');
}
