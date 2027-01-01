import 'package:flutter/widgets.dart';

/// How much room a layout has, from the width of the window.
///
/// Only the width counts, never the device or its orientation, so an app on a
/// tablet in split screen gets the layout that fits the space it has.
enum WindowSizeClass {
  /// Narrower than [mediumMinWidth]: phones in portrait, narrow split screens.
  compact,

  /// From [mediumMinWidth] up to [expandedMinWidth]: small tablets in portrait.
  medium,

  /// [expandedMinWidth] and wider: tablets in landscape, desktop windows.
  expanded;

  /// The narrowest [medium] window, in logical pixels.
  static const double mediumMinWidth = 600;

  /// The narrowest [expanded] window, in logical pixels.
  static const double expandedMinWidth = 840;

  /// The class of a window [width] logical pixels wide.
  static WindowSizeClass fromWidth(double width) => switch (width) {
    < mediumMinWidth => compact,
    < expandedMinWidth => medium,
    _ => expanded,
  };

  /// The class of the window around [context]. The caller rebuilds when the
  /// window is resized.
  static WindowSizeClass of(BuildContext context) => fromWidth(MediaQuery.sizeOf(context).width);
}
