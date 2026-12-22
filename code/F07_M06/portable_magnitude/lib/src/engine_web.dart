import 'dart:js_interop';

@JS('Math.abs')
external JSNumber absolute(JSNumber value);

const platformName = 'js';
int platformMagnitude(int value) => absolute(value.toJS).toDartInt;
