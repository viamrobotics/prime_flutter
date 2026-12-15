import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../prime_flutter.dart';

enum ToastVariant { neutral, success, info, warning, danger }

/// A toast shown by [Toast.show]. Use it to close the toast early.
class ToastHandle {
  ToastHandle._();

  GlobalKey<_ToastOverlayState>? _key;
  OverlayEntry? _entry;

  /// Whether the toast is still on screen.
  bool get isActive => _entry != null;

  /// Closes the toast with its exit animation.
  void dismiss() {
    final state = _key?.currentState;
    if (state != null) {
      state._dismiss();
    } else {
      _remove();
    }
  }

  OverlayState? _overlay;

  void _remove() {
    _entry?.remove();
    _entry = null;
    final overlay = _overlay;
    if (overlay != null && identical(Toast._current[overlay], this)) Toast._current[overlay] = null;
  }
}

/// A toast widget used to show temporary messages.
///
/// Show one with [Toast.show]. Screen readers announce it when it appears,
/// and its close button can be reached with Tab and pressed with Enter or
/// Space; the toast stays up while focus is on it.
class Toast extends StatelessWidget {
  /// The message to display.
  final String message;

  /// The variant of the toast. Defaults to [ToastVariant.neutral].
  final ToastVariant variant;

  /// An optional action widget (e.g., a button).
  final Widget? action;

  /// Callback for the close button.
  final VoidCallback? onClose;

  /// Replaces the variant's icon. The neutral variant's default is
  /// [PrimeIcons.domain].
  final IconData? icon;

  /// A smaller toast for dense desktop layouts: 13px text, a 16px icon and
  /// 36px minimum height instead of 16px, 20px and 48px.
  final bool compact;

  const Toast({
    super.key,
    required this.message,
    this.variant = ToastVariant.neutral,
    this.action,
    this.onClose,
    this.icon,
    this.compact = false,
  });

  // One current toast per Overlay, so separate Flutter views (multi-view web
  // embedding) and nested navigators do not replace each other's toasts.
  static final Expando<ToastHandle> _current = Expando('Toast._current');

  /// Shows a toast message, and returns a handle that can close it early.
  ///
  /// Only one toast shows at a time in an [Overlay]: a new one replaces the
  /// one on screen in the same overlay, unless [replace] is false. Toasts that
  /// are not replaced stack in the same spot. Toasts in other overlays, such
  /// as another Flutter view on the same web page, are left alone.
  ///
  /// [compact] shows the smaller toast; see [Toast.compact].
  static ToastHandle show(
    BuildContext context, {
    required String message,
    ToastVariant variant = ToastVariant.neutral,
    Duration duration = const Duration(seconds: 4),
    Widget? action,
    IconData? icon,
    bool replace = true,
    bool compact = false,
  }) {
    final overlay = Overlay.of(context);
    final focusParent = FocusScope.of(context, createDependency: false);
    if (replace) _current[overlay]?._remove();
    final handle = ToastHandle._();
    final key = GlobalKey<_ToastOverlayState>();
    handle._key = key;
    handle._overlay = overlay;
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    late OverlayEntry entry;

    // Calculate bottom offset based on Scaffold and SafeArea
    final layoutData = PrimeLayoutData.of(context);
    final safePadding = MediaQuery.of(context).padding.bottom;
    final bottomOffset = (layoutData?.bottomOffset ?? 0) + safePadding + 24;

    entry = OverlayEntry(
      builder: (context) {
        return themes.wrap(
          _ToastOverlay(
            key: key,
            message: message,
            variant: variant,
            duration: duration,
            action: action,
            icon: icon,
            compact: compact,
            focusParent: focusParent,
            bottomOffset: bottomOffset,
            onDismiss: handle._remove,
          ),
        );
      },
    );

    overlay.insert(entry);
    handle._entry = entry;
    _current[overlay] = handle;
    return handle;
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        Color iconColor;
        IconData iconData;

        switch (variant) {
          case ToastVariant.success:
            iconColor = theme.colorScheme.statusSuccessDark;
            iconData = PrimeIcons.checkCircle;
            break;
          case ToastVariant.info:
            iconColor = theme.colorScheme.statusInfoDark;
            iconData = PrimeIcons.information;
            break;
          case ToastVariant.warning:
            iconColor = theme.colorScheme.statusWarningDark;
            iconData = PrimeIcons.alert;
            break;
          case ToastVariant.danger:
            iconColor = theme.colorScheme.statusDangerDark;
            iconData = PrimeIcons.alertCircle;
            break;
          case ToastVariant.neutral:
            iconColor = theme.colorScheme.iconPrimary;
            iconData = PrimeIcons.domain;
            break;
        }

        final textStyle = compact ? theme.textTheme.bodyCompact : theme.textTheme.bodyDefault;
        final iconSize = compact ? 16.0 : 20.0;
        final closeSize = compact ? 14.0 : 16.0;
        final Widget close = Icon(PrimeIcons.close, color: theme.colorScheme.iconSecondary, size: closeSize);

        return Container(
          constraints: BoxConstraints(minHeight: compact ? 36 : 48, maxWidth: 400),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceOffset,
            borderRadius: BorderRadius.circular(theme.cornerRadius),
            border: Border.all(color: theme.colorScheme.borderSubtle),
          ),
          child: DefaultTextStyle(
            style: textStyle.copyWith(color: theme.colorScheme.textPrimary),
            child: Padding(
              padding: compact
                  ? EdgeInsets.symmetric(horizontal: 10, vertical: action != null ? 2 : 8)
                  : EdgeInsets.symmetric(horizontal: 12, vertical: action != null ? 4 : 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(icon ?? iconData, color: iconColor, size: iconSize),
                  SizedBox(width: compact ? 8 : 12),
                  Flexible(child: Text(message)),
                  if (action != null) ...[SizedBox(width: compact ? 12 : 16), action!],
                  SizedBox(width: compact ? 8 : 12),
                  if (onClose == null)
                    MouseRegion(cursor: SystemMouseCursors.click, child: close)
                  else
                    Semantics(
                      container: true,
                      child: Pressable(
                        onTap: onClose,
                        focusable: true,
                        semanticLabel: 'Dismiss notification',
                        focusRingRadius: 4,
                        focusRingOutset: const EdgeInsets.all(4),
                        builder: (context, hovered, pressed) => close,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToastOverlay extends StatefulWidget {
  final String message;
  final ToastVariant variant;
  final Duration duration;
  final Widget? action;
  final VoidCallback onDismiss;
  final double bottomOffset;
  final IconData? icon;
  final bool compact;
  final FocusScopeNode? focusParent;

  const _ToastOverlay({
    super.key,
    required this.message,
    required this.variant,
    required this.duration,
    required this.onDismiss,
    required this.bottomOffset,
    this.action,
    this.icon,
    this.compact = false,
    this.focusParent,
  });

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _offset;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 300),
    );

    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(widget.duration, _dismiss);
  }

  // Keeps the toast up while a keyboard user is on its close button or action.
  void _handleFocusChange(bool focused) {
    if (_controller.status == AnimationStatus.reverse) return;
    if (focused) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  void _dismiss() {
    _timer?.cancel();
    if (_controller.status == AnimationStatus.reverse) return;
    _controller.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: widget.bottomOffset,
      left: 24,
      right: 24,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _opacity,
              child: SlideTransition(position: _offset, child: child),
            );
          },
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              // The overlay sits outside the page's focus scope; joining it puts the close button in the page's Tab order.
              parentNode: widget.focusParent?.context?.mounted ?? false ? widget.focusParent : null,
              onFocusChange: _handleFocusChange,
              child: Toast(
                message: widget.message,
                variant: widget.variant,
                action: widget.action,
                icon: widget.icon,
                compact: widget.compact,
                onClose: _dismiss,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
