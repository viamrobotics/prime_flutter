import 'package:flutter/widgets.dart';

import '../../prime_flutter.dart';

/// A simple divider widget.
///
/// ```dart
/// const Divider(spacing: 16) // 16px of space above and below the line
/// ```
class Divider extends StatelessWidget {
  /// Space above and below the line. Defaults to none.
  final double spacing;

  /// Space before the line's start and after its end. Defaults to none.
  final double indent;

  const Divider({super.key, this.spacing = 0, this.indent = 0});

  @override
  Widget build(BuildContext context) {
    final line = Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: PrimeTheme.of(context).colorScheme.borderSubtle)),
      ),
    );
    if (spacing == 0 && indent == 0) return line;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing, horizontal: indent),
      child: line,
    );
  }
}
