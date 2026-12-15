import 'dart:js_interop';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external _Element? getElementById(String id);
  external _Element createElement(String tagName);
  external _Element? get head;
}

extension type _Element._(JSObject _) implements JSObject {
  external set id(String value);
  external set textContent(String value);
  external void setAttribute(String name, String value);
  external void appendChild(_Element child);
}

bool installStyle({required String id, required String css, String? nonce}) {
  if (_document.getElementById(id) != null) return true;
  final head = _document.head;
  if (head == null) return false;
  final style = _document.createElement('style')
    ..id = id
    ..textContent = css;
  if (nonce != null) style.setAttribute('nonce', nonce);
  head.appendChild(style);
  return true;
}
