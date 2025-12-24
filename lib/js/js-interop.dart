import 'dart:js_interop';

@JS('window.open')
external JSAny openWindow(String url, String name);

void openInNewTab(String url) {
  openWindow(url, '_blank');
}
