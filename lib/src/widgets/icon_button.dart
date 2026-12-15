import 'package:flutter/widgets.dart';

import '../theme/prime_color_scheme.dart';
import '../theme/prime_theme.dart';
import 'button.dart';
import 'internal/pressable.dart';
import 'progress.dart';
import 'tooltip.dart';

enum IconButtonVariant { primary, secondary, ghost, ghostOutline, danger, dangerFilled, dark }

/// The size of an [IconButton].
enum IconButtonSize {
  /// 36x36 with a 20px icon, the default.
  medium,

  /// 44x44 with a 20px icon.
  large,

  /// 30x30 with a 16px icon, matching a [ButtonSize.compact] button, for
  /// toolbars and dense rows.
  compact,
}

/// An icon-only button for user triggered actions.
///
/// It takes keyboard focus and is pressed with Enter or Space.
///
/// ```dart
/// IconButton(
///   icon: const Icon(PrimeIcons.trashCanOutline),
///   label: 'Delete',
///   variant: IconButtonVariant.danger,
///   onPressed: () {},
/// )
/// ```
class IconButton extends StatelessWidget {
  /// The icon shown in the button.
  final Widget icon;

  /// Accessible label. Also shown as a tooltip unless [showTooltip] is false.
  final String? label;

  final VoidCallback? onPressed;

  /// Whether the button rejects taps and renders dimmed.
  final bool disabled;

  final IconButtonVariant variant;

  /// [IconButtonSize.medium] is 36x36, [IconButtonSize.large] is 44x44 and
  /// [IconButtonSize.compact] is 30x30.
  final IconButtonSize size;

  /// Replaces the icon with a [Progress] spinner.
  final bool loading;

  /// Whether [label] is surfaced as a tooltip. The tooltip still shows while
  /// [disabled], so a dimmed button can say what it does.
  final bool showTooltip;

  /// The focus node for keyboard focus. One is created when null.
  final FocusNode? focusNode;

  /// Whether to take keyboard focus when first built.
  final bool autofocus;

  const IconButton({
    super.key,
    required this.icon,
    this.label,
    this.onPressed,
    this.disabled = false,
    this.variant = IconButtonVariant.primary,
    this.size = IconButtonSize.medium,
    this.loading = false,
    this.showTooltip = true,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final (dimension, iconSize) = switch (size) {
      IconButtonSize.medium => (36.0, 20.0),
      IconButtonSize.large => (44.0, 20.0),
      IconButtonSize.compact => (30.0, 16.0),
    };

    Widget button = Pressable(
      disabled: disabled,
      onTap: onPressed,
      semanticLabel: label,
      focusable: true,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, hovered, pressed) {
        final colors = _colors(theme.colorScheme, hovered, pressed);
        return AnimatedContainer(
          duration: pressed ? Duration.zero : const Duration(milliseconds: 100),
          width: dimension,
          height: dimension,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(theme.cornerRadius),
            border: Border.all(color: colors.border ?? const Color(0x00000000)),
          ),
          child: IconTheme(
            data: IconThemeData(size: iconSize, color: colors.foreground),
            child: loading ? Progress(size: iconSize == 20 ? 16 : 14, color: colors.foreground) : icon,
          ),
        );
      },
    );

    if (label != null && showTooltip) {
      button = Tooltip(message: label, hoverDelay: const Duration(milliseconds: 500), child: button);
    }
    // A node of its own, so the button is not merged into a banner, toast or row it sits in.
    return Semantics(container: true, child: button);
  }

  ({Color background, Color foreground, Color? border}) _colors(PrimeColorScheme c, bool hovered, bool pressed) {
    const transparent = Color(0x00000000);
    Color scrim(Color base, [Color? tintColor]) {
      final tint = tintColor ?? c.textPrimary;
      if (pressed) return Color.alphaBlend(tint.withValues(alpha: 0.16), base);
      if (hovered) return Color.alphaBlend(tint.withValues(alpha: 0.08), base);
      return base;
    }

    if (disabled) {
      final filled =
          variant == IconButtonVariant.secondary || variant == IconButtonVariant.dangerFilled || variant == IconButtonVariant.dark;
      return (background: filled ? c.surfaceHighlight : transparent, foreground: c.iconDisabled, border: null);
    }

    switch (variant) {
      case IconButtonVariant.primary:
        return (
          background: pressed ? c.surfaceHighlight : (hovered ? c.surfaceHover : transparent),
          foreground: hovered || pressed ? c.textTertiary : c.iconSecondary,
          border: null,
        );
      case IconButtonVariant.ghost:
        return (background: scrim(transparent), foreground: c.textPrimary, border: null);
      case IconButtonVariant.secondary:
        return (
          background: pressed ? c.surfaceHighlight : (hovered ? c.surfaceHover : c.actionNeutralBg),
          foreground: c.textTertiary,
          border: c.borderSubtle,
        );
      case IconButtonVariant.ghostOutline:
        return (background: scrim(transparent), foreground: hovered || pressed ? c.textSecondary : c.iconSecondary, border: c.borderSubtle);
      case IconButtonVariant.danger:
        return (
          background: scrim(transparent, c.statusDangerDark),
          foreground: hovered || pressed ? c.statusDangerDark : c.iconSecondary,
          border: null,
        );
      case IconButtonVariant.dangerFilled:
        return (background: scrim(c.statusDangerLight, c.statusDangerDark), foreground: c.statusDangerDark, border: c.statusDangerMedium);
      case IconButtonVariant.dark:
        return (
          background: pressed ? c.actionPrimaryPressed : (hovered ? c.actionPrimaryHover : c.actionPrimaryBg),
          foreground: c.actionPrimaryFg,
          border: null,
        );
    }
  }
}
