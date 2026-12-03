import 'dart:js_interop';

@JS('window.open')
external void _windowOpen(String url, String target, String features);

void openExternalUrl(String url) {
  _windowOpen(url, '_blank', 'noopener,noreferrer');
}
