@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

void main() {
  test('disableNativeSelectionOfControlLabels does nothing off the web', () {
    expect(PrimeWeb.disableNativeSelectionOfControlLabels(), isFalse);
  });

  test('the control label rule reaches only control roles inside Flutter views', () {
    final css = PrimeWeb.controlLabelSelectionCss;
    final selectors = css.substring(0, css.indexOf('{')).split(RegExp(r',(?![^(]*\))'));
    expect(selectors, hasLength(2));
    for (final selector in selectors) {
      expect(selector, startsWith('flutter-view flt-semantics-host :is('));
    }
    for (final role in PrimeWeb.controlRoles) {
      expect(css, contains('[role="$role"]'));
    }
    for (final role in ['textbox', 'text', 'heading', 'group', 'dialog', 'slider']) {
      expect(css, isNot(contains('[role="$role"]')));
    }
    expect(css, endsWith('{-webkit-user-select:none;user-select:none}'));
  });
}
