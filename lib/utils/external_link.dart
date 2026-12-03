import 'external_link_stub.dart'
    if (dart.library.js_interop) 'external_link_web.dart' as impl;

/// Opens an external URL in a new browser tab safely on Flutter Web (JS & Wasm).
void openExternalUrl(String url) => impl.openExternalUrl(url);
