import 'package:flutter/widgets.dart';

/// Internal: marks the scroll view under a Prime `Scrollbar`, so that
/// `PrimeScrollBehavior` does not add a second scrollbar to it.
class ExplicitScrollbarScope extends InheritedWidget {
  const ExplicitScrollbarScope({super.key, required super.child});

  /// Whether the scrollable whose context is [scrollableContext] is the first
  /// one below a Prime `Scrollbar`, which then draws its scrollbar.
  static bool covers(BuildContext scrollableContext) {
    final scope = scrollableContext.getElementForInheritedWidgetOfExactType<ExplicitScrollbarScope>();
    if (scope == null) return false;
    final enclosing = scrollableContext.findAncestorStateOfType<ScrollableState>();
    if (enclosing == null) return true;
    // A scrollable between the scope and this one is the one the Scrollbar follows.
    return scope.depth > (enclosing.context as Element).depth;
  }

  @override
  bool updateShouldNotify(ExplicitScrollbarScope oldWidget) => false;
}
