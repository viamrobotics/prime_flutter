import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_color_scheme.dart';
import '../theme/prime_theme.dart';
import 'internal/focus_ring.dart';
import 'internal/press_hold.dart';
import 'progress.dart';

enum ButtonVariant { primary, secondary, ghost, danger, outlineDanger, success }

/// The height and type size of a [Button].
enum ButtonSize {
  /// 44px tall with 16px text, the default.
  medium,

  /// 30px tall with 12px text, the size of Prime for the web's button. For
  /// toolbars and dense panels.
  compact,
}

/// A button widget. With different variants for different use cases.
///
/// The [Button] widget provides a clickable element that can be configured with
/// different variants, icons, and states.
///
/// ## Variants
///
/// The [Button] comes in several variants:
/// - [ButtonVariant.primary]: For the main action on a screen.
/// - [ButtonVariant.secondary]: For alternative actions.
/// - [ButtonVariant.ghost]: For less prominent actions.
/// - [ButtonVariant.danger]: For destructive actions.
/// - [ButtonVariant.outlineDanger]: For less prominent destructive actions.
/// - [ButtonVariant.success]: For positive actions.
///
/// ## Examples
///
/// ### Basic Usage
///
/// ```dart
/// Button(
///   label: const Text('Click Me'),
///   onPressed: () {
///     print('Button clicked');
///   },
/// )
/// ```
///
/// ### With Icon
///
/// ```dart
/// Button(
///   label: const Text('Add Item'),
///   icon: const Icon(PrimeIcons.plus),
///   onPressed: () {},
///   variant: ButtonVariant.primary,
/// )
/// ```
///
/// ### Full Width
///
/// ```dart
/// Button(
///   label: const Text('Submit'),
///   fullWidth: true,
///   onPressed: () {},
///   variant: ButtonVariant.primary,
/// )
/// ```
///
/// ### Disabled State
///
/// ```dart
/// Button(
///   label: const Text('Disabled'),
///   disabled: true,
///   onPressed: () {},
/// )
/// ```
///
/// A button with no [onPressed] still looks enabled, because a [Menu],
/// [Popover] or [FloatingMenu] trigger is a [Button] whose taps the menu
/// handles. Set [disabled] to dim it.
///
/// ### Loading State
///
/// ```dart
/// Button(
///   label: const Text('Saving'),
///   loading: true,
///   onPressed: save,
/// )
/// ```
///
/// ### Compact
///
/// ```dart
/// Button(
///   label: const Text('Run'),
///   size: ButtonSize.compact,
///   onPressed: run,
/// )
/// ```
///
/// ### Press and hold
///
/// For an action that runs only while the button is held, such as jogging a
/// robot arm, use [onPressStart] and [onPressEnd]:
///
/// ```dart
/// Button(
///   label: const Text('Jog'),
///   onPressStart: startJog,
///   onPressEnd: stopJog,
/// )
/// ```
///
/// The press starts when a pointer goes down on the button, or when Space or
/// Enter goes down while it has focus, and ends when the pointer lifts or is
/// cancelled, the key goes up, focus leaves, the button is disabled or set
/// [loading], or it is removed. Every start gets exactly one end. The button
/// shows its pressed state for as long as it is held. [onPressed], if also
/// set, is called after a completed tap, or when the key goes up. A screen
/// reader's single activation calls [onPressStart], [onPressEnd] and then
/// [onPressed].
///
/// ## Keyboard and accessibility
///
/// The button takes keyboard focus, shows a focus ring while focused from the
/// keyboard, and is pressed with Enter or Space. It reports itself as a button,
/// with its enabled and [selected] state, to accessibility tools.
class Button extends StatefulWidget {
  final Widget? label;

  /// Called when the button is tapped or activated with Enter or Space.
  final VoidCallback? onPressed;

  /// Called when a press starts, for an action that runs while the button is
  /// held. See "Press and hold" above.
  final VoidCallback? onPressStart;

  /// Called once when a press that [onPressStart] reported ends, however it
  /// ends.
  final VoidCallback? onPressEnd;
  final ButtonVariant variant;
  final Widget? icon;

  /// Dims the button and rejects taps.
  final bool disabled;
  final bool fullWidth;

  /// Padding between the button's border and its [icon] and [label].
  ///
  /// Defaults to [defaultPadding], or [compactPadding] for [ButtonSize.compact].
  /// Pass a smaller value for dense layouts where several buttons share a row.
  final EdgeInsetsGeometry? padding;

  /// The height and type size. Defaults to [ButtonSize.medium], 44px tall.
  final ButtonSize size;

  /// Shows a spinner in place of [icon] and ignores taps, without dimming the
  /// button.
  final bool loading;

  /// Shows the button as toggled on, for a button that turns a mode on and off.
  final bool selected;

  /// The focus node for keyboard focus. One is created when null.
  final FocusNode? focusNode;

  /// Whether to take keyboard focus when first built.
  final bool autofocus;

  /// The accessible label. Leave null when [label] is text.
  final String? semanticLabel;

  static const EdgeInsetsGeometry defaultPadding = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsetsGeometry compactPadding = EdgeInsets.symmetric(horizontal: 12);

  const Button({
    super.key,
    this.label,
    this.onPressed,
    this.onPressStart,
    this.onPressEnd,
    this.variant = ButtonVariant.secondary,
    this.icon,
    this.disabled = false,
    this.fullWidth = false,
    this.padding,
    this.size = ButtonSize.medium,
    this.loading = false,
    this.selected = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  });

  @override
  State<Button> createState() => _ButtonState();
}

class _ButtonState extends State<Button> {
  /// How long the pressed state lingers after release, so a quick tap is still visible.
  static const Duration _pressLinger = Duration(milliseconds: 60);

  /// The pressed state appears immediately; only the return to rest animates.
  static const Duration _pressInDuration = Duration.zero;
  static const Duration _pressOutDuration = Duration(milliseconds: 100);

  static const Map<ShortcutActivator, Intent> _activationShortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  static const Map<ShortcutActivator, Intent> _noShortcuts = {};

  bool _isHovered = false;
  bool _isPressed = false;
  bool _isHeld = false;
  bool _focusHighlight = false;
  int _pressCount = 0;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        if (_interactive && widget.onPressed != null) {
          _handlePressStart();
          _handlePressEnd();
          widget.onPressed!();
        }
        return null;
      },
    ),
  };

  bool get _disabled => widget.disabled;
  bool get _interactive => !_disabled && !widget.loading;
  bool get _holds => widget.onPressStart != null || widget.onPressEnd != null;

  void _handleHeldChanged(bool held) {
    if (!mounted || held == _isHeld) return;
    setState(() => _isHeld = held);
    if (held) {
      _handlePressStart();
    } else {
      _handlePressEnd();
    }
  }

  void _handleKeyRelease() {
    if (_interactive) widget.onPressed?.call();
  }

  void _semanticPress() {
    if (!_interactive) return;
    widget.onPressStart?.call();
    widget.onPressEnd?.call();
    widget.onPressed?.call();
  }

  void _handlePressStart() {
    _pressCount++;
    setState(() => _isPressed = true);
  }

  Future<void> _handlePressEnd() async {
    final press = _pressCount;
    await Future<void>.delayed(_pressLinger);
    if (mounted && press == _pressCount && !_isHeld) setState(() => _isPressed = false);
  }

  /// Keeps a gap between the focus ring and the label when a custom [Button.padding] leaves less room than the ring needs.
  static EdgeInsets _focusRingOutset(EdgeInsets padding) {
    const clearance = FocusRing.width + 2;
    double side(double inset) => inset >= clearance ? 0 : clearance - inset;
    return EdgeInsets.only(left: side(padding.left), right: side(padding.right));
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final colors = _getColors(theme.colorScheme);
        final cornerRadius = theme.cornerRadius;
        final compact = widget.size == ButtonSize.compact;
        final height = compact ? 30.0 : 44.0;
        final iconSize = compact ? 16.0 : 18.0;
        final textStyle = compact
            ? theme.textTheme.bodySmall.copyWith(fontSize: 12, fontWeight: FontWeight.w500)
            : theme.textTheme.bodyDefault;
        final padding = widget.padding ?? (compact ? Button.compactPadding : Button.defaultPadding);

        final MouseCursor cursor = _disabled
            ? SystemMouseCursors.forbidden
            : (widget.loading ? SystemMouseCursors.basic : SystemMouseCursors.click);

        final Widget? leading = widget.loading ? Progress(size: compact ? 12 : 14, color: colors.iconColor) : widget.icon;
        final holds = _holds;

        Widget button = FocusableActionDetector(
          enabled: !_disabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          shortcuts: holds ? _noShortcuts : _activationShortcuts,
          actions: _actions,
          mouseCursor: cursor,
          onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
          child: MouseRegion(
            cursor: cursor,
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) {
                if (_interactive) _handlePressStart();
              },
              onTapUp: (_) {
                if (_interactive) _handlePressEnd();
              },
              onTapCancel: () {
                if (_interactive) _handlePressEnd();
              },
              onTap: _interactive ? (widget.onPressed ?? (holds ? () {} : null)) : null,
              excludeFromSemantics: holds,
              child: SelectionContainer.disabled(
                child: SizedBox(
                  height: height,
                  child: FocusRing(
                    visible: _focusHighlight && !_disabled,
                    color: theme.colorScheme.inputFocus,
                    radius: cornerRadius,
                    outset: _focusRingOutset(padding.resolve(Directionality.of(context))),
                    child: AnimatedContainer(
                      width: widget.fullWidth ? double.infinity : null,
                      duration: _isPressed ? _pressInDuration : _pressOutDuration,
                      curve: Curves.easeInOut,
                      padding: padding,
                      decoration: BoxDecoration(
                        color: colors.backgroundColor,
                        borderRadius: BorderRadius.circular(cornerRadius),
                        border: colors.borderColor != null ? Border.all(color: colors.borderColor!, width: 1) : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (leading != null) ...[
                            IconTheme(
                              data: IconThemeData(size: iconSize, color: colors.iconColor),
                              child: leading,
                            ),
                            if (widget.label != null) SizedBox(width: compact ? 4 : 6),
                          ],
                          if (widget.label != null)
                            Flexible(
                              child: DefaultTextStyle(
                                style: textStyle.copyWith(color: colors.foregroundColor, height: 1.0),
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                child: widget.label!,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        if (holds) {
          button = PressHold(
            enabled: _interactive,
            onPressStart: widget.onPressStart,
            onPressEnd: widget.onPressEnd,
            onHeldChanged: _handleHeldChanged,
            onKeyActivate: _handleKeyRelease,
            child: button,
          );
        }

        return Semantics(
          button: true,
          enabled: !_disabled,
          selected: widget.selected ? true : null,
          label: widget.semanticLabel,
          onTap: holds && _interactive ? _semanticPress : null,
          child: button,
        );
      },
    );
  }

  ({Color backgroundColor, Color foregroundColor, Color iconColor, Color? borderColor}) _getColors(PrimeColorScheme colorScheme) {
    final defaultDisabled = (
      backgroundColor: colorScheme.surfaceHighlight,
      foregroundColor: colorScheme.textPlaceholder,
      iconColor: colorScheme.iconDisabled,
      borderColor: null,
    );

    // Hover and press tint the background with the scheme's text color: 10% on hover, 20% on press.
    Color withHover(Color base) {
      if (!_isHovered) return base;

      // Primary buttons have their own hover and press colors.
      if (widget.variant == ButtonVariant.primary) {
        return colorScheme.actionPrimaryHover;
      }

      // Outline danger buttons should be dark red
      if (widget.variant == ButtonVariant.outlineDanger) {
        return Color.alphaBlend(colorScheme.statusDangerDark.withValues(alpha: 0.1), base);
      }
      return Color.alphaBlend(colorScheme.textPrimary.withValues(alpha: 0.1), base);
    }

    Color withPress(Color base) {
      if (!_isPressed) return base;

      if (widget.variant == ButtonVariant.primary) {
        return colorScheme.actionPrimaryPressed;
      }

      // Outline danger buttons should be dark red
      if (widget.variant == ButtonVariant.outlineDanger) {
        return Color.alphaBlend(colorScheme.statusDangerDark.withValues(alpha: 0.2), base);
      }

      return Color.alphaBlend(colorScheme.textPrimary.withValues(alpha: 0.2), base);
    }

    Color resolve(Color base) {
      if (_isPressed) return withPress(base);
      if (_isHovered && !widget.loading) return withHover(base);
      if (widget.selected && widget.variant != ButtonVariant.primary) {
        return Color.alphaBlend(colorScheme.textPrimary.withValues(alpha: 0.1), base);
      }
      return base;
    }

    // A selected button keeps its fill tint and gains a stronger border.
    Color? selectedBorder(Color? border) => widget.selected ? colorScheme.textTertiary : border;

    switch (widget.variant) {
      case ButtonVariant.primary:
        if (_disabled) return defaultDisabled;
        final base = colorScheme.actionPrimaryBg;
        return (
          backgroundColor: resolve(base),
          foregroundColor: colorScheme.actionPrimaryFg,
          iconColor: colorScheme.actionPrimaryFg,
          borderColor: colorScheme.borderSubtle,
        );
      case ButtonVariant.secondary:
        if (_disabled) return defaultDisabled;
        final base = colorScheme.actionNeutralBg;
        return (
          backgroundColor: resolve(base),
          foregroundColor: colorScheme.textPrimary,
          iconColor: colorScheme.textTertiary,
          borderColor: selectedBorder(colorScheme.borderSubtle),
        );
      case ButtonVariant.ghost:
        if (_disabled) {
          return (
            backgroundColor: const Color(0x00000000),
            foregroundColor: colorScheme.textPlaceholder,
            iconColor: colorScheme.textPlaceholder,
            borderColor: null,
          );
        }
        // Ghost starts transparent.
        // Hover and press show the tint alone.
        return (
          backgroundColor: resolve(const Color(0x00000000)),
          foregroundColor: colorScheme.textPrimary, // Match secondary text color
          iconColor: colorScheme.textTertiary,
          borderColor: selectedBorder(null),
        );
      case ButtonVariant.danger:
        if (_disabled) return defaultDisabled;
        final base = colorScheme.statusDangerDark;
        return (
          backgroundColor: resolve(base),
          foregroundColor: colorScheme.actionStatusFg,
          iconColor: colorScheme.actionStatusFg,
          borderColor: null,
        );
      case ButtonVariant.outlineDanger:
        if (_disabled) return defaultDisabled;
        final base = colorScheme.statusDangerLight;
        return (
          backgroundColor: resolve(base),
          foregroundColor: colorScheme.statusDangerDark,
          iconColor: colorScheme.statusDangerDark,
          borderColor: colorScheme.statusDangerDark,
        );
      case ButtonVariant.success:
        if (_disabled) return defaultDisabled;
        final base = colorScheme.statusSuccessDark;
        return (
          backgroundColor: resolve(base),
          foregroundColor: colorScheme.actionStatusFg,
          iconColor: colorScheme.actionStatusFg,
          borderColor: null,
        );
    }
  }
}
