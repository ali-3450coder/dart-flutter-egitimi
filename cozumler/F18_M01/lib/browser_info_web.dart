import 'dart:js_interop';

@JS('navigator.language')
external JSString get _browserLanguage;

String readBrowserLanguage() => _browserLanguage.toDart;
