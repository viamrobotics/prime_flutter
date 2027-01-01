import 'package:flutter/widgets.dart';

import '../../theme/prime_theme.dart';
import '../navigation_bar.dart';

/// The icon above its label that `NavigationBar` and `NavigationRail` both draw
/// for a destination, centered in the space it is given.
class NavigationItemContent extends StatelessWidget {
  final NavigationBarItemData item;
  final bool isSelected;

  const NavigationItemContent({super.key, required this.item, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isSelected ? item.selectedIcon ?? item.icon : item.icon,
          color: isSelected ? colors.iconPrimary : colors.iconSecondary,
          size: 24,
        ),
        const SizedBox(height: 2),
        DefaultTextStyle(
          style: theme.textTheme.bodySmall.copyWith(
            fontSize: 12,
            color: isSelected ? colors.textPrimary : colors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          child: item.label ?? const SizedBox.shrink(),
        ),
      ],
    );
  }
}
