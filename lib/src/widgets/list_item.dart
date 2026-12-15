import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';

enum _ListItemVariant { standard, card }

/// A widget for building lists of items.
///
/// With [onPressed], the item takes keyboard focus, shows a focus ring when
/// focused from the keyboard, is pressed with Enter or Space, and reports
/// itself as a button to accessibility tools.
///
/// A [trailing] control with its own action, such as a delete button or a
/// hold-to-run button, should set [isolateTrailing]: then pressing or
/// hovering the trailing area does not press or highlight the item, and the
/// control stays a separate node for screen readers instead of part of the
/// item's button.
///
/// ```dart
/// ListItem(
///   title: Text(step.name),
///   onPressed: () => select(step),
///   isolateTrailing: true,
///   trailing: IconButton(icon: const Icon(PrimeIcons.trashCanOutline), label: 'Delete', onPressed: () => delete(step)),
/// )
/// ```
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

  /// Keeps [trailing] out of the item's tap area, hover and press highlight,
  /// and button semantics, for a trailing control with its own action.
  final bool isolateTrailing;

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
    this.isolateTrailing = false,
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
    this.isolateTrailing = false,
  }) : _variant = _ListItemVariant.card;

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
  static const Map<ShortcutActivator, Intent> _activationShortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  final GlobalKey _trailingKey = GlobalKey();
  bool _isHovered = false;
  bool _isPressed = false;
  bool _focusHighlight = false;
  bool _hasFocus = false;
  bool _tapInTrailing = false;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onPressed?.call();
        return null;
      },
    ),
  };

  bool get _isolates => widget.isolateTrailing && widget.trailing != null;

  bool _inTrailing(Offset globalPosition) {
    if (!_isolates) return false;
    final box = _trailingKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    return (Offset.zero & box.size).contains(box.globalToLocal(globalPosition));
  }

  void _setHovered(bool value) {
    if (_isHovered != value) setState(() => _isHovered = value);
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final isInteractive = widget.onPressed != null;
        final isCard = widget._variant == _ListItemVariant.card;
        final isolates = _isolates && isInteractive;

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

        final leadingAndTitle = <Widget>[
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
        ];

        Widget? trailing;
        if (widget.trailing != null) {
          trailing = DefaultTextStyle(
            style: theme.textTheme.bodyDefault.copyWith(
              color: isCard ? theme.colorScheme.textPlaceholder : theme.colorScheme.textTertiary,
              height: 1.25,
            ),
            child: IconTheme(
              data: IconThemeData(color: isCard ? theme.colorScheme.iconDisabled : theme.colorScheme.iconSecondary, size: 20),
              child: widget.trailing!,
            ),
          );
          if (isolates) {
            trailing = MouseRegion(
              key: _trailingKey,
              cursor: SystemMouseCursors.basic,
              child: Semantics(container: true, child: trailing),
            );
          }
        }

        // With an isolated trailing, only the leading and title are the button for accessibility tools.
        Widget content = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isolates)
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  enabled: true,
                  selected: widget.selected ? true : null,
                  focusable: true,
                  focused: _hasFocus,
                  onTap: widget.onPressed,
                  child: Row(children: leadingAndTitle),
                ),
              )
            else
              ...leadingAndTitle,
            if (trailing != null) ...[const SizedBox(width: 16), trailing],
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

        if (isInteractive && _focusHighlight) {
          content = DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: isCard ? BorderRadius.circular(theme.cornerRadius) : null,
              border: Border.all(color: theme.colorScheme.inputFocus, width: 2),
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

        if (!isInteractive) {
          if (widget.selected) content = Semantics(selected: true, child: content);
          return content;
        }

        content = FocusableActionDetector(
          shortcuts: _activationShortcuts,
          actions: _actions,
          includeFocusSemantics: !isolates,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
          onFocusChange: (value) => setState(() => _hasFocus = value),
          child: MouseRegion(
            onEnter: (event) => _setHovered(!_inTrailing(event.position)),
            onHover: (event) => _setHovered(!_inTrailing(event.position)),
            onExit: (_) => _setHovered(false),
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTapDown: (details) {
                _tapInTrailing = _inTrailing(details.globalPosition);
                if (!_tapInTrailing) setState(() => _isPressed = true);
              },
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() {
                _isPressed = false;
                _tapInTrailing = false;
              }),
              onTap: () {
                if (_tapInTrailing) {
                  _tapInTrailing = false;
                  return;
                }
                widget.onPressed?.call();
              },
              excludeFromSemantics: isolates,
              behavior: HitTestBehavior.opaque,
              child: SelectionContainer.disabled(child: content),
            ),
          ),
        );

        if (isolates) return Semantics(container: true, child: content);
        return Semantics(container: true, button: true, enabled: true, selected: widget.selected ? true : null, child: content);
      },
    );
  }
}
