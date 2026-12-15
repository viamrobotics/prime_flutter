import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';

/// The look of a [Progress] indicator.
enum ProgressVariant {
  /// A ring of ticks that light up in turn.
  spinner,

  /// A single braille glyph cycling through its frames, for inline text.
  dots,
}

/// A progress widget. Used to display a progress indicator.
class Progress extends StatefulWidget {
  final double size;

  /// The color of the progress indicator.
  /// If null, it will fallback to [IconTheme] color, and then [PrimeTheme] iconPrimary.
  final Color? color;

  /// The number of ticks to display in the progress indicator.
  final int tickCount;

  final ProgressVariant variant;

  const Progress({super.key, this.size = 16.0, this.color, this.tickCount = 8, this.variant = ProgressVariant.spinner});

  @override
  State<Progress> createState() => _ProgressState();
}

class _ProgressState extends State<Progress> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800), // Adjust speed here
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final color = widget.color ?? IconTheme.of(context).color ?? theme.colorScheme.iconPrimary;

        if (widget.variant == ProgressVariant.dots) {
          const frames = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'];
          return Semantics(
            label: 'Loading',
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Text(
                  frames[(_controller.value * frames.length).floor() % frames.length],
                  style: theme.textTheme.label.copyWith(
                    fontSize: widget.size * 0.75,
                    height: 1,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w400,
                    color: color,
                  ),
                ),
              ),
            ),
          );
        }

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: _SpinnerPainter(color: color, tickCount: widget.tickCount, progress: _controller.value),
              );
            },
          ),
        );
      },
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  final Color color;
  final int tickCount;
  final double progress;

  _SpinnerPainter({required this.color, required this.tickCount, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Config: How long and thick the ticks are relative to size
    final tickLength = radius * 0.35;
    final tickWidth = radius * 0.12;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round; // Makes them "pills" not rectangles

    canvas.save();
    canvas.translate(center.dx, center.dy);

    for (int i = 0; i < tickCount; i++) {
      // Calculate opacity based on rotation
      // We offset the "active" index by the current animation progress
      final double indexRatio = i / tickCount;
      final double distance = (indexRatio - progress);

      // Math magic to create the "trail" effect
      // We normalize the distance to be between 0.0 and 1.0
      double opacity = (distance % 1.0);
      if (opacity < 0) opacity += 1.0;

      // Invert it so the "head" is dark and "tail" is light
      opacity = 1.0 - opacity;

      // Optional: Curve the opacity to make it fade faster or slower
      opacity = math.pow(opacity, 2).toDouble();

      // Set color with calculated opacity
      paint.color = color.withValues(alpha: opacity.clamp(0.2, 1.0)); // Keep min opacity 0.2

      // Draw the tick at the top (12 o'clock position)
      // We draw it at -radius (top) plus padding
      final RRect tick = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -radius + (tickLength / 2)), width: tickWidth, height: tickLength),
        Radius.circular(tickWidth / 2),
      );

      canvas.drawRRect(tick, paint);

      // Rotate canvas for the next tick
      canvas.rotate((2 * math.pi) / tickCount);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// A horizontal progress bar.
///
/// With a [value] between 0 and 1 it shows how much is done. With no value it
/// shows an indeterminate sweep, for work whose length is unknown.
///
/// ```dart
/// ProgressBar(value: uploaded / total)
/// ```
class ProgressBar extends StatefulWidget {
  /// The fraction done, from 0 to 1. Null shows an indeterminate sweep.
  final double? value;

  /// The bar's thickness. Defaults to 4.
  final double height;

  /// The filled part. Defaults to the theme's `actionPrimaryBg`.
  final Color? color;

  /// The unfilled track. Defaults to the theme's `surfaceHighlight`.
  final Color? trackColor;

  /// The accessible label, such as "Uploading".
  final String? semanticLabel;

  const ProgressBar({super.key, this.value, this.height = 4, this.color, this.trackColor, this.semanticLabel});

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> with SingleTickerProviderStateMixin {
  AnimationController? _sweep;

  @override
  void initState() {
    super.initState();
    _syncSweep();
  }

  @override
  void didUpdateWidget(ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSweep();
  }

  void _syncSweep() {
    if (widget.value == null) {
      _sweep ??= AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
    } else {
      _sweep?.dispose();
      _sweep = null;
    }
  }

  @override
  void dispose() {
    _sweep?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    final color = widget.color ?? theme.colorScheme.actionPrimaryBg;
    final track = widget.trackColor ?? theme.colorScheme.surfaceHighlight;
    final value = widget.value?.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(widget.height / 2);

    final Widget bar;
    if (value != null) {
      bar = Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: radius),
          ),
        ),
      );
    } else {
      bar = AnimatedBuilder(
        animation: _sweep!,
        builder: (context, child) => CustomPaint(
          painter: _SweepPainter(progress: _sweep!.value, color: color),
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: radius,
          child: DecoratedBox(
            decoration: BoxDecoration(color: track),
            child: bar,
          ),
        ),
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  final double progress;
  final Color color;

  _SweepPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // A segment a third of the width travels from just off the start to just off the end.
    final segment = size.width / 3;
    final left = -segment + (size.width + segment) * progress;
    final rect = Rect.fromLTWH(left, 0, segment, size.height);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SweepPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.color != color;
}
