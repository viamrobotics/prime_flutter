import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Internal: reports when a press on [child] starts and ends, for controls
/// that act only while held.
///
/// A primary pointer going down starts the press and its release or cancel
/// ends it. While focus is inside [child], Space or Enter going down starts
/// it and the same key going up ends it; losing focus also ends it. The press
/// also ends when [enabled] turns false or the widget is removed.
///
/// Place it around the control's `FocusableActionDetector`, and leave Space
/// and Enter out of that detector's shortcuts, so the key events reach here.
class PressHold extends StatefulWidget {
  final bool enabled;
  final VoidCallback? onPressStart;
  final VoidCallback? onPressEnd;

  /// Called with true when the press starts and false when it ends, to draw
  /// the pressed state.
  final ValueChanged<bool>? onHeldChanged;

  /// Called after a key press ends with the key going up: the keyboard
  /// equivalent of a tap.
  final VoidCallback? onKeyActivate;

  final Widget child;

  const PressHold({
    super.key,
    required this.enabled,
    required this.child,
    this.onPressStart,
    this.onPressEnd,
    this.onHeldChanged,
    this.onKeyActivate,
  });

  /// Space and Enter, the keys that press a focused control.
  static bool isActivationKey(LogicalKeyboardKey key) =>
      key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter;

  @override
  State<PressHold> createState() => _PressHoldState();
}

class _PressHoldState extends State<PressHold> {
  int? _pointer;
  LogicalKeyboardKey? _key;

  bool get _held => _pointer != null || _key != null;

  void _start() {
    widget.onPressStart?.call();
    widget.onHeldChanged?.call(true);
  }

  void _end({bool notifyHeld = true}) {
    widget.onPressEnd?.call();
    if (notifyHeld) widget.onHeldChanged?.call(false);
  }

  // The callbacks usually call setState, which the framework rejects while it
  // is building or unmounting widgets.
  void _runOutsideBuild(VoidCallback callback) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks || phase == SchedulerPhase.midFrameMicrotasks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => callback());
    } else {
      callback();
    }
  }

  void _cancel({required bool mounted}) {
    if (!_held) return;
    _pointer = null;
    _key = null;
    final onPressEnd = widget.onPressEnd;
    final onHeldChanged = widget.onHeldChanged;
    _runOutsideBuild(() {
      onPressEnd?.call();
      if (mounted) onHeldChanged?.call(false);
    });
  }

  @override
  void didUpdateWidget(PressHold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _cancel(mounted: true);
  }

  @override
  void dispose() {
    _cancel(mounted: false);
    super.dispose();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!widget.enabled || _pointer != null) return;
    if (event.kind == PointerDeviceKind.mouse && event.buttons & kPrimaryMouseButton == 0) return;
    final wasHeld = _held;
    _pointer = event.pointer;
    if (!wasHeld) _start();
  }

  void _handlePointerEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    if (!_held) _end();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled || !PressHold.isActivationKey(event.logicalKey)) return KeyEventResult.ignored;
    switch (event) {
      case KeyDownEvent():
        if (_key != null) return KeyEventResult.handled;
        final wasHeld = _held;
        _key = event.logicalKey;
        if (!wasHeld) _start();
        return KeyEventResult.handled;
      case KeyRepeatEvent():
        return _key == null ? KeyEventResult.ignored : KeyEventResult.handled;
      case KeyUpEvent():
        if (event.logicalKey != _key) return KeyEventResult.ignored;
        _key = null;
        if (!_held) _end();
        widget.onKeyActivate?.call();
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleFocusChange(bool focused) {
    if (focused || _key == null) return;
    _key = null;
    if (!_held) _end();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _handleKey,
      onFocusChange: _handleFocusChange,
      child: Listener(
        onPointerDown: _handlePointerDown,
        onPointerUp: _handlePointerEnd,
        onPointerCancel: _handlePointerEnd,
        child: widget.child,
      ),
    );
  }
}
