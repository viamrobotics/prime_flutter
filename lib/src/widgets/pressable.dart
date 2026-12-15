import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';

/// Builds a [Pressable]'s content for its current hover and press state.
typedef PressableWidgetBuilder = Widget Function(BuildContext context, bool hovered, bool pressed);

/// Tracks hover and press for a tappable region, and reports it as a button
/// to accessibility tools.
///
/// The building block behind Prime's buttons, menu items and links. Use it for
/// a tappable widget of your own that should behave like them:
///
/// ```dart
/// Pressable(
///   onTap: open,
///   focusable: true,
///   builder: (context, hovered, pressed) => Container(
///     color: hovered ? colors.surfaceHover : null,
///     child: const Text('Open'),
///   ),
/// )
/// ```
///
/// With [focusable], the region takes keyboard focus, Enter and Space call
/// [onTap], and a focus ring is drawn while focus came from the keyboard.
class Pressable extends StatefulWidget {
  /// Builds the content. `hovered` and `pressed` are always false while [disabled].
  final PressableWidgetBuilder builder;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Rejects taps, shows the forbidden cursor and reports the button as disabled.
  final bool disabled;

  /// The accessible label. Leave null when the content's text is the label.
  final String? semanticLabel;

  /// Reported to accessibility tools as the selected state, for toggles,
  /// segments and tabs. Null reports no selected state.
  final bool? selected;

  /// Whether the region takes keyboard focus and responds to Enter and Space.
  ///
  /// Off by default, because many uses sit inside a widget that handles the
  /// keyboard itself, such as a menu with arrow-key navigation.
  final bool focusable;

  /// The focus node used when [focusable]. One is created when null.
  final FocusNode? focusNode;

  /// Whether to request focus when first built. Only applies when [focusable].
  final bool autofocus;

  /// Corner radius of the focus ring. Defaults to the theme's corner radius.
  final double? focusRingRadius;

  /// The cursor over the region while enabled. Defaults to [SystemMouseCursors.click].
  final MouseCursor? mouseCursor;

  const Pressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.disabled = false,
    this.semanticLabel,
    this.selected,
    this.focusable = false,
    this.focusNode,
    this.autofocus = false,
    this.focusRingRadius,
    this.mouseCursor,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  static const Map<ShortcutActivator, Intent> _activationShortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  bool _hovered = false;
  bool _pressed = false;
  bool _focusHighlight = false;

  late final Map<Type, Action<Intent>> _actions = {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate())};

  void _setPressed(bool value) {
    if (widget.disabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  Object? _activate() {
    if (!widget.disabled) widget.onTap?.call();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.disabled;
    Widget content = widget.builder(context, _hovered && !disabled, _pressed && !disabled);

    if (widget.focusable && _focusHighlight && !disabled) {
      final theme = PrimeTheme.of(context);
      final ring = theme.colorScheme.inputFocus;
      final radius = widget.focusRingRadius ?? theme.cornerRadius;
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: ring, width: 2),
        ),
        child: content,
      );
    }

    final gestures = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: disabled ? null : (_) => _setPressed(true),
      onTapUp: disabled ? null : (_) => _setPressed(false),
      onTapCancel: disabled ? null : () => _setPressed(false),
      onTap: disabled ? null : widget.onTap,
      onLongPress: disabled ? null : widget.onLongPress,
      child: content,
    );

    final cursor = disabled ? SystemMouseCursors.forbidden : (widget.mouseCursor ?? SystemMouseCursors.click);

    Widget interactive = MouseRegion(
      cursor: cursor,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: gestures,
    );
    if (widget.focusable) {
      interactive = FocusableActionDetector(
        enabled: !disabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        shortcuts: _activationShortcuts,
        actions: _actions,
        mouseCursor: cursor,
        onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
        child: interactive,
      );
    }

    return Semantics(button: true, enabled: !disabled, selected: widget.selected, label: widget.semanticLabel, child: interactive);
  }
}
