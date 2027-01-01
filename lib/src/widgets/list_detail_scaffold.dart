import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'window_size_class.dart';

/// A list and the detail of its selected item: side by side in an expanded
/// window, one at a time in a narrower one.
///
/// Holds no selection and does no navigation. The caller passes the [detail] of
/// the selected item, or null when nothing is selected, and in a narrower window
/// handles going back by passing null again.
///
/// The [list] stays mounted while the [detail] covers it, and both keep their
/// state when the window changes size class. Needs a bounded width and height,
/// and draws no background of its own.
class ListDetailScaffold extends StatelessWidget {
  /// The items to choose from. Shown alone in a narrower window while [detail]
  /// is null.
  final Widget list;

  /// The selected item, or null when there is none. Replaces the [list] in a
  /// narrower window.
  ///
  /// Key it by item if its state should not carry over from one to the next.
  final Widget? detail;

  /// Fills the detail side of an expanded window while [detail] is null.
  final Widget? emptyDetail;

  /// The width of the [list] in an expanded window, without the left safe area.
  final double listWidth;

  const ListDetailScaffold({super.key, required this.list, required this.detail, this.emptyDetail, this.listWidth = 320});

  @override
  Widget build(BuildContext context) {
    final sideBySide = WindowSizeClass.of(context) == WindowSizeClass.expanded;
    final listExtent = listWidth + MediaQuery.paddingOf(context).left;

    Widget detailPane(Widget child, {Key? key}) => Positioned(
      key: key,
      left: sideBySide ? listExtent + 1 : 0,
      right: 0,
      top: 0,
      bottom: 0,
      child: MediaQuery.removePadding(context: context, removeLeft: sideBySide, child: child),
    );

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: sideBySide ? null : 0,
          width: sideBySide ? listExtent : null,
          top: 0,
          bottom: 0,
          child: Visibility(
            visible: sideBySide || detail == null,
            maintainState: true,
            child: MediaQuery.removePadding(context: context, removeRight: sideBySide, child: list),
          ),
        ),
        if (detail != null)
          detailPane(detail!, key: const ValueKey('detail'))
        else if (sideBySide && emptyDetail != null)
          detailPane(emptyDetail!),
        if (sideBySide)
          Positioned(
            left: listExtent,
            width: 1,
            top: 0,
            bottom: 0,
            child: ColoredBox(color: PrimeTheme.of(context).colorScheme.borderSubtle),
          ),
      ],
    );
  }
}
