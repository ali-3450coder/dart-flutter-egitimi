import 'fallback.dart' if (dart.library.io) 'native.dart' as adapter;

String readCapability() => adapter.readCapability();
