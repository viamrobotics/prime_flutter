import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_color_scheme.dart';
import '../theme/prime_theme.dart';
import 'internal/scrollbar_scope.dart';

/// A thin Prime scrollbar for a scroll view.
///
/// `PrimeApp` already gives vertical scroll views a scrollbar on desktop (see
/// [PrimeScrollBehavior]). Wrap a scroll view in a [Scrollbar] when it needs
/// more: a thumb that stays visible while the content overflows, a visible
/// track, a horizontal scrollbar, or a scrollbar on touch devices.
///
/// ```dart
/// final controller = ScrollController();
///
/// Scrollbar(
///   controller: controller,
///   thumbVisibility: true,
///   child: ListView(controller: controller, children: rows),
/// )
/// ```
///
/// Pass the same [controller] to the scroll view. Without one, both use the
/// [PrimaryScrollController]. The scroll view then gets no second scrollbar
/// from [PrimeScrollBehavior].
///
/// On desktop and the desktop web the scrollbar is 8px wide, its thumb
/// darkens while hovered and while dragged, its track shows while the pointer
/// is over it, and the thumb can be dragged and the track clicked to page.
/// On Android and iOS (including the mobile web) it is 4px wide, only shows
/// while scrolling unless [thumbVisibility] is set, and ignores touches, so a
/// drag along the edge scrolls the content.
class Scrollbar extends StatelessWidget {
  /// The width of the scrollbar on desktop.
  static const double desktopThickness = 8;

  /// The width of the scrollbar on Android and iOS.
  static const double touchThickness = 4;

  /// The gap between the thumb and the edge of the scroll view, and at the
  /// ends of the track.
  static const double margin = 2;

  /// The scroll view to follow, usually a [ListView], [GridView] or
  /// [SingleChildScrollView].
  final Widget child;

  /// The scroll view's controller. Defaults to the [PrimaryScrollController].
  final ScrollController? controller;

  /// Keeps the thumb visible whenever the content overflows, instead of
  /// fading it out when scrolling stops. Off by default.
  final bool? thumbVisibility;

  /// Shows the track behind the thumb while the thumb is visible. Off by
  /// default; on desktop the track still shows while the pointer is over it.
  final bool? trackVisibility;

  /// The scrollbar's width. Defaults to [desktopThickness], or
  /// [touchThickness] on Android and iOS.
  final double? thickness;

  /// The thumb's corner radius. Defaults to the theme's corner radius, at most
  /// half the [thickness].
  final Radius? radius;

  /// Whether the thumb can be dragged and the track clicked. Defaults to true
  /// on desktop and false on Android and iOS.
  final bool? interactive;

  /// Which scroll notifications the scrollbar follows. Defaults to the
  /// scroll view directly below it.
  final ScrollNotificationPredicate? notificationPredicate;

  /// Which edge the scrollbar sits on. Defaults to the trailing edge for a
  /// vertical scroll view and the bottom for a horizontal one.
  final ScrollbarOrientation? scrollbarOrientation;

  const Scrollbar({
    super.key,
    required this.child,
    this.controller,
    this.thumbVisibility,
    this.trackVisibility,
    this.thickness,
    this.radius,
    this.interactive,
    this.notificationPredicate,
    this.scrollbarOrientation,
  });

  /// Whether [platform] gets the touch scrollbar.
  static bool isTouchPlatform(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia => true,
    TargetPlatform.linux || TargetPlatform.macOS || TargetPlatform.windows => false,
  };

  /// The color of an idle thumb, shared with [PrimeScrollBehavior]'s scrollbar.
  static Color idleThumbColor(PrimeColorScheme colors) => colors.iconDisabled.withValues(alpha: 0.7);

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final touch = isTouchPlatform(ScrollConfiguration.of(context).getPlatform(context));
    final width = thickness ?? (touch ? touchThickness : desktopThickness);
    return _PrimeRawScrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: trackVisibility,
      thickness: width,
      radius: radius ?? Radius.circular(math.min(theme.cornerRadius, width / 2)),
      interactive: interactive ?? !touch,
      notificationPredicate: notificationPredicate ?? defaultScrollNotificationPredicate,
      scrollbarOrientation: scrollbarOrientation,
      colors: theme.colorScheme,
      child: ExplicitScrollbarScope(child: child),
    );
  }
}

class _PrimeRawScrollbar extends RawScrollbar {
  final PrimeColorScheme colors;

  const _PrimeRawScrollbar({
    required super.child,
    required super.controller,
    required super.thumbVisibility,
    required super.trackVisibility,
    required super.thickness,
    required super.radius,
    required super.interactive,
    required super.notificationPredicate,
    required super.scrollbarOrientation,
    required this.colors,
  }) : super(crossAxisMargin: Scrollbar.margin, mainAxisMargin: Scrollbar.margin, fadeDuration: const Duration(milliseconds: 300));

  @override
  RawScrollbarState<_PrimeRawScrollbar> createState() => _PrimeRawScrollbarState();
}

class _PrimeRawScrollbarState extends RawScrollbarState<_PrimeRawScrollbar> {
  bool _hovered = false;
  bool _dragged = false;

  @override
  void updateScrollbarPainter() {
    super.updateScrollbarPainter();
    final colors = widget.colors;
    final trackShown = showScrollbar && (widget.trackVisibility ?? false) || (enableGestures && (_hovered || _dragged));
    scrollbarPainter
      ..color = _dragged
          ? colors.textSecondary
          : _hovered
          ? colors.textTertiary
          : Scrollbar.idleThumbColor(colors)
      ..trackColor = trackShown ? colors.surfaceHover : const Color(0x00000000)
      ..trackBorderColor = const Color(0x00000000)
      ..trackRadius = widget.radius;
  }

  @override
  void handleThumbPressStart(Offset localPosition) {
    super.handleThumbPressStart(localPosition);
    setState(() => _dragged = true);
  }

  @override
  void handleThumbPressEnd(Offset localPosition, Velocity velocity) {
    super.handleThumbPressEnd(localPosition, velocity);
    setState(() => _dragged = false);
  }

  @override
  void handleHover(PointerHoverEvent event) {
    super.handleHover(event);
    final over = isPointerOverScrollbar(event.position, event.kind, forHover: true);
    if (over != _hovered) setState(() => _hovered = over);
  }

  @override
  void handleHoverExit(PointerExitEvent event) {
    super.handleHoverExit(event);
    if (_hovered) setState(() => _hovered = false);
  }
}
