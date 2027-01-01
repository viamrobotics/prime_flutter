import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'internal/navigation_item_content.dart';
import 'navigation_bar.dart';
import 'window_size_class.dart';

/// The vertical counterpart of [NavigationBar], for the left edge of windows
/// with room beside the content.
///
/// Takes the same [items], [selectedIndex] and [onDestinationSelected], so one
/// set of destinations serves both. Fills the height it is given and pads
/// itself by the left, top and bottom safe areas. Destinations scroll when they
/// do not fit between [leading] and [trailing].
///
/// `AdaptiveScaffold` switches between the two by window width.
class NavigationRail extends StatelessWidget {
  /// The index in [items] of the destination shown as selected.
  final int selectedIndex;

  /// Called with the index of a tapped destination, including the selected one.
  final ValueChanged<int> onDestinationSelected;

  /// The destinations, from top to bottom.
  final List<NavigationBarItemData> items;

  /// Shown above the destinations, e.g. a logo.
  final Widget? leading;

  /// Shown at the bottom of the rail, e.g. an account button.
  final Widget? trailing;

  /// The width of the rail, without the left safe area. Defaults to 88 in an
  /// expanded window and 72 in a narrower one.
  final double? width;

  const NavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
    this.leading,
    this.trailing,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    final insets = MediaQuery.paddingOf(context);
    final effectiveWidth = width ?? (WindowSizeClass.of(context) == WindowSizeClass.expanded ? 88 : 72);

    return Container(
      width: effectiveWidth + insets.left,
      padding: EdgeInsets.only(left: insets.left, top: insets.top, bottom: insets.bottom),
      decoration: BoxDecoration(
        color: colors.surfaceOffset,
        border: Border(right: BorderSide(color: colors.borderSubtle)),
      ),
      child: Column(
        children: [
          if (leading != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: leading),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, item) in items.indexed)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onDestinationSelected(index),
                      child: _RailItem(item: item, isSelected: index == selectedIndex),
                    ),
                ],
              ),
            ),
          ),
          if (trailing != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: trailing),
        ],
      ),
    );
  }
}

class _RailItem extends StatefulWidget {
  final NavigationBarItemData item;
  final bool isSelected;

  const _RailItem({required this.item, required this.isSelected});

  @override
  State<_RailItem> createState() => _RailItemState();
}

class _RailItemState extends State<_RailItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final colors = theme.colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 6),
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? colors.surfaceHighlight
              : _isHovered
              ? colors.surfaceHover
              : null,
          borderRadius: BorderRadius.circular(theme.cornerRadius),
        ),
        child: NavigationItemContent(item: widget.item, isSelected: widget.isSelected),
      ),
    );
  }
}
