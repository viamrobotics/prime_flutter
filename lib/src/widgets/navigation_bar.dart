import 'package:flutter/widgets.dart';
import '../theme/prime_theme.dart';

/// A navigation bar widget. Used to navigate between different destinations.
class NavigationBar extends StatelessWidget implements PreferredSizeWidget {
  /// The index of the currently selected destination.
  final int selectedIndex;

  /// The callback function to be called when a destination is selected.
  final ValueChanged<int> onDestinationSelected;

  /// The list of navigation bar items, used to render the navigation bar.
  final List<NavigationBarItemData> items;

  const NavigationBar({super.key, required this.selectedIndex, required this.onDestinationSelected, required this.items});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        // Extend the bar's background through the bottom safe area (e.g. iOS home indicator)
        // so the area below the items matches the bar instead of showing the scaffold background.
        final bottomInset = MediaQuery.paddingOf(context).bottom;

        return Container(
          height: 60 + bottomInset,
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceOffset,
            border: Border(top: BorderSide(color: theme.colorScheme.borderSubtle, width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == selectedIndex;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onDestinationSelected(index),
                  child: SelectionContainer.disabled(
                    child: _NavBarItemRenderer(item: item, isSelected: isSelected),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class NavigationBarItemData {
  final IconData icon;
  final Widget? label;
  final IconData? selectedIcon;

  const NavigationBarItemData({required this.icon, this.label, this.selectedIcon});
}

class _NavBarItemRenderer extends StatefulWidget {
  final NavigationBarItemData item;
  final bool isSelected;

  const _NavBarItemRenderer({required this.item, required this.isSelected});

  @override
  State<_NavBarItemRenderer> createState() => _NavBarItemRendererState();
}

class _NavBarItemRendererState extends State<_NavBarItemRenderer> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    final typography = PrimeTheme.of(context).textTheme;

    final iconColor = widget.isSelected ? colors.iconPrimary : colors.iconSecondary;
    final textColor = widget.isSelected ? colors.textPrimary : colors.textSecondary;
    final iconData = (widget.isSelected && widget.item.selectedIcon != null) ? widget.item.selectedIcon! : widget.item.icon;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Container(
        color: _isHovered ? colors.surfaceHighlight : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconData, color: iconColor, size: 24),
            const SizedBox(height: 2),
            DefaultTextStyle(
              style: typography.bodySmall.copyWith(
                fontSize: 12,
                color: textColor,
                fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              child: widget.item.label ?? const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
