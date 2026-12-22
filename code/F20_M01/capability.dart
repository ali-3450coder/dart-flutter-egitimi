import 'fallback.dart'
    if (dart.library.io) 'native.dart'
    if (dart.library.js_interop) 'web.dart'
    as adapter;

String readCapability() => adapter.readCapability();
