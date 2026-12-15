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

  void _remove() {
    _entry?.remove();
    _entry = null;
    if (identical(Toast._current, this)) Toast._current = null;
  }
}

/// A toast widget used to show temporary messages.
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

  const Toast({super.key, required this.message, this.variant = ToastVariant.neutral, this.action, this.onClose, this.icon});

  static ToastHandle? _current;

  /// Shows a toast message, and returns a handle that can close it early.
  ///
  /// Only one toast shows at a time: a new one replaces the one on screen,
  /// unless [replace] is false. Toasts that are not replaced stack in the same
  /// spot.
  static ToastHandle show(
    BuildContext context, {
    required String message,
    ToastVariant variant = ToastVariant.neutral,
    Duration duration = const Duration(seconds: 4),
    Widget? action,
    IconData? icon,
    bool replace = true,
  }) {
    if (replace) _current?._remove();
    final handle = ToastHandle._();
    final key = GlobalKey<_ToastOverlayState>();
    handle._key = key;
    final overlay = Overlay.of(context);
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
            bottomOffset: bottomOffset,
            onDismiss: handle._remove,
          ),
        );
      },
    );

    overlay.insert(entry);
    handle._entry = entry;
    _current = handle;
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

        return Container(
          constraints: const BoxConstraints(minHeight: 48, maxWidth: 400),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceOffset,
            borderRadius: BorderRadius.circular(theme.cornerRadius),
            border: Border.all(color: theme.colorScheme.borderSubtle),
          ),
          child: DefaultTextStyle(
            style: theme.textTheme.bodyDefault.copyWith(color: theme.colorScheme.textPrimary),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: action != null ? 4 : 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(icon ?? iconData, color: iconColor, size: 20),
                  const SizedBox(width: 12),
                  Flexible(child: Text(message)),
                  if (action != null) ...[const SizedBox(width: 16), action!],
                  const SizedBox(width: 12),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: onClose,
                      child: Icon(PrimeIcons.close, color: theme.colorScheme.iconSecondary, size: 16),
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

  const _ToastOverlay({
    super.key,
    required this.message,
    required this.variant,
    required this.duration,
    required this.onDismiss,
    required this.bottomOffset,
    this.action,
    this.icon,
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

    _timer = Timer(widget.duration, () {
      _dismiss();
    });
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
          child: Toast(message: widget.message, variant: widget.variant, action: widget.action, icon: widget.icon, onClose: _dismiss),
        ),
      ),
    );
  }
}
