@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

@JS('document.querySelectorAll')
external _NodeList _querySelectorAll(String selector);

extension type _NodeList._(JSObject _) implements JSObject {
  external int get length;
}

void main() {
  test('disableNativeSelectionOfControlLabels installs one style element, once', () {
    expect(PrimeWeb.disableNativeSelectionOfControlLabels(), isTrue);
    expect(PrimeWeb.disableNativeSelectionOfControlLabels(nonce: 'abc'), isTrue);
    expect(_querySelectorAll('head style#${PrimeWeb.controlLabelStyleId}').length, 1);
  });
}
