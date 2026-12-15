import 'package:flutter/widgets.dart';

import '../theme/prime_color_scheme.dart';
import '../theme/prime_theme.dart';
import 'progress.dart';

enum BadgeVariant {
  success,
  danger,
  warning,
  info,
  neutral,

  /// Work that has not started or finished, in purple.
  pending,

  /// Work under way: info colors with a spinner in place of the icon.
  progress,

  /// A muted, bordered badge for an inactive state.
  inactive,
}

/// A simple Badge widget. Used for labeling items with status or type.
class Badge extends StatelessWidget {
  /// The content to display in the badge.
  final Widget? child;

  /// The variant of the badge. Defaults to [BadgeVariant.neutral].
  final BadgeVariant variant;

  /// Whether to show the background color of the badge. Defaults to true.
  final bool showBackground;

  /// The icon to display in the badge. Defaults to null.
  final Widget? icon;

  /// The size of [icon]. Defaults to 18.
  final double iconSize;

  const Badge({super.key, this.child, this.variant = BadgeVariant.neutral, this.icon, this.showBackground = true, this.iconSize = 18});

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final colors = _getColors(variant, theme.colorScheme);

        return Container(
          padding: showBackground ? EdgeInsets.symmetric(horizontal: 8, vertical: 4) : null,
          decoration: showBackground
              ? BoxDecoration(
                  color: colors.backgroundColor,
                  borderRadius: BorderRadius.circular(4),
                  border: variant == BadgeVariant.inactive ? Border.all(color: theme.colorScheme.borderSubtle) : null,
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (variant == BadgeVariant.progress) ...[
                Progress(size: 14, color: colors.foregroundColor),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                IconTheme(
                  data: IconThemeData(size: iconSize, color: colors.foregroundColor),
                  child: icon!,
                ),
                const SizedBox(width: 8),
              ],
              DefaultTextStyle(
                style: theme.textTheme.label.copyWith(color: colors.foregroundColor),
                child: child ?? const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }

  ({Color backgroundColor, Color foregroundColor}) _getColors(BadgeVariant variant, PrimeColorScheme colorScheme) {
    switch (variant) {
      case BadgeVariant.success:
        return (backgroundColor: colorScheme.statusSuccessLight, foregroundColor: colorScheme.statusSuccessDark);
      case BadgeVariant.danger:
        return (backgroundColor: colorScheme.statusDangerLight, foregroundColor: colorScheme.statusDangerDark);
      case BadgeVariant.warning:
        return (backgroundColor: colorScheme.statusWarningLight, foregroundColor: colorScheme.statusWarningDark);
      case BadgeVariant.info:
        return (backgroundColor: colorScheme.statusInfoLight, foregroundColor: colorScheme.statusInfoDark);
      case BadgeVariant.neutral:
        return (backgroundColor: colorScheme.surfaceHighlight, foregroundColor: colorScheme.textSecondary);
      case BadgeVariant.pending:
        return (backgroundColor: colorScheme.statusPendingLight, foregroundColor: colorScheme.statusPendingDark);
      case BadgeVariant.progress:
        return (backgroundColor: colorScheme.statusInfoLight, foregroundColor: colorScheme.statusInfoDark);
      case BadgeVariant.inactive:
        return (backgroundColor: colorScheme.surfaceOffset, foregroundColor: colorScheme.textPrimary);
    }
  }
}
