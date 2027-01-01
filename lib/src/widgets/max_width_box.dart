import 'package:flutter/widgets.dart';

/// Keeps its child from growing wider than [maxWidth], for forms and text that
/// are hard to read across a tablet.
///
/// The child gets the constraints this box was given with only the width capped:
/// one that would fill a narrow window still does, and one given an exact height
/// (the body of a `Scaffold`) still gets it. Any space left over goes around the
/// child as [alignment] says.
///
/// It cannot be placed under an [IntrinsicWidth] or [IntrinsicHeight].
class MaxWidthBox extends StatelessWidget {
  /// The widest the child can be, in logical pixels.
  final double maxWidth;

  /// Where the child sits in the space it does not fill. Defaults to the top,
  /// centered horizontally.
  final AlignmentGeometry alignment;

  final Widget child;

  const MaxWidthBox({super.key, this.maxWidth = 560, this.alignment = Alignment.topCenter, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: constraints.enforce(BoxConstraints(maxWidth: maxWidth)),
          child: child,
        ),
      ),
    );
  }
}
