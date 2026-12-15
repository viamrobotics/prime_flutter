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

  const Card({super.key, required this.child, this.title, this.trailing, this.padding = const EdgeInsets.all(16), this.color, this.onTap});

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
                  style: theme.textTheme.bodyDefault.copyWith(fontWeight: FontWeight.w600, color: colors.textPrimary, height: 1.25),
                  child: title ?? const SizedBox.shrink(),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          const SizedBox(height: 12),
          Flexible(child: child),
        ],
      );
    }

    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? colors.surfaceBase,
        borderRadius: BorderRadius.circular(theme.cornerRadius),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: content,
    );

    if (onTap == null) return card;
    return Pressable(onTap: onTap, focusable: true, builder: (context, hovered, pressed) => card);
  }
}
