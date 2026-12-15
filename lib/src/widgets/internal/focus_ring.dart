import 'package:flutter/widgets.dart';

/// Internal: paints Prime's keyboard focus ring over [child] without
/// affecting its layout.
///
/// The ring's outer edge sits [outset] outside the child's box (inside it for
/// negative values). With [EdgeInsets.zero] the ring is drawn on the inside of
/// the box's edge, like a 2px `Border.all`. It is painted in the foreground,
/// so it can extend past the child's box; it takes no hit tests.
class FocusRing extends StatelessWidget {
  static const double width = 2;

  final bool visible;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry outset;
  final Widget child;

  const FocusRing({
    super.key,
    required this.visible,
    required this.color,
    required this.radius,
    this.outset = EdgeInsets.zero,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = outset.resolve(Directionality.maybeOf(context) ?? TextDirection.ltr);
    return CustomPaint(
      foregroundPainter: visible ? FocusRingPainter(color: color, radius: radius, outset: resolved) : null,
      child: child,
    );
  }
}

/// Paints the ring for [FocusRing]. [ringRect] is where the ring's outer edge
/// is drawn for a given child size.
class FocusRingPainter extends CustomPainter {
  final Color color;
  final double radius;
  final EdgeInsets outset;

  const FocusRingPainter({required this.color, required this.radius, required this.outset});

  Rect ringRect(Size size) => Rect.fromLTRB(-outset.left, -outset.top, size.width + outset.right, size.height + outset.bottom);

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(ringRect(size), Radius.circular(radius));
    canvas.drawDRRect(outer, outer.deflate(FocusRing.width), Paint()..color = color);
  }

  @override
  bool shouldRepaint(FocusRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius || oldDelegate.outset != outset;
}
