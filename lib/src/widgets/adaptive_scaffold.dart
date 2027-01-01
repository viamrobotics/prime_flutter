import 'package:flutter/widgets.dart';

import 'navigation_bar.dart';
import 'navigation_rail.dart';
import 'prime_scaffold.dart';
import 'window_size_class.dart';

/// A [Scaffold] whose top-level navigation suits the width of the window: a
/// [NavigationBar] under the body when it is compact, and a full-height
/// [NavigationRail] to the left when it is wider.
///
/// The [body] keeps its state when the window changes size class, such as when
/// a tablet is rotated.
class AdaptiveScaffold extends StatelessWidget {
  /// The destinations, shown in the bar or the rail.
  final List<NavigationBarItemData> items;

  /// The index in [items] of the destination shown as selected.
  final int selectedIndex;

  /// Called with the index of a tapped destination. The caller updates
  /// [selectedIndex] and [body].
  final ValueChanged<int> onDestinationSelected;

  /// The content of the selected destination.
  final Widget body;

  /// Shown above the [body], beside the rail rather than over it.
  final PreferredSizeWidget? appBar;

  /// Shown at the top of the rail. Not shown in a compact window.
  final Widget? railLeading;

  /// Shown at the bottom of the rail. Not shown in a compact window.
  final Widget? railTrailing;

  /// A button floating over the bottom end corner of the [body].
  final Widget? floatingActionButton;

  const AdaptiveScaffold({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.railLeading,
    this.railTrailing,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final showRail = WindowSizeClass.of(context) != WindowSizeClass.compact;

    return Row(
      textDirection: TextDirection.ltr,
      children: [
        if (showRail)
          NavigationRail(
            items: items,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            leading: railLeading,
            trailing: railTrailing,
          ),
        Expanded(
          // Without the key, the rail coming or going rebuilds the body from scratch.
          key: const ValueKey('content'),
          child: MediaQuery.removePadding(
            context: context,
            removeLeft: showRail,
            child: Scaffold(
              appBar: appBar,
              floatingActionButton: floatingActionButton,
              bottomNavigationBar: showRail
                  ? null
                  : NavigationBar(items: items, selectedIndex: selectedIndex, onDestinationSelected: onDestinationSelected),
              body: body,
            ),
          ),
        ),
      ],
    );
  }
}
