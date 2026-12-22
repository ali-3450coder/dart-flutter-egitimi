import 'dart:js_interop';

@JS('readFixture')
external JSPromise<JSString> _readFixture(JSString key, JSString credentials);

Future<String> readFixture(String key, String credentials) async {
  final result = await _readFixture(key.toJS, credentials.toJS).toDart;
  return result.toDart;
}
