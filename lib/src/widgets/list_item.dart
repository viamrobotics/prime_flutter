import 'package:flutter/widgets.dart';
import '../theme/prime_theme.dart';

enum _ListItemVariant { standard, card }

/// A widget for building lists of items.
class ListItem extends StatefulWidget {
  /// The leading widget of the list item. A widget to be displayed before the title.
  final Widget? leading;

  /// The title of the list item.
  final Widget? title;

  /// The subtitle of the list item.
  final Widget? subtitle;

  /// The trailing widget of the list item. A widget to be displayed after the title.
  final Widget? trailing;

  /// The callback function to be called when the list item is tapped.
  final VoidCallback? onPressed;

  final bool isThreeLine;

  /// Shows the item as the current one, with a highlighted background, and
  /// reports it as selected to accessibility tools.
  final bool selected;

  /// A bar of this color along the item's leading edge, for example to mark
  /// the selected item or a status.
  final Color? accentColor;

  /// A compact item for desktop lists: 36px tall, 6px vertical padding and
  /// 14px text.
  final bool dense;

  final _ListItemVariant _variant;

  /// Creates a standard list item.
  const ListItem({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onPressed,
    this.isThreeLine = false,
    this.selected = false,
    this.accentColor,
    this.dense = false,
  }) : _variant = _ListItemVariant.standard;

  /// Creates a card list item.
  const ListItem.card({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onPressed,
    this.isThreeLine = false,
    this.selected = false,
    this.accentColor,
    this.dense = false,
  }) : _variant = _ListItemVariant.card;

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final isInteractive = widget.onPressed != null;
        final isCard = widget._variant == _ListItemVariant.card;

        Color? backgroundColor;
        Color? borderColor;

        if (isCard) {
          backgroundColor = theme.colorScheme.surfaceOffset;
          borderColor = theme.colorScheme.borderSubtle;

          if (isInteractive) {
            if (_isPressed) {
              backgroundColor = theme.colorScheme.surfaceHighlight;
            } else if (_isHovered) {
              backgroundColor = theme.colorScheme.surfaceHover;
            }
          }
        } else if (isInteractive) {
          if (_isPressed) {
            backgroundColor = theme.colorScheme.surfaceHighlight;
          } else if (_isHovered) {
            backgroundColor = theme.colorScheme.surfaceHover;
          } else {
            backgroundColor = theme.colorScheme.surfaceHover.withAlpha(0);
          }
        }
        if (widget.selected && !_isPressed) backgroundColor = theme.colorScheme.surfaceHighlight;

        final dense = widget.dense;
        final titleStyle = dense ? theme.textTheme.bodySmall : theme.textTheme.bodyDefault;

        Widget content = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              IconTheme(
                data: IconThemeData(color: theme.colorScheme.iconSecondary, size: 20),
                child: widget.leading!,
              ),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.title != null)
                    DefaultTextStyle(
                      style: titleStyle.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.textPrimary, height: 1),
                      child: widget.title!,
                    ),
                  if (widget.subtitle != null) ...[
                    SizedBox(height: dense ? 2 : 4),
                    DefaultTextStyle(
                      style: theme.textTheme.bodySmall.copyWith(
                        color: theme.colorScheme.textSecondary,
                        fontSize: dense ? 12 : null,
                        height: dense ? 1.3 : null,
                      ),
                      child: widget.subtitle!,
                    ),
                  ],
                ],
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: 16),
              DefaultTextStyle(
                style: theme.textTheme.bodyDefault.copyWith(
                  color: isCard ? theme.colorScheme.textPlaceholder : theme.colorScheme.textTertiary,
                  height: 1.25,
                ),
                child: IconTheme(
                  data: IconThemeData(color: isCard ? theme.colorScheme.iconDisabled : theme.colorScheme.iconSecondary, size: 20),
                  child: widget.trailing!,
                ),
              ),
            ],
          ],
        );

        double minHeight = 48; //default

        if (isCard) {
          minHeight = 54;
          if (widget.subtitle != null) {
            minHeight = 66;
          }
        }
        if (dense) minHeight = widget.subtitle != null ? 44 : 36;

        // Add padding and min height
        content = Container(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: dense ? 6 : 12),
            child: content,
          ),
        );

        if (widget.accentColor != null) {
          content = DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: widget.accentColor!, width: 3)),
            ),
            child: content,
          );
        }

        // Decoration
        if (isCard || isInteractive || widget.selected) {
          content = AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: backgroundColor ?? const Color(0x00000000),
              borderRadius: isCard ? BorderRadius.circular(theme.cornerRadius) : null,
              border: borderColor != null ? Border.all(color: borderColor) : null,
            ),
            child: content,
          );
        }

        if (widget.selected) content = Semantics(selected: true, child: content);

        if (isInteractive) {
          return MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: widget.onPressed,
              behavior: HitTestBehavior.opaque,
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }
}
