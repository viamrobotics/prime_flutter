import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'internal/pressable.dart';
import 'prime_icons.dart';
import 'progress.dart';
import 'tooltip.dart';

enum PillVariant { base, dark, info, warning }

/// A compact token for displaying one item of a list, optionally removable.
///
/// For a selectable filter chip, use [FilterPill] instead.
///
/// ```dart
/// Pill(value: 'Chocolate chip', onRemove: (value) => remove(value))
/// ```
class Pill extends StatelessWidget {
  /// The text in the pill.
  final String value;

  final PillVariant variant;

  /// When set, the text behaves as a link.
  final VoidCallback? onTap;

  /// A readonly pill has no remove button.
  final bool readOnly;

  final bool disabled;

  /// Whether to show a remove button (when not [readOnly]).
  final bool removable;

  /// Optional leading icon. Gives the pill an outlined look.
  final IconData? icon;

  /// Tooltip for [icon].
  final String? iconTooltip;

  final Color? iconColor;

  final ValueChanged<String>? onRemove;

  const Pill({
    super.key,
    required this.value,
    this.variant = PillVariant.base,
    this.onTap,
    this.readOnly = false,
    this.disabled = false,
    this.removable = true,
    this.icon,
    this.iconTooltip,
    this.iconColor,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final c = theme.colorScheme;
    final hasIcon = icon != null;

    Color background = hasIcon ? c.surfaceOffset : c.surfaceHover;
    Color? border = hasIcon ? c.borderSubtle : null;
    Color foreground = c.textPrimary;
    Color removeColor = c.iconSecondary;
    Color removeHover = c.textPrimary;

    switch (variant) {
      case PillVariant.base:
        break;
      case PillVariant.dark:
        if (hasIcon) {
          // A softer inverse surface: the inverse text color mixed into it.
          background = Color.alphaBlend(c.textInverse.withValues(alpha: 0.45), c.surfaceInverse);
          border = Color.alphaBlend(c.textInverse.withValues(alpha: 0.25), c.surfaceInverse);
          foreground = c.textInverse;
        }
        removeColor = hasIcon ? c.textInverse.withValues(alpha: 0.85) : removeColor;
        removeHover = hasIcon ? c.textInverse : removeHover;
      case PillVariant.info:
        background = c.statusInfoLight;
        border = c.statusInfoMedium;
        foreground = c.statusInfoDark;
        removeColor = c.statusInfoDark;
        removeHover = c.statusInfoMedium;
      case PillVariant.warning:
        background = c.statusWarningLight;
        border = c.statusWarningMedium;
        foreground = c.statusWarningDark;
        removeColor = c.statusWarningDark;
        removeHover = c.statusWarningMedium;
    }
    if (disabled || readOnly) {
      background = c.surfaceHighlight;
      foreground = c.textPlaceholder;
    }

    final textStyle = theme.textTheme.bodySmall.copyWith(fontSize: 12, height: 1.3, color: foreground);
    Widget? leading;
    if (hasIcon) {
      leading = Icon(icon, size: 14, color: iconColor ?? (variant == PillVariant.dark ? c.textInverse : c.iconSecondary));
      if (iconTooltip != null) leading = Tooltip(message: iconTooltip, child: leading);
    }

    final label = Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: textStyle);
    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.forbidden : MouseCursor.defer,
      child: Container(
        constraints: BoxConstraints(minHeight: hasIcon ? 24 : 0),
        padding: EdgeInsets.fromLTRB(hasIcon ? 6 : 8, 2, 8, 2),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(4),
          border: border != null ? Border.all(color: border) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 6)],
            Flexible(
              child: GestureDetector(
                onTap: disabled ? null : onTap,
                child: MouseRegion(
                  cursor: onTap != null && !disabled ? SystemMouseCursors.click : MouseCursor.defer,
                  child: onTap == null ? label : SelectionContainer.disabled(child: label),
                ),
              ),
            ),
            if (!readOnly && removable) ...[
              const SizedBox(width: 4),
              Pressable(
                disabled: disabled,
                semanticLabel: 'Remove $value',
                onTap: onRemove == null ? null : () => onRemove!(value),
                builder: (context, hovered, pressed) => Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(PrimeIcons.close, size: 12, color: hovered ? removeHover : removeColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum StatusPillVariant { success, warning, danger, inactive, info }

/// A small status indicator with a colored dot. The label is uppercase
/// unless [uppercase] is false.
///
/// ```dart
/// StatusPill(label: 'Live', variant: StatusPillVariant.success)
/// ```
class StatusPill extends StatelessWidget {
  final String label;
  final StatusPillVariant variant;

  /// Optional tooltip shown on hover or long press.
  final String? tooltip;

  /// Replaces the dot with a spinner, for in-flight states.
  final bool loading;

  /// Whether the label is shown in capitals. Turn off for labels that carry
  /// case, such as a file or machine name.
  final bool uppercase;

  const StatusPill({super.key, required this.label, required this.variant, this.tooltip, this.loading = false, this.uppercase = true});

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final c = theme.colorScheme;

    final Color background, border, foreground, dot;
    switch (variant) {
      case StatusPillVariant.success:
        (background, border, foreground, dot) = (c.statusSuccessLight, c.statusSuccessMedium, c.statusSuccessDark, c.statusSuccessDark);
      case StatusPillVariant.warning:
        (background, border, foreground, dot) = (c.statusWarningLight, c.statusWarningMedium, c.statusWarningDark, c.statusWarningBright);
      case StatusPillVariant.danger:
        (background, border, foreground, dot) = (c.statusDangerLight, c.statusDangerMedium, c.statusDangerDark, c.statusDangerDark);
      case StatusPillVariant.inactive:
        (background, border, foreground, dot) = (c.surfaceOffset, c.borderSubtle, c.textSecondary, c.iconSecondary);
      case StatusPillVariant.info:
        (background, border, foreground, dot) = (c.statusInfoLight, c.statusInfoMedium, c.statusInfoDark, c.statusInfoDark);
    }

    final pill = Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            Progress(size: 10, color: foreground)
          else
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          const SizedBox(width: 6),
          Text(
            uppercase ? label.toUpperCase() : label,
            style: theme.textTheme.label.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              height: 1,
              letterSpacing: 0.6,
              color: foreground,
            ),
          ),
        ],
      ),
    );

    if (tooltip == null) return pill;
    return Tooltip(message: tooltip, hoverDelay: const Duration(milliseconds: 500), child: pill);
  }
}
