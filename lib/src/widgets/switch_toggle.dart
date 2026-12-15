import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'internal/focus_ring.dart';

/// A switch toggle widget.
///
/// Used to toggle a boolean state on or off. It takes keyboard focus, toggles
/// with Enter or Space, and reports itself as a toggle to accessibility tools.
class Switch extends StatefulWidget {
  /// Whether the switch is on or off.
  final bool value;

  /// Called when the user toggles the switch.
  final ValueChanged<bool>? onChanged;

  /// Whether the switch is disabled.
  final bool disabled;

  /// Custom color for the track when the switch is on.
  final Color? activeColor;

  /// Custom color for the track when the switch is off.
  final Color? inactiveColor;

  /// Shows the state as text beside the switch.
  final bool annotated;

  /// The annotation while on and while off.
  final String onText;
  final String offText;

  /// The accessible label, for a switch with no visible label beside it.
  final String? semanticLabel;

  /// The focus node for keyboard focus. One is created when null.
  final FocusNode? focusNode;

  /// Whether to take keyboard focus when first built.
  final bool autofocus;

  const Switch({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
    this.activeColor,
    this.inactiveColor,
    this.annotated = false,
    this.onText = 'On',
    this.offText = 'Off',
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  State<Switch> createState() => _SwitchState();
}

class _SwitchState extends State<Switch> {
  static const Map<ShortcutActivator, Intent> _activationShortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
  };

  bool _focusHighlight = false;

  bool get _interactive => !widget.disabled && widget.onChanged != null;

  void _toggle() {
    if (_interactive) widget.onChanged!(!widget.value);
  }

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        _toggle();
        return null;
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final disabled = widget.disabled;
    final activeColor = widget.activeColor;
    final inactiveColor = widget.inactiveColor;
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final colors = theme.colorScheme;
        final cornerRadius = theme.cornerRadius;
        final isInteractive = _interactive;

        // Colors
        // Off state: surfaceHighlight (gray)
        // On state: actionPrimaryBg (black/primary)
        // Disabled: reduce opacity
        Color trackColor;
        Color knobColor;

        if (value) {
          trackColor = activeColor ?? colors.actionPrimaryBg;
          knobColor = colors.actionPrimaryFg;
        } else {
          trackColor = inactiveColor ?? colors.surfaceHighlight;
          knobColor = colors.surfaceBase;
        }

        if (disabled) {
          trackColor = trackColor.withValues(alpha: 0.5);
          knobColor = knobColor.withValues(alpha: 0.5);
        }

        final Widget toggle = FocusableActionDetector(
          enabled: isInteractive,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          shortcuts: _activationShortcuts,
          actions: _actions,
          mouseCursor: isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
          child: GestureDetector(
            onTap: isInteractive ? _toggle : null,
            behavior: HitTestBehavior.opaque,
            // Outside the track, so the ring does not touch the knob.
            child: FocusRing(
              visible: _focusHighlight && isInteractive,
              color: colors.inputFocus,
              radius: cornerRadius + FocusRing.width,
              outset: const EdgeInsets.all(FocusRing.width),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                width: 44,
                height: 24,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(cornerRadius),
                  border: Border.all(color: value ? trackColor : colors.borderSubtle, width: 1),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: knobColor,
                          borderRadius: BorderRadius.circular(cornerRadius - 2),
                          boxShadow: [BoxShadow(color: const Color(0x1F000000), blurRadius: 1, offset: const Offset(0, 1))],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final semantic = Semantics(toggled: value, enabled: isInteractive, label: widget.semanticLabel, child: toggle);
        if (!widget.annotated) return semantic;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            semantic,
            const SizedBox(width: 8),
            Text(
              value ? widget.onText : widget.offText,
              style: theme.textTheme.bodySmall.copyWith(height: 1.2, color: disabled ? colors.textPlaceholder : colors.textPrimary),
            ),
          ],
        );
      },
    );
  }
}

/// The former name of [Switch].
@Deprecated('Use Switch instead. Run `dart fix --apply` to migrate.')
typedef SwitchToggle = Switch;
