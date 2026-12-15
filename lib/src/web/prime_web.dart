import 'control_label_style_stub.dart' if (dart.library.js_interop) 'control_label_style_web.dart' as style;

/// Settings for Prime apps on the Flutter web.
abstract final class PrimeWeb {
  /// The id of the `<style>` element that
  /// [disableNativeSelectionOfControlLabels] adds to the page's `<head>`.
  static const String controlLabelStyleId = 'prime-flutter-control-label-selection';

  /// The interactive roles whose text [controlLabelSelectionCss] covers.
  static const List<String> controlRoles = [
    'button',
    'tab',
    'switch',
    'checkbox',
    'radio',
    'menuitem',
    'menuitemcheckbox',
    'menuitemradio',
    'option',
    'link',
  ];

  /// The rule [disableNativeSelectionOfControlLabels] installs. It reaches only
  /// semantics elements inside Flutter views, not the host page or platform
  /// views. Add it yourself where a `<head>` style does not reach, such as a
  /// Flutter view inside a shadow root.
  static final String controlLabelSelectionCss = () {
    final roles = controlRoles.map((role) => '[role="$role"]').join(',');
    final controls = 'flutter-view flt-semantics-host :is($roles)';
    return '$controls,$controls *{-webkit-user-select:none;user-select:none}';
  }();

  /// Stops the browser selecting the text of buttons, tabs, switches and other
  /// controls when the user drags across the page.
  ///
  /// With semantics enabled (for example with
  /// `SemanticsBinding.instance.ensureSemantics()`, so that find-in-page can
  /// match the app's text), Flutter web puts every label into the page as
  /// text. The browser's own selection then picks up control labels on a
  /// drag, even though Prime keeps them out of a `SelectionArea`. This adds a
  /// stylesheet that makes the text of elements with a control role
  /// ([controlRoles]) unselectable, in every Flutter view on the page.
  ///
  /// Find-in-page still finds the labels, screen readers still read them, and
  /// other text stays selectable. Calling it again does nothing. Off the web
  /// it does nothing. Pass [nonce] when the page's Content Security Policy
  /// requires one for inline styles.
  ///
  /// Returns whether the stylesheet is on the page.
  static bool disableNativeSelectionOfControlLabels({String? nonce}) =>
      style.installStyle(id: controlLabelStyleId, css: controlLabelSelectionCss, nonce: nonce);
}
