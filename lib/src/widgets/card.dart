import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'pressable.dart';

/// A bordered surface that groups related content, such as a settings
/// section or a dashboard tile.
///
/// ```dart
/// Card(
///   title: const Text('Joints'),
///   trailing: IconButton(icon: const Icon(PrimeIcons.refresh), label: 'Refresh', onPressed: refresh),
///   child: const JointTable(),
/// )
/// ```
///
/// Prime is flat: the card has a border and no shadow.
///
/// For a list whose rows paint their own hover or selected fill, set
/// [clipBehavior] so the fills stay inside the rounded corners:
///
/// ```dart
/// Card(
///   padding: EdgeInsets.zero,
///   clipBehavior: Clip.antiAlias,
///   child: Column(children: [for (final row in rows) ListItem(title: Text(row), onPressed: () {})]),
/// )
/// ```
class Card extends StatelessWidget {
  /// The card's content.
  final Widget child;

  /// An optional heading, shown above [child].
  final Widget? title;

  /// A widget at the end of the heading row, such as an action.
  final Widget? trailing;

  /// Space between the border and the content. Defaults to 16 on every side.
  final EdgeInsetsGeometry padding;

  /// The fill. Defaults to the theme's `surfaceBase`; pass `surfaceOffset`
  /// for a card that sits on a white page.
  final Color? color;

  /// Called when the card is tapped. Leave null for a static card.
  final VoidCallback? onTap;

  /// Clips the content to the inside of the border, so fills drawn by the
  /// content follow the rounded corners. Defaults to [Clip.none].
  final Clip clipBehavior;

  /// A smaller heading for dense layouts: 13px instead of 16px, with 8px
  /// below it instead of 12px.
  final bool compact;

  const Card({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
    this.clipBehavior = Clip.none,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final colors = theme.colorScheme;

    Widget content = child;
    if (title != null || trailing != null) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DefaultTextStyle(
                  style: (compact ? theme.textTheme.bodyCompact : theme.textTheme.bodyDefault).copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                    height: 1.25,
                  ),
                  child: title ?? const SizedBox.shrink(),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          Flexible(child: child),
        ],
      );
    }

    final decoration = BoxDecoration(
      color: color ?? colors.surfaceBase,
      borderRadius: BorderRadius.circular(theme.cornerRadius),
      border: Border.all(color: colors.borderSubtle),
    );
    // Clips inside the 1px border, so the content cannot paint over it.
    final card = clipBehavior == Clip.none
        ? Container(padding: padding, decoration: decoration, child: content)
        : Container(
            decoration: decoration,
            child: ClipRRect(
              borderRadius: BorderRadius.circular((theme.cornerRadius - 1).clamp(0.0, double.infinity)),
              clipBehavior: clipBehavior,
              child: Padding(padding: padding, child: content),
            ),
          );

    if (onTap == null) return card;
    return Pressable(onTap: onTap, focusable: true, builder: (context, hovered, pressed) => card);
  }
}
