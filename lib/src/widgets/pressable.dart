import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'internal/focus_ring.dart';
import 'internal/press_hold.dart';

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
///
/// The content is kept out of an enclosing `SelectionArea`: its text is not
/// selected or copied, and the region's cursor shows over it instead of the
/// text cursor.
///
/// ## Press and hold
///
/// [onPressStart] and [onPressEnd] report how long the region is held, for a
/// control that acts only while held, such as a jog button:
///
/// ```dart
/// Pressable(
///   focusable: true,
///   onPressStart: startJog,
///   onPressEnd: stopJog,
///   builder: (context, hovered, pressed) => JogFace(active: pressed),
/// )
/// ```
///
/// The press starts when a pointer goes down, or when Space or Enter goes down
/// while the region has focus. It ends when that pointer lifts or is
/// cancelled, when the key goes up, when focus leaves, when the region
/// becomes [disabled], or when it is removed. Each start is followed by
/// exactly one end. While either callback is set, Enter and Space call
/// [onTap] when the key goes up rather than down, and the region claims taps
/// even when [onTap] is null, so a list row it sits in does not also take
/// them. An accessibility tool's single activation calls [onPressStart],
/// [onPressEnd] and then [onTap].
class Pressable extends StatefulWidget {
  /// Builds the content. `hovered` and `pressed` are always false while [disabled].
  final PressableWidgetBuilder builder;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Called when a press starts: a pointer goes down, or Space or Enter goes
  /// down while focused. See "Press and hold" above.
  final VoidCallback? onPressStart;

  /// Called once when a press that [onPressStart] reported ends, however it
  /// ends.
  final VoidCallback? onPressEnd;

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

  /// How far outside the content's box the focus ring's outer edge is drawn.
  ///
  /// With the default, [EdgeInsets.zero], the 2px ring is drawn just inside
  /// the box's edge, which suits content with padding of its own, such as a
  /// button face. For content with no padding, such as a bare label or icon,
  /// pass an outset so the ring does not cross it. Negative values draw that
  /// side inside the box. The ring never changes the layout.
  final EdgeInsetsGeometry focusRingOutset;

  /// The cursor over the region while enabled. Defaults to [SystemMouseCursors.click].
  final MouseCursor? mouseCursor;

  const Pressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.onPressStart,
    this.onPressEnd,
    this.disabled = false,
    this.semanticLabel,
    this.selected,
    this.focusable = false,
    this.focusNode,
    this.autofocus = false,
    this.focusRingRadius,
    this.focusRingOutset = EdgeInsets.zero,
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

  static const Map<ShortcutActivator, Intent> _noShortcuts = {};

  bool _hovered = false;
  bool _pressed = false;
  bool _held = false;
  bool _focusHighlight = false;

  bool get _holds => widget.onPressStart != null || widget.onPressEnd != null;

  late final Map<Type, Action<Intent>> _actions = {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate())};

  void _setPressed(bool value) {
    if (widget.disabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  Object? _activate() {
    if (!widget.disabled) widget.onTap?.call();
    return null;
  }

  void _setHeld(bool value) {
    if (mounted && _held != value) setState(() => _held = value);
  }

  void _semanticPress() {
    if (widget.disabled) return;
    widget.onPressStart?.call();
    widget.onPressEnd?.call();
    widget.onTap?.call();
  }

  @override
  void didUpdateWidget(Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.disabled;
    final holds = _holds;
    Widget content = widget.builder(context, _hovered && !disabled, (_pressed || _held) && !disabled);

    if (widget.focusable) {
      final theme = PrimeTheme.of(context);
      content = FocusRing(
        visible: _focusHighlight && !disabled,
        color: theme.colorScheme.inputFocus,
        radius: widget.focusRingRadius ?? theme.cornerRadius,
        outset: widget.focusRingOutset,
        child: content,
      );
    }

    content = SelectionContainer.disabled(child: content);

    final gestures = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: disabled ? null : (_) => _setPressed(true),
      onTapUp: disabled ? null : (_) => _setPressed(false),
      onTapCancel: disabled ? null : () => _setPressed(false),
      onTap: disabled ? null : (widget.onTap ?? (holds ? () {} : null)),
      onLongPress: disabled ? null : widget.onLongPress,
      excludeFromSemantics: holds,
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
        shortcuts: holds ? _noShortcuts : _activationShortcuts,
        actions: _actions,
        mouseCursor: cursor,
        onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
        child: interactive,
      );
    }

    if (holds) {
      interactive = PressHold(
        enabled: !disabled,
        onPressStart: widget.onPressStart,
        onPressEnd: widget.onPressEnd,
        onHeldChanged: _setHeld,
        onKeyActivate: _activate,
        child: interactive,
      );
    }

    return Semantics(
      button: true,
      enabled: !disabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: holds && !disabled ? _semanticPress : null,
      child: interactive,
    );
  }
}
